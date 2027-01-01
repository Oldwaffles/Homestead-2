# Builds build\@Homestead and signs it. Close any game or server using that folder first.
# -Models -Only hs_axe,hs_can repaints just those detailed models and keeps the rest.
# -Models also remakes the textures, models, icons and sound (needs Blender); without it only the scripts and config are repacked.
param([switch]$Models, [string]$Only = '', [string]$Steam = 'E:\Program Files (x86)\Steam\steamapps\common', [string]$Blender = 'E:\Program Files\Blender Foundation\Blender 5.3')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot; $src = "$root\addons\main"; $data = "$src\data"; $w = "$root\build\work"; $mod = "$root\build\@Homestead"
$tools = "$Steam\Arma 3 Tools"; $py = "$Blender\5.3\python\bin\python.exe"
$stage = Join-Path $env:TEMP 'hs_stage' # a short path: the game's tools fail on long ones. Kept between builds, because it holds the unpacked base-game surfaces.
$clock = [Diagnostics.Stopwatch]::StartNew()
New-Item -ItemType Directory -Force "$w\png", "$w\icons", $data, "$mod\addons", "$mod\keys", "$root\keys", "$stage\hs\main" | Out-Null
function Start-Tool($exe, $arguments, $log, $dir = $w) { $p = Start-Process $exe $arguments -PassThru -WindowStyle Hidden -WorkingDirectory $dir -RedirectStandardOutput "$log.log" -RedirectStandardError "$log.err"; $null = $p.Handle; $p | Add-Member Log $log; $p }
function Wait-Tools($jobs) { foreach ($p in $jobs) { if (-not $p.WaitForExit(180000)) { Stop-Process -Id $p.Id; throw "too slow: $($p.Log)" }; if ($p.ExitCode) { Get-Content "$($p.Log).err", "$($p.Log).log" | Select-Object -Last 8; throw "failed: $($p.Log)" } } }

