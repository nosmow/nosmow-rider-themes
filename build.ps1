# Genera todos los temas desde palettes/*.json y mappings/*.map y los empaqueta en dist/nosmow-rider-themes-<versión>.jar
# Versión, nombre y vendor: metadata/plugin-info.json

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
. (Join-Path $PSScriptRoot 'lib\SchemeWriter.ps1')
. (Join-Path $PSScriptRoot 'lib\ThemeWriter.ps1')
. (Join-Path $PSScriptRoot 'lib\JavaBuild.ps1')

$out  = Join-Path $PSScriptRoot 'out'
$dist = Join-Path $PSScriptRoot 'dist'
$info = Get-Content (Join-Path $PSScriptRoot 'metadata\plugin-info.json') -Raw | ConvertFrom-Json
$jar  = Join-Path $dist "nosmow-rider-themes-$($info.version).jar"
$template = Join-Path $PSScriptRoot 'templates\ui.theme.json'
$maps = Get-ChildItem (Join-Path $PSScriptRoot 'mappings') -Filter *.map | Sort-Object Name |
    Select-Object -ExpandProperty FullName

if (Test-Path $out) { Remove-Item $out -Recurse -Force }
foreach ($d in 'META-INF', 'themes', 'colorSchemes') { New-Item -ItemType Directory -Force (Join-Path $out $d) | Out-Null }

$palettes = Get-ChildItem (Join-Path $PSScriptRoot 'palettes') -Filter *.json | Sort-Object Name |
    ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json }

$utf8 = [System.Text.UTF8Encoding]::new($false)
foreach ($p in $palettes) {
    $schemeXml = New-SchemeXml -Palette $p -MapFiles $maps
    [xml]$schemeXml | Out-Null   # valida XML
    [IO.File]::WriteAllText((Join-Path $out "colorSchemes\$($p.id).xml"), $schemeXml, $utf8)

    $themeJson = New-ThemeJson -Palette $p -TemplatePath $template
    [IO.File]::WriteAllText((Join-Path $out "themes\$($p.id).theme.json"), $themeJson, $utf8)
    Write-Output ("  {0,-15} {1}" -f $p.name, $(if ($p.dark) { 'oscuro' } else { 'claro' }))
}

Invoke-JavaBuild -SourceDir (Join-Path $PSScriptRoot 'java') -OutDir $out
Copy-Item (Join-Path $PSScriptRoot 'resources\*') $out -Recurse -Force   # iconos
Copy-Item (Join-Path $PSScriptRoot 'LICENSE') (Join-Path $out 'META-INF\LICENSE')

$pluginXml = New-PluginXml -Palettes $palettes -MetadataDir (Join-Path $PSScriptRoot 'metadata')
[xml]$pluginXml | Out-Null
[IO.File]::WriteAllText((Join-Path $out 'META-INF\plugin.xml'), $pluginXml, $utf8)

New-Item -ItemType Directory -Force $dist | Out-Null
Get-ChildItem $dist -Filter *.jar | Remove-Item -Force
[IO.Compression.ZipFile]::CreateFromDirectory($out, $jar)
Write-Output "Plugin generado: $jar"
