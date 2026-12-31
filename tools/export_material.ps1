# Exports a Material Maker project (.ptex) to texture files.
# Version 1.8 has a known bug (github.com/RodZill4/material-maker/issues/1506): by command it starts exporting before its graphics are ready, and crashes.
# wait_for_graphics.tscn, switched on through override.cfg next to the program, makes it wait. The program itself is unchanged.
param([Parameter(Mandatory)][string]$Material, [Parameter(Mandatory)][string]$Out, [string]$Target = 'Blender', [int]$Size = 2048, [string]$Driver = 'vulkan')
$app = Join-Path $PSScriptRoot 'material-maker\app\material_maker_1_8_windows'
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$file = (Resolve-Path $Material).Path
$log = Join-Path $Out 'export_log.txt'
$line = "--rendering-driver $Driver --export-material --target `"$Target`" --size $Size -o `"$($Out.Replace('\', '/'))`" `"$($file.Replace('\', '/'))`""
$wait = (Join-Path $PSScriptRoot 'wait_for_graphics.tscn').Replace('\', '/')
[IO.File]::WriteAllText("$app\override.cfg", "[application]`n`nrun/main_scene=`"$wait`"`n")
$p = Start-Process "$app\material_maker.exe" $line -PassThru -WorkingDirectory $app -RedirectStandardOutput $log -RedirectStandardError (Join-Path $Out 'export_errors.txt')
$null = $p.Handle
if (-not $p.WaitForExit(60000)) { Stop-Process -Id $p.Id; "FAILED: no result after 60 s"; exit 1 }
if ($p.ExitCode -ne 0 -or -not (Select-String -Path $log -Pattern 'succesfully exported' -Quiet)) { "FAILED: exit code $($p.ExitCode), see $log"; exit 1 }
'exported'
Get-ChildItem $Out -File | Where-Object { $_.Name -notlike 'export_*' } | ForEach-Object { "$($_.Name)  $([math]::Round($_.Length / 1KB)) KB" }
