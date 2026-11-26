#!/usr/bin/env bash
set -euo pipefail

# Lists Argo workflows (default: last 24h) and prints each workflow's Kubernetes
# labels as name=value pairs on one line.
#
# Extra arguments are passed to `argo list`. --since defaults to 24h when omitted.
# -n / --namespace is also applied to the kubectl calls that read labels.
#
# Examples:
#   argo-list-with-labels.sh
#   argo-list-with-labels.sh --since 6h
#   argo-list-with-labels.sh --since 2h --running
#   argo-list-with-labels.sh -n 198672-dev --since 24h

sinceSet=false
namespace=""
argoArgs=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --since)
            if [[ $# -lt 2 ]]; then
                echo "error: --since requires a value (for example 24h, 6h, 30m)" >&2
                exit 1
            fi
            sinceSet=true
            argoArgs+=(--since "$2")
            shift 2
            ;;
        --since=*)
            sinceSet=true
            argoArgs+=("$1")
            shift
            ;;
        -n|--namespace)
            if [[ $# -lt 2 ]]; then
                echo "error: $1 requires a namespace" >&2
                exit 1
            fi
            namespace="$2"
            argoArgs+=("$1" "$2")
            shift 2
            ;;
        --namespace=*)
            namespace="${1#--namespace=}"
            argoArgs+=("$1")
            shift
            ;;
        -n*)
            namespace="${1#-n}"
            argoArgs+=("$1")
            shift
            ;;
        *)
            argoArgs+=("$1")
            shift
            ;;
    esac
done

if [[ "$sinceSet" == false ]]; then
    argoArgs+=(--since 24h)
fi

kubectl_ns=()
if [[ -n "$namespace" ]]; then
    kubectl_ns=(-n "$namespace")
fi

mapfile -t names < <(argo list "${argoArgs[@]}" -o name)
if [[ ${#names[@]} -eq 0 || -z "${names[0]:-}" ]]; then
    echo "No workflows found."
    exit 0
fi

for raw in "${names[@]}"; do
    name="${raw##*/}"
    [[ -z "$name" ]] && continue

    labelLine="$(
        kubectl get workflow "$name" "${kubectl_ns[@]}" \
            -o go-template='{{range $k, $v := .metadata.labels}}{{printf "%s=%s\n" $k $v}}{{end}}' \
            | LC_ALL=C sort \
            | paste -sd' ' -
    )"

    if [[ -n "$labelLine" ]]; then
        printf '%s    %s\n' "$name" "$labelLine"
    else
        printf '%s    (no labels)\n' "$name"
    fi
done
