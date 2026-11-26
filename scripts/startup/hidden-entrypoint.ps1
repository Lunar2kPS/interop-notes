
# Use Win + R, "shell:startup".
# Create a new shortcut, enter in:
# C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\dev\scripts\startup\hidden-entrypoint.ps1"
# (Name: "Hidden PowerShell Autostart")

Start-Process -FilePath "C:\Program Files\Git\bin\bash.exe" -ArgumentList '--login -c "C:/dev/scripts/startup/on-startup.sh"' -WindowStyle Hidden
