#!/usr/bin/env bash
# Render every node's machine config with throwaway secrets and validate it. It never calls `op`, so it needs no
# 1Password access. It checks the config schema only, not whether the settings work on the hardware.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
talosctl gen secrets -o "${tmp}/secrets.yaml"

# Every op:// reference in the templates needs a stand-in of the right shape.
substitutions=()
stub() {
    substitutions+=(-e "s|{{ op://kubernetes/$1 }}|$2|g" -e "s|op://kubernetes/$1\b|$2|g")
}
stub_from_bundle() {
    stub "talos/$1" "$(yq -r -e "$2" "${tmp}/secrets.yaml")"
}
stub_from_bundle CLUSTER_AGGREGATORCA_CRT .certs.k8saggregator.crt
stub_from_bundle CLUSTER_AGGREGATORCA_KEY .certs.k8saggregator.key
stub_from_bundle CLUSTER_CA_CRT .certs.k8s.crt
stub_from_bundle CLUSTER_CA_KEY .certs.k8s.key
stub_from_bundle CLUSTER_ETCD_CA_CRT .certs.etcd.crt
stub_from_bundle CLUSTER_ETCD_CA_KEY .certs.etcd.key
stub_from_bundle CLUSTER_ID .cluster.id
stub_from_bundle CLUSTER_SECRET .cluster.secret
stub_from_bundle CLUSTER_SECRETBOXENCRYPTIONSECRET .secrets.secretboxencryptionsecret
stub_from_bundle CLUSTER_SERVICEACCOUNT_KEY .certs.k8sserviceaccount.key
stub_from_bundle CLUSTER_TOKEN .secrets.bootstraptoken
stub_from_bundle MACHINE_CA_CRT .certs.os.crt
stub_from_bundle MACHINE_CA_KEY .certs.os.key
stub_from_bundle MACHINE_TOKEN .trustdinfo.token
stub ups-nut/password placeholder

render() {
    local output
    output="$(minijinja-cli "$@" | sed "${substitutions[@]}")"
    if grep -o 'op://[^ }"]*' <<<"${output}" >&2; then
        echo "$1: the op:// references above have no stand-in in talos/validate.sh" >&2
        return 1
    fi
    printf '%s\n' "${output}"
}

for node in nodes/*/*.yaml.j2; do
    [[ ${node} == *.schematic.yaml.j2 ]] && continue
    role="$(basename "$(dirname "${node}")")"
    render cluster.yaml.j2 -D schematic=validate >"${tmp}/cluster.yaml"
    render "${role}.yaml.j2" >"${tmp}/role.yaml"
    render "${node}" >"${tmp}/node.yaml"
    talosctl machineconfig patch "${tmp}/cluster.yaml" -p "@${tmp}/role.yaml" -p "@${tmp}/node.yaml" >"${tmp}/config.yaml"
    echo "${node}:"
    talosctl validate --strict --mode metal --config "${tmp}/config.yaml"
done
