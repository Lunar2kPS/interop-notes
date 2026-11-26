$envPath = Join-Path $PSScriptRoot ".env"

if (Test-Path $envPath) {
    Get-Content $envPath | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]*)\s*=\s*(.*)\s*$') {
            $name  = $Matches[1].Trim()
            $value = $Matches[2].Trim()

            # NOTE: This removes optional surrounding quotes.
            #   \1 requires that the closing character must match the opening character, so it will match only if the quotes are consistent/the same as each other.
            if ($value -match '^(["''])(.*)\1$') {
                $value = $Matches[2]
            }

            [Environment]::SetEnvironmentVariable($name, $value, [EnvironmentVariableTarget]::Process)
        }
    }
}
