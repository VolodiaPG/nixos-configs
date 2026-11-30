#!/usr/bin/env bash
# Throwaway Ubuntu 26.04 desktop VM for testing the Ansible install.
#
#   scripts/vm.sh                      boot the VM (first time: create it), then
#                                      run bootstrap + the work and gaming layers
#   scripts/vm.sh up [--headless]      boot only
#   scripts/vm.sh install [all|work|gaming] [-- <ansible-playbook args>]
#                                      e.g. install -- --skip-tags svp
#                                           install work -- --tags base,users
#   scripts/vm.sh ssh [cmd...]         shell (or command) in the VM
#   scripts/vm.sh reset                back to the clean desktop, before Ansible
#   scripts/vm.sh down                 power off
#   scripts/vm.sh destroy              delete the VM (keeps the cached image)
#   scripts/vm.sh status
#
# What the VM is: Ubuntu's 26.04 cloud image plus ubuntu-desktop-minimal,
# installed by cloud-init on first boot. That is the GNOME desktop the
# official image installs, minus the installer itself (and with cloud-init
# and netplan's networkd left in place). A second 1 GiB disk labelled
# `Games` stands in for msi's game disk. Right after the desktop install the
# disk is snapshotted as "fresh"; `reset` returns to it in seconds.
#
# Login (GDM window or ssh): volodia / $VM_PASSWORD. Sudo needs no password.
#
# Settings, as environment variables:
#   VM_MEM (MiB, 6144)  VM_CPUS (4)  VM_DISK (50G)  VM_SSH_PORT (2222)
#   VM_PASSWORD (volodia)  VM_DISPLAY (gtk if a desktop session, else none)
#   VM_DESKTOP (1; 0 = no GNOME, a quick server-only VM. Read at creation)
#
# Needs: qemu-system-x86_64, qemu-img, KVM (/dev/kvm), mkfs.vfat + mcopy
# (mtools), mkfs.ext4, curl, ssh-keygen, ansible-playbook. State lives in
# ansible/.vm/ (gitignored).
set -euo pipefail

ANSIBLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE="$ANSIBLE_DIR/.vm"
IMAGE_URL_DIR="https://cloud-images.ubuntu.com/resolute/current"
IMAGE_NAME="resolute-server-cloudimg-amd64.img"
BASE="$STATE/$IMAGE_NAME"
DISK="$STATE/disk.qcow2"
GAMES="$STATE/games.img"
SEED="$STATE/seed.img"
KEY="$STATE/id_ed25519"
PIDFILE="$STATE/qemu.pid"
CONSOLE="$STATE/console.log"

