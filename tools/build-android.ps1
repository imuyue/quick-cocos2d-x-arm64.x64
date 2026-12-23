#Requires -Version 5.1
<#
.SYNOPSIS
    Builds and packages a Quick-Cocos2d-x-x64 Lua project into a signed Android APK
    (supports arm64-v8a, x86_64, armeabi-v7a).

.PARAMETER Project
    Path to the game project directory containing src/ (and optionally res/ and config.json).

.PARAMETER Abi
    Target ABI list, e.g. "arm64-v8a" (default), "arm64-v8a,x86", or "all"
    ("arm64-v8a,armeabi-v7a,x86,x86_64").

.PARAMETER Output
    Final APK output file path. Defaults to <Project>/dist/<AppName>-<abi>.apk.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Project,

    [string]$Abi = "arm64-v8a",

    [string]$PackageName = "com.quickx64.app",

    [string]$AppName = "",

    [string]$Entry = "",

    [string]$NdkRoot = "",

    [string]$SdkRoot = "",

    [string]$Keystore = "",

    [string]$KeystorePassword = "android",

    [string]$KeyAlias = "androiddebugkey",

    [string]$KeyPassword = "android",

    [string]$Output = ""
)

$ErrorActionPreference = "Stop"

function Info([string]$msg) { Write-Host "[INFO] $msg" }
function Ok([string]$msg)   { Write-Host "[OK]   $msg" -ForegroundColor Green }
function Die([string]$msg)  { Write-Error "[ERROR] $msg"; exit 1 }

