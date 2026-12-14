# Builds libGMLibretro.so for every Android ABI (CMake presets android-<abi>-release) into AndroidSource/libs/<abi>/,
# and the demo's cores into the extension GMLibretroDemoCores.
# Usage: build_android.ps1 -Root <repo folder> -Ndk <NDK folder (r27 or newer)>
param([string]$Root = '', [Parameter(Mandatory)][string]$Ndk, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
if (-not $Root) { $Root = (Resolve-Path "$PSScriptRoot\..\..").Path }
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
$env:ANDROID_NDK_HOME = $Ndk
$src = "$Root\source\GMLibretro_gml\extensions\GMLibretro\source"
Set-Location $src
foreach ($abi in 'arm64-v8a', 'armeabi-v7a', 'x86_64') {
    "== $abi"
    cmake --preset "android-$abi-release" 2>&1 | Select-String -Pattern 'Error|error|Build files' | Select-Object -First 10
    cmake --build --preset "android-$abi-release" 2>&1 | Select-String -Pattern 'error|warning:|FAILED|Copying' | Select-Object -First 20
}
$demo = "$Root\source\GMLibretro_gml\extensions\GMLibretroDemoCores\AndroidSource\libs"
foreach ($abi in 'arm64-v8a', 'armeabi-v7a', 'x86_64') {
    foreach ($core in 'testcore', 'sameboy') {
        if (-not (Test-Path "$Root\cores\$core\CMakeLists.txt") -or ($core -eq 'sameboy' -and -not (Test-Path "$Root\cores\sameboy\SameBoy"))) { continue }
        "== $core $abi"
        $b = "$Root\cores\$core\build_android_$abi"
        cmake -S "$Root\cores\$core" -B $b -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_TOOLCHAIN_FILE=$($Ndk -replace '\\','/')/build/cmake/android.toolchain.cmake" "-DANDROID_ABI=$abi" -DANDROID_PLATFORM=android-23 -DANDROID_STL=c++_static "-DCORE_OUT=$($demo -replace '\\','/')/$abi" 2>&1 | Select-String 'Error|error' | Select-Object -First 10
        cmake --build $b 2>&1 | Select-String 'error|warning:|FAILED' | Select-Object -First 20
    }
}
$all = Get-ChildItem "$src\..\AndroidSource\libs", $demo -Recurse -Filter *.so
$all | ForEach-Object { "$($_.Directory.Name)/$($_.Name) $($_.Length)" }
# 16 KB page alignment check (every LOAD segment's alignment must be 2**14)
$readelf = Get-ChildItem "$Ndk\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-readelf.exe" -ErrorAction SilentlyContinue
if ($readelf) {
    $all | ForEach-Object {
        $al = & $readelf.FullName -lW $_.FullName | Select-String '^\s+LOAD' | ForEach-Object { ($_.Line -split '\s+')[-1] } | Select-Object -Unique
        "$($_.Directory.Name)/$($_.Name): LOAD align $($al -join ',')"
    }
}
