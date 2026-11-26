#!/bin/bash

# USAGE:        ./scripts/az-user-login.sh
# 
# This script makes it easy to generate a new 1-hour access token for Azure services,
#   such as the netlist databases that are hosted on Azure.
# This script copies the output access token to your clipboard,
#   so you may paste (Ctrl + V, or if in command-line, Shift + Insert) it where needed.

echo "Generating user access token..."
# NOTE: Regarding the two following ways of authenticating... both obtain a Microsoft Entra ID / AAD Token for Azure Postgres DB, but they use different identities and authentication flows.
# This script uses Azure CLI and depends on whoever is currently logged into the Azure CLI with `az login` (prior), and caches tokens *for* you. Access/permissions depend on the user that is logged in.

if ! az account show &>/dev/null; then
    echo "You must log into Azure."
    if ! az login; then
        echo "Azure login failed."
        exit 1
    fi
else
    echo "You're already logged in!"
fi
azureAccessToken="$(az account get-access-token --resource-type oss-rdbms --query accessToken --output tsv)"
exitCode=$?

if [ $exitCode -eq 0 ]; then
    if command -v clip &>/dev/null; then
        printf "%s" "$azureAccessToken" | clip
    elif command -v pbcopy &>/dev/null; then
        printf "%s" "$azureAccessToken" | pbcopy
    elif command -v wl-copy &>/dev/null; then
        printf "%s" "$azureAccessToken" | wl-copy
    elif command -v xclip &>/dev/null; then
        printf "%s" "$azureAccessToken" | xclip -selection clipboard
    else
        echo "No clipboard utility found (expected one of: clip, pbcopy, wl-copy, xclip)." >&2
        exit 1
    fi

    sha256Value="$(printf "%s" "$azureAccessToken" | sha256sum)"
    echo "Copied the new access token to your clipboard! (SHA256 begins with: ${sha256Value:0:8})"
    unset azureAccessToken
    unset sha256Value
else
    echo "Failed to get access token." >&2
fi
