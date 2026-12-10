# Saves a PNG of the whole primary screen, or of the main window of -ProcessName (Billing = Oone), to -Path.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File capture.ps1 -Path "<run>\evidence\step-01-open.png" [-ProcessName Oone]
# Copies the screen area, so the window must be in front.
param([Parameter(Mandatory)][string]$Path, [string]$ProcessName)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class W { [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Ri, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }
'@
[W]::SetProcessDPIAware() | Out-Null
$b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
if ($ProcessName) {
    $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if (-not $p) { throw "No window for process '$ProcessName'" }
    $r = New-Object W+R; [W]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null
    $b = [System.Drawing.Rectangle]::FromLTRB($r.L, $r.T, $r.Ri, $r.B)
}
New-Item -ItemType Directory -Force (Split-Path $Path) | Out-Null
$bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
$bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "Saved $Path ($($b.Width)x$($b.Height))"
