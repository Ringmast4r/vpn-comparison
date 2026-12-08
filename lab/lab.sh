#!/usr/bin/env bash
# VPN // Comparison: the lab.
#
# Two offices and a made-up internet are built on this machine out of Linux network namespaces. The offices are then joined
# three times: with WireGuard, with strongSwan (IPsec, IKEv2) and with OpenVPN, each from the settings in site-to-site/.
# Every time a PC in office A pings a PC in office B, and a capture on the "internet" in between shows what an outsider sees.
#
#   sudo ./lab.sh                   all three, one after the other
#   sudo ./lab.sh wireguard         only one: wireguard, strongswan or openvpn
#   sudo ./lab.sh --speed           also 5 seconds of iperf3 through each tunnel
#   sudo ./lab.sh --keep openvpn    leave that tunnel standing so you can look around
#   sudo ./lab.sh down              remove what --keep or a stopped run left behind
#
# It ends with status 0 only if every tunnel carried the pings and the internet could read none of them.
#
# Needs root and, on Debian or Ubuntu (iperf3 only for --speed):
#   apt install --no-install-recommends iproute2 iputils-ping openssl tcpdump iperf3 \
#               wireguard-tools openvpn charon-systemd strongswan-swanctl libstrongswan-standard-plugins
#
# Nothing here touches the network this machine is really on. Every address is from the ranges kept for examples, the
# namespaces have no way out, and every key is made for the run in a folder under /tmp and deleted with it.

set -euo pipefail
export LC_ALL=C
umask 077

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONF=$HERE/site-to-site
P=vpnlab                                                      # everything this script makes starts with this
PCA=$P-pc-a; A=$P-office-a; NET=$P-internet; B=$P-office-b; PCB=$P-pc-b
PC_B=10.2.0.10

declare -A TITLE=([wireguard]=WireGuard [strongswan]=strongSwan [openvpn]=OpenVPN)
declare -A SETTINGS FIRST WIRE SPEEDS SWAN
RUN=(); SPEED=0; KEEP=""; FAILED=0; W=""; CAP=""

say()  { printf '%s\n' "$*"; }
row()  { printf '  %-5s %-29s %s\n' "$1" "$2" "$3"; }
ok()   { row ok "$1" "$2"; }
bad()  { row FAIL "$1" "$2"; FAILED=1; }
note() { row "" "$1" "$2"; }
show() { say "  $1"; shift; { "$@" 2>> "$W/log" || true; } | sed 's/^/      /'; }      # a command, and what it printed

# ---------- the world: pc-a -- office-a == internet == office-b -- pc-b ----------

down() {
  local ns pid found=0
  for ns in $(ip netns list 2> /dev/null | awk -v p="$P-" 'index($1, p) == 1 { print $1 }'); do
    for pid in $(ip netns pids "$ns" 2> /dev/null); do kill "$pid" 2> /dev/null && found=1; done
  done
  [ $found = 0 ] || sleep 1
  for ns in $(ip netns list 2> /dev/null | awk -v p="$P-" 'index($1, p) == 1 { print $1 }'); do
    for pid in $(ip netns pids "$ns" 2> /dev/null); do kill -9 "$pid" 2> /dev/null || true; done
    ip netns del "$ns" 2> /dev/null || true
  done
  rm -rf /tmp/$P.*
}

build() {
  local ns
  for ns in $PCA $A $NET $B $PCB; do
    ip netns add "$ns"
    ip netns exec "$ns" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1
    ip -n "$ns" link set lo up
  done
  ip -n $PCA link add eth0 type veth peer name lan  netns $A
  ip -n $A   link add wan  type veth peer name to-a netns $NET
  ip -n $B   link add wan  type veth peer name to-b netns $NET
  ip -n $PCB link add eth0 type veth peer name lan  netns $B
  addr() { ip -n "$1" addr add "$3" dev "$2"; ip -n "$1" link set "$2" up; }
  addr $PCA eth0 10.1.0.10/24;       addr $A   lan  10.1.0.1/24
  addr $A   wan  192.0.2.1/24;       addr $NET to-a 192.0.2.254/24
  addr $B   wan  198.51.100.1/24;    addr $NET to-b 198.51.100.254/24
  addr $PCB eth0 10.2.0.10/24;       addr $B   lan  10.2.0.1/24
  ip -n $PCA route add default via 10.1.0.1
  ip -n $A   route add default via 192.0.2.254
  ip -n $B   route add default via 198.51.100.254
  ip -n $PCB route add default via 10.2.0.1
  # the offices and the internet pass packets on; the internet knows the two public networks and nothing else
  for ns in $A $NET $B; do ip netns exec "$ns" sysctl -qw net.ipv4.ip_forward=1; done
}

