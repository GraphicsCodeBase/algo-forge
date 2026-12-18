<#
.SYNOPSIS
    Build one problem's solution.cpp with CMake (MSVC) and run its local tests.
.EXAMPLE
    .\scripts\run.ps1 217
.EXAMPLE
    .\scripts\run.ps1 217 -Release   # optimised build, e.g. to sanity-check speed
#>
param(
    [Parameter(Mandatory = $true)][int]$Id,
    [switch]$Release
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build'
$target = 'p{0:D4}' -f $Id
$config = if ($Release) { 'Release' } else { 'Debug' }

$found = Get-ChildItem (Join-Path $root 'problems') -Directory -ErrorAction SilentlyContinue |
    Get-ChildItem -Directory | Where-Object { $_.Name -like ('{0:D4}-*' -f $Id) }
if (-not $found) {
    Write-Error "No folder for #$Id yet. Create it first: .\scripts\new.ps1 $Id"
}

# (Re)configure when the build folder is new or doesn't know this problem yet.
$vcxproj = Join-Path $build "$target.vcxproj"
if (-not (Test-Path (Join-Path $build 'CMakeCache.txt')) -or -not (Test-Path $vcxproj)) {
    cmake -S $root -B $build | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Error 'CMake configure failed.' }
}

cmake --build $build --target $target --config $config -- /nologo /verbosity:minimal
if ($LASTEXITCODE -ne 0) { Write-Error "Build failed for $target." }

Write-Host ""
& (Join-Path $build "bin/$target.exe")
exit $LASTEXITCODE
