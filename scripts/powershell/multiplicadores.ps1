#Requires -Version 5.1
<#
.SYNOPSIS
    Pregunta y guarda los multiplicadores COCOMO II de la funcionalidad actual.
#>
[CmdletBinding()]
param([string]$Funcionalidad = $env:SPECIFY_FEATURE)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib-metricas.ps1')
$repoRoot = Get-RepoRoot
$dataDir = Get-DataDir $repoRoot
$csvPath = Join-Path $dataDir 'factores-cocomo.csv'
$modelPath = Join-Path $script:ExtensionRoot 'datos/cocomo-ii-2000.json'
if (-not (Test-Path -LiteralPath $csvPath)) { Write-Warning 'Metricas no inicializadas; no se configuran multiplicadores.'; return }
if ([string]::IsNullOrWhiteSpace($Funcionalidad)) { $Funcionalidad = Get-CurrentFeature $repoRoot }
if ([string]::IsNullOrWhiteSpace($Funcionalidad) -or $Funcionalidad -eq '000-proyecto') { Write-Warning 'No se pudo determinar la funcionalidad activa.'; return }

$rows = @(Import-CsvSafe $csvPath)
if ($rows.Count -eq 0) { throw "El archivo $csvPath no contiene filas." }
$columns = @($rows[0].PSObject.Properties.Name)
$standard = Get-Content -LiteralPath $modelPath -Raw -Encoding UTF8 | ConvertFrom-Json
$tables = @($standard.multiplicadores, $standard.multiplicadores_sdd)
$factors = @()
foreach ($table in $tables) { foreach ($property in $table.PSObject.Properties) { if ($property.Name -ne '_nota') { $factors += $property.Name } } }
$missingColumns = @($factors | Where-Object { $columns -notcontains $_ })
if ($missingColumns.Count -gt 0) { throw "Faltan columnas en $csvPath`: $($missingColumns -join ', ')." }
$row = $rows | Where-Object { $_.funcionalidad -eq $Funcionalidad } | Select-Object -First 1
if (-not $row) { throw "No existe una fila para $Funcionalidad. Ejecute primero after_specify." }

$levels = @($standard.niveles)
foreach ($factor in $factors) {
    $table = if ($standard.multiplicadores.PSObject.Properties[$factor]) { $standard.multiplicadores } else { $standard.multiplicadores_sdd }
    $values = @($table.$factor)
    $choices = @(); for ($i = 0; $i -lt $levels.Count; $i++) { if ($null -ne $values[$i]) { $choices += ('{0}={1:0.00}' -f $levels[$i], [double]$values[$i]) } }
    $accepted = @($choices | ForEach-Object { ($_ -split '=')[0] })
    while ($true) {
        $answer = (Read-Host "$factor - valores permitidos: $($choices -join ', ') (Enter conserva en blanco)").Trim().ToUpperInvariant()
        if (-not $answer) { break }
        if ($accepted -contains $answer) { $row.$factor = $answer; break }
        Write-Warning "Valor no valido. Ingrese uno de: $($accepted -join ', ')"
    }
}
if ($columns -contains 'fecha_calificacion') { $row.fecha_calificacion = (Get-Date).ToString('dd-MM-yyyy', [Globalization.CultureInfo]::InvariantCulture) }
Write-CsvFile $csvPath $rows $columns
Write-Host "Multiplicadores guardados para $Funcionalidad."


