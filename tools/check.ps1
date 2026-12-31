# Checks every script and config of Homestead with HEMTT, in a scratch copy: nothing in the project or the build is changed.
#   powershell -ExecutionPolicy Bypass -File tools/check.ps1 [-All]
# Exit code 1: there is a real error. -All also shows tips about speed and style, and findings known to be harmless.
param([switch]$All)
$root = Split-Path $PSScriptRoot; $w = "$root\build\work\hemtt"
New-Item -ItemType Directory -Force "$w\.hemtt", "$w\addons" | Out-Null
if (Test-Path "$w\addons\main") { Remove-Item "$w\addons\main" -Recurse -Force }
Copy-Item "$root\addons\main" "$w\addons\main" -Recurse
if (Test-Path "$w\addons\main\data\hs_axe_ca.paa") { Copy-Item "$w\addons\main\data\hs_axe_ca.paa" "$w\addons\main\data\hs_axe_x_ca.paa" } # build.ps1 renames it
[IO.File]::WriteAllText("$w\.hemtt\project.toml", "name = `"Homestead`"`nauthor = `"Matt`"`nprefix = `"hs`"`nmainprefix = `"hs`"`n[version]`nmajor = 0`nminor = 1`npatch = 0`nbuild = 0`ngit_hash = 0`n")
[IO.File]::WriteAllText("$w\addons\main\`$PBOPREFIX`$", 'hs\main')
Push-Location $w
try { $out = cmd /c "`"$PSScriptRoot\hemtt\hemtt.exe`" check -p 2>&1"; $code = $LASTEXITCODE } finally { Pop-Location }
$text = ($out | ForEach-Object { "$_" -replace '\x1b\[[0-9;]*m', '' }) -join "`n"
$parts = [regex]::Split($text, '(?m)^(?=(?:error|warning|help)\[)')
$shown = @($parts | Select-Object -Skip 1 | Where-Object { $All -or $_ -match '^error' -or ($_ -match '^warning' -and $_ -notmatch '^warning\[(L-C21|INVALID-PBOPREFIX)\]|is missing \d+ (texture|material)s?:\s+\\a3\\') }) # L-C21: every piece shares one list of paintable parts, on purpose. Files under \a3\ are the game's own, which HEMTT can't see
$shown | ForEach-Object { $_.Trim(); '' }
$errors = @($parts | Where-Object { $_ -match '^error' }).Count
"HEMTT: $errors errors, $(@($parts | Where-Object { $_ -match '^warning' }).Count) warnings, $(@($parts | Where-Object { $_ -match '^help' }).Count) tips; $($shown.Count) shown"
if ($code -and -not $errors) { $text }
exit [int][bool]($errors -or $code)
