$ErrorActionPreference = 'Stop'

if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
    Write-Error 'WSL is not installed.'
    exit 1
}

$linuxPath = (& wsl.exe wslpath -a "$PSScriptRoot").Trim()
if (-not $linuxPath) {
    Write-Error 'Could not map the project folder into WSL.'
    exit 1
}

$command = "cd `"$linuxPath`" && ./stop.sh"
& wsl.exe bash -lc $command
exit $LASTEXITCODE
