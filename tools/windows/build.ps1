# Builds GMLibretro.dll with CMake (Visual Studio 2022), and the demo's cores (test core with MSVC, SameBoy with the
# clang-cl of an Android NDK, because MSVC can't compile it). Usage: build.ps1 -Root <repo> [-Clang <clang-cl.exe>]
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools',
      [string]$Clang = 'C:\gmx\gmmic\27.2.12479018\toolchains\llvm\prebuilt\windows-x86_64\bin\clang-cl.exe')
$ErrorActionPreference = 'Continue'
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
Set-Location "$Root\source\GMLibretro_gml\extensions\GMLibretro\source"
cmake --preset win-x64-release 2>&1 | Select-Object -Last 4
cmake --build --preset win-x64-release --clean-first 2>&1 | Select-String -Pattern 'error|warning C|-> |Build succeeded|FAILED' | Select-Object -First 60
Get-ChildItem ..\*.dll | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String

$cores = "$Root\source\GMLibretro_gml\datafiles\cores"
$vs = 'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat'
cmd /c "`"$vs`" && set" | ForEach-Object { if ($_ -match '^([^=]+)=(.*)$') { Set-Item "env:$($matches[1])" $matches[2] } }
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
function Build-Core([string]$name, [string[]]$more) {
    $b = "$Root\cores\$name\build_win"
    "== core $name"
    cmake -S "$Root\cores\$name" -B $b -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCORE_OUT=$($cores -replace '\\','/')" @more 2>&1 | Select-String 'Error|error|not found' | Select-Object -First 10
    cmake --build $b 2>&1 | Select-String 'error|warning C|FAILED' | Select-Object -First 30
}
Build-Core testcore @()
if (Test-Path "$Root\cores\sameboy\SameBoy") { Build-Core sameboy @("-DCMAKE_C_COMPILER=$($Clang -replace '\\','/')") } else { 'no SameBoy sources (cores/sameboy/get_sources.sh)' }
Get-ChildItem $cores -Filter *.dll | Select-Object Name, Length | Format-Table -AutoSize | Out-String
