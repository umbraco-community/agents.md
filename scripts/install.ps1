<#
.SYNOPSIS
Installs a plugin from this repo into a project, for tools that do not use Claude Code plugins
(or when you also want the always-on rules file).

.DESCRIPTION
Copies the plugin's AGENTS.md and skills. Writes CLAUDE.md with an import line. Never
overwrites an existing AGENTS.md or CLAUDE.md. Offers to append instead.

Skill folders by tool:
  claude   .claude/skills   (GitHub Copilot in VS Code also reads this folder)
  codex    .agents/skills   (GitHub Copilot also reads this folder)
  copilot  .github/skills   (used only when neither claude nor codex is chosen)

Claude Code users can install the plugin instead (see the README). A plugin cannot load an
always-on rules file, so this script is the way to get AGENTS.md.

.PARAMETER Plugin
Plugin to install. Default: umbraco-sustainability.

.PARAMETER List
List the plugins in this repo and exit.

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
    [string]$Plugin = 'umbraco-sustainability',
    [switch]$List,
    [string]$Target = (Get-Location).Path,
    [string[]]$Tools,
    [switch]$Append,
    [switch]$UpdateSkills
)

$ErrorActionPreference = 'Stop'

$Repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if ($List) {
    Get-ChildItem -LiteralPath (Join-Path $Repo 'plugins') -Directory | ForEach-Object { $_.Name }
    return
}

$Src = Join-Path $Repo "plugins/$Plugin"
if (-not (Test-Path -LiteralPath $Src -PathType Container)) {
    throw "Unknown plugin: $Plugin. Use -List to see the plugins."
}
if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
    throw "Target folder does not exist: $Target"
}
$Target = (Resolve-Path -LiteralPath $Target).Path

$MarkerStart = "<!-- umbraco-community:${Plugin}:start -->"
$MarkerEnd = "<!-- umbraco-community:${Plugin}:end -->"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$Nl = [Environment]::NewLine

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
$RulesInAgents = $false

function Read-Text([string]$Path) { [System.IO.File]::ReadAllText($Path) }
function Append-Text([string]$Path, [string]$Text) { [System.IO.File]::AppendAllText($Path, $Text, $Utf8NoBom) }
function Block-Text { $MarkerStart + $Nl + (Read-Text (Join-Path $Src 'AGENTS.md')) + $Nl + $MarkerEnd + $Nl }

# AGENTS.md
if (Test-Path -LiteralPath (Join-Path $Src 'AGENTS.md')) {
    $dest = Join-Path $Target 'AGENTS.md'
    if (-not (Test-Path -LiteralPath $dest)) {
        Append-Text $dest (Block-Text)
        $Done.Add('created   AGENTS.md (between markers, so it can be updated or removed later)')
        $RulesInAgents = $true
    } elseif ((Read-Text $dest).Contains($MarkerStart)) {
        $Done.Add("skipped   AGENTS.md (already has the $Plugin block)")
        $RulesInAgents = $true
    } elseif ($Append -or (Ask "AGENTS.md already exists. Append the $Plugin rules to it?")) {
        Append-Text $dest ($Nl + (Block-Text))
        $Done.Add('appended  AGENTS.md (between markers, so you can remove it later)')
        $RulesInAgents = $true
    } else {
        $Done.Add('skipped   AGENTS.md (exists; run again with -Append to add the rules)')
    }

    # CLAUDE.md: Claude Code reads AGENTS.md only when no CLAUDE.md exists, so import it.
    if ($Tools -contains 'claude') {
        $dest = Join-Path $Target 'CLAUDE.md'
        if (-not (Test-Path -LiteralPath $dest)) {
            Append-Text $dest ('@AGENTS.md' + $Nl)
            $Done.Add('created   CLAUDE.md (@AGENTS.md)')
        } elseif ((Read-Text $dest) -split "\r?\n" | Where-Object { $_ -match '^@AGENTS\.md\s*$' }) {
            $Done.Add('skipped   CLAUDE.md (already imports AGENTS.md)')
        } elseif ($Append -or (Ask 'CLAUDE.md already exists. Add the line @AGENTS.md to it? Claude Code ignores AGENTS.md when a CLAUDE.md exists.')) {
            Append-Text $dest ($Nl + '@AGENTS.md' + $Nl)
            $Done.Add('appended  CLAUDE.md (@AGENTS.md)')
        } else {
            $Done.Add('skipped   CLAUDE.md (exists; Claude Code will not read AGENTS.md until CLAUDE.md imports it)')
        }
    }
} else {
    $Done.Add("info      $Plugin has no AGENTS.md, so only skills are installed")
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

$skillsSrc = Join-Path $Src 'skills'
if (Test-Path -LiteralPath $skillsSrc) {
    foreach ($rel in $skillDirs) {
        $base = Join-Path $Target $rel
        New-Item -ItemType Directory -Force -Path $base | Out-Null
        foreach ($skill in Get-ChildItem -LiteralPath $skillsSrc -Directory) {
            $out = Join-Path $base $skill.Name
            # A *-core-rules skill repeats AGENTS.md. Skip it when AGENTS.md already carries the rules.
            if ($RulesInAgents -and $skill.Name -like '*-core-rules') {
                $Done.Add("skipped   $rel/$($skill.Name) (the same rules are in AGENTS.md)")
                continue
            }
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
}

Write-Output "Plugin: $Plugin"
Write-Output "Target: $Target"
$Done | ForEach-Object { Write-Output $_ }