if ($Models) {
    if ($Only) { New-Item -ItemType Directory -Force "$w\keep" | Out-Null; Copy-Item "$data\*.p3d" "$w\keep" -Force }
    Copy-Item "$root\model\painted\*.png" "$w\png" -Force # made by model\paint.ps1
    Wait-Tools @((Start-Tool $py "`"$root\model\models.py`" `"$data`"" "$w\models"), (Start-Tool $py "`"$root\model\sounds.py`" `"$data`"" "$w\sounds"), (Start-Tool $py "`"$root\model\anims.py`" `"$data`" `"$Steam\Arma 3`"" "$w\anims"))
    # the detailed models paint themselves, in groups side by side
    $n = 0; $jobs = @(Start-Tool "$Blender\blender.exe" "--background --factory-startup --python-exit-code 1 --python `"$root\model\icons.py`" -- `"$w\png`" `"$w\icons`"" "$w\iconlog")
    $jobs += foreach ($g in $(if ($Only) { $Only } else { 'hs_workbench', 'hs_crate,hs_can,hs_nails,hs_parts', 'hs_axe,hs_hammer,hs_codelock,hs_lock_shut,hs_lock_open,hs_log,hs_planks,hs_kit,hs_scrap' })) { $n++; Start-Tool "$Blender\blender.exe" "--background --factory-startup --python-exit-code 1 --python `"$root\model\heroes.py`" -- `"$data`" `"$w\png`" `"$w\icons`" $g" "$w\heroes$n" }
    foreach ($p in $jobs) { $p.PriorityClass = 'BelowNormal' }
    Wait-Tools $jobs
    . "$root\tools\lighter.ps1"; New-Item -ItemType Directory -Force "$w\light" | Out-Null; foreach ($f in Get-ChildItem "$w\icons\*_ca.png") { [Lighter]::Save($f.FullName, "$w\light\$($f.Name)") | Out-Null }
    Wait-Tools @(foreach ($f in Get-ChildItem "$w\png\*.png", "$w\light\*.png") { Start-Tool "$tools\ImageToPAA\ImageToPAA.exe" "`"$($f.FullName)`" `"$data\$($f.BaseName).paa`"" "$w\paa_$($f.BaseName)" })
    foreach ($m in @('wood', 40, 0.35), @('bark', 15, 0.05), @('felt', 20, 0.08), @('iron', 60, 0.7)) {
        $s = $m[2]
        $stageText = { param($n, $tex) "class Stage$n { texture = `"$tex`"; uvSource = `"tex`"; class uvTransform { aside[] = {1,0,0}; up[] = {0,1,0}; dir[] = {0,0,0}; pos[] = {0,0,0}; }; };`r`n" }
        $t = "ambient[] = {1,1,1,1};`r`ndiffuse[] = {1,1,1,1};`r`nforcedDiffuse[] = {0,0,0,0};`r`nemmisive[] = {0,0,0,1};`r`nspecular[] = {$s,$s,$s,1};`r`nspecularPower = $($m[1]);`r`nPixelShaderID = `"Super`";`r`nVertexShaderID = `"Super`";`r`n"
        $t += (& $stageText 1 "hs\main\data\$($m[0])_nohq.paa") + (& $stageText 2 '#(argb,8,8,3)color(0.5,0.5,0.5,0.5,DT)') + (& $stageText 3 '#(argb,8,8,3)color(0,0,0,0,MC)') + (& $stageText 4 '#(argb,8,8,3)color(1,1,1,1,AS)') + (& $stageText 5 $(if (Test-Path "$root\model\painted\$($m[0])_smdi.png") { "hs\main\data\$($m[0])_smdi.paa" } else { "#(argb,8,8,3)color(1,$s,0.5,1,SMDI)" }))
        $t += "class Stage6 { texture = `"#(ai,32,128,1)fresnel(1.2,0.3)`"; uvSource = `"none`"; };`r`nclass Stage7 { texture = `"a3\data_f\env_land_co.paa`"; uvSource = `"none`"; };`r`n"
        [IO.File]::WriteAllText("$data\$($m[0]).rvmat", $t)
    }
    if ($Only) { Get-ChildItem "$w\keep\*.p3d" | Where-Object { $_.BaseName -notin ($Only -split ',') } | Copy-Item -Destination $data -Force }
    # the converter wants to see the base-game surfaces the models mention
    if (-not (Test-Path "$stage\a3\data_f\penetration")) {
        & "$tools\BankRev\BankRev.exe" -f $stage "$Steam\Arma 3\Addons\data_f.pbo" | Out-Null
        if (-not (Test-Path "$stage\a3\data_f\penetration")) { $found = Get-ChildItem $stage -Recurse -Directory -Filter penetration | Select-Object -First 1; if (-not $found) { throw 'no base-game surfaces' }; New-Item -ItemType Directory -Force "$stage\a3" | Out-Null; Move-Item (Split-Path $found.FullName) "$stage\a3\data_f" }
    }
    $in = "$stage\hs\main\data"; $out = "$stage\out"
    foreach ($d in $in, $out) { if (Test-Path $d) { Remove-Item $d -Recurse }; New-Item -ItemType Directory -Force $d | Out-Null }
    Copy-Item "$data\*" $in
    $p = Start-Tool "$tools\Binarize\binarize_x64.exe" '-norecurse -always -silent -maxProcesses=0 hs\main\data out *.p3d' "$w\binarize" $stage
    Wait-Tools @($p)
    New-Item -ItemType Directory -Force "$w\p3d" | Out-Null; Remove-Item "$w\p3d\*"
    Get-ChildItem $out -Recurse -Filter *.p3d | Copy-Item -Destination "$w\p3d"
    $want = (Get-ChildItem "$data\*.p3d").Count; $got = (Get-ChildItem "$w\p3d\*.p3d").Count
    if ($want -ne $got) { throw "converted $got of $want models" }
    "models ready at $([int]$clock.Elapsed.TotalSeconds) s ($got converted)"
}

$pack = "$stage\pack\hs_main"
if (Test-Path "$stage\pack") { Remove-Item "$stage\pack" -Recurse }
New-Item -ItemType Directory -Force $pack | Out-Null
Copy-Item "$src\*" $pack -Recurse
Remove-Item "$pack\data\*.p3d", "$pack\data\model.cfg"
Copy-Item "$w\p3d\*.p3d" "$pack\data"
foreach ($n in 'axe', 'hammer') { Move-Item "$pack\data\hs_${n}_ca.paa" "$pack\data\hs_${n}_x_ca.paa" } # for a weapon the game swaps the last part of the name for x in the inventory
& "$tools\CfgConvert\CfgConvert.exe" -bin -dst "$pack\config.bin" "$pack\config.cpp"
if ($LASTEXITCODE -or -not (Test-Path "$pack\config.bin")) { throw 'config.cpp has an error' }
& "$tools\CfgConvert\CfgConvert.exe" -txt -dst "$w\config.txt" "$pack\config.bin"
$bad = Select-String -Path "$w\config.txt" -Pattern '##|\\ hs_|HS_ '; if ($bad) { $bad | Select-Object -First 5 | ForEach-Object Line; throw 'a name in config.cpp came out broken' }
Remove-Item "$pack\config.cpp", "$pack\ui.hpp"
& "$tools\FileBank\FileBank.exe" -property prefix=hs\main -dst "$stage\pack" $pack | Out-Null
if (-not (Test-Path "$stage\pack\hs_main.pbo")) { throw 'packing failed' }
# The private key stays in keys\ and is never shipped or shared.
$key = "$root\keys\Homestead"
if (-not (Test-Path "$key.biprivatekey")) { Push-Location "$root\keys"; try { & "$tools\DSSignFile\DSCreateKey.exe" Homestead | Out-Null } finally { Pop-Location } }
Copy-Item "$key.biprivatekey" "$stage\pack"
& "$tools\DSSignFile\DSSignFile.exe" "$stage\pack\Homestead.biprivatekey" "$stage\pack\hs_main.pbo" | Out-Null
Remove-Item "$stage\pack\Homestead.biprivatekey"
if (-not (Test-Path "$stage\pack\hs_main.pbo.Homestead.bisign")) { throw 'signing failed' }
Copy-Item "$stage\pack\hs_main.pbo", "$stage\pack\hs_main.pbo.Homestead.bisign" "$mod\addons" -Force
Copy-Item "$key.bikey" "$mod\keys" -Force
Copy-Item "$root\mod.cpp" $mod -Force
"Built and signed at $([int]$clock.Elapsed.TotalSeconds) s: $mod ($([math]::Round((Get-Item "$mod\addons\hs_main.pbo").Length / 1MB, 1)) MB)"
