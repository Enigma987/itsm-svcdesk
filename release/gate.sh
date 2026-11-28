# ai-generated: 100% - Codex implemented SLO burn-rate decisions, completion-throughput checks, shadow validation and flag ramps.
# Sourced by deploy.sh after the course's plumbing and record helpers.
source release/set-flag.sh

AVAILABILITY_LIMIT=$(calc "$AVAILABILITY_MAX_BURN * (1 - $AVAILABILITY_OBJECTIVE)")
LATENCY_LIMIT=$(calc "$LATENCY_MAX_BURN * (1 - $LATENCY_OBJECTIVE)")
AVAILABILITY_MIN_BAD=$(cfg gate.availability.min_bad_requests)
LATENCY_MIN_BAD=$(cfg gate.latency.min_bad_requests)
WINDOW=$(cfg gate.observation_window)
WINDOW_S=$(dur_seconds "$WINDOW")
EXPECTED_RATE=$(cfg gate.expected_rate)
THROUGHPUT_FRACTION=$(cfg gate.throughput_floor_fraction)
FILTER='job="svcdesk",track="canary",http_route="/kb/search",feature_flag_variant="on"'

# One Prometheus query returns every number at the same evaluation instant.
read_stats() {
  local expression body at
  at=$(( $(now_s) - 2 ))
  expression="label_replace((sum(http_server_request_duration_seconds_count{$FILTER}) or vector(0)),\"measure\",\"total\",\"\",\".*\")"
  expression+=" or label_replace((sum(increase(http_server_request_duration_seconds_count{$FILTER}[$WINDOW])) or vector(0)),\"measure\",\"recent\",\"\",\".*\")"
  expression+=" or label_replace((sum(increase(http_server_request_duration_seconds_count{$FILTER,http_response_status_code=~\"5..\"}[$WINDOW])) or vector(0)),\"measure\",\"errors\",\"\",\".*\")"
  expression+=" or label_replace((sum(increase(http_server_request_duration_seconds_bucket{$FILTER,le=\"$LATENCY_THRESHOLD_S\"}[$WINDOW])) or vector(0)),\"measure\",\"good\",\"\",\".*\")"
  expression+=" or label_replace((max(timestamp(http_server_request_duration_seconds_count{$FILTER})) or vector(0)),\"measure\",\"sample_time\",\"\",\".*\")"
  body=$(curl -fsS --max-time 3 "${PROMETHEUS_URL%/}/api/v1/query" \
    --data-urlencode "time=$at" --data-urlencode "query=$expression") || return 1
  jq -ce 'if .status != "success" then error("Prometheus query failed") else .data.result end
    | map({key: .metric.measure, value: (.value[1] | tonumber)}) | from_entries
    | if (has("total") and has("recent") and has("errors") and has("good") and has("sample_time")
      and all(.[]; type == "number" and . >= 0 and . < 1e100)) then .
      else error("missing or non-finite gate data") end' <<<"$body"
}

