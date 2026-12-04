#!/usr/bin/env fish
if test (count $argv) -ne 1
    echo "Usage: push_pq_keys <host>"
    echo "Copies the host's PQ SSH host key and PQ age key from deploy-pq.yaml to a running host."
    echo "Run it BEFORE deploying the hostKeys/sops.age.keyFile change to that host."
    exit
end
set host $argv[1]

# One decrypt, so one security key touch for both keys.
set all (sops decrypt --output-type json ./secrets/deploy-pq.yaml | string collect)
set ssh_key (echo $all | jq -r --arg h $host '.ssh_host_keys_mldsa44_ed25519[$h] // empty' | string collect)
set age_key (echo $all | jq -r --arg h $host '.age_pq_keys[$h] // empty' | string collect)
if test -z "$ssh_key" -o -z "$age_key"
    echo "No PQ keys for host '$host' in secrets/deploy-pq.yaml" >&2
    exit 1
end

# KEX is pinned so the keys never travel over a classical-only session.
set ssh_opts -o KexAlgorithms=mlkem768x25519-sha256

# Written under /persist because / is a tmpfs. Never overwrites: sshd's keygen
# skips existing files, so replacing a host-generated key would change the host identity.
function push --argument-names path contents
    printf '%s\n' $contents | ssh $ssh_opts root@$host "
        if [ -e '$path' ]; then echo 'exists, not overwriting: $path' >&2; exit 1; fi
        install -d -m755 \"\$(dirname '$path')\" && (umask 077 && cat > '$path')"
end

push /persist/etc/ssh/ssh_host_mldsa44_ed25519_key $ssh_key
or exit 1
push /persist/var/lib/sops-nix/key.txt $age_key
or exit 1

ssh $ssh_opts root@$host ssh-keygen -l -f /persist/etc/ssh/ssh_host_mldsa44_ed25519_key
