# Compila el código Java del plugin (transparencia por tema) con el javac del JBR de Rider.

function Find-RiderHome {
    $running = Get-Process -Name rider64 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($running) { return Split-Path (Split-Path $running.Path) }
    $exe = Get-ChildItem 'C:\Program Files\JetBrains\*\bin\rider64.exe' -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $exe) { throw 'No se encontró la instalación de Rider.' }
    return Split-Path (Split-Path $exe.FullName)
}

function Invoke-JavaBuild {
    param([string]$SourceDir, [string]$OutDir)

    $rider = Find-RiderHome
    $javac = Join-Path $rider 'jbr\bin\javac.exe'
    if (-not (Test-Path $javac)) { throw "No hay javac en $javac" }

    $cp = Join-Path $rider 'lib\*'
    $sources = Get-ChildItem $SourceDir -Recurse -Filter *.java | Select-Object -ExpandProperty FullName

    & $javac --release 25 -nowarn -encoding UTF-8 -cp $cp -d $OutDir @sources
    if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación Java.' }
}
