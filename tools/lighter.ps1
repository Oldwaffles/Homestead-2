# the menu is dark: pictures of our things are made lighter, each as far as its light parts allow (at most 1.75 times, as in Matt's chosen drawing)
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class Lighter { public static double Save(string from, string to) { using (var s = new Bitmap(from)) using (var b = s.Clone(new Rectangle(0, 0, s.Width, s.Height), PixelFormat.Format32bppArgb)) {
    var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb); var p = new byte[d.Stride * b.Height]; Marshal.Copy(d.Scan0, p, 0, p.Length); var l = new List<int>();
    for (int i = 0; i < p.Length; i += 4) if (p[i + 3] > 200) l.Add(Math.Max(p[i], Math.Max(p[i + 1], p[i + 2])));
    l.Sort(); double k = l.Count == 0 ? 1 : Math.Max(1, Math.Min(1.75, 215.0 / Math.Max(1, l[(int)(l.Count * 0.95)])));
    for (int i = 0; i < p.Length; i += 4) for (int c = 0; c < 3; c++) p[i + c] = (byte)Math.Min(255, p[i + c] * k);
    Marshal.Copy(p, 0, d.Scan0, p.Length); b.UnlockBits(d); b.Save(to, ImageFormat.Png); return k; } } }
"@
