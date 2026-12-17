$ErrorActionPreference = 'Stop'
function Run([string]$exe, [string[]]$argv) {
    Write-Host "+ $exe $($argv -join ' ')"
    & $exe @argv
    if ($LASTEXITCODE -ne 0) { throw "명령 실패($LASTEXITCODE): $exe $($argv -join ' ')" }
}
$venv = Join-Path $env:RUNNER_TEMP "gy-venv-$env:GITHUB_RUN_ID"
Run 'python' @('-m', 'venv', $venv)
$python = Join-Path $venv 'Scripts/python.exe'
Run $python @('-m', 'pip', 'install', '-q', '--upgrade', 'pip')
if (Test-Path -LiteralPath './requirements.txt') {
    Run $python @('-m', 'pip', 'install', '-q', '-r', 'requirements.txt')
}
if (Test-Path -LiteralPath './requirements-dev.txt') {
    Run $python @('-m', 'pip', 'install', '-q', '-r', 'requirements-dev.txt')
}
if (Test-Path -LiteralPath './pyproject.toml') {
    $pyproject = Get-Content -LiteralPath './pyproject.toml' -Raw
    if ($pyproject -match '(?m)^\[(build-system|project)\]\s*$') {
        Run $python @('-m', 'pip', 'install', '-q', '-e', '.[test,dev]')
    }
}
Run $python @('-m', 'pip', 'install', '-q', 'pytest', 'pytest-xdist')
Run $python @('-m', 'pytest', '-q', '-n', 'auto')
