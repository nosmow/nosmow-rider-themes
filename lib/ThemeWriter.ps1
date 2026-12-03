# Genera el .theme.json de cada paleta y el plugin.xml con todos los temas.

function New-ThemeJson {
    param([pscustomobject]$Palette, [string]$TemplatePath)

    $template = Get-Content $TemplatePath -Raw | ConvertFrom-Json -AsHashtable
    $theme = [ordered]@{
        name         = $Palette.name
        dark         = [bool]$Palette.dark
        author       = 'nosmow'
        parentTheme  = if ($Palette.dark) { 'ExperimentalDark' } else { 'ExperimentalLight' }
        editorScheme = "/colorSchemes/$($Palette.id).xml"
        colors       = $Palette.ui
        ui           = $template.ui
    }
    Assert-UiColorsDefined $theme.ui $Palette
    return ($theme | ConvertTo-Json -Depth 10)
}

# Cada valor del template que no sea un #hex debe existir en palette.ui
function Assert-UiColorsDefined($Node, [pscustomobject]$Palette) {
    foreach ($entry in $Node.GetEnumerator()) {
        if ($entry.Value -is [System.Collections.IDictionary]) {
            Assert-UiColorsDefined $entry.Value $Palette
        } elseif ($entry.Value -is [string] -and -not $entry.Value.StartsWith('#')) {
            if (-not $Palette.ui.PSObject.Properties[$entry.Value]) {
                throw "Color '$($entry.Value)' ($($entry.Key)) no está en ui de $($Palette.name)."
            }
        }
    }
}

function New-PluginXml {
    param([pscustomobject[]]$Palettes, [string]$MetadataDir)

    $info = Get-Content (Join-Path $MetadataDir 'plugin-info.json') -Raw | ConvertFrom-Json
    $description = Get-Content (Join-Path $MetadataDir 'description.html') -Raw
    $changeNotes = Get-Content (Join-Path $MetadataDir 'change-notes.html') -Raw

    $providers = $Palettes | ForEach-Object {
        "    <themeProvider id=`"$($info.id).$($_.id)`" path=`"/themes/$($_.id).theme.json`"/>"
    }
    $vendorAttrs = ''
    if ($info.vendorUrl)   { $vendorAttrs += " url=`"$($info.vendorUrl)`"" }
    if ($info.vendorEmail) { $vendorAttrs += " email=`"$($info.vendorEmail)`"" }

    return @"
<idea-plugin>
  <id>$($info.id)</id>
  <name>$($info.name)</name>
  <version>$($info.version)</version>
  <vendor$vendorAttrs>$($info.vendor)</vendor>
  <description><![CDATA[
$description
  ]]></description>
  <change-notes><![CDATA[
$changeNotes
  ]]></change-notes>
  <idea-version since-build="$($info.sinceBuild)"/>
  <depends>com.intellij.modules.platform</depends>
  <extensions defaultExtensionNs="com.intellij">
$($providers -join "`n")
  </extensions>
  <applicationListeners>
    <listener class="com.nosmow.theme.NosmowLafListener" topic="com.intellij.ide.ui.LafManagerListener"/>
    <listener class="com.nosmow.theme.NosmowAppListener" topic="com.intellij.ide.AppLifecycleListener"/>
  </applicationListeners>
</idea-plugin>
"@
}
