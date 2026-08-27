<#
    One-time setup for the local n8n stack on Windows.

    Run from this folder:
        powershell -ExecutionPolicy Bypass -File .\setup.ps1

    Works in both Windows PowerShell 5.1 and PowerShell 7+.
#>

$ErrorActionPreference = 'Stop'

Set-Location -Path $PSScriptRoot

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker is not installed, or Docker Desktop is not on your PATH."
    Write-Host "Get it here: https://www.docker.com/products/docker-desktop/"
    exit 1
}

# 'docker compose version' exits non-zero when the plugin is missing.
docker compose version *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "'docker compose' is unavailable. Update Docker Desktop, or install the compose plugin."
    exit 1
}

$envPath = Join-Path $PSScriptRoot '.env'

if (-not (Test-Path $envPath)) {
    # 32 random bytes, hex-encoded, for N8N_ENCRYPTION_KEY.
    $bytes = New-Object 'byte[]' 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try   { $rng.GetBytes($bytes) }
    finally { $rng.Dispose() }
    $key = -join ($bytes | ForEach-Object { $_.ToString('x2') })

    $lines = Get-Content (Join-Path $PSScriptRoot '.env.example') | ForEach-Object {
        if ($_ -match '^N8N_ENCRYPTION_KEY=') { "N8N_ENCRYPTION_KEY=$key" } else { $_ }
    }

    # WriteAllLines gives UTF-8 with no BOM; Set-Content in PS 5.1 would add one,
    # and a BOM breaks the first variable docker compose reads out of .env.
    [System.IO.File]::WriteAllLines($envPath, $lines)

    Write-Host "Created .env with a fresh encryption key. Back this file up."
} else {
    Write-Host ".env already exists - leaving it alone."
}

docker compose up -d
if ($LASTEXITCODE -ne 0) {
    Write-Host "docker compose failed. Is Docker Desktop running?"
    exit 1
}

Write-Host ""
Write-Host "n8n is starting. Open http://localhost:5678 and create your owner account."
Write-Host "Logs:  docker compose logs -f n8n"
