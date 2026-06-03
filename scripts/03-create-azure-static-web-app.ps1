# =============================================================================
# 03-create-azure-static-web-app.ps1
# Create a Free-tier Azure Static Web App, read its deployment token, store the
# token as an ENCRYPTED GitHub secret, and trigger the deploy workflow.
#
# SECURITY: the deployment token is never written to disk and never printed.
#           It exists only in Azure and in the GitHub encrypted secret.
# COST:     $0 (Static Web Apps Free tier).
# Idempotent: reuses an existing app; re-running just refreshes the secret and
#             re-triggers the deploy.
# =============================================================================
. "$PSScriptRoot\_common.ps1"

Write-Head "AI Connectivity demo - create Azure Static Web App (Free)"

# --- preconditions -----------------------------------------------------------
if (-not (Test-Cmd 'az')) { Write-Bad "Azure CLI (az) not found."; exit 1 }
if (-not (Test-Cmd 'gh')) { Write-Bad "GitHub CLI (gh) not found."; exit 1 }
$acct = az account show --query "{name:name}" -o json 2>$null | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $acct) { Write-Bad "Not logged in to Azure.  Fix:  az login"; exit 1 }

$names = Get-DemoNames
$state = Get-DemoState
$rg    = if ($state['resourceGroup']) { [string]$state['resourceGroup'] } else { $names.resourceGroup }
$swa   = if ($state['staticWebAppName']) { [string]$state['staticWebAppName'] } else { $names.staticWebAppName }
$loc   = if ($state['location']) { [string]$state['location'] } else { $script:DemoLocation }
$repoFull = if ($state['repoFullName']) { [string]$state['repoFullName'] } else { $names.repoFullName }

Write-Note ("Resource group : {0}" -f $rg)
Write-Note ("Static Web App : {0}  (SKU: Free)" -f $swa)
Write-Note ("GitHub repo    : {0}" -f $repoFull)

# --- ensure resource group ---------------------------------------------------
$rgExists = az group exists -n $rg 2>$null
if ($rgExists -ne 'true') {
  Write-Step "Resource group missing - creating it..."
  az group create -n $rg -l $loc -o none 2>$null
  if ($LASTEXITCODE -ne 0) { Write-Bad "Could not create resource group. Run ./scripts/01-create-resource-group.ps1 first."; exit 1 }
  Write-Ok "Resource group created."
}

# --- ensure GitHub repo exists (secret target) -------------------------------
if (-not (Set-GhAccount)) { exit 1 }
gh repo view $repoFull 1>$null 2>$null
if ($LASTEXITCODE -ne 0) {
  Write-Bad "GitHub repo '$repoFull' not found. Run ./scripts/02-create-github-repo.ps1 first."
  exit 1
}

# --- idempotent create of the Static Web App ---------------------------------
az staticwebapp show -n $swa -g $rg 1>$null 2>$null
if ($LASTEXITCODE -eq 0) {
  Write-Ok "Static Web App already exists - reusing it (idempotent)."
} else {
  Write-Step "Creating Static Web App on the Free tier (no GitHub link; token-based deploy)..."
  # No --source/--login-with-github: fully non-interactive, we own the workflow.
  az staticwebapp create -n $swa -g $rg --sku Free -l $loc -o none 2>$null
  if ($LASTEXITCODE -ne 0) {
    Write-Warn2 "Create failed in '$loc'; trying fallback regions..."
    $created = $false
    foreach ($alt in $script:DemoLocationFallbacks) {
      if ($alt -eq $loc) { continue }
      Write-Step "Trying region: $alt"
      az staticwebapp create -n $swa -g $rg --sku Free -l $alt -o none 2>$null
      if ($LASTEXITCODE -eq 0) { $loc = $alt; $created = $true; break }
    }
    if (-not $created) { Write-Bad "Could not create the Static Web App."; exit 1 }
  }
  Write-Ok "Static Web App created (Free tier, $0)."
}

# --- read deployment token (NEVER printed, NEVER stored on disk) -------------
Write-Step "Reading deployment token from Azure..."
$token = az staticwebapp secrets list -n $swa -g $rg --query "properties.apiKey" -o tsv 2>$null
if ($LASTEXITCODE -ne 0 -or -not $token) { Write-Bad "Could not read the deployment token."; exit 1 }
$token = $token.Trim()   # CRITICAL: trailing CR/LF makes the deploy action reject the token
if ([string]::IsNullOrWhiteSpace($token)) { Write-Bad "Deployment token was empty."; exit 1 }
Write-Ok "Deployment token retrieved (kept in memory only)."

# --- store as an encrypted GitHub secret -------------------------------------
Write-Step "Storing token as encrypted GitHub secret '$($script:DemoSecretName)'..."
$token | gh secret set $script:DemoSecretName -R $repoFull 2>$null
$secretOk = ($LASTEXITCODE -eq 0)
Remove-Variable token -ErrorAction SilentlyContinue   # wipe from memory ASAP
if (-not $secretOk) { Write-Bad "Failed to set the GitHub secret."; exit 1 }
Write-Ok "Secret set (encrypted at rest by GitHub; not visible to anyone)."

# --- deployment info ---------------------------------------------------------
$hostName = az staticwebapp show -n $swa -g $rg --query "defaultHostname" -o tsv 2>$null
if ($hostName) { $hostName = $hostName.Trim() }
$siteUrl = if ($hostName) { "https://$hostName" } else { "" }

# --- trigger a clean deploy via workflow_dispatch ----------------------------
Write-Step "Triggering the deploy workflow (workflow_dispatch)..."
gh workflow run $script:DemoWorkflowFile -R $repoFull --ref main 2>$null
if ($LASTEXITCODE -eq 0) { Write-Ok "Deploy workflow triggered." }
else { Write-Warn2 "Could not dispatch the workflow; a push to main also triggers it." }

# --- persist state -----------------------------------------------------------
$state['resourceGroup']    = $rg
$state['staticWebAppName'] = $swa
$state['location']         = $loc
$state['defaultHostname']  = $hostName
$state['siteUrl']          = $siteUrl
Save-DemoState $state

Write-Head "Done"
Write-Ok "Static Web App provisioned and deploy triggered."
if ($siteUrl) { Write-Link "Live site" $siteUrl }
Write-Link "Actions" "https://github.com/$repoFull/actions"
Write-Note "First deploy takes ~1-3 minutes. Watch it with ./scripts/04-show-status.ps1"
Write-Note "Then ask your AI agent (Playwright MCP) to open the live site and screenshot it."
