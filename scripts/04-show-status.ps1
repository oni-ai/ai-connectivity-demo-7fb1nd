# =============================================================================
# 04-show-status.ps1 — show the live state of the demo. READ-ONLY.
# Resource group, repo URL, Static Web App URL, latest GitHub Actions run,
# and useful links. No secrets.
# =============================================================================
. "$PSScriptRoot\_common.ps1"

Write-Head "AI Connectivity demo - status"

$state = Get-DemoState
if (-not $state['suffix']) {
  Write-Warn2 "No demo state found. Run ./scripts/01-create-resource-group.ps1 first."
  exit 0
}

$rg       = [string]$state['resourceGroup']
$swa      = [string]$state['staticWebAppName']
$repoFull = [string]$state['repoFullName']
$repoUrl  = [string]$state['repoUrl']
$siteUrl  = [string]$state['siteUrl']

Write-Note ("Suffix : {0}" -f $state['suffix'])

# --- Azure resource group ----------------------------------------------------
Write-Head "Azure"
if (Test-Cmd 'az') {
  $exists = az group exists -n $rg 2>$null
  if ($exists -eq 'true') {
    Write-Ok "Resource group '$rg' exists."
    $swaInfo = az staticwebapp show -n $swa -g $rg --query "{host:defaultHostname, sku:sku.name}" -o json 2>$null | ConvertFrom-Json
    if ($LASTEXITCODE -eq 0 -and $swaInfo) {
      Write-Ok ("Static Web App '{0}' (SKU: {1})" -f $swa, $swaInfo.sku)
      if ($swaInfo.host) { $siteUrl = "https://$($swaInfo.host)" }
    } else {
      Write-Warn2 "Static Web App not found yet (run 03 to create it)."
    }
  } else {
    Write-Warn2 "Resource group '$rg' does not exist (run 01, then 03)."
  }
} else { Write-Warn2 "az not installed - skipping Azure status." }

# --- GitHub repo + latest workflow run --------------------------------------
Write-Head "GitHub"
if ((Test-Cmd 'gh') -and $repoFull) {
  gh repo view $repoFull 1>$null 2>$null
  if ($LASTEXITCODE -eq 0) {
    Write-Ok "Repository '$repoFull' exists (public)."
    Write-Step "Latest Actions run:"
    $run = gh run list -R $repoFull -L 1 --json status,conclusion,displayTitle,headBranch,createdAt,url 2>$null | ConvertFrom-Json
    if ($LASTEXITCODE -eq 0 -and $run -and $run.Count -gt 0) {
      $r = $run[0]
      $concl = if ($r.conclusion) { $r.conclusion } else { $r.status }
      $color = 'Yellow'
      if ($concl -eq 'success') { $color = 'Green' }
      elseif ($concl -in @('failure','cancelled','timed_out')) { $color = 'Red' }
      Write-Host ("       {0,-10} {1}" -f $concl.ToUpper(), $r.displayTitle) -ForegroundColor $color
      Write-Link "Run" $r.url
    } else {
      Write-Note "No workflow runs yet."
    }
  } else {
    Write-Warn2 "Repository not found (run 02 to create it)."
  }
} else { Write-Warn2 "gh not installed or repo unknown - skipping GitHub status." }

# --- links -------------------------------------------------------------------
Write-Head "Useful links"
if ($siteUrl)  { Write-Link "Live site" $siteUrl }
if ($repoUrl)  { Write-Link "Repository" $repoUrl }
if ($repoUrl)  { Write-Link "Actions"    "$repoUrl/actions" }
if ($rg)       { Write-Link "Azure RG"   "https://portal.azure.com/#blade/HubsExtension/BrowseResourceGroups" }

# --- live check --------------------------------------------------------------
if ($siteUrl) {
  Write-Head "Live check"
  try {
    $resp = Invoke-WebRequest -Uri $siteUrl -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
    if ($resp.StatusCode -eq 200) {
      Write-Ok ("Site responded HTTP 200 ({0} bytes)." -f $resp.RawContentLength)
      if ($resp.Content -match 'Connectivity') { Write-Ok "Page content verified (hero text present)." }
    }
  } catch {
    Write-Warn2 "Site not reachable yet (deploy may still be running). Try again shortly."
  }
}

Write-Note "Tip: re-run this script to watch the deploy go green."
