#!/usr/bin/env fish
# Adapt https://github.com/nix-community/nixos-anywhere/blob/main/docs/howtos/secrets.md
# for me.
if test (count $argv) -lt 1
    echo "Usage: provision_host <host> <optional other nixos-anywhere args>"
    echo "Reimage anew a host. Assumes host keys are already generated."
    exit
end

# TODO: fix it: in particular jonsnow private key in the store is something else ..
# Unverified: keys were staged on the tmpfs root before; they are now staged under $temp/persist/ (PQ-only).
echo "Unfortunately this script failed to properly provision SSH keys last time."
exit

read -l -P 'Remember that this only works if the remote is *not* connected via wifi [enter to continue]' ignored

echo $argv | read -l host passthru
# Create a temporary directory
set temp $(mktemp -d)

# Function to cleanup temporary directory on exit
function cleanup --on-event fish_exit
    rm -rf "$temp"
end

# / is a tmpfs: anything that must survive boot is delivered under /persist.
# Fresh installs only get post-quantum keys. sops-nix needs sops.age.keyFile at that path.
install -d -m755 "$temp/persist/etc/ssh" "$temp/persist/var/lib/sops-nix"

sops decrypt --extract "[\"ssh_host_keys_mldsa44_ed25519\"][\"$host\"]" ./secrets/deploy-pq.yaml >"$temp/persist/etc/ssh/ssh_host_mldsa44_ed25519_key"
sops decrypt --extract "[\"age_pq_keys\"][\"$host\"]" ./secrets/deploy-pq.yaml >"$temp/persist/var/lib/sops-nix/key.txt"

# Set the correct permissions so sshd and sops-nix accept the keys
chmod 600 "$temp/persist/etc/ssh/ssh_host_mldsa44_ed25519_key" "$temp/persist/var/lib/sops-nix/key.txt"

# Install NixOS to the host system with our secrets
#  1. No need for substitutions, local network is faster.
#  2. Do not reboot when done so I can inspect the state.
nix run github:nix-community/nixos-anywhere -- \
    --no-substitute-on-destination --no-reboot \
    --extra-files "$temp" --flake ".#$host" "$passthru" --target-host root@$host
