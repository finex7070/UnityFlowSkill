# install.ps1 - links the unity-flow skill into the user's Claude Code skills folder.
#
# Creates a directory junction  ~/.claude/skills/unity-flow  ->  <this repo>/unity-flow,
# so edits in the repo take effect in the next Claude Code session without copying.
#
# Usage (from the repo root):  .\install.ps1          # create / refresh the junction
#                              .\install.ps1 -Remove  # remove the junction (repo stays untouched)

[CmdletBinding()]
param(
    [switch]$Remove
)

$ErrorActionPreference = "Stop"

$source = Join-Path $PSScriptRoot "unity-flow"
$skillsDir = Join-Path $HOME ".claude\skills"
$target = Join-Path $skillsDir "unity-flow"

if (-not (Test-Path (Join-Path $source "SKILL.md"))) {
    Write-Error "No SKILL.md under $source."
    exit 1
}

$existing = Get-Item $target -Force -ErrorAction SilentlyContinue
if ($null -ne $existing) {
    if ($existing.LinkType -eq "Junction" -or $existing.LinkType -eq "SymbolicLink") {
        # Removing a junction only removes the link, never the files it points to.
        $existing.Delete()
        Write-Host "removed existing link $target"
    }
    else {
        Write-Error "$target is a real folder, not a link. Move or delete it first, then run this again."
        exit 1
    }
}

if ($Remove) {
    exit 0
}

New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null
New-Item -ItemType Junction -Path $target -Target $source | Out-Null
Write-Host "linked $target -> $source"
