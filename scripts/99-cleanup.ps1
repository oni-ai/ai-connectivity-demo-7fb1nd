# =============================================================================
# 99-cleanup.ps1 — tear down the demo's cloud resources. DESTRUCTIVE.
# Deletes the Azure resource group (and everything in it). Optionally archives
# the GitHub repo. Always asks for explicit confirmation first.
# =============================================================================
. "$PSScriptRoot\_common.ps1"

Write-Head "AI Connectivity demo - cleanup"
Write-Warn2 "This removes cloud resources created for the demo."

$state = Get-DemoState
if (-not $state['suffix']) {
  Write-Warn2 "No demo state found - nothing to clean up."
  exit 0
}

$rg       = [string]$state['resourceGroup']
$repoFull = [string]$state['repoFullName']

Write-Host ""
Write-Note "Planned actions:"
Write-Note ("  - DELETE Azure resource group : {0}  (and all resources inside it)" -f $rg)
Write-Note ("  - GitHub repository           : {0}  (kept by default)" -f $repoFull)

# --- delete the Azure resource group -----------------------------------------
if (Test-Cmd 'az') {
  $exists = az group exists -n $rg 2>$null
  if ($exists -eq 'true') {
    if (Confirm-Action "Delete Azure resource group '$rg'?" 'yes') {
      Write-Step "Deleting resource group (this can take 1-2 minutes)..."
      az group delete -n $rg --yes 2>$null
      if ($LASTEXITCODE -eq 0) { Write-Ok "Resource group deleted." }
      else { Write-Bad "Delete failed. Check the Azure portal." }
    } else {
      Write-Note "Skipped Azure deletion."
    }
  } else {
    Write-Ok "Resource group '$rg' does not exist (already clean)."
  }
} else {
  Write-Warn2 "az not installed - cannot delete the resource group here."
}

# --- optional: archive the GitHub repo ---------------------------------------
if ((Test-Cmd 'gh') -and $repoFull) {
  Write-Host ""
  Write-Note "The GitHub repo is kept so you can re-run the demo. You may archive it"
  Write-Note "(read-only, non-destructive). Full deletion needs the 'delete_repo' scope:"
  Write-Note "  gh auth refresh -h github.com -s delete_repo   then   gh repo delete $repoFull"
  if (Confirm-Action "Archive (make read-only) the GitHub repo '$repoFull'?" 'archive') {
    gh repo archive $repoFull --yes 2>$null
    if ($LASTEXITCODE -eq 0) { Write-Ok "Repository archived." }
    else { Write-Warn2 "Could not archive (older gh, or already archived)." }
  } else {
    Write-Note "Repository left as-is."
  }
}

# --- offer to clear local state ----------------------------------------------
Write-Host ""
if (Confirm-Action "Remove local .demo-state.json?" 'yes') {
  $p = Get-DemoStatePath
  if (Test-Path $p) { Remove-Item $p -Force; Write-Ok "Local state removed." }
} else {
  Write-Note "Local .demo-state.json kept."
}

Write-Head "Cleanup complete"
Write-Ok "Estimated remaining Azure cost: \$0."
