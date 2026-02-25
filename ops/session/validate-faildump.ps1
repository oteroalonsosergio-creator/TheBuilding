$PatternsFile = $args[0]
$PacksPath = $args[1]
$LogPath = $args[2]
if (-not (Test-Path $PatternsFile)) { Write-Host "ERROR: PatternsFile no encontrado: $PatternsFile"; exit 1 }
if (-not (Test-Path $PacksPath))     { Write-Host "ERROR: PacksPath no encontrado: $PacksPath"; exit 1 }
if (-not (Test-Path $LogPath))       { New-Item -ItemType Directory -Path $LogPath | Out-Null }
$patterns = Get-Content $PatternsFile | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") }
$logFile = Join-Path $LogPath ("faildump_validation{0}.log" -f (Get-Date -Format "yyyy-MM-dd_HH-mm-ss"))
$summary = @()
$globalMatch = $false
Get-ChildItem -Path $PacksPath -Directory | ForEach-Object {
    $packName = $_.Name
    $packPath = $_.FullName
    $packMatches = @()
    Get-ChildItem -Path $packPath -Recurse -File | ForEach-Object {
        $text = ""
        try { $text = Get-Content -Path $_.FullName -Raw -ErrorAction Stop } catch { return }
        for ($i=0; $i -lt $patterns.Count; $i++) {
            $p = $patterns[$i]
            try { if ($text -match $p) { $packMatches += [PSCustomObject]@{ File = $_.FullName; PatternIndex = $i+1; Pattern = $p } } } catch {}
        }
    }
    if ($packMatches.Count -gt 0) {
        $globalMatch = $true
        $summary += "MATCH: Pack=$packName Matches=$($packMatches.Count)"
        Add-Content -Path $logFile -Value ("--- Pack: {0} ---" -f $packName)
        $packMatches | ForEach-Object { Add-Content -Path $logFile -Value ("File: {0} | PatternIndex: {1} | Pattern: {2}" -f $_.File, $_.PatternIndex, $_.Pattern) }
    } else { $summary += "NO_MATCH: Pack=$packName" }
}
$final = if ($globalMatch) { "FAIL" } else { "PASS" }
Add-Content -Path $logFile -Value ("Result: {0}" -f $final)
$summary | ForEach-Object { Add-Content -Path $logFile -Value $_ }
Write-Host "VALIDATION_RESULT: $final"
Write-Host "LOG_FILE: $logFile"
Write-Host "SUMMARY:"
$summary | ForEach-Object { Write-Host $_ }