apply_flag() {
  local percent=$1 expected sample attempt
  set_flag_percent "$percent" || return 1
  record_action closed-loop "set svcdesk-2-1 enabled percentage to $percent"
  sleep 1
  if [[ $percent == 0 || $percent == 100 ]]; then
    expected=false
    [[ $percent == 100 ]] && expected=true
    for attempt in 1 2 3; do
      if sample=$(stack_curl -fsS --max-time 2 -H 'Content-Type: application/json' \
        -d '{"context":{"targetingKey":"release-gate-state-check"}}' \
        http://flagd:8016/ofrep/v1/evaluate/flags/svcdesk-2-1) \
        && [[ $(jq -r '.value' <<<"$sample") == "$expected" ]]; then
        record_action read-only "confirmed flag state $expected through OFREP"
        return 0
      fi
      sleep 1
    done
    log "flag state did not reach $expected"
    return 1
  fi
}

rollback() {
  local reason=$1
  trap - ERR
  if [[ $RELEASE_STRATEGY == flag ]]; then
    apply_flag 0 || die "could not confirm flag rollback"
  fi
  set_weights 100 0 0 || die "could not restore stable routing"
  record_action closed-loop "restore stable routing 100/0/0"
  finish rolled-back "$reason"
}

control_failure() {
  local status=$1 line=$2
  trap - ERR
  rollback "release control failed with status $status at script line $line"
}
set -E
trap 'control_failure $? $LINENO' ERR
trap 'rollback "release interrupted by a termination signal"' TERM INT

# Counts used for the minimum sample cover this phase. Ratios and throughput use
# the recent window, so completed traffic from before a hang cannot mask it.
observe_phase() {
  local name=$1 minimum_seconds=$2 minimum_requests=$3 rate=$4
  local start boundary baseline stats age total recent errors good slow completed error_share slow_share floor sample_time
  start=$(now_s)
  boundary=$(date -u +%s.%N)
  baseline=
  if stats=$(read_stats); then
    record_action read-only "$name confirmed Prometheus is available before collecting a fresh phase baseline"
  else
    rollback "$name: could not establish the phase's Prometheus baseline"
  fi
  while true; do
    if check "$(time_left_s) <= 8"; then
      rollback "$name: release deadline reached without sufficient healthy evidence"
    fi
    sleep "$INTERVAL_S"
    age=$(( $(now_s) - start ))
    if ! stats=$(read_stats); then
      rollback "$name: Prometheus returned missing, invalid or non-finite measurements"
    fi
    record_action read-only "$name read completed searches, errors and latency buckets from Prometheus"
    total=$(jq -r '.total' <<<"$stats")
    sample_time=$(jq -r '.sample_time' <<<"$stats")
    recent=$(jq -r '.recent' <<<"$stats")
    errors=$(jq -r '.errors' <<<"$stats")
    good=$(jq -r '.good' <<<"$stats")
    # A scrape before the routing/flag change may contain trailing shadow work.
    # Start counting at the first scrape inside this phase, excluding that work.
    if [[ -z $baseline ]] && check "$sample_time >= $boundary"; then
      baseline=$total
      record_action read-only "$name established fresh scrape baseline at counter $baseline"
    fi
    completed=0
    if [[ -n $baseline ]]; then
      completed=$(calc "$total - $baseline")
    fi
    floor=$(calc "$rate * $WINDOW_S * $THROUGHPUT_FRACTION")
    slow=$(calc "$recent - $good")
    log "$name age=${age}s completed=$completed recent=$recent errors=$errors slow=$slow throughput_floor=$floor"
    # A full observation window provides two scrapes even on a newly started track.
    if check "$age >= $WINDOW_S"; then
      if check "$recent < $floor"; then
        rollback "$name: recent completions $recent below throughput floor $floor over $WINDOW"
      fi
      if check "$recent > 0"; then
        error_share=$(calc "$errors / $recent")
        slow_share=$(calc "$slow / $recent")
        if check "$errors >= $AVAILABILITY_MIN_BAD && $error_share > $AVAILABILITY_LIMIT"; then
          rollback "$name: availability bad share $error_share exceeds $AVAILABILITY_LIMIT with $errors failures"
        fi
        if check "$slow >= $LATENCY_MIN_BAD && $slow_share > $LATENCY_LIMIT"; then
          rollback "$name: latency bad share $slow_share exceeds $LATENCY_LIMIT with $slow slow searches"
        fi
        if check "$age >= $minimum_seconds && $completed >= $minimum_requests && $error_share <= $AVAILABILITY_LIMIT && $slow_share <= $LATENCY_LIMIT"; then
          log "$name passed: availability=$error_share latency=$slow_share completed=$completed"
          return 0
        fi
      fi
    fi
  done
}

case $RELEASE_STRATEGY in canary|flag) ;; *) die "unsupported strategy $RELEASE_STRATEGY" ;; esac
record_action read-only "read release plan and accepted Lab 3 SLO thresholds from configuration"
set_weights 100 0 0
record_action closed-loop "isolate candidate at routing weights 100/0/0"
# The stable image ignores the flag; candidate validation needs its real behaviour.
apply_flag 100
start_canary "$CANDIDATE" || rollback "candidate did not become ready while isolated"
record_action closed-loop "start isolated candidate through Compose with no dependency recreation"
set_weights 0 0 100
record_action closed-loop "mirror live searches to candidate while serving users from stable"
observe_phase shadow "$(dur_seconds "$(cfg shadow.min_duration)")" "$(cfg shadow.min_requests)" "$EXPECTED_RATE"
set_weights 100 0 0
record_action closed-loop "finish shadow and restore direct stable routing"

if [[ $RELEASE_STRATEGY == flag ]]; then
  apply_flag 0
  set_weights 0 100 0
  record_action closed-loop "route users to candidate with feature disabled"
  mapfile -t percentages < <(yq '.lab6_deploy.flag.steps[].percent' "$CONFIG_FILE")
  mapfile -t durations < <(yq '.lab6_deploy.flag.steps[].min_duration' "$CONFIG_FILE")
  for index in "${!percentages[@]}"; do
    percent=${percentages[$index]}
    apply_flag "$percent"
    observe_phase "flag-$percent" "$(dur_seconds "${durations[$index]}")" "$MIN_REQUESTS" "$(calc "$EXPECTED_RATE * $percent / 100")"
  done
  apply_flag 100
  record_action closed-loop "promote candidate with feature enabled for all searches"
else
  for index in "${!STEP_WEIGHTS[@]}"; do
    weight=${STEP_WEIGHTS[$index]}
    set_weights "$((100 - weight))" "$weight" 0
    record_action closed-loop "set candidate routing weight to $weight percent"
    observe_phase "canary-$weight" "${STEP_MIN_S[$index]}" "$MIN_REQUESTS" "$(calc "$EXPECTED_RATE * $weight / 100")"
  done
  set_weights 0 100 0
  record_action closed-loop "promote candidate at routing weights 0/100/0"
fi
finish promoted "shadow and every $RELEASE_STRATEGY step passed the configured SLI and completion-throughput gates"
