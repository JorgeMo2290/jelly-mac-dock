param([ValidateSet('boot','shutdown','test')][string]$Mode='test')
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$imgPath = Join-Path $dir 'manzana_blanca.png'

$win = New-Object System.Windows.Window
$win.WindowStyle = 'None'; $win.ResizeMode = 'NoResize'
$win.WindowState = 'Maximized'; $win.Topmost = $true
$win.Background = [System.Windows.Media.Brushes]::Black
$win.ShowInTaskbar = $false; $win.Cursor = [System.Windows.Input.Cursors]::None
$win.Opacity = 0

$grid = New-Object System.Windows.Controls.Grid
$stack = New-Object System.Windows.Controls.StackPanel
$stack.HorizontalAlignment = 'Center'; $stack.VerticalAlignment = 'Center'

$img = New-Object System.Windows.Controls.Image
$src = New-Object System.Windows.Media.Imaging.BitmapImage
$src.BeginInit(); $src.UriSource = [Uri]$imgPath; $src.CacheOption = 'OnLoad'; $src.EndInit()
$img.Source = $src; $img.Width = 150; $img.Height = 200
$img.HorizontalAlignment = 'Center'
$stack.Children.Add($img) | Out-Null

$barBg = New-Object System.Windows.Controls.Border
$barBg.Width = 230; $barBg.Height = 6; $barBg.CornerRadius = 3
$barBg.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#3A3A3C')
$barBg.Margin = '0,58,0,0'; $barBg.HorizontalAlignment = 'Center'
$bar = New-Object System.Windows.Controls.Border
$bar.Width = 0; $bar.Height = 6; $bar.CornerRadius = 3
$bar.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#F5F5F7')
$bar.HorizontalAlignment = 'Left'
$barBg.Child = $bar
$stack.Children.Add($barBg) | Out-Null

if ($Mode -eq 'shutdown') {
  $hint = New-Object System.Windows.Controls.TextBlock
  $hint.Text = 'Esc para cancelar'
  $hint.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#8E8E93')
  $hint.FontSize = 13; $hint.HorizontalAlignment = 'Center'; $hint.Margin = '0,26,0,0'
  $stack.Children.Add($hint) | Out-Null
}
$grid.Children.Add($stack) | Out-Null
$win.Content = $grid

$script:cancelled = $false
$win.Add_KeyDown({ if ($_.Key -eq 'Escape') { $script:cancelled = $true; $win.Close() } })

$duration = if ($Mode -eq 'boot') { 1900 } else { 2800 }
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(16)
$timer.Add_Tick({
  $t = $sw.ElapsedMilliseconds / $duration
  if ($t -ge 1) {
    $timer.Stop()
    if ($Mode -eq 'shutdown' -and -not $script:cancelled) {
      Start-Process "$env:SystemRoot\System32\shutdown.exe" -ArgumentList '/s','/t','0' -WindowStyle Hidden
    }
    $win.Close(); return
  }
  # fade in fast, hold, fade out only for boot/test
  if ($t -lt 0.18) { $win.Opacity = $t / 0.18 }
  elseif ($Mode -ne 'shutdown' -and $t -gt 0.78) { $win.Opacity = [Math]::Max(0, (1-$t)/0.22) }
  else { $win.Opacity = 1 }
  $ease = 1 - [Math]::Pow(1-$t, 3)
  $bar.Width = 230 * $ease
})
$win.Add_Loaded({ $win.Activate(); $win.Focus() | Out-Null; $timer.Start() })
$win.ShowDialog() | Out-Null
