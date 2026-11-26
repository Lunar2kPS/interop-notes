#!/bin/bash
# NOTE: This starts a new Git Bash terminal to run a command.
# However, if run from a Windows Terminal, this means the "exit" will ONLY exit the Git Bash terminal, and will leave the Windows Terminal hanging!
# Instead, we call into this script from hidden-entrypoint.ps1 to solve this issue so that no terminal window is left hanging for the user to deal with exiting manually.
#   "C:\Program Files\Git\bin\bash.exe" --login -c "C:/dev/scripts/startup/on-startup.sh"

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

echo "Custom Git Bash auto-startup commands starting..."

autoOpenFolders=(
    "C:/dev"
)

for folder in "${autoOpenFolders[@]}"; do
    code "$folder"
done

nicifyScript="$currentFolder/nicify-startup-windows.ps1"
echo "Cleaning up VS Code windows, using $nicifyScript..."
powershell -NoProfile -File "$nicifyScript"

exit
