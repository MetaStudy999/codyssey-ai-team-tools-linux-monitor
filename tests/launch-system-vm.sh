#!/usr/bin/env bash
# This script is limited to the standard hosted CI runner, not a user host.
set -Eeuo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_ENVIRONMENT:-}" == github-hosted && "${RUNNER_OS:-}" == Linux ]] ||
    { echo 'Refused: GitHub-hosted Linux runner only'; exit 2; }
repo=$(git rev-parse --show-toplevel)
scratch=$(mktemp -d "${RUNNER_TEMP:?}/b41-qemu.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
cd "$scratch"
base=https://cloud-images.ubuntu.com/minimal/releases/noble/release
image=ubuntu-24.04-minimal-cloudimg-amd64.img
fingerprint=D2EB44626FDDC30B513D5BB71A5D6C4C7DB87C81
for f in SHA256SUMS SHA256SUMS.gpg "$image"; do
    curl --fail --location --retry 2 --max-time 300 -o "$f" "$base/$f"
done
mkdir -m 700 gnupg
export GNUPGHOME="$scratch/gnupg"
curl --fail --location --retry 2 --max-time 60 -o cloud-image-key.asc "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x$fingerprint"
gpg --batch --import cloud-image-key.asc
gpg --batch --with-colons --fingerprint "$fingerprint" | grep -F ":$fingerprint:"
gpg --batch --status-fd 1 --verify SHA256SUMS.gpg SHA256SUMS > signature-status.txt
grep -F '[GNUPG:] VALIDSIG' signature-status.txt | grep -F "$fingerprint"
awk -v f="$image" '$2==f || $2=="*"f {print}' SHA256SUMS > selected.sha256
[[ $(wc -l < selected.sha256) == 1 ]]
sha256sum -c selected.sha256
sha256sum "$image"
chmod a-w "$image"
qemu-img create -f qcow2 -F qcow2 -b "$scratch/$image" guest.qcow2
qemu-img resize guest.qcow2 10G
qemu-img info --backing-chain guest.qcow2

cat > user-data <<'CLOUD'
#cloud-config
hostname: b41-system-validation
manage_etc_hosts: true
ssh_pwauth: false
disable_root: true
package_upgrade: false
write_files:
  - path: /etc/systemd/system/b41-vm-verify.service
    permissions: '0644'
    content: |
      [Unit]
      Description=B4-1 disposable VM integration validation
      After=network-online.target
      Wants=network-online.target
      [Service]
      Type=oneshot
      ExecStartPre=/usr/bin/mkdir -p /mnt/b41
      ExecStartPre=/usr/bin/mount -t 9p -o trans=virtio,version=9p2000.L,ro b41 /mnt/b41
      ExecStart=/bin/bash /mnt/b41/tests/system-setup-vm.sh
      StandardInput=tty-force
      StandardOutput=tty
      StandardError=tty
      TTYPath=/dev/ttyS0
      TimeoutStartSec=25min
runcmd:
  - [systemctl, stop, serial-getty@ttyS0.service]
  - [systemctl, daemon-reload]
  - [systemctl, start, --no-block, b41-vm-verify.service]
CLOUD
cat > meta-data <<'CLOUD'
instance-id: b41-system-validation-20261217
local-hostname: b41-system-validation
CLOUD
cloud-localds seed.iso user-data meta-data
# No host port forwarding. Repository mount is read-only. No host files beyond this checkout.
# Console confirmations are driven only after the guest's hard-coded identity guard succeeds.
# Software CPU emulation avoids relying on nested virtualization privileges.
/usr/bin/python3 - "$repo" "$scratch" <<'PY'
import sys, pexpect, time, os
repo, scratch = sys.argv[1:]
args = [
  '-machine','q35,accel=tcg','-cpu','max','-smp','2','-m','3072',
  '-display','none','-monitor','none','-serial','stdio','-no-reboot',
  '-smbios','type=1,serial=B41-SYSTEM-VALIDATION-20261217',
  '-drive',f'file={scratch}/guest.qcow2,format=qcow2,if=virtio',
  '-drive',f'file={scratch}/seed.iso,format=raw,if=virtio,readonly=on',
  '-netdev','user,id=net0','-device','virtio-net-pci,netdev=net0',
  '-virtfs',f'local,path={repo},mount_tag=b41,security_model=none,readonly=on',
]
child=pexpect.spawn('qemu-system-x86_64',args,encoding='utf-8',codec_errors='replace',timeout=900)
child.logfile_read=sys.stdout
child.delaybeforesend=0.1
try:
    child.expect_exact('B41-VM-CONFIRMED: fresh disposable QEMU/ttyS0',timeout=360)
    prompts=[
        '확인했다면 INSTALL을 입력하세요:',
        '확인했다면 APPLY ssh 입력:',
        '확인했다면 APPLY firewall 입력:',
        '별도 PC 일반 계정 SSH 20022 접속을 확인했다면 SSH_OK 입력:',
        '확인했다면 APPLY users 입력:',
        'B41-SYSTEM-VM-END ',
    ]
    replies=['INSTALL','APPLY ssh','APPLY firewall','SSH_OK','APPLY users']
    # Prompts must arrive in order; package prompt can be skipped if all installed.
    last=-1
    deadline=time.monotonic()+1500
    while True:
        timeout=max(1,min(300,deadline-time.monotonic()))
        if time.monotonic() >= deadline:
            raise RuntimeError('guest time limit')
        i=child.expect_exact(prompts+[pexpect.EOF,pexpect.TIMEOUT],timeout=timeout)
        if i<5:
            if i<=last or (last==-1 and i not in (0,1)) or (last>=0 and i!=last+1):
                raise RuntimeError(f'unexpected console prompt order: {i}, previous {last}')
            last=i
            child.sendline(replies[i])
        elif i==5:
            child.expect(r'([0-9]+)\r?\n',timeout=10)
            rc=int(child.match.group(1))
            child.expect(pexpect.EOF,timeout=90)
            child.close()
            if rc!=0 or last!=4:
                raise RuntimeError(f'VM validation failed status={rc}, prompt_index={last}')
            print('HOST-PASS: guest completed and shut down; temporary disk will be removed')
            break
        elif i==6:
            raise RuntimeError('VM exited without completion marker')
        else:
            raise RuntimeError('VM output stalled')
finally:
    if child.isalive():
        child.terminate(force=True)
        child.close(force=True)
PY
