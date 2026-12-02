#!/usr/bin/env bash
# pizote.extract stack manager. First argument is the environment: dev or prd.
# Default is the interactive menu. Pass a command for headless use.
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
COMPOSE_ABS=$REPO_ROOT/docker-compose.yml
ENVIRONMENT=
ENV_FILE=
PROFILE=
START_SH_MENU=0
APP_SERVICE=app

usage() {
  cat >&2 <<'EOF'
Usage: bin/start.sh <dev|prd> [command]

With no command, the interactive menu opens. Pass a command to run headless.

Environments use separate compose projects, host ports, and output directories.
Host ports are stored in .env.dev and .env.prd. A busy saved port is replaced.

Lifecycle:
  start       Build and start detached
  start-fg    Start detached, then follow logs (Ctrl-C stops the log only)
  stop        Stop this environment (volumes kept)
  restart     Stop, then start detached
  recreate    Force-recreate containers (rebuild)
  pause       Pause running containers
  unpause     Resume paused containers

Observe:
  status      Containers, ports, and URLs
  logs        Follow logs (--tail=200)
  health      Hit /healthz until ready or fail
  top         Processes inside the stack
  images      Images used by this project
  urls        Print the UI URL and output path
  config      Show the rendered compose config

Build / image:
  build       Build the image (--pull)
  pull        Pull base images for the build

Operate:
  shell       Open a shell in the app container
  exec        Run a one-shot command in the app (pass args after --)
  clean-out   Empty this environment's output directory (confirm twice)
  reassign-port  Pick a new free host port and write it to the env file

Dangerous:
  nuke        Remove containers, network, and volumes (confirm twice)

Other:
  menu        Interactive menu (default)
  help        Show this text

Examples:
  bin/start.sh dev
  bin/start.sh prd start
  bin/start.sh dev health
  bin/start.sh prd exec -- python -c 'print(1)'
  MENU_QUIET=1 bin/start.sh prd start
EOF
}

