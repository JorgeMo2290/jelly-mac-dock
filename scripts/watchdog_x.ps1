# Vigilante X visible v2: ninguna ventana maximizada queda bajo la barra Mac (31px).
# Robusto: instancia unica, try/catch por ventana, cache de procesos, heartbeat.
$mutex = New-Object System.Threading.Mutex($false, "JellyMacWatchdogXMutex")
if (-not $mutex.WaitOne(0)) { exit 0 }
Add-Type @"
using System;using System.Runtime.InteropServices;using System.Text;
public class WX2{
 [StructLayout(LayoutKind.Sequential)] public struct RECT{public int Left,Top,Right,Bottom;}
 [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb,IntPtr p);
 public delegate bool EnumProc(IntPtr h,IntPtr p);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out RECT r);
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h,IntPtr after,int x,int y,int cx,int cy,uint flags);
 [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out uint pid);
 [DllImport("user32.dll")] public static extern int GetSystemMetrics(int n);
}
"@
$BAR = 31
$SW = [WX2]::GetSystemMetrics(0); $SH = [WX2]::GetSystemMetrics(1)
$exclude = @('Rainmeter','Nexus','TextInputHost','NVIDIA Overlay','ShellExperienceHost','StartMenuExperienceHost','SearchHost')
$procCache = @{}
$lastMove = @{}
$beat = "__INSTALL_DIR__\scripts\watchdog_x_heartbeat.txt"
$tick = 0
while ($true) {
  try {
    $cb = [WX2+EnumProc]{param($h,$p)
      try {
        if ([WX2]::IsWindowVisible($h)) {
          $r = New-Object WX2+RECT; [WX2]::GetWindowRect($h,[ref]$r) | Out-Null
          $w = $r.Right-$r.Left; $ht = $r.Bottom-$r.Top
          if ($w -gt 300 -and $ht -gt 200 -and $r.Top -lt $BAR) {
            $s = New-Object System.Text.StringBuilder 128; [WX2]::GetWindowText($h,$s,128) | Out-Null; $t = $s.ToString()
            if ($t -and $t -ne 'Program Manager') {
              $pid2 = 0; [WX2]::GetWindowThreadProcessId($h,[ref]$pid2) | Out-Null
              if (-not $procCache.ContainsKey($pid2)) {
                $procCache[$pid2] = (Get-Process -Id $pid2 -ErrorAction SilentlyContinue).ProcessName
              }
              $proc = $procCache[$pid2]
              if ($proc -notin $exclude) {
                $key = "$h"
                $now = [DateTime]::UtcNow
                $cool = $lastMove.ContainsKey($key) -and (($now - $lastMove[$key]).TotalMilliseconds -lt 1500)
                if (-not $cool) {
                  if ([WX2]::IsZoomed($h)) {
                    # Maximizada: borde superior justo bajo la barra, X completa visible
                    [WX2]::SetWindowPos($h,[IntPtr]::Zero,-8,$BAR,($SW+16),($SH-$BAR+8),0x0010 -bor 0x0004) | Out-Null
                    $lastMove[$key] = $now
                  } elseif ($r.Top -ge -8 -and $ht -lt $SH) {
                    # Ventana normal pegada arriba (fullscreen ht>=SH no se toca: juegos)
                    [WX2]::SetWindowPos($h,[IntPtr]::Zero,$r.Left,$BAR,$w,$ht,0x0010 -bor 0x0004) | Out-Null
                    $lastMove[$key] = $now
                  }
                }
              }
            }
          }
        }
      } catch {}
      return $true
    }
    [WX2]::EnumWindows($cb,[IntPtr]::Zero) | Out-Null
  } catch {}
  $tick++
  if ($tick % 20 -eq 0) {
    try { "$(Get-Date -Format o) pid=$PID" | Set-Content $beat -Encoding UTF8 } catch {}
    if ($procCache.Count -gt 500) { $procCache.Clear() }
  }
  Start-Sleep -Milliseconds 300
}
