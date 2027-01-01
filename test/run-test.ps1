# Private tests on this PC. 'world' is a server alone; 'player' is a server plus the real game in a window with its own test profile.
# The game runs silently on a hidden desktop, so nothing pops up and it can't take the focus; -Show puts it on the normal screen.
# 'antistasi' takes several minutes: one server goes through four maps in a row (run it alone, with a longer -TimeoutSeconds).
# 'campaign' plays a new Antistasi campaign on Green Sea like a person would (4 to 6 minutes: use -TimeoutSeconds 480).
# 'big' loads a base of 600 pieces and measures speed.
# The main test map is Green Sea; -Map Altis (or Stratis, Tanoa) picks another.
# -Script (with 'player' or 'single') runs another script of this folder: 'swings' films the axe, 'hammer' the hammer, 'menu' photographs the menu beside the chosen drawing, 'friends' runs what went wrong in the first session with friends: lost entries, the crate, late items, lights.
# They don't depend on each other and run side by side. Only processes started here are stopped.
param([ValidateSet('world', 'player', 'antistasi', 'ai', 'single', 'trees', 'campaign', 'big')][string[]]$Parts = @('world', 'player'), [int]$TimeoutSeconds = 200, [switch]$Show, [switch]$Quick, [string]$Script = '', [string]$Map = 'green_sea', [string[]]$Extra = @(), [string]$Steam = 'E:\Program Files (x86)\Steam\steamapps')
$ErrorActionPreference = 'Stop'
if (($Parts | Where-Object { $_ -in 'player', 'single', 'campaign', 'big' }) -and (Get-Process arma3, arma3_x64 -ErrorAction SilentlyContinue)) { throw 'Arma 3 is already running. Close it yourself first; this test never closes your game.' }
$tools = "$Steam\common\Arma 3 Tools"; $game = "$Steam\common\Arma 3"; $w = "$Steam\workshop\content\107410"
$run = Join-Path $env:TEMP $(if ('antistasi' -in $Parts) { 'hs_a3a' } else { 'hs_test' }) # short, or the logs can't be written
if (Test-Path $run) { Remove-Item $run -Recurse }
New-Item -ItemType Directory -Force $run | Out-Null
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class HiddenDesktop {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SI { public int cb; public string r; public string desk; public string title; public int x, y, w, h, cx, cy, fill, flags; public short show, r2; public IntPtr r3, i, o, e; }
    [StructLayout(LayoutKind.Sequential)] struct PI { public IntPtr p, t; public int pid, tid; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateDesktop(string n, IntPtr d, IntPtr m, int f, uint a, IntPtr s);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcess(string a, System.Text.StringBuilder c, IntPtr p, IntPtr t, bool i, uint f, IntPtr e, string d, ref SI s, out PI o);
    delegate bool EW(IntPtr h, IntPtr l); [StructLayout(LayoutKind.Sequential)] struct RC { public int l, t, r, b; }
    [DllImport("user32.dll")] static extern bool EnumDesktopWindows(IntPtr d, EW f, IntPtr l); [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out int p); [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out RC r);
    [DllImport("user32.dll")] static extern bool SetThreadDesktop(IntPtr d); [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f); [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    public static void Picture(int pid, string file) {
        var th = new System.Threading.Thread(() => { SetThreadDesktop(desk); IntPtr win = IntPtr.Zero; int best = 0; RC big = new RC();
            EnumDesktopWindows(desk, (h, l) => { int p; RC r; GetWindowThreadProcessId(h, out p); GetClientRect(h, out r); if (p == pid && IsWindowVisible(h) && r.r * r.b > best) { best = r.r * r.b; win = h; big = r; } return true; }, IntPtr.Zero);
            if (win == IntPtr.Zero) return;
            using (var b = new System.Drawing.Bitmap(big.r, big.b)) { using (var g = System.Drawing.Graphics.FromImage(b)) { IntPtr dc = g.GetHdc(); PrintWindow(win, dc, 3); g.ReleaseHdc(dc); } b.Save(file); } });
        th.Start(); th.Join(5000);
    }
    static IntPtr desk = IntPtr.Zero;
    public static int Start(string exe, string args, string dir) {
        if (desk == IntPtr.Zero) desk = CreateDesktop("HomesteadTest", IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
        if (desk == IntPtr.Zero) throw new System.ComponentModel.Win32Exception();
        SI s = new SI(); s.cb = Marshal.SizeOf(typeof(SI)); s.desk = "HomesteadTest"; PI o;
        if (!CreateProcess(null, new System.Text.StringBuilder("\"" + exe + "\" " + args), IntPtr.Zero, IntPtr.Zero, false, 0x4000, IntPtr.Zero, dir, ref s, out o)) throw new System.ComponentModel.Win32Exception();
        return o.pid;
    }
}
"@
$shot = @{}; $all = @(); $servers = @{}; $clock = [Diagnostics.Stopwatch]::StartNew()
try {
    foreach ($part in $Parts) {
        $r = "$run\$part"; $port = @{ world = 2902; player = 2912; antistasi = 2922; ai = 2932; trees = 2942; campaign = 2962; big = 2972; single = 0 }[$part]
        New-Item -ItemType Directory -Force "$r\@t\addons", "$r\s", "$r\p", "$r\hs_test" | Out-Null
        Copy-Item "$PSScriptRoot\*.sqf", "$PSScriptRoot\config.cpp", "$PSScriptRoot\HS_Test.Stratis" "$r\hs_test" -Recurse
        if ($Script -eq "menu") { # a square picture of it, as the menu is drawn on a square board
            Add-Type -AssemblyName System.Drawing; $i = [Drawing.Image]::FromFile("$(Split-Path $PSScriptRoot)\pictures\menu_v2_building.jpg"); $b = New-Object Drawing.Bitmap $i, 2048, 2048; $b.Save("$r\drawing_co.png"); $b.Dispose(); $i.Dispose()
            & "$tools\ImageToPAA\ImageToPAA.exe" "$r\drawing_co.png" "$r\hs_test\HS_Test.Stratis\drawing_co.paa" | Out-Null
        }
        Add-Content "$r\hs_test\config.cpp" "class HS_Part_$part {};$(if ($Quick) { ' class HS_Quick {};' })$(if ($Script) { ' HS_script = ' + [char]34 + $Script + [char]34 + ';' })" -Encoding ascii
        $map = if ($part -eq 'antistasi') { 'Stratis' } else { $Map } # 'antistasi' changes from Stratis to the Green Sea campaign by itself
        if ($map -ne 'Stratis') { Rename-Item "$r\hs_test\HS_Test.Stratis" "HS_Test.$map"; $q = "$r\hs_test\config.cpp"; [IO.File]::WriteAllText($q, [IO.File]::ReadAllText($q).Replace('HS_Test.Stratis', "HS_Test.$map")) }
        & "$tools\FileBank\FileBank.exe" -property prefix=hs_test -dst "$r\@t\addons" "$r\hs_test" | Out-Null
        $mods = "$w\450814997;$(($Extra | ForEach-Object { "$w\$_;" }) -join '')$(if ($part -in 'antistasi', 'campaign') { "$w\3020755032;" })$(if ($part -eq 'antistasi' -or $map -eq 'green_sea') { "$w\583496184;$w\583544987;$w\2645015212;" })$(Split-Path $PSScriptRoot)\build\@Homestead;$r\@t"
        Set-Content "$r\server.cfg" -Encoding ascii "hostname = `"HS local $part`"; password = `"local`"; passwordAdmin = `"local`"; serverCommandPassword = `"local`"; maxPlayers = 2; loopback = true; upnp = 0; persistent = 1; BattlEye = 0; verifySignatures = 0; skipLobby = 1; class Missions { class Test { template = `"$(if ($part -eq 'campaign') { 'Antistasi_green_sea.green_sea' } else { "HS_Test.$map" })`"; difficulty = `"Regular`"; }; };"
        if ($part -eq 'single') { # the ordinary game, single player, no server
            $a = "-window -x=1280 -y=720 -noSplash -skipIntro -noPause -noSound -world=empty -name=hsplayer `"-init=playMission['','\hs_test\HS_Test.$map']`" `"-profiles=$r\p`" `"-mod=$mods`""
            $p = Get-Process -Id ([HiddenDesktop]::Start("$game\arma3_x64.exe", $a, $game)); $null = $p.Handle; $p.PriorityClass = 'BelowNormal'; $all += $p; $servers[$part] = $p
            continue
        }
        $p = Start-Process "$game\arma3server_x64.exe" -WorkingDirectory $game -WindowStyle Hidden -PassThru -ArgumentList @("`"-config=$r\server.cfg`"", "`"-profiles=$r\s`"", '-name=hstest', "-port=$port", '-autoInit', "`"-mod=$mods`"")
        $p.PriorityClass = 'BelowNormal'; $all += $p; $servers[$part] = $p
        if ($part -in 'player', 'campaign', 'big') {
            Start-Sleep 6
            $a = @('-window', '-x=1280', '-y=720', '-noSplash', '-skipIntro', '-noPause', '-world=empty', '-name=hsplayer', '-connect=127.0.0.1', "-port=$port", '-password=local', "`"-profiles=$r\p`"", "`"-mod=$mods`"")
            if ($Show) { $all += Start-Process "$game\arma3_x64.exe" -WorkingDirectory $game -PassThru -ArgumentList $a } else { $all += Get-Process -Id ([HiddenDesktop]::Start("$game\arma3_x64.exe", (($a + '-noSound') -join ' '), $game)) }; $client = $all[-1].Id; $all[-1].PriorityClass = 'BelowNormal'
        }
    }
    $open = [Collections.ArrayList]@($Parts)
    while ($open.Count -and $clock.Elapsed.TotalSeconds -lt $TimeoutSeconds) {
        Start-Sleep 1
        if ($Script -in 'swings', 'hammer') { # the game stops saving pictures once its folder holds 250 MB
            New-Item -ItemType Directory -Force "$run\film" | Out-Null
            Get-ChildItem "$run\single\p\Users\hsplayer\Screenshots" -Filter *.png -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | ForEach-Object -Begin { $still = $null } { if ($null -eq $still) { $still = $_.LastWriteTime -lt (Get-Date).AddSeconds(-1.5) }; if ($still) { $_ } } | Move-Item -Destination "$run\film" -ErrorAction SilentlyContinue
        }
        # pictures of the hidden window, menus included
        $log = Get-ChildItem "$run\player\p", "$run\campaign\p" -Filter *.rpt -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($log -and -not $Show) { foreach ($m in Select-String -Path $log.FullName -Pattern 'HSTEST UIPIC (\w+)') { $n = $m.Matches[0].Groups[1].Value; if (-not $shot[$n]) { $shot[$n] = 1; [HiddenDesktop]::Picture($client, "$($log.DirectoryName)\ui_$n.png") } } }
        foreach ($part in @($open)) {
            $log = Get-ChildItem "$run\$part\$(@{ world = 's'; player = 'p'; antistasi = 's'; ai = 's'; trees = 's'; campaign = 'p'; big = 's'; single = 'p' }[$part])" -Filter *.rpt | Select-Object -First 1
            if ($servers[$part].HasExited -or ($log -and (Select-String -Path $log.FullName -Pattern 'HSTEST finished|Error Missing' -Quiet))) { "$part done at $([int]$clock.Elapsed.TotalSeconds) s"; $open.Remove($part) }
        }
    }
    foreach ($part in $open) { "$part did NOT finish" }
} finally { foreach ($p in $all) { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } } }
Start-Sleep 1
foreach ($part in $Parts) {
    foreach ($log in Get-ChildItem "$run\$part\s", "$run\$part\p" -Filter *.rpt) {
        "=== $part $(Split-Path -Leaf $log.DirectoryName)"
        Select-String -Path $log.FullName -Pattern 'HSTEST|Homestead:' | ForEach-Object { $_.Line -replace '^\s*\S+ "?', '' }
        $bad = Select-String -Path $log.FullName -Pattern 'Error in expression|Error position|Error Undefined|Error Type|Error Missing|Error Generic|hs\\main|HS_fnc|hs_[a-z]+\.(p3d|paa|rvmat)|HS_[A-Z][a-z]+' -Context 0, 1 | Where-Object { $_.Line -notmatch 'HSTEST|Homestead:|-mod=|Mission |PostInit started|sessionID|\.pbo - |GAME DIR' } | Select-Object -First 25
        if ($bad) { '--- problems'; $bad | ForEach-Object { $_.Line; $_.Context.PostContext } }
    }
}
Get-ChildItem "$run\player\p", "$run\single\p" -Recurse -Filter *.png -ErrorAction SilentlyContinue | ForEach-Object FullName
