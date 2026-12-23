#Requires -Version 5.1
<#
.SYNOPSIS
    Regenerates the x64 MSBuild project files from their Win32 counterparts for
    quick-cocos2dx-community-3.3-x64.

.DESCRIPTION
    Paths are resolved relative to this script (<engine>\tools\..), so the engine
    folder can be moved anywhere without editing hardcoded paths. Bundled x64
    dependencies under external\x64-deps are used automatically.
#>
$ErrorActionPreference = 'Stop'

$engine = Split-Path -Parent $PSScriptRoot
$playerSource = Join-Path $engine 'quick\player\proj.win32'
$playerX64 = Join-Path $engine 'quick\player\proj.x64'
$luaSource = Join-Path $engine 'cocos\scripting\lua-bindings\proj.win32'
$luaX64 = Join-Path $engine 'cocos\scripting\lua-bindings\proj.x64'
$boxSource = Join-Path $engine 'external\Box2D\proj.win32'
$boxX64 = Join-Path $engine 'external\Box2D\proj.x64'
$spineSource = Join-Path $engine 'cocos\editor-support\spine\proj.win32'
$spineX64 = Join-Path $engine 'cocos\editor-support\spine\proj.x64'

foreach ($dir in @($playerX64, $luaX64, $boxX64, $spineX64)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

$sourceExtensions = @('.cpp', '.c', '.h', '.hpp', '.rc', '.ico', '.manifest')
Get-ChildItem -LiteralPath $playerSource -File |
    Where-Object { $sourceExtensions -contains $_.Extension.ToLowerInvariant() } |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $playerX64 $_.Name) -Force }

# Restore AMD64 manifest metadata in PlayerWin.cpp copied from proj.win32
$playerWinCpp = Join-Path $playerX64 'PlayerWin.cpp'
(Get-Content -Raw -LiteralPath $playerWinCpp).Replace("processorArchitecture='x86'", "processorArchitecture='amd64'") |
    Set-Content -LiteralPath $playerWinCpp -Encoding utf8

