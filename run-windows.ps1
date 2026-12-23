$ErrorActionPreference = 'Stop'

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    Write-Error 'WSL is not installed. In an Administrator PowerShell, run: wsl --install -d Ubuntu'
    exit 1
}

$distros = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ($_ -replace "`0", '').Trim() } | Where-Object { $_ })
if ($distros.Count -eq 0) {
    Write-Error 'No WSL Linux distribution is installed. Run: wsl --install -d Ubuntu, then restart Windows.'
    exit 1
}

$linuxPath = (& wsl.exe wslpath -a "$PSScriptRoot").Trim()
if (-not $linuxPath) {
    Write-Error 'Could not map the project folder into WSL.'
    exit 1
}

$command = "cd `"$linuxPath`" && ./run.sh"
$output = @(& wsl.exe bash -lc $command 2>&1)
$output | ForEach-Object { Write-Host $_ }
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$text = $output -join "`n"
if ($text -match 'Paisewise is running at (http://localhost:\d+)') {
    Start-Process $Matches[1]
} else {
    Write-Host 'Use the Paisewise URL printed above in your browser.'
}
