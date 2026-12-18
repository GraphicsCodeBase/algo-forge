<#
.SYNOPSIS
    Create the folder for a NeetCode 150 problem from the templates.
.EXAMPLE
    .\scripts\new.ps1 217
    Creates problems/01-arrays-hashing/0217-contains-duplicate/{solution.cpp,NOTES.md}
#>
param(
    [Parameter(Mandatory = $true)][int]$Id
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$problem = Import-Csv (Join-Path $root 'data/neetcode150.csv') | Where-Object { [int]$_.id -eq $Id }
if (-not $problem) {
    Write-Error "LeetCode #$Id is not in the NeetCode 150 list (data/neetcode150.csv)."
}

$dirName = '{0:D4}-{1}' -f $Id, $problem.slug
$dir = Join-Path $root (Join-Path 'problems' (Join-Path $problem.folder $dirName))

if (Test-Path $dir) {
    Write-Host "Already exists: $dir" -ForegroundColor Yellow
} else {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    foreach ($file in 'solution.cpp', 'NOTES.md') {
        $text = [IO.File]::ReadAllText((Join-Path $root "templates/$file"))
        $text = $text.Replace('{{ID}}', [string]$Id).
                      Replace('{{TITLE}}', $problem.title).
                      Replace('{{SLUG}}', $problem.slug).
                      Replace('{{DIFFICULTY}}', $problem.difficulty).
                      Replace('{{CATEGORY}}', $problem.category).
                      Replace('{{DATE}}', (Get-Date -Format 'yyyy-MM-dd'))
        [IO.File]::WriteAllText((Join-Path $dir $file), $text, $utf8NoBom)
    }
    Write-Host "Created $dir" -ForegroundColor Green
}

Write-Host "  $($problem.title) ($($problem.difficulty)) - $($problem.category)"
Write-Host "  LeetCode: https://leetcode.com/problems/$($problem.slug)/"
if ($problem.premium -eq 'yes') {
    Write-Host "  Premium on LeetCode: solve it free at https://neetcode.io/practice instead." -ForegroundColor Yellow
}
Write-Host "  Run tests: .\scripts\run.ps1 $Id"
