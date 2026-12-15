# Waits until Setup has written what it writes last, its entry in Windows' list of apps, then for its last screen.
param([string]$Since)
$t = [Diagnostics.Stopwatch]::StartNew()
while (-not (Get-Command crux -ErrorAction SilentlyContinue)) {
  $env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('PATH', 'User')
  if ($t.Elapsed.TotalSeconds -gt 120) { throw 'Setup did not finish' }
  Start-Sleep -Milliseconds 500
}
"installed $([int]$t.Elapsed.TotalSeconds) s after the click"; Start-Sleep 8
