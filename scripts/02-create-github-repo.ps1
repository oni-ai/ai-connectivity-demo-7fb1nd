# =============================================================================
# 02-create-github-repo.ps1 — create the public GitHub repo and push the app.
# Idempotent: reuses the repo if it already exists; re-running just pushes again.
# Pins the active gh account to the demo account. Pushing the workflow requires
# the token's 'workflow' scope (checked by 00-preflight.ps1).
# =============================================================================
. "$PSScriptRoot\_common.ps1"
$root = $script:DemoRepoRoot

Write-Head "AI Connectivity demo - create GitHub repo"

# --- preconditions -----------------------------------------------------------
if (-not (Test-Cmd 'gh'))  { Write-Bad "GitHub CLI (gh) not found. See ./scripts/00-preflight.ps1"; exit 1 }
if (-not (Test-Cmd 'git')) { Write-Bad "git not found.";  exit 1 }
if (-not (Set-GhAccount))  { exit 1 }

$names    = Get-DemoNames
$state    = Get-DemoState
$repoName = $names.repoName
$repoFull = $names.repoFullName
$repoUrl  = "https://github.com/$repoFull"

Write-Note ("Repository : {0} (public)" -f $repoFull)

# --- write the Live API demo's own repo into public/demo-config.json ----------
Write-Step "Pointing the Live API demo at this repo (public/demo-config.json)..."
$cfgPath = Join-Path $root 'public\demo-config.json'
$cfg = [ordered]@{
  repo = $repoFull
  note = "Written by scripts/02-create-github-repo.ps1. The Live API demo fetches this repo's public metadata."
}
($cfg | ConvertTo-Json) | Set-Content -Path $cfgPath -Encoding UTF8
Write-Ok "demo-config.json updated."

# --- init git ----------------------------------------------------------------
Push-Location $root
try {
  if (-not (Test-Path (Join-Path $root '.git'))) {
    Write-Step "Initializing git repository (branch: main)..."
    git init -b main 2>$null | Out-Null
  } else {
    Write-Ok "git repository already initialized."
    git checkout -B main 2>$null | Out-Null
  }

  # Ensure a commit identity exists (use a local noreply identity if unset).
  $email = (git config user.email 2>$null)
  if (-not $email) {
    git config user.name  "$($script:DemoGitHubAccount)" | Out-Null
    git config user.email "$($script:DemoGitHubAccount)@users.noreply.github.com" | Out-Null
    Write-Note "Set a local git identity (no global identity was configured)."
  }

  # --- create the repo if missing -------------------------------------------
  gh repo view $repoFull 1>$null 2>$null
  if ($LASTEXITCODE -eq 0) {
    Write-Ok "Repository already exists - opening it (idempotent)."
  } else {
    Write-Step "Creating public repository on GitHub..."
    gh repo create $repoFull --public --description "AI Connectivity: From Chatbot to Operator - live demo" --disable-wiki 2>$null
    if ($LASTEXITCODE -ne 0) { Write-Bad "Failed to create the repository."; exit 1 }
    Write-Ok "Repository created."
  }

  # --- remote ---------------------------------------------------------------
  $hasOrigin = (git remote 2>$null) -contains 'origin'
  if ($hasOrigin) { git remote set-url origin $repoUrl | Out-Null }
  else { git remote add origin $repoUrl | Out-Null }
  Write-Ok "Remote 'origin' -> $repoUrl"

  # Make sure gh's credentials back git pushes over https.
  gh auth setup-git 2>$null | Out-Null

  # --- commit + push --------------------------------------------------------
  Write-Step "Staging and committing files..."
  git add -A 2>$null
  $pending = git status --porcelain 2>$null
  if ($pending) {
    git commit -m "AI Connectivity demo: app, scripts, workflow, docs" 2>$null | Out-Null
    Write-Ok "Commit created."
  } else {
    Write-Ok "Nothing new to commit (working tree clean)."
  }

  Write-Step "Pushing to origin/main..."
  git push -u origin main 2>$null
  if ($LASTEXITCODE -ne 0) {
    Write-Bad "Push failed. Common cause: token lacks 'workflow' scope to push .github/workflows."
    Write-Note "Fix:  gh auth refresh -h github.com -s workflow   (then re-run)"
    exit 1
  }
  Write-Ok "Pushed to main."
}
finally { Pop-Location }

# --- persist state -----------------------------------------------------------
$state['repoName']     = $repoName
$state['repoFullName'] = $repoFull
$state['repoUrl']      = $repoUrl
$state['githubAccount']= $script:DemoGitHubAccount
Save-DemoState $state

Write-Head "Done"
Write-Ok "Repository is live and code is pushed."
Write-Link "Repository" $repoUrl
Write-Link "Actions"    "$repoUrl/actions"
Write-Warn2 "The first Actions run will WAIT for the Azure deploy token."
Write-Note "That token is created and injected as an encrypted secret by the next script."
Write-Note "Next:  ./scripts/03-create-azure-static-web-app.ps1"
