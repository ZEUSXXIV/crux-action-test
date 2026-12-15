# A terminal opened after Setup: the PATH as the registry has it now, not this job's.
$env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('PATH', 'User')
"user PATH: " + [Environment]::GetEnvironmentVariable('PATH', 'User')
$found = Get-Command crux -ErrorAction SilentlyContinue
if (-not $found) { 'crux in a terminal: NO'; return }
"crux in a terminal: $($found.Source)"
"cmd:        " + (cmd /c 'crux --version')
"powershell: " + (powershell -NoProfile -Command 'crux --version')
"pwsh:       " + (pwsh -NoProfile -Command 'crux --version')
"git bash:   " + (& 'C:\Program Files\Git\bin\bash.exe' -c 'crux --version')
