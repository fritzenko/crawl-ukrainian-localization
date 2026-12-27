# Builds the Windows game from the source tree this script lies in.
# Needs Visual Studio 2022 (C++ desktop workload), Python 3 with PyYAML, and Perl
# (the one of Git for Windows will do). Usage: build_release.ps1 [-Drive K]
# The result is crawl-ref\source\crawl.exe with SDL2.dll, SDL2_image.dll, libpng.dll.
param([string]$Drive='K',[int]$Jobs=10)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $MyInvocation.MyCommand.Path
$ms=Get-ChildItem 'C:\Program Files\Microsoft Visual Studio\2022\*\MSBuild\Current\Bin\MSBuild.exe' | Select-Object -First 1
if (-not $ms) { throw 'Visual Studio 2022 not found' }
if (Test-Path "${Drive}:\") { throw "drive ${Drive}: is in use, choose another one with -Drive" }
# A drive letter of its own keeps the folder of the person who builds out of the program.
subst "${Drive}:" $root
try {
    $env:PATH="$env:PATH;C:\Program Files\Git\usr\bin"
    [Diagnostics.Process]::GetCurrentProcess().PriorityClass='BelowNormal'
    $env:_CL_="/MT /MP$Jobs"      # /MT: the C++ runtime goes into the program, nothing to install
    $log="$root\build.log"
    $t=Get-Date
    & $ms.FullName "${Drive}:\crawl-ref\source\MSVC\crawl-ref.sln" '/p:Configuration=Release Tiles' /p:Platform=x64 /p:PlatformToolset=v143 "/p:CL_MPCount=$Jobs" /m:2 /nologo /v:minimal /clp:ErrorsOnly "/flp:logfile=$log;verbosity=minimal;encoding=utf-8"
    $rc=$LASTEXITCODE
    "exit $rc, $([int]((Get-Date)-$t).TotalSeconds) s, log $log"
} finally {
    subst "${Drive}:" /D
}
exit $rc
