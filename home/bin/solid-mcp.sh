usage() {
  cat <<'EOF'
Usage: solid-mcp [--headless] [--port PORT] [--allow-path DIR]...

Opens SolidCraft with its control port, and starts the MCP server connected to
it. The output of both goes to this terminal; SolidCraft's stdout is sent to
stderr, so stdout carries only the MCP protocol. Leaving stops both.

  --headless        only the MCP server; do not open SolidCraft, connect to one
                    that is already running on the port
  --port PORT       control port (default 7878)
  --allow-path DIR  let the MCP server use only DIR (repeatable); without it
                    the MCP server may use any path
  -h, --help        this text
EOF
}

die() {
  echo "solid-mcp: $1" >&2
  exit 2
}

port=7878
headless=false
allow_paths=()

while (($#)); do
  case $1 in
    -h | --help)
      usage
      exit 0
      ;;
    --headless)
      headless=true
      ;;
    --port)
      (($# >= 2)) || die "$1 needs a port"
      port=$2
      shift
      ;;
    --allow-path)
      (($# >= 2)) || die "$1 needs a directory"
      allow_paths+=("$2")
      shift
      ;;
    *)
      die "unknown argument: $1 (see --help)"
      ;;
  esac
  shift
done

if ! [[ $port =~ ^[0-9]{1,5}$ ]] || ((10#$port < 1 || 10#$port > 65535)); then
  die "not a port: $port"
fi

mcp=(solidcraft-cli mcp --connect "127.0.0.1:$port")
if ((${#allow_paths[@]})); then
  for dir in "${allow_paths[@]}"; do
    mcp+=(--allow-path "$dir")
  done
else
  mcp+=(--allow-any-path)
fi

pids=()

stop_children() {
  kill "${pids[@]}" 2>/dev/null || true
}

trap stop_children EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP

# Both run in the background so that a signal reaches the traps at once instead
# of after the foreground child ended; the MCP server gets this script's stdin.
if ! $headless; then
  solidcraft --control "$port" >&2 </dev/null &
  pids+=($!)
fi
"${mcp[@]}" <&0 &
mcp_pid=$!
pids+=("$mcp_pid")

wait "$mcp_pid"