read_dotenv_value() {
  local file="$1" want="$2" line key value
  [[ -f "$file" ]] || return 1
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "${line:0:1}" == "#" ]] && continue
    key="${line%%=*}"
    key="${key%"${key##*[![:space:]]}"}"
    key="${key#"${key%%[![:space:]]*}"}"
    [[ "$key" == "$want" ]] || continue
    value="${line#*=}"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    if [[ ${#value} -ge 2 && "$value" == \"*\" && "$value" == *\" ]]; then
      value="${value:1:${#value}-2}"
    elif [[ ${#value} -ge 2 && "$value" == \'*\' && "$value" == *\' ]]; then
      value="${value:1:${#value}-2}"
    fi
    printf '%s' "$value"
    return 0
  done <"$file"
  return 1
}

load_env() {
  local line key value
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "${line:0:1}" == "#" ]] && continue
    key="${line%%=*}"
    key="${key%"${key##*[![:space:]]}"}"
    key="${key#"${key%%[![:space:]]*}"}"
    [[ "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    value="$(read_dotenv_value "$ENV_FILE" "$key" || true)"
    printf -v "$key" '%s' "$value"
    export "$key"
  done <"$ENV_FILE"
  if [[ -z "${COMPOSE_PROJECT_NAME:-}" ]]; then
    COMPOSE_PROJECT_NAME="pizote_extract_${ENVIRONMENT}"
    export COMPOSE_PROJECT_NAME
  fi
  PUBLIC_HOST="${PUBLIC_HOST:-127.0.0.1}"
  export PUBLIC_HOST
  OUTPUT_HOST_DIR="${OUTPUT_HOST_DIR:-./output/${ENVIRONMENT}}"
  export OUTPUT_HOST_DIR
}

hydrate_token() {
  local home_file token
  if [[ -n "${BRIEF_TOKEN:-}" ]]; then
    return 0
  fi
  home_file="${BRIEF_CONFIG:-$HOME/.config/brief/config.env}"
  if [[ ! -f "$home_file" ]]; then
    return 0
  fi
  token="$(read_dotenv_value "$home_file" TOKEN || true)"
  if [[ -n "$token" ]]; then
    BRIEF_TOKEN=$token
    export BRIEF_TOKEN
    printf 'Using the brief token from %s for this run. It was not written to %s.\n' \
      "$home_file" "$ENV_FILE" >&2
  fi
}

require_compose_file() {
  if [[ ! -f "$COMPOSE_ABS" ]]; then
    printf 'ERROR: compose file missing: %s\n' "$COMPOSE_ABS" >&2
    exit 1
  fi
  if [[ ! -f "$ENV_FILE" ]]; then
    printf 'ERROR: env file missing: %s\n' "$ENV_FILE" >&2
    exit 1
  fi
}

_compose_invoke() {
  docker compose \
    --project-directory "$REPO_ROOT" \
    -f "$COMPOSE_ABS" \
    --env-file "$ENV_FILE" \
    -p "$COMPOSE_PROJECT_NAME" \
    --profile "$PROFILE" \
    "$@"
}

dc() {
  _compose_invoke "$@"
}

quiet_dc() {
  local log status
  if [[ "${MENU_QUIET:-0}" != "1" ]]; then
    dc "$@"
    return
  fi
  log=$(mktemp "${TMPDIR:-/tmp}/pizote-startsh.XXXXXX")
  set +e
  _compose_invoke "$@" >"$log" 2>&1
  status=$?
  set -e
  if [[ "$status" -ne 0 ]]; then
    printf 'ERROR: docker compose failed (%s).\n' "$status" >&2
    cat "$log" >&2
    rm -f "$log"
    return "$status"
  fi
  rm -f "$log"
}

stream_compose_ops() {
  [[ "$START_SH_MENU" == "1" && "${MENU_QUIET:-0}" == "0" ]]
}

run_dc() {
  if stream_compose_ops; then
    dc "$@"
  else
    quiet_dc "$@"
  fi
}

wait_ack_if_menu() {
  [[ "$START_SH_MENU" == "1" ]] || return 0
  if [[ -r /dev/tty && -w /dev/tty ]]; then
    read -r -n1 -s -p 'Press any key…' </dev/tty || true
    printf '\n' >&2
  else
    read -r -n1 -s -p 'Press any key…' || true
    printf '\n' >&2
  fi
}

print_banner() {
  printf 'Project: %s\nEnvironment: %s\nRepo: %s\nCompose: %s\nEnv file: %s\nProfile: %s\n' \
    "$COMPOSE_PROJECT_NAME" "$ENVIRONMENT" "$REPO_ROOT" "$COMPOSE_ABS" "$ENV_FILE" "$PROFILE" >&2
}

current_port() {
  read_dotenv_value "$ENV_FILE" WEB_HOST_PORT || true
}

urls_hint() {
  local port
  port="$(current_port)"
  printf 'UI: http://%s:%s/\n' "${PUBLIC_HOST:-127.0.0.1}" "${port:-unset}" >&2
  printf 'Health: http://%s:%s/healthz\n' "${PUBLIC_HOST:-127.0.0.1}" "${port:-unset}" >&2
  printf 'Output: %s\n' "$REPO_ROOT/${OUTPUT_HOST_DIR#./}" >&2
}

ui_base_url() {
  local port
  port="$(current_port)"
  printf 'http://%s:%s' "${PUBLIC_HOST:-127.0.0.1}" "${port:-0}"
}

port_in_use() {
  local port="$1"
  if command -v ss >/dev/null 2>&1; then
    ss -ltnH | awk '{print $4}' | grep -Eq "(^|:)${port}$"
    return $?
  fi
  python3 -c 'import socket,sys
s=socket.socket()
try:
    s.bind(("0.0.0.0", int(sys.argv[1])))
except OSError:
    sys.exit(0)
finally:
    s.close()
sys.exit(1)' "$port"
}

port_owned_by_project() {
  local port="$1"
  docker ps \
    --filter "label=com.docker.compose.project=${COMPOSE_PROJECT_NAME}" \
    --format '{{.Ports}}' 2>/dev/null | grep -Eq ":${port}->"
}

allocate_port() {
  python3 -c 'import socket
s=socket.socket()
s.bind(("0.0.0.0", 0))
print(s.getsockname()[1])
s.close()'
}

update_dotenv_value() {
  local file="$1" key="$2" value="$3" tmp found=0 line
  tmp=$(mktemp "${TMPDIR:-/tmp}/pizote-dotenv.XXXXXX")
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ ^[[:space:]]*${key}= ]]; then
      printf '%s=%s\n' "$key" "$value" >>"$tmp"
      found=1
    else
      printf '%s\n' "$line" >>"$tmp"
    fi
  done <"$file"
  if [[ "$found" -eq 0 ]]; then
    printf '%s=%s\n' "$key" "$value" >>"$tmp"
  fi
  mv "$tmp" "$file"
}

ensure_host_port() {
  local current port tries=0
  current="$(current_port)"
  if [[ -n "$current" ]] && port_owned_by_project "$current"; then
    WEB_HOST_PORT=$current
    export WEB_HOST_PORT
    return 0
  fi
  if [[ -n "$current" ]] && ! port_in_use "$current"; then
    WEB_HOST_PORT=$current
    export WEB_HOST_PORT
    return 0
  fi
  while [[ "$tries" -lt 30 ]]; do
    port="$(allocate_port)"
    if ! port_in_use "$port"; then
      update_dotenv_value "$ENV_FILE" WEB_HOST_PORT "$port"
      WEB_HOST_PORT=$port
      export WEB_HOST_PORT
      if [[ -n "$current" ]]; then
        printf 'Host port %s is busy. %s now uses %s.\n' "$current" "$ENVIRONMENT" "$port" >&2
      else
        printf 'Assigned host port %s for %s.\n' "$port" "$ENVIRONMENT" >&2
      fi
      return 0
    fi
    tries=$((tries + 1))
  done
  printf 'ERROR: no free host port for %s.\n' "$ENVIRONMENT" >&2
  return 1
}

prepare_output_dir() {
  mkdir -p "$REPO_ROOT/${OUTPUT_HOST_DIR#./}"
}

validate_config() {
  run_dc config -q
}

cmd_start_detached() {
  ensure_host_port
  hydrate_token
  prepare_output_dir
  validate_config
  run_dc up --build -d --remove-orphans
  print_banner
  run_dc ps -a
  urls_hint
}

cmd_start_attached() {
  cmd_start_detached
  wait_ack_if_menu
  set +e
  dc logs -f --tail=200
  set -e
}

cmd_stop() {
  print_banner
  run_dc down --remove-orphans
}

cmd_restart() {
  cmd_stop
  cmd_start_detached
}

cmd_recreate() {
  ensure_host_port
  hydrate_token
  prepare_output_dir
  validate_config
  run_dc up --build -d --force-recreate --remove-orphans
  print_banner
  run_dc ps -a
  urls_hint
}

cmd_pause() {
  print_banner
  run_dc pause
}

cmd_unpause() {
  print_banner
  run_dc unpause
}

cmd_status() {
  print_banner
  run_dc ps -a
  urls_hint
}

cmd_logs() {
  dc logs -f --tail=200
}

cmd_health() {
  local port url i
  port="$(current_port)"
  if [[ -z "$port" ]]; then
    printf 'ERROR: WEB_HOST_PORT is not set in %s.\n' "$ENV_FILE" >&2
    return 1
  fi
  url="$(ui_base_url)/healthz"
  printf 'Checking %s\n' "$url" >&2
  for i in $(seq 1 30); do
    if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
      curl -fsS --max-time 2 "$url"
      printf '\n' >&2
      return 0
    fi
    sleep 1
  done
  printf 'ERROR: health check failed for %s\n' "$url" >&2
  return 1
}

cmd_top() {
  print_banner
  run_dc top
}

cmd_images() {
  print_banner
  run_dc images
}

cmd_config() {
  print_banner
  dc config
}

cmd_build_only() {
  ensure_host_port
  run_dc build --pull
}

cmd_pull() {
  ensure_host_port
  run_dc pull --ignore-buildable || run_dc build --pull
}

cmd_shell() {
  print_banner
  if ! dc ps --status running -q "$APP_SERVICE" >/dev/null 2>&1; then
    printf 'ERROR: %s is not running. Start the stack first.\n' "$APP_SERVICE" >&2
    return 1
  fi
  if dc exec -T "$APP_SERVICE" sh -c 'command -v bash >/dev/null' >/dev/null 2>&1; then
    dc exec "$APP_SERVICE" bash
  else
    dc exec "$APP_SERVICE" sh
  fi
}

cmd_exec() {
  if [[ "${1:-}" == "--" ]]; then
    shift
  fi
  if [[ "$#" -eq 0 ]]; then
    printf 'ERROR: pass a command after exec, e.g. bin/start.sh %s exec -- python -V\n' "$ENVIRONMENT" >&2
    return 1
  fi
  if ! dc ps --status running -q "$APP_SERVICE" >/dev/null 2>&1; then
    printf 'ERROR: %s is not running. Start the stack first.\n' "$APP_SERVICE" >&2
    return 1
  fi
  dc exec "$APP_SERVICE" "$@"
}

cmd_clean_out() {
  local dir confirm confirm2
  dir="$REPO_ROOT/${OUTPUT_HOST_DIR#./}"
  print_banner
  printf 'This empties files under %s for %s only.\n' "$dir" "$COMPOSE_PROJECT_NAME" >&2
  read -r -p 'Type the project name to confirm: ' confirm
  if [[ "$confirm" != "$COMPOSE_PROJECT_NAME" ]]; then
    printf 'Aborted (name mismatch).\n' >&2
    return 0
  fi
  read -r -p 'Second confirm: type YES to empty the output directory: ' confirm2
  if [[ "$confirm2" != "YES" ]]; then
    printf 'Aborted.\n' >&2
    return 0
  fi
  mkdir -p "$dir"
  find "$dir" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} +
  printf 'Output directory cleared: %s\n' "$dir" >&2
}

cmd_reassign_port() {
  local old port tries=0
  old="$(current_port)"
  print_banner
  while [[ "$tries" -lt 30 ]]; do
    port="$(allocate_port)"
    if [[ "$port" == "$old" ]]; then
      tries=$((tries + 1))
      continue
    fi
    if ! port_in_use "$port"; then
      update_dotenv_value "$ENV_FILE" WEB_HOST_PORT "$port"
      WEB_HOST_PORT=$port
      export WEB_HOST_PORT
      printf 'Host port for %s is now %s (was %s).\n' "$ENVIRONMENT" "$port" "${old:-unset}" >&2
      printf 'Restart the stack for the new port to take effect.\n' >&2
      urls_hint
      return 0
    fi
    tries=$((tries + 1))
  done
  printf 'ERROR: no free host port for %s.\n' "$ENVIRONMENT" >&2
  return 1
}

cmd_nuke() {
  print_banner
  printf 'This deletes containers, the network, and volumes for %s only.\n' "$COMPOSE_PROJECT_NAME" >&2
  local confirm confirm2
  read -r -p 'Type the project name to confirm: ' confirm
  if [[ "$confirm" != "$COMPOSE_PROJECT_NAME" ]]; then
    printf 'Aborted (name mismatch).\n' >&2
    return 0
  fi
  read -r -p 'Second confirm: type YES to delete volumes: ' confirm2
  if [[ "$confirm2" != "YES" ]]; then
    printf 'Aborted.\n' >&2
    return 0
  fi
  run_dc down -v --remove-orphans
}

cmd_urls() {
  print_banner
  urls_hint
}

show_menu() {
  print_banner
  urls_hint
  cat >&2 <<'EOF'

Lifecycle
  1  start-fg      Start and follow logs
  2  start         Start detached
  3  stop          Stop (keep volumes)
  4  restart       Stop and start
  5  recreate      Force-recreate containers
  6  pause         Pause containers
  7  unpause       Resume containers

Observe
  8  status        Container status
  9  logs          Follow logs
 10  health        Check /healthz
 11  top           Processes in the stack
 12  images        Project images
 13  urls          Show URLs
 14  config        Rendered compose config

Build
 15  build         Build the image
 16  pull          Pull base images

Operate
 17  shell         Shell in the app container
 18  clean-out     Empty the mapped output folder
 19  reassign-port Pick a new free host port

Dangerous
 20  nuke          Delete volumes (confirm twice)

  0  exit
EOF
}

menu_loop() {
  local choice
  START_SH_MENU=1
  while true; do
    show_menu
    read -r -p 'Choice: ' choice || return 0
    set +e
    case "$choice" in
      1) cmd_start_attached ;;
      2) cmd_start_detached ;;
      3) cmd_stop ;;
      4) cmd_restart ;;
      5) cmd_recreate ;;
      6) cmd_pause ;;
      7) cmd_unpause ;;
      8) cmd_status ;;
      9) cmd_logs ;;
      10) cmd_health ;;
      11) cmd_top ;;
      12) cmd_images ;;
      13) cmd_urls ;;
      14) cmd_config ;;
      15) cmd_build_only ;;
      16) cmd_pull ;;
      17) cmd_shell ;;
      18) cmd_clean_out ;;
      19) cmd_reassign_port ;;
      20) cmd_nuke ;;
      0|q|exit) set -e; return 0 ;;
      *) printf 'Unknown choice.\n' >&2 ;;
    esac
    set -e
    wait_ack_if_menu
  done
}

