#!/bin/bash

function getAbsolutePath() {
    local inputPath="$1"
    local absolutePath="$inputPath"
    absolutePath="$(realpath "$absolutePath")"
    if command -v cygpath >/dev/null 2>&1; then
         absolutePath="$(cygpath -w "$absolutePath")"
         absolutePath="${absolutePath//\\/\/}"
     fi
    echo "$absolutePath"
}

currentFolder="$(dirname "${BASH_SOURCE[0]}")"
currentFolder="$(getAbsolutePath "$currentFolder")"
for repoFolder in "./projects/"*; do
    echo "$repoFolder"
    cd "$repoFolder"
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "    Git repo found!"
        git fetch -fpP
        git branch -f develop origin/develop
    fi
    cd "$currentFolder"
done
