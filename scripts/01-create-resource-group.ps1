# =============================================================================
# 01-create-resource-group.ps1 — create the Azure resource group for the demo.
# Idempotent: re-running reuses the same suffix and resource group.
# Cost: $0 (a resource group is free; only the Free-tier SWA goes inside it).
# =============================================================================
. "$PSScriptRoot\_common.ps1"

Write-Head "AI Connectivity demo - create resource group"

# --- preconditions -----------------------------------------------------------
if (-not (Test-Cmd 'az')) { Write-Bad "Azure CLI (az) not found. See ./scripts/00-preflight.ps1"; exit 1 }
$acct = az account show --query "{name:name}" -o json 2>$null | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $acct) {
  Write-Bad "Not logged in to Azure.  Fix:  az login"
  exit 1
}
Write-Ok ("Azure subscription: {0}" -f $acct.name)

# --- names / state -----------------------------------------------------------
$names  = Get-DemoNames
$state  = Get-DemoState
$rg     = $names.resourceGroup
$loc    = if ($state['location']) { [string]$state['location'] } else { $script:DemoLocation }

Write-Note ("Resource group : {0}" -f $rg)
Write-Note ("Location       : {0}" -f $loc)

# --- idempotent create -------------------------------------------------------
$exists = az group exists -n $rg 2>$null
if ($exists -eq 'true') {
  Write-Ok "Resource group already exists - reusing it (idempotent)."
} else {
  Write-Step "Creating resource group..."
  az group create -n $rg -l $loc -o none 2>$null
  if ($LASTEXITCODE -ne 0) {
    Write-Warn2 ("Create failed in '{0}'. Trying fallback regions..." -f $loc)
    $created = $false
    foreach ($alt in $script:DemoLocationFallbacks) {
      if ($alt -eq $loc) { continue }
      Write-Step ("Trying region: {0}" -f $alt)
      az group create -n $rg -l $alt -o none 2>$null
      if ($LASTEXITCODE -eq 0) { $loc = $alt; $created = $true; break }
    }
    if (-not $created) { Write-Bad "Could not create the resource group in any region."; exit 1 }
  }
  Write-Ok "Resource group created."
}

# --- persist non-secret state ------------------------------------------------
$state['suffix']           = $names.suffix
$state['location']         = $loc
$state['resourceGroup']    = $rg
$state['staticWebAppName'] = $names.staticWebAppName
$state['githubAccount']    = $script:DemoGitHubAccount
$state['repoName']         = $names.repoName
$state['repoFullName']     = $names.repoFullName
$state['subscriptionName'] = $acct.name
Save-DemoState $state

Write-Head "Done"
Write-Ok ("Resource group '{0}' ready in '{1}'." -f $rg, $loc)
Write-Link "Azure portal" ("https://portal.azure.com/#@/resource/subscriptions/_/resourceGroups/{0}/overview" -f $rg)
Write-Note "State saved to .demo-state.json (non-secret)."
Write-Note "Next:  ./scripts/02-create-github-repo.ps1"