dispatch() {
  local cmd="$1"
  shift || true
  case "$cmd" in
    start) cmd_start_detached ;;
    start-fg) cmd_start_attached ;;
    stop) cmd_stop ;;
    restart) cmd_restart ;;
    recreate) cmd_recreate ;;
    pause) cmd_pause ;;
    unpause) cmd_unpause ;;
    status) cmd_status ;;
    logs) cmd_logs ;;
    health) cmd_health ;;
    top) cmd_top ;;
    images) cmd_images ;;
    urls) cmd_urls ;;
    config) cmd_config ;;
    build) cmd_build_only ;;
    pull) cmd_pull ;;
    shell) cmd_shell ;;
    exec) cmd_exec "$@" ;;
    clean-out|clean_out) cmd_clean_out ;;
    reassign-port|reassign_port) cmd_reassign_port ;;
    nuke) cmd_nuke ;;
    menu) menu_loop ;;
    help|-h|--help) usage ;;
    *)
      printf 'ERROR: unknown command: %s\n' "$cmd" >&2
      usage
      exit 1
      ;;
  esac
}

main() {
  local arg=${1:-}
  if [[ -z "$arg" || "$arg" == "-h" || "$arg" == "--help" || "$arg" == "help" ]]; then
    usage
    [[ -z "$arg" ]] && exit 1
    exit 0
  fi
  case "$arg" in
    dev|prd) ENVIRONMENT=$arg ;;
    *)
      printf 'ERROR: first argument must be dev or prd.\n' >&2
      usage
      exit 1
      ;;
  esac
  shift
  ENV_FILE=$REPO_ROOT/.env.$ENVIRONMENT
  PROFILE=$ENVIRONMENT
  require_compose_file
  load_env
  if [[ "$#" -eq 0 ]]; then
    dispatch menu
  else
    dispatch "$@"
  fi
}

main "$@"