VM_MEM="${VM_MEM:-6144}"
VM_CPUS="${VM_CPUS:-4}"
VM_DISK="${VM_DISK:-50G}"
VM_SSH_PORT="${VM_SSH_PORT:-2222}"
VM_PASSWORD="${VM_PASSWORD:-volodia}"
VM_DESKTOP="${VM_DESKTOP:-1}"
if [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
  VM_DISPLAY="${VM_DISPLAY:-gtk}"
else
  VM_DISPLAY="${VM_DISPLAY:-none}"
fi
export VM_SSH_PORT # read by inventory/vm.yml

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

running() { [[ -f "$PIDFILE" ]] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; }

vm_ssh() {
  ssh -i "$KEY" -p "$VM_SSH_PORT" \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o IdentitiesOnly=yes -o LogLevel=ERROR -o ConnectTimeout=5 \
    volodia@127.0.0.1 "$@"
}

wait_ssh() {
  log "waiting for ssh on 127.0.0.1:$VM_SSH_PORT (console: $CONSOLE)"
  for _ in $(seq 1 180); do
    vm_ssh true 2>/dev/null && return 0
    running || die "the VM exited during boot, see $CONSOLE"
    sleep 5
  done
  die "ssh did not come up within 15 minutes, see $CONSOLE"
}

check_tools() {
  local missing=()
  for c in qemu-system-x86_64 qemu-img mkfs.vfat mcopy mkfs.ext4 curl ssh-keygen sha256sum; do
    command -v "$c" >/dev/null || missing+=("$c")
  done
  ((${#missing[@]} == 0)) || die "missing tools: ${missing[*]}"
  [[ -r /dev/kvm && -w /dev/kvm ]] || die "/dev/kvm is not usable by $(id -un)"
}

fetch_image() {
  [[ -f "$BASE.ok" ]] && return 0
  log "downloading the Ubuntu 26.04 cloud image (~700 MB, cached in .vm/)"
  curl -fL --progress-bar -o "$BASE" "$IMAGE_URL_DIR/$IMAGE_NAME"
  local want
  want="$(curl -fsSL "$IMAGE_URL_DIR/SHA256SUMS" | awk -v f="*$IMAGE_NAME" '$2 == f {print $1}')"
  [[ -n "$want" ]] || die "no checksum for $IMAGE_NAME in SHA256SUMS"
  echo "$want  $BASE" | sha256sum -c --quiet - || die "checksum mismatch for $BASE"
  touch "$BASE.ok"
}

make_seed() {
  local dir
  dir="$(mktemp -d)"
  cat >"$dir/meta-data" <<EOF
instance-id: ansible-test-$(date +%s)
local-hostname: ubuntu-vm
EOF
  local desktop=""
  [[ "$VM_DESKTOP" == 1 ]] && desktop=$'packages:\n  - ubuntu-desktop-minimal\nruncmd:\n  - systemctl set-default graphical.target'
  cat >"$dir/user-data" <<EOF
#cloud-config
# Same account name as group_vars/all username; roles/users takes it over.
users:
  - name: volodia
    groups: [sudo]
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: false
    plain_text_passwd: "$VM_PASSWORD"
    ssh_authorized_keys:
      - $(cat "$KEY.pub")
ssh_pwauth: false
package_update: true
# What the official Desktop image's default install puts on: GNOME + GDM.
$desktop
EOF
  rm -f "$SEED"
  mkfs.vfat -n CIDATA -C "$SEED" 2048 >/dev/null
  mcopy -i "$SEED" "$dir/user-data" "$dir/meta-data" ::
  rm -rf "$dir"
}

create() {
  check_tools
  mkdir -p "$STATE"
  local free
  free="$(df -BG --output=avail "$STATE" | tail -1 | tr -dc 0-9)"
  ((free >= 30)) || log "warning: only ${free}G free under $STATE; a full run needs ~30G"
  fetch_image
  [[ -f "$KEY" ]] || ssh-keygen -q -t ed25519 -N '' -C ansible-test-vm -f "$KEY"
  log "creating the VM disk ($VM_DISK, thin), the Games disk and the cloud-init seed"
  qemu-img create -q -f qcow2 -F qcow2 -b "$BASE" "$DISK" "$VM_DISK"
  truncate -s 1G "$GAMES"
  mkfs.ext4 -q -F -L Games "$GAMES"
  make_seed
}

start() {
  local display=(-display none)
  [[ "$VM_DISPLAY" == gtk ]] && display=(-display gtk -device usb-tablet)
  if ss -ltn "sport = :$VM_SSH_PORT" | grep -q LISTEN; then
    die "port $VM_SSH_PORT is in use; set VM_SSH_PORT"
  fi
  log "booting the VM (${VM_CPUS} vCPU, ${VM_MEM} MiB, display: $VM_DISPLAY)"
  setsid qemu-system-x86_64 \
    -name ansible-test-vm \
    -machine q35,accel=kvm -cpu host -smp "$VM_CPUS" -m "$VM_MEM" \
    -drive if=virtio,file="$DISK",format=qcow2 \
    -drive if=virtio,file="$GAMES",format=raw \
    -drive if=virtio,file="$SEED",format=raw,readonly=on \
    -netdev user,id=net0,hostfwd=tcp:127.0.0.1:"$VM_SSH_PORT"-:22 \
    -device virtio-net-pci,netdev=net0 \
    -device virtio-vga -usb "${display[@]}" \
    -serial file:"$CONSOLE" \
    -pidfile "$PIDFILE" \
    </dev/null >"$STATE/qemu.log" 2>&1 &
  sleep 2
  running || die "qemu failed to start: $(cat "$STATE/qemu.log")"
}

has_fresh_snapshot() { qemu-img snapshot -U -l "$DISK" 2>/dev/null | grep -qw fresh; }

cmd_up() {
  [[ "${1:-}" == --headless ]] && VM_DISPLAY=none
  [[ -f "$DISK" ]] || create
  if running; then
    log "the VM is already running"
  else
    start
  fi
  wait_ssh
  if ! has_fresh_snapshot; then
    log "first boot: waiting for cloud-init (with VM_DESKTOP=1 it installs GNOME: 10-20 min)"
    # shellcheck disable=SC2016 # expands in the VM
    vm_ssh 'cloud-init status --wait >/dev/null; rc=$?; [ $rc -eq 0 ] || [ $rc -eq 2 ]' ||
      die "cloud-init failed; inspect with: scripts/vm.sh ssh cloud-init status --long"
    cmd_down
    log "saving the clean desktop as snapshot \"fresh\" (scripts/vm.sh reset returns to it)"
    qemu-img snapshot -c fresh "$DISK"
    start
    wait_ssh
  fi
  log "VM ready: scripts/vm.sh ssh, or log in on the window as volodia / $VM_PASSWORD"
}

cmd_down() {
  running || return 0
  log "powering off"
  vm_ssh 'sudo systemctl poweroff' 2>/dev/null || true
  for _ in $(seq 1 60); do running || return 0; sleep 2; done
  log "no clean shutdown after 2 minutes, killing qemu"
  kill "$(cat "$PIDFILE")" 2>/dev/null || true
  sleep 2
}

cmd_install() {
  local target=all
  if [[ $# -gt 0 && "$1" != -- ]]; then target="$1"; shift; fi
  [[ "${1:-}" == -- ]] && shift
  running || die "the VM is not running: scripts/vm.sh up"
  local playbooks
  case "$target" in
    all) playbooks=(playbooks/bootstrap.yml playbooks/site.yml) ;;
    work) playbooks=(playbooks/bootstrap.yml playbooks/work.yml) ;;
    gaming) playbooks=(playbooks/gaming.yml) ;;
    *) die "install target must be all, work or gaming (got: $target)" ;;
  esac
  cd "$ANSIBLE_DIR"
  for pb in "${playbooks[@]}"; do
    log "ansible-playbook $pb $*"
    ansible-playbook -i inventory/vm.yml "$pb" "$@"
  done
  log "done. Reboot to see the result as msi would boot: scripts/vm.sh ssh sudo reboot"
}

cmd_reset() {
  if ! { [[ -f "$DISK" ]] && has_fresh_snapshot; }; then
    die "no VM with a \"fresh\" snapshot yet: scripts/vm.sh up"
  fi
  cmd_down
  log "reverting the disk to snapshot \"fresh\""
  qemu-img snapshot -a fresh "$DISK"
  rm -f "$ANSIBLE_DIR/.ansible_facts/vm"
  cmd_up "$@"
}

cmd_destroy() {
  cmd_down
  log "deleting the VM (the cached cloud image and SSH key stay)"
  rm -f "$DISK" "$GAMES" "$SEED" "$PIDFILE" "$CONSOLE" "$STATE/qemu.log" "$ANSIBLE_DIR/.ansible_facts/vm"
}

cmd_status() {
  if running; then
    echo "running (pid $(cat "$PIDFILE"), ssh port $VM_SSH_PORT)"
  elif [[ -f "$DISK" ]]; then
    echo "stopped"
  else
    echo "not created"
  fi
  [[ -f "$DISK" ]] && qemu-img snapshot -U -l "$DISK" | sed -n '3,$p'
  return 0
}

case "${1:-}" in
  "") cmd_up && cmd_install all ;;
  up) shift; cmd_up "$@" ;;
  install) shift; cmd_install "$@" ;;
  ssh) shift; vm_ssh -t "$@" ;;
  reset) shift; cmd_reset "$@" ;;
  down) cmd_down ;;
  destroy) cmd_destroy ;;
  status) cmd_status ;;
  -h | --help | help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//' ;;
  *) die "unknown command: $1 (see scripts/vm.sh help)" ;;
esac
