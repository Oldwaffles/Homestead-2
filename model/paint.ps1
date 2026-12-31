# Paints the surfaces: recipes.py writes Material Maker projects, Material Maker turns them into the PNGs in model\painted. build.ps1 -Models uses those.
# Run it after changing recipes.py. -Only wood1_co,wood_nohq repaints just those. Material Maker runs on a hidden desktop, so no window opens.
param([string]$Only = '', [string]$Blender = 'E:\Program Files\Blender Foundation\Blender 5.3')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot; $w = "$root\build\work\paint"; $out = "$PSScriptRoot\painted"
$app = "$root\tools\material-maker\app\material_maker_1_8_windows"
New-Item -ItemType Directory -Force $w, $out | Out-Null
$list = & "$Blender\5.3\python\bin\python.exe" "$PSScriptRoot\recipes.py" $w
[IO.File]::WriteAllText("$app\override.cfg", "[application]`n`nrun/main_scene=`"$("$root\tools\wait_for_graphics.tscn".Replace('\', '/'))`"`n") # waits for the graphics card: see tools\export_material.ps1
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class HiddenPaint {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct SI { public int cb; public string r; public string desk; public string title; public int x, y, w, h, cx, cy, fill, flags; public short show, r2; public IntPtr r3, i, o, e; }
    [StructLayout(LayoutKind.Sequential)] struct PI { public IntPtr p, t; public int pid, tid; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateDesktop(string n, IntPtr d, IntPtr m, int f, uint a, IntPtr s);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcess(string a, System.Text.StringBuilder c, IntPtr p, IntPtr t, bool i, uint f, IntPtr e, string d, ref SI s, out PI o);
    static IntPtr desk;
    public static int Start(string line, string dir) {
        if (desk == IntPtr.Zero) desk = CreateDesktop("HomesteadPaint", IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
        SI s = new SI(); s.cb = Marshal.SizeOf(typeof(SI)); s.desk = "HomesteadPaint"; PI o;
        if (!CreateProcess(null, new System.Text.StringBuilder(line), IntPtr.Zero, IntPtr.Zero, false, 0x4000, IntPtr.Zero, dir, ref s, out o)) throw new System.ComponentModel.Win32Exception();
        return o.pid;
    }
}
"@
$todo = @($list -split ' ' | Where-Object { $_ -and (-not $Only -or ($_ -split ':')[0] -in ($Only -split ',')) })
$clock = [Diagnostics.Stopwatch]::StartNew()
for ($i = 0; $i -lt $todo.Count; $i += 4) { # four at a time
    $jobs = foreach ($t in $todo[$i..([math]::Min($i + 3, $todo.Count - 1))]) {
        $n, $size = $t -split ':'; $made = "$w\$($n)_albedo.png"; if (Test-Path $made) { Remove-Item $made }
        $id = [HiddenPaint]::Start("`"$app\material_maker.exe`" --rendering-driver vulkan --log-file `"$w\$n.log`" --export-material --target Blender --size $size -o `"$($w.Replace('\', '/'))`" `"$("$w\$n.ptex".Replace('\', '/'))`"", $app)
        [pscustomobject]@{ Name = $n; Made = $made; P = Get-Process -Id $id -ErrorAction SilentlyContinue }
    }
    foreach ($j in $jobs) {
        if ($j.P -and -not $j.P.WaitForExit(60000)) { Stop-Process -Id $j.P.Id; throw "$($j.Name): no result after 60 s" }
        if (-not (Test-Path $j.Made)) { if (Test-Path "$w\$($j.Name).log") { Get-Content "$w\$($j.Name).log" | Select-Object -Last 15 }; throw "$($j.Name) was not painted" }
        Copy-Item $j.Made "$out\$($j.Name).png" -Force
    }
}
"painted $($todo.Count) in $([int]$clock.Elapsed.TotalSeconds) s"
