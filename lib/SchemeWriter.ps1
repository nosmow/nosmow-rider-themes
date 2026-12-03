# Convierte los archivos mappings/*.map + una paleta en un esquema de color (.xml) de JetBrains.

$script:FontTypes   = @{ italic = 2; bold = 1; bolditalic = 3 }
$script:EffectTypes = @{ box = 0; underline = 1; wave = 2; strike = 3 }

function Get-RoleHex([hashtable]$Roles, [string]$Role, [string]$Key) {
    if (-not $Roles.ContainsKey($Role)) { throw "Rol '$Role' (en $Key) no existe en la paleta." }
    return $Roles[$Role].TrimStart('#')
}

function ConvertTo-AttributeXml([string]$Key, [string[]]$Tokens, [hashtable]$Roles) {
    $opts = [System.Collections.Generic.List[string]]::new()
    foreach ($t in $Tokens) {
        if ($script:FontTypes.ContainsKey($t)) {
            $opts.Add("<option name=`"FONT_TYPE`" value=`"$($script:FontTypes[$t])`" />")
        } elseif ($t -like 'bg:*') {
            $opts.Add("<option name=`"BACKGROUND`" value=`"$(Get-RoleHex $Roles $t.Substring(3) $Key)`" />")
        } elseif ($t -like 'stripe:*') {
            $opts.Add("<option name=`"ERROR_STRIPE_COLOR`" value=`"$(Get-RoleHex $Roles $t.Substring(7) $Key)`" />")
        } elseif ($t -like 'fx:*') {
            $parts = $t.Split(':')
            if (-not $script:EffectTypes.ContainsKey($parts[2])) { throw "Efecto '$($parts[2])' desconocido en $Key." }
            $opts.Add("<option name=`"EFFECT_COLOR`" value=`"$(Get-RoleHex $Roles $parts[1] $Key)`" />")
            $opts.Add("<option name=`"EFFECT_TYPE`" value=`"$($script:EffectTypes[$parts[2]])`" />")
        } else {
            $opts.Insert(0, "<option name=`"FOREGROUND`" value=`"$(Get-RoleHex $Roles $t $Key)`" />")
        }
    }
    return "    <option name=`"$Key`"><value>$($opts -join '')</value></option>"
}

function New-SchemeXml {
    param([pscustomobject]$Palette, [string[]]$MapFiles)

    $roles = @{}
    $Palette.editor.PSObject.Properties | ForEach-Object { $roles[$_.Name] = $_.Value }

    $colors = [System.Collections.Generic.List[string]]::new()
    $attrs  = [System.Collections.Generic.List[string]]::new()
    $seen   = @{}

    foreach ($file in $MapFiles) {
        foreach ($raw in Get-Content $file) {
            $line = $raw.Trim()
            if (-not $line -or $line.StartsWith('//')) { continue }
            $tokens = $line -split '\s+'
            $key = $tokens[0]
            if ($seen.ContainsKey($key)) { throw "Clave duplicada '$key' en $file." }
            $seen[$key] = $true

            if ($key.StartsWith('@')) {
                $name = $key.Substring(1)
                $colors.Add("    <option name=`"$name`" value=`"$(Get-RoleHex $roles $tokens[1] $key)`" />")
            } else {
                $attrs.Add((ConvertTo-AttributeXml $key $tokens[1..($tokens.Count - 1)] $roles))
            }
        }
    }

    $parent = if ($Palette.dark) { 'Darcula' } else { 'Default' }
    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.AppendLine("<scheme name=`"$($Palette.name)`" version=`"142`" parent_scheme=`"$parent`">")
    [void]$sb.AppendLine('  <!-- Generado por build.ps1. Edita palettes/ y mappings/, no este archivo. -->')
    [void]$sb.AppendLine('  <colors>')
    $colors | ForEach-Object { [void]$sb.AppendLine($_) }
    [void]$sb.AppendLine('  </colors>')
    [void]$sb.AppendLine('  <attributes>')
    $attrs | ForEach-Object { [void]$sb.AppendLine($_) }
    [void]$sb.AppendLine('  </attributes>')
    [void]$sb.AppendLine('</scheme>')
    return $sb.ToString()
}
