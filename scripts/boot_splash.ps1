param([switch]$Force)
# Candado: una sola vez por arranque + instancia unica
$dir0 = Split-Path -Parent $MyInvocation.MyCommand.Path
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToString('yyyyMMddHHmmss')
$stamp = Join-Path $dir0 'arranque_stamp.txt'
if(-not $Force -and (Test-Path $stamp) -and ((Get-Content $stamp -Raw).Trim() -eq $boot)){ exit 0 }
$boot | Set-Content $stamp
$mutex = New-Object System.Threading.Mutex($false,'JellyManzanaArranque')
if(-not $mutex.WaitOne(0)){ exit 0 }
# Splash de arranque estilo Mac: cubre todo primero, carga detras, desvanece al escritorio completo
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$log = Join-Path $dir 'arranque_log.txt'
"$(Get-Date -Format HH:mm:ss.fff) splash start" | Set-Content $log
$imgPath = Join-Path $dir 'manzana_blanca.png'

$win = New-Object System.Windows.Window
$win.WindowStyle='None'; $win.ResizeMode='NoResize'
$win.WindowState='Maximized'; $win.Topmost=$true
$win.Background=[System.Windows.Media.Brushes]::Black
$win.ShowInTaskbar=$false; $win.Cursor=[System.Windows.Input.Cursors]::None
$win.Opacity=1
$grid=New-Object System.Windows.Controls.Grid
$stack=New-Object System.Windows.Controls.StackPanel
$stack.HorizontalAlignment='Center'; $stack.VerticalAlignment='Center'
$img=New-Object System.Windows.Controls.Image
$src=New-Object System.Windows.Media.Imaging.BitmapImage
$src.BeginInit(); $src.UriSource=[Uri]$imgPath; $src.CacheOption='OnLoad'; $src.EndInit()
$img.Source=$src; $img.Width=150; $img.Height=200; $img.HorizontalAlignment='Center'
$stack.Children.Add($img)|Out-Null
$barBg=New-Object System.Windows.Controls.Border
$barBg.Width=230;$barBg.Height=6;$barBg.CornerRadius=3
$barBg.Background=[System.Windows.Media.BrushConverter]::new().ConvertFromString('#3A3A3C')
$barBg.Margin='0,58,0,0';$barBg.HorizontalAlignment='Center'
$bar=New-Object System.Windows.Controls.Border
$bar.Width=0;$bar.Height=6;$bar.CornerRadius=3
$bar.Background=[System.Windows.Media.BrushConverter]::new().ConvertFromString('#F5F5F7')
$bar.HorizontalAlignment='Left';$barBg.Child=$bar
$stack.Children.Add($barBg)|Out-Null
$grid.Children.Add($stack)|Out-Null
$win.Content=$grid
$win.Add_KeyDown({ if($_.Key -eq 'Escape'){ $win.Close() } })

function Ready-Fraction {
  $checks=@()
  $checks += [bool](Get-Process Nexus -ErrorAction SilentlyContinue)
  $checks += [bool](Get-Process Rainmeter -ErrorAction SilentlyContinue)
  $checks += [bool](Get-Process 'Flow.Launcher' -ErrorAction SilentlyContinue)
  $checks += ((Get-Process AutoHotkey64 -ErrorAction SilentlyContinue).Count -ge 2)
  $stats='__INSTALL_DIR__\scripts\stats.txt'
  $checks += ((Test-Path $stats) -and ((Get-Date)-(Get-Item $stats).LastWriteTime).TotalSeconds -lt 4)
  return ($checks | Where-Object {$_}).Count / $checks.Count
}
$sw=[System.Diagnostics.Stopwatch]::StartNew()
$script:fading=$false; $script:fadeStart=0
$timer=New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval=[TimeSpan]::FromMilliseconds(100)
$timer.Add_Tick({
  $el=$sw.ElapsedMilliseconds
  # re-afirmar encima de dock/launcher/escritorio
  if(-not $script:fading){ $win.Topmost=$false; $win.Topmost=$true }
  if($script:fading){
    $ft=($el-$script:fadeStart)/600
    if($ft -ge 1){ $timer.Stop(); "$(Get-Date -Format HH:mm:ss.fff) fade done $($el)ms" | Add-Content $log; $win.Close(); return }
    $win.Opacity=1-$ft; return
  }
  $frac=Ready-Fraction
  $timeFrac=[Math]::Min(1,$el/6000)
  $prog=[Math]::Max($timeFrac*0.85, [Math]::Min(0.97,$frac))
  $bar.Width=230*$prog
  if(($el -ge 5000 -and $frac -ge 1) -or $el -ge 18000){
    $bar.Width=230; $script:fading=$true; $script:fadeStart=$el
    "$(Get-Date -Format HH:mm:ss.fff) ready frac=$frac elapsed=$($el)ms, fading" | Add-Content $log
  }
})
$win.Add_Loaded({ $win.Activate(); $win.Focus()|Out-Null; $timer.Start(); "$(Get-Date -Format HH:mm:ss.fff) visible" | Add-Content $log })
$win.ShowDialog()|Out-Null
