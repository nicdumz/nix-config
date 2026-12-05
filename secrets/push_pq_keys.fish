#!/usr/bin/env fish
if test (count $argv) -ne 1
    echo "Usage: push_pq_keys <host>"
    echo "Copies the host's PQ SSH host key and PQ age key from deploy-pq.yaml to a running host."
    echo "Run it BEFORE deploying the hostKeys/sops.age.keyFile change to that host, and before"
    echo "that host has generated its own ssh_host_mldsa44_ed25519_key (this always overwrites)."
    echo "Assumes the /etc/ssh and /var/lib/sops-nix persistence entries are already deployed."
    exit
end
set host $argv[1]

# Key material only ever touches these tmpfiles, never a shell variable.
set tmpdir (mktemp -d)
function _cleanup --on-event fish_exit
    rm -rf $tmpdir
end

# deploy-pq.yaml is wrapped to 4 PQ FIDO2 recipients, none of which need to
# live in the user's personal sops age keyring: build an ephemeral identity
# file from the ones already committed in secrets/identities/*.pub.
set identity_file $tmpdir/identities.txt
grep -h '^AGE-PLUGIN-FIDO2-HMAC' secrets/identities/yubikey-v5-*.pub >$identity_file

# age tries each of the 4 recipient stanzas in turn until yours validates,
# and the hmac-secret extension requires a touch per attempt regardless of
# match, so this may ask for several touches.
echo "Decrypting secrets/deploy-pq.yaml -- touch your security key (may ask more than once)." >&2
SOPS_AGE_KEY_FILE=$identity_file sops decrypt --output-type json ./secrets/deploy-pq.yaml >$tmpdir/deploy-pq.json
or exit 1

set ssh_key_file $tmpdir/ssh_host_mldsa44_ed25519_key
set age_key_file $tmpdir/key.txt
jq -r --arg h $host '.ssh_host_keys_mldsa44_ed25519[$h] // empty' $tmpdir/deploy-pq.json >$ssh_key_file
jq -r --arg h $host '.age_pq_keys[$h] // empty' $tmpdir/deploy-pq.json >$age_key_file
chmod 600 $ssh_key_file $age_key_file

if test ! -s $ssh_key_file -o ! -s $age_key_file
    echo "No PQ keys for host '$host' in secrets/deploy-pq.yaml" >&2
    exit 1
end

# KEX is pinned so the keys never travel over a classical-only session.
set ssh_opts -o KexAlgorithms=mlkem768x25519-sha256

# Written under /persist because / is a tmpfs.
scp -p $ssh_opts $ssh_key_file root@$host:/persist/etc/ssh/ssh_host_mldsa44_ed25519_key
or exit 1
scp -p $ssh_opts $age_key_file root@$host:/persist/var/lib/sops-nix/key.txt
or exit 1

ssh $ssh_opts root@$host ssh-keygen -l -f /persist/etc/ssh/ssh_host_mldsa44_ed25519_key
