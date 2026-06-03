# =============================================================================
# _common.ps1 — shared helpers for the AI Connectivity demo scripts.
# Dot-sourced by every other script:  . "$PSScriptRoot\_common.ps1"
# ASCII-only output for maximum console compatibility (Windows PowerShell 5.1).
# Never prints secrets.
# =============================================================================

# Repo root = the parent of the scripts/ folder.
$script:DemoRepoRoot = Split-Path -Parent $PSScriptRoot

# ---- demo defaults ----------------------------------------------------------
$script:DemoGitHubAccount = 'oni-ai'                 # account that hosts the repo
$script:DemoLocation      = 'westeurope'             # primary Azure region
$script:DemoLocationFallbacks = @('westeurope', 'eastus2', 'centralus', 'westus2')
$script:DemoWorkflowFile  = 'azure-static-web-app.yml'
$script:DemoSecretName    = 'AZURE_STATIC_WEB_APPS_API_TOKEN'

# ---- pretty output (ASCII only) --------------------------------------------
function Write-Head([string]$t) {
  Write-Host ""
  Write-Host ("=== {0} " -f $t).PadRight(72, '=') -ForegroundColor Cyan
}
function Write-Step([string]$t) { Write-Host ("-> {0}" -f $t) -ForegroundColor White }
function Write-Ok([string]$t)   { Write-Host ("[ OK ] {0}" -f $t) -ForegroundColor Green }
function Write-Warn2([string]$t){ Write-Host ("[ !  ] {0}" -f $t) -ForegroundColor Yellow }
function Write-Bad([string]$t)  { Write-Host ("[FAIL] {0}" -f $t) -ForegroundColor Red }
function Write-Note([string]$t) { Write-Host ("       {0}" -f $t) -ForegroundColor DarkGray }
function Write-Link([string]$label, [string]$url) {
  Write-Host ("       {0,-16}" -f $label) -ForegroundColor DarkGray -NoNewline
  Write-Host $url -ForegroundColor Blue
}

# ---- demo state (.demo-state.json) -----------------------------------------
# Holds NON-SECRET resource names/URLs so scripts share context. Gitignored.
function Get-DemoStatePath { return (Join-Path $script:DemoRepoRoot '.demo-state.json') }

function Get-DemoState {
  $path = Get-DemoStatePath
  $h = [ordered]@{}
  if (Test-Path $path) {
    try {
      $obj = Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json
      foreach ($p in $obj.PSObject.Properties) { $h[$p.Name] = $p.Value }
    } catch {
      Write-Warn2 "Could not parse .demo-state.json; starting a fresh state object."
    }
  }
  return $h
}

function Save-DemoState($state) {
  $path = Get-DemoStatePath
  ($state | ConvertTo-Json -Depth 8) | Set-Content -Path $path -Encoding UTF8
}

# Read existing suffix or generate+persist a new one so all scripts agree.
function Get-DemoSuffix {
  $state = Get-DemoState
  if ($state['suffix']) { return [string]$state['suffix'] }
  $chars = '0123456789abcdefghijklmnopqrstuvwxyz'
  $suffix = -join (1..6 | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
  $state['suffix'] = $suffix
  Save-DemoState $state
  return $suffix
}

# Derived resource names (stable for a given suffix).
function Get-DemoNames {
  $suffix = Get-DemoSuffix
  return [ordered]@{
    suffix          = $suffix
    resourceGroup   = "rg-ai-connectivity-demo-$suffix"
    staticWebAppName= "swa-ai-conn-demo-$suffix"
    repoName        = "ai-connectivity-demo-$suffix"
    repoFullName    = "$script:DemoGitHubAccount/ai-connectivity-demo-$suffix"
  }
}

# ---- tool checks ------------------------------------------------------------
function Test-Cmd([string]$name) {
  return [bool](Get-Command $name -ErrorAction SilentlyContinue)
}

# Run a native command, return $true on exit code 0. Output is shown to the user.
function Invoke-Native {
  param([scriptblock]$Script)
  & $Script
  return ($LASTEXITCODE -eq 0)
}

# ---- GitHub account pinning -------------------------------------------------
function Get-GhActiveUser {
  if (-not (Test-Cmd 'gh')) { return $null }
  $u = gh api user -q .login 2>$null
  if ($LASTEXITCODE -eq 0) { return ($u | Out-String).Trim() }
  return $null
}

# Ensure the active gh account is the demo account; switch if possible.
function Set-GhAccount([string]$want = $script:DemoGitHubAccount) {
  $current = Get-GhActiveUser
  if (-not $current) {
    Write-Bad "GitHub CLI is not authenticated. Run:  gh auth login"
    return $false
  }
  if ($current -eq $want) {
    Write-Ok "GitHub account active: $current"
    return $true
  }
  Write-Step "Switching active GitHub account: $current -> $want"
  gh auth switch --user $want 2>$null
  $now = Get-GhActiveUser
  if ($now -eq $want) {
    Write-Ok "GitHub account active: $now"
    return $true
  }
  Write-Bad "Could not switch to '$want'. Logged-in accounts:"
  gh auth status 2>&1 | Select-String 'account' | ForEach-Object { Write-Note $_.ToString().Trim() }
  Write-Note "Fix with:  gh auth login --hostname github.com   (then re-run)"
  return $false
}

# ---- confirmation -----------------------------------------------------------
function Confirm-Action([string]$prompt, [string]$expected = 'yes') {
  Write-Host ""
  Write-Host ("{0} (type '{1}' to proceed): " -f $prompt, $expected) -ForegroundColor Yellow -NoNewline
  $answer = Read-Host
  return ($answer.Trim() -eq $expected)
}