# ---------- measuring ----------

answered() {                                                  # how many of N pings from pc-a to pc-b came back
  local n
  n=$(ip netns exec $PCA ping -c "$1" -i 0.2 -W 1 -q $PC_B 2> /dev/null | sed -n 's/.* \([0-9][0-9]*\) received.*/\1/p' || true)
  echo "${n:-0}"
}

cap_start() {                                                 # listen on the internet's side of office A's line
  local i
  ip netns exec $NET tcpdump -i to-a -n -U --immediate-mode -Z root -w "$W/$1.pcap" ip > /dev/null 2>&1 &
  CAP=$!
  for i in $(seq 100); do [ -s "$W/$1.pcap" ] && return 0; sleep 0.05; done
  say "tcpdump did not start"; exit 1
}
cap_stop() { sleep 0.4; kill -INT "$CAP" 2> /dev/null || true; wait "$CAP" 2> /dev/null || true; }

packets()  { tcpdump -r "$W/$1.pcap" -n -e -q -t "${@:2}" 2> /dev/null || true; }      # one line for each packet of a capture
count()    { packets "$@" | wc -l | tr -d ' '; }
readable() { count "$1" net 10.0.0.0/8; }                    # packets that show an address inside one of the offices
kinds() {                                                     # "UDP 500 x2, UDP 4500 x2, ESP x2", in the order they came
  packets "$1" | awk '
    { k = "other" }
    / ESP\(/  { k = "ESP" }
    /: UDP, / { k = $0; sub(/: UDP, .*/, "", k); sub(/.*\./, "", k); k = "UDP " k }
    / ICMP /  { k = "ICMP" }
    { if (!(k in n)) order[++m] = k; n[k]++ }
    END { for (i = 1; i <= m; i++) printf "%s%s x%d", (i > 1 ? ", " : ""), order[i], n[order[i]]; print "" }'
}
wire() {                                                      # the size of the usual packet of a capture, as an IP packet
  packets "$1" | awk '
    { f = $0; sub(/.*IPv4, length /, "", f); sub(/:.*/, "", f); c[f - 14]++ }
    END { for (l in c) if (c[l] > best) { best = c[l]; len = l }; print len + 0 }'
}
settings() {                                                  # lines that set something, in both offices' files
  cat "$CONF/$1"/office-* | sed 's/#.*//' \
    | grep -cvE '^[[:space:]]*($|\[.*\][[:space:]]*$|[^[:space:]]+[[:space:]]*\{[[:space:]]*$|\}[[:space:]]*$)' || true
}
speed() {                                                     # 5 seconds of TCP from pc-a to pc-b
  ip netns exec $PCB iperf3 -s -1 -D > /dev/null 2>&1
  sleep 0.5
  ip netns exec $PCA iperf3 -c $PC_B -t 5 -f m 2> /dev/null | awk '/receiver/ { print $(NF - 2) " " $(NF - 1) }'
}

# ---------- WireGuard ----------

wireguard_version() { wg --version | cut -d' ' -f1-2; }
wireguard_up() {
  local s
  for s in a b; do wg genkey > "$W/$s.key" && wg pubkey < "$W/$s.key" > "$W/$s.pub" || return 1; done
  for s in a b; do
    sed -e "s|OFFICE_A_PRIVATE_KEY|$(cat "$W/a.key")|; s|OFFICE_B_PRIVATE_KEY|$(cat "$W/b.key")|" \
        -e "s|OFFICE_A_PUBLIC_KEY|$(cat "$W/a.pub")|; s|OFFICE_B_PUBLIC_KEY|$(cat "$W/b.pub")|" \
        "$CONF/wireguard/office-$s.conf" > "$W/office-$s/wg0.conf"
    ip netns exec "$P-office-$s" wg-quick up "$W/office-$s/wg0.conf" >> "$W/log" 2>&1 || return 1
  done
}
wireguard_status() { show 'office-a$ wg show' ip netns exec $A wg show; }
wireguard_down() {
  local s
  for s in a b; do ip netns exec "$P-office-$s" wg-quick down "$W/office-$s/wg0.conf" >> "$W/log" 2>&1 || true; done
  return 0
}
wireguard_look() { say "  sudo ip netns exec $A wg show"; }

# ---------- strongSwan ----------

strongswan_version() { swanctl --help 2> /dev/null | head -1 | sed 's/ swanctl//'; }
swan() { local s=$1; shift; nsenter -t "${SWAN[$s]}" -m -n "$@"; }      # run a command where that office's daemon lives
strongswan_up() {
  local s i psk
  psk=$(openssl rand -base64 32)
  for s in a b; do
    mkdir -p "$W/office-$s/swanctl"
    sed "s|PRE_SHARED_KEY|$psk|" "$CONF/strongswan/office-$s.swanctl.conf" > "$W/office-$s/swanctl/swanctl.conf"
    # One daemon for each office. "ip netns exec" gives a command its own view of the file system as well, so in there this
    # office's settings can sit at /etc/swanctl and its control socket in an empty /run, without touching the machine's own.
    ip netns exec "$P-office-$s" sh -c 'mount -t tmpfs tmpfs /run && mount --bind "$1" /etc/swanctl && exec charon-systemd' \
      sh "$W/office-$s/swanctl" >> "$W/log" 2>&1 &
    SWAN[$s]=$!
  done
  for s in a b; do
    for i in $(seq 100); do swan "$s" test -S /run/charon.vici 2> /dev/null && break; sleep 0.1; done
    swan "$s" swanctl --load-all >> "$W/log" 2>&1 || return 1
  done
  swan a swanctl --initiate --child lan-to-lan > "$W/initiate.log" 2>&1 || return 1
}
strongswan_status() { show 'office-a$ swanctl --list-sas' swan a swanctl --list-sas; }
strongswan_down() {
  local s
  if [ -n "${SWAN[a]:-}" ]; then swan a swanctl --terminate --ike office-b >> "$W/log" 2>&1 || true; fi
  for s in a b; do if [ -n "${SWAN[$s]:-}" ]; then kill "${SWAN[$s]}" 2> /dev/null || true; fi; done
  for s in a b; do if [ -n "${SWAN[$s]:-}" ]; then wait "${SWAN[$s]}" 2> /dev/null || true; fi; done
  SWAN=()
}
strongswan_look() { say "  sudo nsenter -t ${SWAN[a]} -m -n swanctl --list-sas"; }

# ---------- OpenVPN ----------

openvpn_version() { openvpn --version | head -1 | cut -d' ' -f1-2; }
openvpn_up() {
  local s other i
  for s in a b; do
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:secp384r1 -nodes -sha256 -days 30 -subj "/CN=office-$s" \
      -keyout "$W/office-$s/office-$s.key" -out "$W/office-$s/office-$s.crt" >> "$W/log" 2>&1 || return 1
    openssl x509 -in "$W/office-$s/office-$s.crt" -noout -fingerprint -sha256 | cut -d= -f2 > "$W/$s.fingerprint"
  done
  for s in a b; do
    if [ $s = a ]; then other=b; else other=a; fi
    sed "s|PEER_FINGERPRINT|$(cat "$W/$other.fingerprint")|" "$CONF/openvpn/office-$s.conf" > "$W/office-$s/openvpn.conf"
    ip netns exec "$P-office-$s" openvpn --cd "$W/office-$s" --config openvpn.conf --verb 4 --daemon \
      --log "$W/office-$s/openvpn.log" --writepid "$W/office-$s/openvpn.pid" || return 1
  done
  for i in $(seq 300); do
    [ "$(cat "$W"/office-?/openvpn.log 2> /dev/null | grep -c 'Initialization Sequence Completed')" -ge 2 ] && return 0
    sleep 0.1
  done
  return 1
}
openvpn_status() {
  show "office-a\$ grep -E 'ovpn-dco|Peer Conn|Data Channel: c|Completed' openvpn.log | cut -d' ' -f4-" \
    sh -c 'grep -E "ovpn-dco|Peer Conn|Data Channel: c|Completed" "$1" | cut -d" " -f4-' sh "$W/office-a/openvpn.log"
}
openvpn_down() {
  local s pid i
  for s in a b; do
    pid=$(cat "$W/office-$s/openvpn.pid" 2> /dev/null || true)
    [ -n "$pid" ] || continue
    kill "$pid" 2> /dev/null || true
    for i in $(seq 50); do [ -d "/proc/$pid" ] || break; sleep 0.1; done
  done
  return 0
}
openvpn_look() { say "  sudo tail $W/office-a/openvpn.log"; }

# ---------- one run ----------

no_tunnel() {
  local n first
  say "no tunnel"
  cap_start none; n=$(answered 3); cap_stop
  if [ "$n" = 0 ]; then ok "pc-a pings pc-b" "0 of 3 answered, as it should be"
  else bad "pc-a pings pc-b" "$n of 3 answered with no tunnel at all"; fi
  first=$(packets none | head -1 | sed 's/.*length [0-9]*: //; s/, id.*//')
  note "the internet could read" "$(readable none) of $(count none): $first"
  if [ $SPEED = 1 ]; then                                     # for comparison: let the internet route the offices for a moment
    ip -n $NET route add 10.1.0.0/24 via 192.0.2.1; ip -n $NET route add 10.2.0.0/24 via 198.51.100.1
    note "5 s of iperf3, no encryption" "$(speed)"
    ip -n $NET route del 10.1.0.0/24; ip -n $NET route del 10.2.0.0/24
  fi
}

run() {
  local t=$1 n=0 tries=0 seen
  say ""
  say "${TITLE[$t]}   $("${t}_version"), Linux $(uname -r | cut -d- -f1)"
  SETTINGS[$t]=$(settings "$t")
  cap_start "$t-setup"
  if ! "${t}_up"; then
    cap_stop; bad "bring it up" "failed; the last lines of its logs:"
    tail -n 12 "$W"/log "$W"/initiate.log "$W"/office-a/openvpn.log 2> /dev/null | sed 's/^/      /'
    "${t}_down"; return 0
  fi
  while [ "$n" != 1 ] && [ $tries -lt 5 ]; do n=$(answered 1); tries=$((tries + 1)); done
  cap_stop
  FIRST[$t]=$(count "$t-setup")
  if [ "$n" = 1 ]; then ok "first answer after" "${FIRST[$t]} packets ($(kinds "$t-setup"))"
  else bad "first answer" "none after $tries pings"; fi
  cap_start "$t-data"; n=$(answered 3); cap_stop
  if [ "$n" = 3 ]; then ok "pc-a pings pc-b" "3 of 3 answered"; else bad "pc-a pings pc-b" "$n of 3 answered"; fi
  seen=$(($(readable "$t-setup") + $(readable "$t-data")))
  if [ "$seen" = 0 ]; then
    ok "the internet could read" "nothing; it saw $(kinds "$t-data"), like this one:"
    say "        $(packets "$t-data" | head -1 | sed 's/.*IPv4, length [0-9]*: //')"
  else bad "the internet could read" "$seen packets with office addresses"; fi
  WIRE[$t]=$(wire "$t-data")
  note "an 84-byte ping on the wire" "${WIRE[$t]} bytes"
  note "settings you write" "${SETTINGS[$t]}, in 2 files"
  if [ $SPEED = 1 ]; then SPEEDS[$t]=$(speed); note "5 s of iperf3 through it" "${SPEEDS[$t]}"; fi
  "${t}_status"
  [ "$KEEP" = "$t" ] || "${t}_down"
}

summary() {
  local t
  line() {
    local -n values=$2
    printf '  %-36s' "$1"; for t in "${RUN[@]}"; do printf '%-16s' "${values[$t]:--}${3:-}"; done; say ""
  }
  say ""
  printf '  %-36s' "side by side"; for t in "${RUN[@]}"; do printf '%-16s' "${TITLE[$t]}"; done; say ""
  line "settings you write" SETTINGS
  line "packets until the first answer" FIRST
  line "an 84-byte ping on the wire" WIRE " bytes"
  if [ $SPEED = 1 ]; then line "5 s of iperf3 through it" SPEEDS; fi
}

main() {
  local arg t c missing=()
  for arg in "$@"; do
    case $arg in
      down) [ "$(id -u)" = 0 ] || { say "run it with sudo"; exit 1; }; down; exit 0 ;;
      --speed) SPEED=1 ;;
      --keep) KEEP=next ;;
      wireguard | strongswan | openvpn) RUN+=("$arg"); [ "$KEEP" != next ] || KEEP=$arg ;;
      -h | --help) sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
      *) sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 1 ;;
    esac
  done
  [ "$KEEP" != next ] || { say "--keep needs a name after it: wireguard, strongswan or openvpn"; exit 1; }
  [ ${#RUN[@]} -gt 0 ] || RUN=(wireguard strongswan openvpn)
  [ "$(id -u)" = 0 ] || { say "run it with sudo: only root may make network namespaces"; exit 1; }

  for c in ip ping openssl tcpdump nsenter; do command -v $c > /dev/null || missing+=("$c"); done
  for t in "${RUN[@]}"; do
    case $t in
      wireguard) for c in wg wg-quick; do command -v $c > /dev/null || missing+=("$c"); done ;;
      strongswan) for c in swanctl charon-systemd; do command -v $c > /dev/null || missing+=("$c"); done ;;
      openvpn) command -v openvpn > /dev/null || missing+=(openvpn) ;;
    esac
  done
  [ $SPEED = 0 ] || command -v iperf3 > /dev/null || missing+=(iperf3)
  if [ ${#missing[@]} -gt 0 ]; then
    say "not installed: ${missing[*]}"
    say "on Debian or Ubuntu: sudo apt install --no-install-recommends iproute2 iputils-ping openssl tcpdump iperf3 wireguard-tools openvpn charon-systemd strongswan-swanctl libstrongswan-standard-plugins"
    exit 1
  fi

  down
  [ -n "$KEEP" ] || trap down EXIT
  W=$(mktemp -d /tmp/$P.XXXXXX)
  mkdir "$W/office-a" "$W/office-b"
  modprobe -a wireguard esp4 xfrm_user tun 2> /dev/null || true
  build

  local ways=("" "one way" "two ways" "three ways")
  say "VPN // Comparison lab $(cat "$HERE/../VERSION" 2> /dev/null || true)"
  say "two offices and a made-up internet on this machine, joined ${ways[${#RUN[@]}]:-${#RUN[@]} times}"
  say ""
  say "  pc-a 10.1.0.10 -- office-a 192.0.2.1 == internet == 198.51.100.1 office-b -- pc-b 10.2.0.10"
  say ""
  no_tunnel
  for t in "${RUN[@]}"; do run "$t"; done
  summary
  say ""
  if [ $FAILED = 0 ]; then say "every tunnel carried the pings, and the internet could read none of them"
  else say "FAILED: see the lines marked FAIL"; fi
  if [ -n "$KEEP" ]; then
    say ""
    say "${TITLE[$KEEP]} is left standing. Look around:"
    "${KEEP}_look"
    say "  sudo ip netns exec $PCA ping $PC_B"
    say "  sudo ip netns exec $NET tcpdump -n -i to-a"
    say "remove it with: sudo ./lab.sh down"
  fi
  exit $FAILED
}

main "$@"