function Convert-X64Project([string]$source, [string]$destination) {
    $text = Get-Content -Raw -LiteralPath $source
    $text = $text.Replace('proj.win32', 'proj.x64')
    $text = $text.Replace('.win32', '.x64')
    $text = $text.Replace('|Win32', '|x64')
    $text = $text.Replace("'Win32'", "'x64'")
    $text = $text.Replace('<Platform>Win32</Platform>', '<Platform>x64</Platform>')
    $text = $text.Replace('<TargetEnvironment>Win32</TargetEnvironment>', '<TargetEnvironment>x64</TargetEnvironment>')
    $text = $text.Replace('<TargetMachine>MachineX86</TargetMachine>', '<TargetMachine>MachineX64</TargetMachine>')
    $text = $text.Replace('libcurl_imp.lib', 'libcurl.lib')
    $text = $text.Replace('libmpg123.lib', 'mpg123.lib')
    $text = $text.Replace('libogg.lib', 'ogg.lib')
    $text = $text.Replace('libvorbisfile.lib', 'vorbisfile.lib')
    $text = $text.Replace('libvorbis.lib', 'vorbis.lib')
    $text = $text.Replace('libzlib.lib', 'z.lib')
    $text = $text.Replace('libpng.lib', 'libpng16.lib')
    $text = $text.Replace('libjpeg.lib', 'jpeg.lib')
    $text = $text.Replace('libtiff.lib', 'tiff.lib')
    $text = $text.Replace('libiconv.lib', 'iconv.lib')
    $text = $text.Replace('glfw3.lib', 'glfw3dll.lib')
    $text = $text.Replace('freetype250.lib', 'freetype.lib')
    $text = $text.Replace('libchipmunk.lib', 'chipmunk.lib')
    $text = $text.Replace('libcurl.lib;libwebsockets.lib', 'libcurl.lib;websockets.lib')
    $text = [regex]::Replace($text, '(?m)^xcopy [^\r\n]*external\\.*?(?=</Command>|\r?$)', 'rem x64 build deploys vcpkg x64 runtime libraries via PostBuildEvent')
    # Default x64 builds to v143; ProjectReference chain already handles static libs
    $text = $text.Replace('<PlatformToolset Condition="''$(VisualStudioVersion)'' == ''10.0''">v100</PlatformToolset>', '<PlatformToolset Condition="''$(PlatformToolset)'' == '''' or ''$(PlatformToolset)'' == ''v100''">v143</PlatformToolset>')
    $text = [regex]::Replace($text, '(?m)\s*<PlatformToolset Condition="''\$\(VisualStudioVersion\)'' == ''1[12]\.0''[^<]*</PlatformToolset>', '')
    Set-Content -LiteralPath $destination -Value $text -Encoding utf8
}

Convert-X64Project (Join-Path $playerSource 'player.vcxproj') (Join-Path $playerX64 'player.vcxproj')
Convert-X64Project (Join-Path $luaSource 'libluacocos2d.vcxproj') (Join-Path $luaX64 'libluacocos2d.vcxproj')
Convert-X64Project (Join-Path $boxSource 'libbox2d.vcxproj') (Join-Path $boxX64 'libbox2d.vcxproj')
Convert-X64Project (Join-Path $spineSource 'libSpine.vcxproj') (Join-Path $spineX64 'libSpine.vcxproj')
Convert-X64Project (Join-Path $engine 'cocos\2d\libcocos2d.vcxproj') (Join-Path $engine 'cocos\2d\libcocos2d.x64.vcxproj')

foreach ($pair in @(
    @((Join-Path $playerSource 'player.vcxproj.filters'), (Join-Path $playerX64 'player.vcxproj.filters')),
    @((Join-Path $luaSource 'libluacocos2d.vcxproj.filters'), (Join-Path $luaX64 'libluacocos2d.vcxproj.filters')),
    @((Join-Path $boxSource 'libbox2d.vcxproj.filters'), (Join-Path $boxX64 'libbox2d.vcxproj.filters')),
    @((Join-Path $spineSource 'libSpine.vcxproj.filters'), (Join-Path $spineX64 'libSpine.vcxproj.filters'))
)) {
    if (Test-Path -LiteralPath $pair[0]) {
        $text = (Get-Content -Raw -LiteralPath $pair[0]).Replace('proj.win32', 'proj.x64').Replace('.win32', '.x64')
        Set-Content -LiteralPath $pair[1] -Value $text -Encoding utf8
    }
}

# Wire libluacocos2d -> libcocos2d.x64 and libcocos2d.x64 -> libbox2d.x64 / libSpine.x64
foreach ($patch in @(
    @{ Path = (Join-Path $luaX64 'libluacocos2d.vcxproj'); Old = '..\..\..\2d\libcocos2d.vcxproj'; New = '..\..\..\2d\libcocos2d.x64.vcxproj' },
    @{ Path = (Join-Path $engine 'cocos\2d\libcocos2d.x64.vcxproj'); Old = 'proj.x64\proj.x64'; New = 'proj.x64' },
    @{ Path = (Join-Path $engine 'cocos\2d\libcocos2d.x64.vcxproj'); Old = 'cocos2dx.props'; New = 'cocos2dx.x64.props' },
    @{ Path = (Join-Path $engine 'cocos\2d\libcocos2d.x64.vcxproj'); Old = 'cocos2d_headers.props'; New = 'cocos2d_headers.x64.props' },
    @{ Path = (Join-Path $playerX64 'player.vcxproj'); Old = '..\..\..\cocos\2d\cocos2dx.props'; New = '..\..\..\cocos\2d\cocos2dx.x64.props' },
    @{ Path = (Join-Path $playerX64 'player.vcxproj'); Old = '..\..\..\cocos\2d\cocos2d_headers.props'; New = '..\..\..\cocos\2d\cocos2d_headers.x64.props' }
)) {
    $t = Get-Content -Raw -LiteralPath $patch.Path
    Set-Content -LiteralPath $patch.Path -Value $t.Replace($patch.Old, $patch.New) -Encoding utf8
}

Write-Output "Generated x64 projects under $engine"
Write-Output "Note: player.vcxproj also imports the shared post-build DLL deploy step (see cocos\2d\cocos2dx.x64.props and build-x64.bat)."