# Run native executables safely under ErrorActionPreference=Stop.
# Uses $ErrorActionPreference='Continue' around invocation and checks $LASTEXITCODE explicitly.
function Invoke-Tool {
    param(
        [Parameter(Mandatory = $true)][string]$Exe,
        [Parameter(Mandatory = $true)][string[]]$Args,
        [string]$LogFile = "",
        [string]$FailMessage = "Command failed"
    )
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $global:LASTEXITCODE = 0
    try {
        if ($LogFile) {
            & $Exe @Args > $LogFile 2>&1
        } else {
            $out = & $Exe @Args 2>&1
        }
        $exit = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($exit -ne 0) {
        if ($LogFile -and (Test-Path $LogFile)) {
            Select-String -Path $LogFile -Pattern "error|Error|FAILED|Exception" | Select-Object -Last 20 | ForEach-Object { Write-Host $_.Line }
        } else {
            $out | Select-Object -Last 25 | ForEach-Object { Write-Host $_ }
        }
        throw "$FailMessage (exit code $exit)"
    }
}

# Locate engine root (tools/ is directly under engine root)
$EngineRoot = (Split-Path -Parent $PSScriptRoot).TrimEnd('\')
if (-not (Test-Path (Join-Path $EngineRoot "quick\player\proj.x64\player.sln"))) {
    Die "Cannot locate engine root from script path: $EngineRoot"
}

$Project = (Resolve-Path -LiteralPath $Project).Path.TrimEnd('\')
if (-not (Test-Path (Join-Path $Project "src\main.lua"))) {
    Die "Project does not contain src\main.lua: $Project"
}
if (-not (Test-Path (Join-Path $Project "src"))) {
    Die "Project does not contain src directory: $Project"
}

# --- Detect NDK (r16+ recommended; r21e known-good) ---
function Find-Ndk([string]$explicit) {
    $candidates = @()
    if ($explicit) { $candidates += $explicit }
    foreach ($name in @("NDK_ROOT", "ANDROID_NDK_ROOT")) {
        $v = [Environment]::GetEnvironmentVariable($name)
        if ($v) { $candidates += $v }
    }
    $sdkHints = @($SdkRoot, $env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk")
    foreach ($s in $sdkHints) {
        if ($s -and (Test-Path "$s\ndk")) {
            $sub = Get-ChildItem "$s\ndk" -Directory | Sort-Object Name -Descending | ForEach-Object FullName
            $candidates += $sub
        }
    }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path (Join-Path $c "ndk-build.cmd"))) {
            return (Resolve-Path -LiteralPath $c).Path.TrimEnd('\')
        }
    }
    Die "Android NDK not found. Pass -NdkRoot <path> or set NDK_ROOT / ANDROID_NDK_ROOT."
}
$NdkDir = Find-Ndk $NdkRoot
Info "NDK: $NdkDir"

# --- Detect Android SDK ---
function Find-Sdk([string]$explicit) {
    $candidates = @($explicit, $env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk")
    foreach ($c in $candidates) {
        if (-not $c -or -not (Test-Path $c)) { continue }
        $btRoot = Join-Path $c "build-tools"
        $platRoot = Join-Path $c "platforms"
        if ((Test-Path $btRoot) -and (Test-Path $platRoot)) {
            $bt = Get-ChildItem $btRoot -Directory | Where-Object { Test-Path (Join-Path $_.FullName "aapt2.exe") } |
                  Sort-Object { try { [version]$_.Name } catch { [version]"0.0" } } -Descending | Select-Object -First 1
            $plat = Get-ChildItem $platRoot -Directory | Where-Object { Test-Path (Join-Path $_.FullName "android.jar") } |
                    Sort-Object { try { [int]($_.Name -replace '[^0-9]', '') } catch { 0 } } -Descending | Select-Object -First 1
            if ($bt -and $plat) {
                return @{ Root = $c; BuildTools = $bt.FullName; AndroidJar = (Join-Path $plat.FullName "android.jar") }
            }
        }
    }
    Die "Android SDK with build-tools and platforms not found. Pass -SdkRoot <path> or set ANDROID_HOME."
}
$sdk = Find-Sdk $SdkRoot
$BuildTools = $sdk.BuildTools
$AndroidJar = $sdk.AndroidJar
Info "SDK BuildTools: $BuildTools"
Info "android.jar:    $AndroidJar"

# --- Detect JDK (prefer 11+ for d8/apksigner; fallback to JAVA_HOME / PATH) ---
function Find-JdkHome() {
    $candidates = @($env:JAVA_HOME)
    foreach ($c in $candidates) {
        if ($c -and (Test-Path (Join-Path $c "bin\javac.exe"))) {
            return (Resolve-Path -LiteralPath $c).Path
        }
    }
    $javac = Get-Command javac -ErrorAction SilentlyContinue
    if ($javac) {
        return (Split-Path -Parent (Split-Path -Parent $javac.Source))
    }
    Die "JDK not found. Install JDK 17+ or set JAVA_HOME."
}
$JdkHome = Find-JdkHome
$env:JAVA_HOME = $JdkHome
$env:Path = "$JdkHome\bin;" + $env:Path
$Javac = Join-Path $JdkHome "bin\javac.exe"
$Keytool = Join-Path $JdkHome "bin\keytool.exe"
Info "JDK: $JdkHome"

# --- Resolve ABI list ---
if ($Abi.ToLowerInvariant() -eq "all") {
    $abiList = @("arm64-v8a", "armeabi-v7a", "x86", "x86_64")
} else {
    $abiList = $Abi.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}

# --- Detect screen orientation / size / entry from config.lua or config.json ---
$isLandscape = $true
$screenW = 960
$screenH = 640
$configLua = Join-Path $Project "src\config.lua"
if (Test-Path $configLua) {
    $luaText = Get-Content -Raw -LiteralPath $configLua -Encoding UTF8
    if ($luaText -match 'CONFIG_SCREEN_ORIENTATION\s*=\s*["'']portrait["'']') { $isLandscape = $false }
    elseif ($luaText -match 'CONFIG_SCREEN_ORIENTATION\s*=\s*["'']landscape["'']') { $isLandscape = $true }
    $mw = [regex]::Match($luaText, 'CONFIG_SCREEN_WIDTH\s*=\s*(\d+)')
    $mh = [regex]::Match($luaText, 'CONFIG_SCREEN_HEIGHT\s*=\s*(\d+)')
    if ($mw.Success -and $mh.Success) {
        $screenW = [int]$mw.Groups[1].Value
        $screenH = [int]$mh.Groups[1].Value
    }
}
if (-not $Entry) { $Entry = "src/main.lua" }
if (-not $AppName) { $AppName = Split-Path $Project -Leaf }

$orientation = if ($isLandscape) { "sensorLandscape" } else { "sensorPortrait" }

# --- Prepare isolated build workspace ---
$workRoot = Join-Path $env:TEMP ("quick-android-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force -Path $workRoot | Out-Null

try {
    $buildDir = Join-Path $workRoot "build"
    New-Item -ItemType Directory -Force -Path $buildDir | Out-Null

    $tplRoot = Join-Path $EngineRoot "quick\templates\lua-template-quick\frameworks\runtime-src\proj.android-arm64"
    $sharedClasses = Join-Path $EngineRoot "quick\templates\shared\frameworks\runtime-src\Classes"

    # Copy jni template, resources, manifest, java
    Copy-Item (Join-Path $tplRoot "jni") (Join-Path $workRoot "jni") -Recurse -Force
    Copy-Item (Join-Path $tplRoot "res") (Join-Path $workRoot "res") -Recurse -Force
    Copy-Item (Join-Path $tplRoot "src") (Join-Path $workRoot "src") -Recurse -Force

    # Copy runtime headers needed by ConfigParser (runtime.cpp is only linked in COCOS2D_DEBUG)
    $runtimeHeadersDir = Join-Path $workRoot "jni\runtime"
    New-Item -ItemType Directory -Force -Path $runtimeHeadersDir | Out-Null
    $rtSrc = Join-Path $EngineRoot "quick\player\Classes\runtime"
    foreach ($h in @("Runtime.h", "FileServer.h", "CodeIDESupport.h")) {
        $srcH = Join-Path $rtSrc $h
        if (-not (Test-Path $srcH)) { $srcH = Join-Path $sharedClasses $h }
        if (Test-Path $srcH) { Copy-Item $srcH $runtimeHeadersDir -Force }
    }

    # Replace manifest placeholders
    $xmlEscapeName = [Security.SecurityElement]::Escape($AppName)
    $manifestText = Get-Content -Raw -LiteralPath (Join-Path $tplRoot "AndroidManifest.xml")
    $manifestText = $manifestText.Replace("__PROJECT_PACKAGE__", $PackageName).Replace("__SCREEN_ORIENTATION__", $orientation)
    [IO.File]::WriteAllText((Join-Path $workRoot "AndroidManifest.xml"), $manifestText, (New-Object System.Text.UTF8Encoding($false)))

    $stringsText = Get-Content -Raw -LiteralPath (Join-Path $tplRoot "res\values\strings.xml")
    $stringsText = $stringsText.Replace("__APP_NAME__", $xmlEscapeName)
    [IO.File]::WriteAllText((Join-Path $workRoot "res\values\strings.xml"), $stringsText, (New-Object System.Text.UTF8Encoding($false)))

    # Assemble assets: assets/src (project + engine framework + cocos lua), assets/res
    $assetsDir = Join-Path $workRoot "assets"
    New-Item -ItemType Directory -Force -Path (Join-Path $assetsDir "src"), (Join-Path $assetsDir "res") | Out-Null
    Copy-Item (Join-Path $Project "src\*") (Join-Path $assetsDir "src") -Recurse -Force
    foreach ($luaDir in @("framework", "cocos")) {
        $dstLua = Join-Path $assetsDir "src\$luaDir"
        if (-not (Test-Path $dstLua)) {
            Copy-Item (Join-Path $EngineRoot "quick\$luaDir") $dstLua -Recurse -Force
        }
    }
    $projRes = Join-Path $Project "res"
    if (Test-Path $projRes) {
        Copy-Item (Join-Path $projRes "*") (Join-Path $assetsDir "res") -Recurse -Force
    }

    # config.json (prefer project's config.json if valid, else generate)
    $projConfig = Join-Path $Project "config.json"
    $configOut = Join-Path $assetsDir "config.json"
    $useProjCfg = $false
    if (Test-Path $projConfig) {
        try {
            $c = Get-Content -Raw -LiteralPath $projConfig | ConvertFrom-Json
            if ($c.init_cfg) { $useProjCfg = $true }
        } catch { }
    }
    if ($useProjCfg) {
        Copy-Item $projConfig $configOut -Force
    } else {
        $cfgObj = @{
            init_cfg = @{
                isLandscape = $isLandscape
                isWindowTop = $false
                name = $AppName
                width = $screenW
                height = $screenH
                entry = $Entry
                consolePort = 6010
                uploadPort = 6020
            }
        }
        [IO.File]::WriteAllText($configOut, ($cfgObj | ConvertTo-Json -Depth 5), (New-Object System.Text.UTF8Encoding($false)))
    }

    # --- 1. Compile native libraries via ndk-build ---
    $abiArg = $abiList -join ","
    $engineFwd = $EngineRoot -replace '\\', '/'
    Info "Building native libraries for ABIs: $abiArg ..."
    $ndkLog = Join-Path $buildDir "ndk-build.log"
    Push-Location $workRoot
    try {
        # Pass APP_ABI as a single make argument (comma-separated list is fine inside one quoted argument)
        $ndkArgs = @("-j8", "NDK_DEBUG=0", "APP_ABI=$abiArg", "COCOS2DX_ROOT=$engineFwd", "APP_OPTIM=release")
        try {
            Invoke-Tool (Join-Path $NdkDir "ndk-build.cmd") $ndkArgs -LogFile $ndkLog -FailMessage "ndk-build failed"
        } catch {
            Copy-Item $ndkLog (Join-Path $Project "ndk-build-error.log") -Force -ErrorAction SilentlyContinue
            throw "$_. Full log copied to $Project\ndk-build-error.log"
        }
    } finally {
        Pop-Location
    }
    foreach ($abi in $abiList) {
        $soFile = Join-Path $workRoot "libs\$abi\libcocos2dlua.so"
        if (-not (Test-Path $soFile)) { throw "Expected .so missing: $soFile" }
    }
    Ok "Native libraries built."

    # --- 2. Compile Android resources (aapt2) ---
    Info "Compiling resources with aapt2..."
    $aapt2 = Join-Path $BuildTools "aapt2.exe"
    $compiledZip = Join-Path $buildDir "compiled.zip"
    $baseApk = Join-Path $buildDir "base.apk"
    $genDir = Join-Path $buildDir "gen"
    New-Item -ItemType Directory -Force -Path $genDir | Out-Null

    Invoke-Tool $aapt2 @("compile", "--dir", (Join-Path $workRoot "res"), "-o", $compiledZip) -FailMessage "aapt2 compile failed"
    Invoke-Tool $aapt2 @("link", "-o", $baseApk, "-I", $AndroidJar, "--manifest", (Join-Path $workRoot "AndroidManifest.xml"), "--java", $genDir, "--min-sdk-version", "21", "--target-sdk-version", "28", $compiledZip) -FailMessage "aapt2 link failed"

    # --- 3. Compile Java sources & generate dex (javac + d8) ---
    Info "Compiling Java sources with javac..."
    $cocosJavaSrc = Join-Path $EngineRoot "cocos\platform\android\java\src"
    $javaSources = @()
    $javaSources += Get-ChildItem $cocosJavaSrc -Recurse -Filter "*.java" | ForEach-Object { $_.FullName }
    $javaSources += Get-ChildItem (Join-Path $workRoot "src") -Recurse -Filter "*.java" | ForEach-Object { $_.FullName }
    $javaSources += Get-ChildItem $genDir -Recurse -Filter "*.java" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }

    $classesDir = Join-Path $buildDir "classes"
    New-Item -ItemType Directory -Force -Path $classesDir | Out-Null
    $srcListFile = Join-Path $buildDir "java-sources.txt"
    $srcListLines = $javaSources | ForEach-Object { '"' + ($_ -replace '\\', '/') + '"' }
    [IO.File]::WriteAllLines($srcListFile, $srcListLines, (New-Object System.Text.UTF8Encoding($false)))

    Invoke-Tool $Javac @("-source", "1.8", "-target", "1.8", "-encoding", "UTF-8", "-bootclasspath", $AndroidJar, "-classpath", $AndroidJar, "-d", $classesDir, "@$srcListFile") -FailMessage "javac failed"

    Info "Generating classes.dex with d8..."
    $d8 = Join-Path $BuildTools "d8.bat"
    $dexDir = Join-Path $buildDir "dex"
    New-Item -ItemType Directory -Force -Path $dexDir | Out-Null
    $classFiles = Get-ChildItem $classesDir -Recurse -Filter "*.class" | ForEach-Object { $_.FullName }
    $dexArgsFile = Join-Path $buildDir "d8-args.txt"
    $d8Lines = @("--release", "--lib", $AndroidJar, "--min-api", "21", "--output", $dexDir)
    $d8Lines += $classFiles
    [IO.File]::WriteAllLines($dexArgsFile, $d8Lines, (New-Object System.Text.UTF8Encoding($false)))
    Invoke-Tool $d8 @("@$dexArgsFile") -FailMessage "d8 failed"
    $dexFile = Join-Path $dexDir "classes.dex"
    if (-not (Test-Path $dexFile)) { throw "d8 did not produce classes.dex" }

    # --- 4. Assemble unsigned APK ---
    Info "Packaging unsigned APK..."
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $unsignedApk = Join-Path $buildDir "unsigned.apk"
    Copy-Item $baseApk $unsignedApk -Force
    $zip = [IO.Compression.ZipFile]::Open($unsignedApk, [IO.Compression.ZipArchiveMode]::Update)
    try {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $dexFile, "classes.dex", [IO.Compression.CompressionLevel]::Optimal) | Out-Null
        foreach ($abi in $abiList) {
            $soPath = Join-Path $workRoot "libs\$abi\libcocos2dlua.so"
            $entryName = "lib/$abi/libcocos2dlua.so"
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $soPath, $entryName, [IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
        $assetFiles = Get-ChildItem $assetsDir -Recurse -File
        foreach ($f in $assetFiles) {
            $rel = $f.FullName.Substring($assetsDir.Length + 1) -replace '\\', '/'
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, "assets/$rel", [IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }

    # --- 5. zipalign + apksigner ---
    Info "Aligning and signing APK..."
    $zipalign = Join-Path $BuildTools "zipalign.exe"
    $apksigner = Join-Path $BuildTools "apksigner.bat"
    $alignedApk = Join-Path $buildDir "aligned.apk"
    Invoke-Tool $zipalign @("-f", "-p", "4", $unsignedApk, $alignedApk) -FailMessage "zipalign failed"

    if (-not $Keystore) {
        $Keystore = Join-Path $env:USERPROFILE ".android\debug.keystore"
        if (-not (Test-Path $Keystore)) {
            $ksDir = Split-Path $Keystore
            New-Item -ItemType Directory -Force -Path $ksDir | Out-Null
            Info "Generating default debug keystore: $Keystore"
            Invoke-Tool $Keytool @("-genkeypair", "-keystore", $Keystore, "-alias", $KeyAlias, "-keyalg", "RSA", "-keysize", "2048", "-validity", "10000", "-storepass", $KeystorePassword, "-keypass", $KeyPassword, "-dname", "CN=Android Debug,O=Android,C=US") -FailMessage "keytool failed"
        }
    }
    if (-not (Test-Path $Keystore)) { throw "Keystore not found: $Keystore" }

    if (-not $Output) {
        $abiLabel = $abiList -join "_"
        $outDir = Join-Path $Project "dist"
        New-Item -ItemType Directory -Force -Path $outDir | Out-Null
        $Output = Join-Path $outDir "$AppName-$abiLabel.apk"
    }
    $outDirFinal = Split-Path $Output
    if ($outDirFinal) { New-Item -ItemType Directory -Force -Path $outDirFinal | Out-Null }

    Invoke-Tool $apksigner @("sign", "--ks", $Keystore, "--ks-key-alias", $KeyAlias, "--ks-pass", "pass:$KeystorePassword", "--key-pass", "pass:$KeyPassword", "--out", $Output, $alignedApk) -FailMessage "apksigner sign failed"
    Invoke-Tool $apksigner @("verify", $Output) -FailMessage "apksigner verify failed"

    $sizeMB = [math]::Round((Get-Item $Output).Length / 1MB, 2)
    Ok "APK generated and signed: $Output ($sizeMB MB)"
    return $Output
}
finally {
    # Clean temp build workspace on success; keep logs only on failure (when $Error occurred)
    if (Test-Path $workRoot) {
        Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
