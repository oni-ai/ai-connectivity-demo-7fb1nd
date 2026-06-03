# =============================================================================
# 00-preflight.ps1 — verify the demo environment is ready. READ-ONLY.
# Checks node / npm / git / az / gh, Azure login, GitHub auth & active account.
# Never prints tokens. Gives clear next steps if anything is missing.
# =============================================================================
. "$PSScriptRoot\_common.ps1"

Write-Head "AI Connectivity demo - preflight"
Write-Note "Read-only checks. No resources are created. No secrets are printed."

$problems = @()

# --- core tooling ------------------------------------------------------------
Write-Head "Core tooling"

function Check-Tool([string]$name, [string]$versionArgs, [string]$installHint) {
  if (Test-Cmd $name) {
    $v = (& $name $versionArgs.Split(' ') 2>$null | Select-Object -First 1 | Out-String).Trim()
    Write-Ok ("{0,-6} {1}" -f $name, $v)
    return $true
  }
  Write-Bad ("{0,-6} not found" -f $name)
  Write-Note ("Install: {0}" -f $installHint)
  return $false
}

if (-not (Check-Tool 'node' '--version' 'https://nodejs.org (LTS)')) { $problems += 'node' }
if (-not (Check-Tool 'npm'  '--version' 'ships with Node.js'))        { $problems += 'npm' }
if (-not (Check-Tool 'git'  '--version' 'https://git-scm.com'))       { $problems += 'git' }
if (-not (Check-Tool 'az'   '--version' 'https://aka.ms/installazurecli')) { $problems += 'az' }
if (-not (Check-Tool 'gh'   '--version' 'https://cli.github.com'))     { $problems += 'gh' }

# --- Azure login -------------------------------------------------------------
Write-Head "Azure CLI login"
if (Test-Cmd 'az') {
  $acct = az account show --query "{name:name, state:state}" -o json 2>$null | ConvertFrom-Json
  if ($LASTEXITCODE -eq 0 -and $acct) {
    Write-Ok ("Logged in. Subscription: {0} ({1})" -f $acct.name, $acct.state)
    Write-Note "Subscription id and tenant are intentionally not printed."
  } else {
    Write-Bad "Not logged in to Azure."
    Write-Note "Fix:  az login        (headless/RDP:  az login --use-device-code)"
    $problems += 'az-login'
  }
} else {
  Write-Warn2 "Skipping Azure login check (az not installed)."
}

# --- GitHub auth -------------------------------------------------------------
Write-Head "GitHub CLI auth"
if (Test-Cmd 'gh') {
  $active = Get-GhActiveUser
  if ($active) {
    Write-Ok "Authenticated to github.com. Active account: $active"
    if ($active -ne $script:DemoGitHubAccount) {
      Write-Warn2 ("Demo expects account '{0}'. Script 02 will switch automatically." -f $script:DemoGitHubAccount)
    }
    # Confirm token scopes include the ones we need (repo, workflow).
    $scopeLine = gh auth status 2>&1 | Select-String 'Token scopes'
    if ($scopeLine) {
      $scopes = ($scopeLine | Select-Object -First 1).ToString()
      $hasRepo = $scopes -match "'repo'"
      $hasWf   = $scopes -match "'workflow'"
      if ($hasRepo -and $hasWf) { Write-Ok "Token scopes include repo + workflow." }
      else { Write-Warn2 "Token may be missing 'repo' or 'workflow' scope (needed to push the Actions workflow)." }
    }
  } else {
    Write-Bad "Not authenticated to GitHub."
    Write-Note "Fix:  gh auth login --hostname github.com"
    $problems += 'gh-auth'
  }
} else {
  Write-Warn2 "Skipping GitHub auth check (gh not installed)."
}

# --- repo / build sanity -----------------------------------------------------
Write-Head "Project"
if (Test-Path (Join-Path $script:DemoRepoRoot 'package.json')) { Write-Ok "package.json present." }
else { Write-Warn2 "package.json not found at repo root." }
if (Test-Path (Join-Path $script:DemoRepoRoot 'node_modules')) { Write-Ok "node_modules present (npm install done)." }
else { Write-Note "Run 'npm install' before the demo (dependencies not installed yet)." }

$state = Get-DemoState
if ($state['suffix']) {
  Write-Note ("Existing demo state: suffix={0} rg={1}" -f $state['suffix'], $state['resourceGroup'])
} else {
  Write-Note "No demo state yet (a unique suffix is created by 01-create-resource-group.ps1)."
}

# --- verdict -----------------------------------------------------------------
Write-Head "Verdict"
if ($problems.Count -eq 0) {
  Write-Ok "All systems online. You are ready to run the live demo."
  Write-Note "Next:  ./scripts/01-create-resource-group.ps1"
} else {
  Write-Bad ("{0} item(s) need attention: {1}" -f $problems.Count, ($problems -join ', '))
  Write-Note "Resolve the items above, then re-run ./scripts/00-preflight.ps1"
  exit 1
}
