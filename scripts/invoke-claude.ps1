param(
  [Parameter(Mandatory=$true)]
  [ValidateSet('code','omc','ccg')]
  [string]$Mode,

  [Parameter(Mandatory=$true, ParameterSetName='ByDir')]
  [string]$ProjectDir,

  [Parameter(Mandatory=$true, ParameterSetName='ByName')]
  [string]$ProjectName,

  [Parameter(Mandatory=$true)]
  [string]$Task,

  [switch]$Continue,

  [int]$MaxTurns = 10,

  [ValidateSet('text','json','stream-json')]
  [string]$OutputFormat = 'text',

  [ValidateSet('default','acceptEdits','bypassPermissions','dontAsk','plan','auto')]
  [string]$PermissionMode = 'bypassPermissions'
)

$ErrorActionPreference = 'Stop'

function StartsWithOmcKeyword([string]$s) {
  if ([string]::IsNullOrWhiteSpace($s)) { return $false }
  $t = $s.TrimStart()
  return (
    $t -match '^(autopilot:|ralph:|ccg\b|ulw\b|team\b|deep-interview\b|/team\b|/deep-interview\b|/ccg\b)'
  )
}

function HasTmux() {
  $cmd = Get-Command tmux -ErrorAction SilentlyContinue
  return [bool]$cmd
}

function ResolveProjectDirByName([string]$name) {
  $mapPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'references\project-paths.json'
  if (-not (Test-Path -LiteralPath $mapPath)) {
    throw "project-paths.json not found: $mapPath"
  }

  $raw = Get-Content -LiteralPath $mapPath -Raw
  $cfg = $raw | ConvertFrom-Json
  if (-not $cfg.projects) {
    throw 'Invalid project-paths.json: missing projects'
  }

  $needle = $name.Trim().ToLowerInvariant()
  if ([string]::IsNullOrWhiteSpace($needle)) {
    throw 'ProjectName is empty'
  }

  $matches = @()
  foreach ($p in $cfg.projects.PSObject.Properties) {
    $projKey = [string]$p.Name
    $proj = $p.Value

    $keys = @($projKey)
    if ($proj.aliases) {
      foreach ($a in $proj.aliases) { $keys += [string]$a }
    }

    foreach ($k in $keys) {
      if ($k -and $k.Trim().ToLowerInvariant() -eq $needle) {
        if (-not $proj.path) {
          throw "Project '$projKey' has no path in project-paths.json"
        }
        $matches += [string]$proj.path
        break
      }
    }
  }

  $matches = @($matches | Select-Object -Unique)

  if ($matches.Count -eq 0) {
    throw "Unknown ProjectName: $name"
  }

  if ($matches.Count -gt 1) {
    $m = ($matches -join '; ')
    throw "Ambiguous ProjectName: $name. Candidates: $m"
  }

  return [string]$matches[0]
}

$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
  throw 'claude command not found. Please install Claude Code CLI first.'
}

if ($PSCmdlet.ParameterSetName -eq 'ByName') {
  $ProjectDir = ResolveProjectDirByName $ProjectName
}

if (-not (Test-Path -LiteralPath $ProjectDir)) {
  throw "ProjectDir not found: $ProjectDir"
}

$prompt = $Task

if ($Mode -eq 'omc') {
  $env:CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = '1'

  if (-not (StartsWithOmcKeyword $prompt)) {
    $prompt = "autopilot: " + $prompt
  }
}

if ($Mode -eq 'ccg') {
  if (HasTmux) {
    if (-not (StartsWithOmcKeyword $prompt)) {
      $prompt = "ccg " + $prompt
    }
  }
  else {
    if (-not (StartsWithOmcKeyword $prompt)) {
      $prompt = "autopilot: " + $prompt
    }
  }
}

Push-Location -LiteralPath $ProjectDir
try {
  $args = @('-p', $prompt, '--output-format', $OutputFormat, '--max-turns', "$MaxTurns", '--permission-mode', $PermissionMode)
  if ($Continue) { $args = @('--continue') + $args }

  & claude @args
  if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
  }
}
finally {
  Pop-Location
}
