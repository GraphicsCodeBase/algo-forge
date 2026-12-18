<#
.SYNOPSIS
    Interactive menu: type a problem number and it gets created (if needed),
    opened in VS Code, built and tested.
.EXAMPLE
    .\forge          # from the repo root (uses forge.cmd)
.EXAMPLE
    .\forge 242      # jump straight to problem 242, then stay in the menu
#>
param([int]$Id = 0)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$problems = Import-Csv (Join-Path $root 'data/neetcode150.csv')
$current = $null

function Get-ProblemDir($p) {
    Join-Path $root ('problems/{0}/{1:D4}-{2}' -f $p.folder, [int]$p.id, $p.slug)
}

function Get-Status($p) {
    $notes = Join-Path (Get-ProblemDir $p) 'NOTES.md'
    if (-not (Test-Path $notes)) { return 'todo' }
    $m = Select-String -Path $notes -Pattern '\*\*Status:\*\*\s*(\w+)' | Select-Object -First 1
    if ($m) {
        $s = $m.Matches[0].Groups[1].Value.ToLower()
        if ($s -in 'attempted', 'solved', 'revisit') { return $s }
    }
    return 'attempted'
}

function Find-Problem([int]$n) {
    $problems | Where-Object { [int]$_.id -eq $n } | Select-Object -First 1
}

function Get-NextProblem {
    # First problem in NeetCode order that isn't finished yet.
    $problems | Where-Object { (Get-Status $_) -notin 'solved', 'revisit' } | Select-Object -First 1
}

function Format-Problem($p) {
    '{0}. {1} ({2}, {3})' -f $p.id, $p.title, $p.difficulty, $p.category
}

function Invoke-Tests($p) {
    Write-Host ''
    Write-Host "--- Building and testing $($p.id) ---" -ForegroundColor Cyan
    try {
        & (Join-Path $PSScriptRoot 'run.ps1') ([int]$p.id)
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function Open-Problem($p) {
    $dir = Get-ProblemDir $p
    if (-not (Test-Path $dir)) {
        & (Join-Path $PSScriptRoot 'new.ps1') ([int]$p.id)
    } else {
        Write-Host "Opening $(Format-Problem $p)" -ForegroundColor Green
        Write-Host "  LeetCode: https://leetcode.com/problems/$($p.slug)/"
    }

    if (Get-Command code -ErrorAction SilentlyContinue) {
        # -r reuses the current VS Code window, with the whole repo open so the
        # include path, scripts and git all keep working. solution.cpp is opened
        # last so it is the tab that gets focus.
        code -r $root (Join-Path $dir 'NOTES.md') (Join-Path $dir 'solution.cpp')
    } else {
        Write-Host "  VS Code's 'code' command isn't on PATH; open $dir yourself." -ForegroundColor Yellow
    }

    Invoke-Tests $p
}

if ($Id -gt 0) {
    $current = Find-Problem $Id
    if ($current) { Open-Problem $current } else { Write-Host "#$Id is not in the NeetCode 150 list." -ForegroundColor Yellow }
}

while ($true) {
    $done = @($problems | Where-Object { (Get-Status $_) -in 'solved', 'revisit' }).Count
    $next = Get-NextProblem

    Write-Host ''
    Write-Host "=== algo-forge === $done/$($problems.Count) done" -ForegroundColor Cyan
    if ($current) { Write-Host "  Current: $(Format-Problem $current)" }
    if ($next)    { Write-Host "  Next up: $(Format-Problem $next)" }
    Write-Host '  <number> open + build + test | Enter = next up | r = rerun tests | l = LeetCode page | p = update progress | q = quit' -ForegroundColor DarkGray

    $choice = Read-Host '>'
    if ($null -eq $choice) { return }   # end of input
    $choice = $choice.Trim().ToLower()

    if ($choice -match '^\d+$') {
        $p = Find-Problem ([int]$choice)
        if ($p) {
            $current = $p
            Open-Problem $p
        } else {
            Write-Host "#$choice is not in the NeetCode 150 list (see PROGRESS.md for the numbers)." -ForegroundColor Yellow
        }
    } elseif ($choice -eq '') {
        if ($next) { $current = $next; Open-Problem $next } else { Write-Host 'All 150 done!' -ForegroundColor Green }
    } elseif ($choice -eq 'r') {
        if ($current) { Invoke-Tests $current } else { Write-Host 'Pick a problem first (type its number).' -ForegroundColor Yellow }
    } elseif ($choice -eq 'l') {
        $target = if ($current) { $current } else { $next }
        if ($target) {
            if ($target.premium -eq 'yes') { Write-Host 'Premium on LeetCode - the free version is on https://neetcode.io/practice' -ForegroundColor Yellow }
            Start-Process "https://leetcode.com/problems/$($target.slug)/"
        }
    } elseif ($choice -eq 'p') {
        & (Join-Path $PSScriptRoot 'progress.ps1')
    } elseif ($choice -eq 'q') {
        return
    } else {
        Write-Host "Didn't understand '$choice'." -ForegroundColor Yellow
    }
}
