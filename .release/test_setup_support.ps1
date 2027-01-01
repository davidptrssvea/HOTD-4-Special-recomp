$ErrorActionPreference='Stop'
. "$PSScriptRoot/../tools/setup_support.ps1"
function Get-Sha256([string]$Path){
    $sha=[Security.Cryptography.SHA256]::Create()
    try{return [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($Path))).Replace('-','')}finally{$sha.Dispose()}
}
function Assert-Throws([scriptblock]$Action,[string]$Pattern){
    $caught=$false
    try{& $Action}catch{if($_.Exception.Message -notmatch $Pattern){throw};$caught=$true}
    if(!$caught){throw "Expected error: $Pattern"}
}
$test=Join-Path ([IO.Path]::GetTempPath()) ('HOTD4 Special [2006] [Arcade] setup tests '+[char]0xe5+' '+[Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($test)
$source=Join-Path $test 'expected.dat';[IO.File]::WriteAllBytes($source,[byte[]](1,2,3,4,5))
$hash=Get-Sha256 $source;$script:downloads=0;$script:alwaysBad=$false
function Invoke-WebRequest {
    param([switch]$UseBasicParsing,$Uri,$OutFile,$TimeoutSec,$Headers)
    if ([IO.Path]::GetFileName($OutFile) -ne $OutFile) {throw 'Expected filename only for PowerShell 5.1'}
    $OutFile=Join-Path $PWD.Path $OutFile
    $script:downloads++
    if($script:alwaysBad -or $script:downloads -eq 1){[IO.File]::WriteAllText($OutFile,'truncated archive')}
    else{[IO.File]::WriteAllBytes($OutFile,[IO.File]::ReadAllBytes($source))}
}
# Use the real validation and atomic replacement, with deterministic HTTP payloads.
$before=$PWD.Path
$archive=Join-Path $test 'cache.exe';[IO.File]::WriteAllText($archive,'old bad cache')
Get-VerifiedBuilderArchive $archive @('https://primary.test/a','https://fallback.test/a') $hash 5 -DelaySeconds 0
if($script:downloads -ne 2 -or (Get-Sha256 $archive) -ne $hash){throw 'Fallback download failed'}
Get-VerifiedBuilderArchive $archive @('https://offline.test/a') $hash 5 -DelaySeconds 0
if($script:downloads -ne 2){throw 'Valid archive cache was not reused'}
$script:alwaysBad=$true
Assert-Throws {Get-VerifiedBuilderArchive $archive @('https://bad.test/a') ('F'*64) 5 -DelaySeconds 0} 'after 3 attempts'
if((Get-Sha256 $archive) -ne $hash){throw 'Failed download damaged the old cache'}
if($PWD.Path -ne $before){throw 'Download did not restore working directory'}
$lock=Join-Path $test 'lock';$handle=Enter-BuilderLock $lock
try{Assert-Throws {Enter-BuilderLock $lock} 'Another installer'}finally{$handle.Dispose()}
$handle=Enter-BuilderLock $lock;$handle.Dispose()
$native="$env:SystemRoot/System32/WindowsPowerShell/v1.0/powershell.exe"
Invoke-Checked $native @('-NoProfile','-Command',"[Console]::Error.WriteLine('ordinary compiler warning'); exit 0")
Assert-Throws {Invoke-Checked $native @('-NoProfile','-Command',"[Console]::Error.WriteLine('actual compiler error'); exit 7")} 'actual compiler error'
Assert-Throws {Invoke-Checked (Join-Path $test 'nonexistent.exe') @()} 'missing or cannot'
$root=Join-Path $test 'builder';$dump=Join-Path $test 'dump';$out=Join-Path $test 'install';$tools=Join-Path $test 'tools/msys64'
Test-BuilderPreflight $root $dump $out $tools
Assert-Throws {Test-BuilderPreflight $root $dump (Join-Path $dump 'bad') $tools} 'outside'
Assert-Throws {Test-BuilderPreflight $root $dump $out (Join-Path $dump 'bad-tools')} 'separate'
Assert-Throws {Test-BuilderPreflight $root $dump (Join-Path $test 'bad;path') $tools} 'semicolon'
if(!(Get-BuilderToolProblems (Join-Path $test 'empty-cache'))){throw 'Missing toolchain was accepted'}
# An incomplete CMake installation must never count as a usable OpenXR SDK.
$xr=Join-Path $test 'openxr'
$fixture=@('bin/libopenxr_loader.dll','lib/libopenxr_loader.dll.a','include/openxr/openxr.h',
    'include/openxr/openxr_platform_defines.h','include/openxr/openxr_platform.h','lib/cmake/openxr/OpenXRConfig.cmake',
    'lib/cmake/openxr/OpenXRTargets.cmake','lib/cmake/openxr/OpenXRTargets-release.cmake')
foreach($part in $fixture){
    $path=Join-Path $xr "mingw64/$part"
    [void][IO.Directory]::CreateDirectory((Split-Path $path))
    [IO.File]::WriteAllText($path,'fixture')
}
$count=$script:downloads
Install-BuilderOpenXR $xr -NoDownload
$header=Join-Path $xr 'mingw64/include/openxr/openxr_platform_defines.h'
[IO.File]::Delete($header)
Assert-Throws {Install-BuilderOpenXR $xr -NoDownload} 'no verified archive'
[IO.File]::WriteAllText($header,'')
Assert-Throws {Install-BuilderOpenXR $xr -NoDownload} 'no verified archive'
[IO.File]::WriteAllText($header,'fixture')
[IO.File]::Delete((Join-Path $xr 'mingw64/bin/libopenxr_loader.dll'))
Assert-Throws {Install-BuilderOpenXR $xr -NoDownload} 'no verified archive'
[IO.File]::WriteAllText((Join-Path $xr 'mingw-w64-x86_64-openxr-sdk-1.1.62-1-any.pkg.tar.zst'),'corrupt')
Assert-Throws {Install-BuilderOpenXR $xr -NoDownload} 'no verified archive'
if($count -ne $script:downloads){throw 'Offline OpenXR check tried the network'}
# Exercise the archive install path without launching bash or contacting MSYS2.
function Get-VerifiedBuilderArchive($Destination,$ExpectedHash,$ExpectedSize,$Urls){
    if($ExpectedSize -ne 2019137 -or $ExpectedHash.Length -ne 64 -or $Urls.Count -lt 2){throw 'Missing SDK verification data'}
}
function Invoke-Checked($Exe,$Arguments){
    if($Arguments[2] -ne 'pacman -U --noconfirm /mingw-w64-x86_64-openxr-sdk-1.1.62-1-any.pkg.tar.zst'){throw 'Expected local SDK install'}
    [IO.File]::WriteAllText((Join-Path $xr 'mingw64/bin/libopenxr_loader.dll'),$script:loader)
}
$script:loader=''
Assert-Throws {Install-BuilderOpenXR $xr} 'installation incomplete: bin/libopenxr_loader.dll'
$script:loader='fixture'
Install-BuilderOpenXR $xr
Install-BuilderOpenXR $xr -NoDownload

# Empty SDL runtime files must trigger repair before any tool probes.
$bin=Join-Path $tools 'mingw64/bin'
foreach($part in 'bin/gcc.exe','bin/cmake.exe','bin/ninja.exe','bin/python.exe','bin/objdump.exe','bin/strip.exe',
    'include/GL/glew.h','include/SDL2/SDL.h','include/AL/al.h','lib/cmake/SDL2/SDL2Config.cmake'){
    $path=Join-Path $tools "mingw64/$part"
    [void][IO.Directory]::CreateDirectory((Split-Path $path))
    [IO.File]::WriteAllText($path,'fixture')
}
[IO.File]::WriteAllText((Join-Path $bin 'SDL2.dll'),'')
if((Get-BuilderToolProblems $tools) -ne 'mingw64/bin/SDL2.dll'){throw 'Empty SDL2 accepted'}
[IO.File]::WriteAllText((Join-Path $bin 'SDL2.dll'),'SDL3.dll')
. "$PSScriptRoot/../ui/hotd4sp-config.ps1"
if((Get-Hotd4SPRuntimeReport $bin) -notmatch 'SDL3.dll absent'){throw 'Missing SDL3 diagnostic'}
[IO.File]::WriteAllText((Join-Path $bin 'SDL3.dll'),'')
if((Get-BuilderToolProblems $tools) -notlike '*SDL3.dll*'){throw 'Empty SDL3 accepted'}
[IO.File]::Copy($native,(Join-Path $bin 'SDL3.dll'),$true)
$report=Get-Hotd4SPRuntimeReport $bin
if($report -notmatch 'libiconv-2.dll absent' -or $report -notmatch 'SDL3.dll [1-9][0-9]+ bytes, version [0-9]' -or $report -notmatch '0xC0000142'){throw $report}
Write-Host 'PASS: offline and staged SDK repair, SDL cache checks and DLL failure report.'
Write-Host 'PASS: pinned fallback/retries, offline reuse, cache preservation, locks, stderr/exit status, writable accented paths, protected folders and missing tools.'
# GitHub's PowerShell wrapper forwards LASTEXITCODE from the deliberately
# failing native-command fixture unless the successful test exits explicitly.
exit 0
