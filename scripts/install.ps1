<#
.SYNOPSIS
Installs the Umbraco sustainability rules and skills into a project.

.DESCRIPTION
Copies AGENTS.md, CLAUDE.md and skills/. Never overwrites an existing AGENTS.md or
CLAUDE.md. Offers to append instead.

Skill folders by tool:
  claude   .claude/skills   (GitHub Copilot in VS Code also reads this folder)
  codex    .agents/skills   (GitHub Copilot also reads this folder)
  copilot  .github/skills   (used only when neither claude nor codex is chosen)

.PARAMETER Target
Project folder to install into. Default: current folder.

.PARAMETER Tools
Comma-separated list: claude, copilot, codex. Asked if not given (required when there is no terminal).

.PARAMETER Append
Allow appending to an existing AGENTS.md or CLAUDE.md. Without it, the script asks, or skips when there is no terminal.

.PARAMETER UpdateSkills
Replace skill folders that already exist in the project.

.EXAMPLE
.\scripts\install.ps1 -Target C:\Projects\MySite -Tools claude,codex
#>
[CmdletBinding()]
param(
    [string]$Target = (Get-Location).Path,
    [string[]]$Tools,
    [switch]$Append,
    [switch]$UpdateSkills
)

$ErrorActionPreference = 'Stop'

$MarkerStart = '<!-- umbraco-sustainability:start -->'
$MarkerEnd = '<!-- umbraco-sustainability:end -->'
$Heading = '# Umbraco sustainability rules'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$Src = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if (-not ((Test-Path (Join-Path $Src 'AGENTS.md')) -and (Test-Path (Join-Path $Src 'skills')))) {
    throw "Cannot find AGENTS.md and skills/ next to the scripts folder: $Src"
}
if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
    throw "Target folder does not exist: $Target"
}
$Target = (Resolve-Path -LiteralPath $Target).Path

$Interactive = [Environment]::UserInteractive -and -not [Console]::IsInputRedirected

function Ask([string]$Question) {
    if (-not $Interactive) { return $false }
    $answer = Read-Host "$Question [y/N]"
    return $answer -match '^(y|yes)$'
}

if (-not $Tools -or $Tools.Count -eq 0) {
    if ($Interactive) {
        $Tools = (Read-Host 'Which tools? Comma-separated from claude, copilot, codex') -split ','
    } else {
        throw '-Tools is required when there is no terminal.'
    }
}
$Tools = @($Tools | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ })
if ($Tools.Count -eq 0) { throw 'No tools chosen. Use claude, copilot, codex.' }
foreach ($t in $Tools) {
    if ($t -notin 'claude', 'copilot', 'codex') { throw "Unknown tool: $t (use claude, copilot, codex)" }
}

$Done = New-Object System.Collections.Generic.List[string]

function Read-Text([string]$Path) { [System.IO.File]::ReadAllText($Path) }
function Append-Text([string]$Path, [string]$Text) { [System.IO.File]::AppendAllText($Path, $Text, $Utf8NoBom) }

# AGENTS.md
$dest = Join-Path $Target 'AGENTS.md'
$srcAgents = Join-Path $Src 'AGENTS.md'
if (-not (Test-Path -LiteralPath $dest)) {
    Copy-Item -LiteralPath $srcAgents -Destination $dest
    $Done.Add('created   AGENTS.md')
} else {
    $existing = Read-Text $dest
    if ($existing.Contains($MarkerStart) -or ($existing -split "\r?\n" | Where-Object { $_ -ceq $Heading })) {
        $Done.Add('skipped   AGENTS.md (already has the sustainability rules)')
    } elseif ($Append -or (Ask 'AGENTS.md already exists. Append the sustainability rules to it?')) {
        $nl = [Environment]::NewLine
        Append-Text $dest ($nl + $MarkerStart + $nl + (Read-Text $srcAgents) + $nl + $MarkerEnd + $nl)
        $Done.Add('appended  AGENTS.md (between markers, so you can remove it later)')
    } else {
        $Done.Add('skipped   AGENTS.md (exists; run again with -Append to add the rules)')
    }
}

# CLAUDE.md
if ($Tools -contains 'claude') {
    $dest = Join-Path $Target 'CLAUDE.md'
    if (-not (Test-Path -LiteralPath $dest)) {
        Copy-Item -LiteralPath (Join-Path $Src 'CLAUDE.md') -Destination $dest
        $Done.Add('created   CLAUDE.md')
    } elseif ((Read-Text $dest) -split "\r?\n" | Where-Object { $_ -match '^@AGENTS\.md\s*$' }) {
        $Done.Add('skipped   CLAUDE.md (already imports AGENTS.md)')
    } elseif ($Append -or (Ask 'CLAUDE.md already exists. Add the line @AGENTS.md to it? Claude Code ignores AGENTS.md when a CLAUDE.md exists.')) {
        $nl = [Environment]::NewLine
        Append-Text $dest ($nl + '@AGENTS.md' + $nl)
        $Done.Add('appended  CLAUDE.md (@AGENTS.md)')
    } else {
        $Done.Add('skipped   CLAUDE.md (exists; Claude Code will not read AGENTS.md until CLAUDE.md imports it)')
    }
}

# Skills
$skillDirs = @()
if ($Tools -contains 'claude') { $skillDirs += '.claude/skills' }
if ($Tools -contains 'codex') { $skillDirs += '.agents/skills' }
if ($Tools -contains 'copilot') {
    if ($skillDirs.Count -eq 0) {
        $skillDirs += '.github/skills'
    } else {
        $Done.Add('info      copilot: skills in the claude or codex folder are also read by GitHub Copilot')
    }
}

foreach ($rel in $skillDirs) {
    $base = Join-Path $Target $rel
    New-Item -ItemType Directory -Force -Path $base | Out-Null
    foreach ($skill in Get-ChildItem -LiteralPath (Join-Path $Src 'skills') -Directory) {
        $out = Join-Path $base $skill.Name
        if (Test-Path -LiteralPath $out) {
            if ($UpdateSkills -or (Ask "$rel/$($skill.Name) already exists. Replace it?")) {
                Remove-Item -LiteralPath $out -Recurse -Force
                Copy-Item -LiteralPath $skill.FullName -Destination $out -Recurse
                $Done.Add("replaced  $rel/$($skill.Name)")
            } else {
                $Done.Add("skipped   $rel/$($skill.Name) (exists; use -UpdateSkills to replace)")
            }
        } else {
            Copy-Item -LiteralPath $skill.FullName -Destination $out -Recurse
            $Done.Add("created   $rel/$($skill.Name)")
        }
    }
}

Write-Output "Target: $Target"
$Done | ForEach-Object { Write-Output $_ }
