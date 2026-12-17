#!/usr/bin/env pwsh
# Installs the runreal CLI, a single binary, on Windows (x64, and Arm64 through emulation).
#   irm https://raw.githubusercontent.com/runreal/cli/main/install.ps1 | iex
#   $v = "2.0.0"; irm https://raw.githubusercontent.com/runreal/cli/main/install.ps1 | iex
# Copyright 2025-2026 runreal. MIT license.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Version = if ($v) { "$v" } elseif ($Args.Length -ge 1) { "$($Args[0])" } else { '' }
$Version = $Version -replace '^v', ''
if ($Version -match '^1(\.|$)') {
  Write-Error "runreal $Version is the 1.x CLI. Install it with: `$v = 'v$Version'; irm https://raw.githubusercontent.com/runreal/cli/1.x/install.ps1 | iex"
}

$RepoUrl = if ($env:RUNREAL_DOWNLOAD_URL) { $env:RUNREAL_DOWNLOAD_URL } else { 'https://github.com/runreal/cli/releases' }
$InstallDir = if ($env:RUNREAL_INSTALL) { $env:RUNREAL_INSTALL } else { Join-Path $HOME '.runreal' }
$BinDir = Join-Path $InstallDir 'bin'
$Archive = 'runreal-win-x64.zip'
$Base = if ($Version) { "$RepoUrl/download/v$Version" } else { "$RepoUrl/latest/download" }

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("runreal-" + [System.Guid]::NewGuid())
New-Item -ItemType Directory -Path $Tmp | Out-Null
try {
  Write-Output "Downloading runreal $(if ($Version) { $Version } else { '(latest)' }) for win-x64"
  Invoke-WebRequest -UseBasicParsing -Uri "$Base/SHA256SUMS" -OutFile (Join-Path $Tmp 'SHA256SUMS')
  Invoke-WebRequest -UseBasicParsing -Uri "$Base/$Archive" -OutFile (Join-Path $Tmp $Archive)

  $Want = Get-Content (Join-Path $Tmp 'SHA256SUMS') |
    ForEach-Object { $Parts = $_ -split '\s+'; if ($Parts[1] -eq $Archive -or $Parts[1] -eq "*$Archive") { $Parts[0] } } |
    Select-Object -First 1
  if (-not $Want) { throw "SHA256SUMS has no entry for $Archive" }
  $Have = (Get-FileHash -Algorithm SHA256 (Join-Path $Tmp $Archive)).Hash.ToLower()
  if ($Want.ToLower() -ne $Have) { throw "$Archive does not match SHA256SUMS (want $Want, got $Have)" }

  Expand-Archive -Path (Join-Path $Tmp $Archive) -DestinationPath (Join-Path $Tmp 'x') -Force
  $Exe = Join-Path $Tmp 'x\runreal.exe'
  if (-not (Test-Path $Exe)) { throw "$Archive does not contain runreal.exe" }
  New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
  Move-Item -Force $Exe (Join-Path $BinDir 'runreal.exe')
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

$User = [System.EnvironmentVariableTarget]::User
$Path = [System.Environment]::GetEnvironmentVariable('Path', $User)
if (-not ((";$Path;").ToLower().Contains(";$($BinDir.ToLower());"))) {
  [System.Environment]::SetEnvironmentVariable('Path', "$Path;$BinDir", $User)
  $env:Path += ";$BinDir"
  Write-Output "Added $BinDir to your user PATH"
}

$PrevPathCheck = $env:RUNREAL_PATH_CHECK
$env:RUNREAL_PATH_CHECK = '0'
try {
  $Installed = & (Join-Path $BinDir 'runreal.exe') --version --no-json 2>$null
} finally {
  if ($null -eq $PrevPathCheck) { Remove-Item Env:RUNREAL_PATH_CHECK -ErrorAction SilentlyContinue } else { $env:RUNREAL_PATH_CHECK = $PrevPathCheck }
}
Write-Output "Installed runreal $Installed to $(Join-Path $BinDir 'runreal.exe')"
Write-Output "Run 'runreal setup' to sign in and set up a product."
