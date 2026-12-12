# Launchpad tipo Mac  - bonito + RESIDENTE pre-cargado (apertura casi instantanea)
param([switch]$ShowFirst)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing
# Si ya hay un residente, solo se le manda la senal de mostrar/ocultar y salimos.
try {
  $existing = [System.Threading.EventWaitHandle]::OpenExisting('JellyLaunchpadShow')
  [void]$existing.Set(); $existing.Dispose(); exit
} catch {}
$script:showEvent = New-Object System.Threading.EventWaitHandle($false, [System.Threading.EventResetMode]::AutoReset, 'JellyLaunchpadShow')
$script:mutex = New-Object System.Threading.Mutex($false, 'JellyLaunchpad')
if (-not $script:mutex.WaitOne(0)) { [void]$script:showEvent.Set(); exit }

$jelly = '__INSTALL_DIR__\assets\icons'
$desk  = [Environment]::GetFolderPath('Desktop')
$progs = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
$allprogs = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs"

function Find-Lnk($names) {
  foreach ($n in $names) {
    foreach ($d in @($desk,$progs,$allprogs)) {
      $p = Join-Path $d $n
      if (Test-Path $p) { return $p }
      $hit = Get-ChildItem $d -Recurse -Filter $n -ErrorAction SilentlyContinue | Select-Object -First 1
      if ($hit) { return $hit.FullName }
    }
  }
  return $null
}

$apps = @(
  @{N='Finder';        I="$jelly\finder_jelly.png";    T='explorer.exe'},
  @{N='Chrome';        I="$jelly\chrome_jelly.png";    T=(Find-Lnk @('Google Chrome.lnk','Drako - Chrome.lnk'))},
  @{N='eFootball';     I="$jelly\efootball_jelly.png"; T='__INSTALL_DIR__\apps\eFootball.lnk'},
  @{N='FL Studio';     I="$jelly\flstudio_jelly.png";  T=(Find-Lnk @('FL Studio 2025.lnk','FL Studio.lnk'))},
  @{N='VirtualDJ';     I="$jelly\virtualdj_jelly.png"; T=(Find-Lnk @('VirtualDJ.lnk'))},
  @{N='Unity Hub';     I="$jelly\unity_jelly.png";     T=(Find-Lnk @('Unity Hub.lnk'))},
  @{N='VS Code';       I="$jelly\vscode_jelly.png";    T=(Find-Lnk @('Visual Studio Code.lnk'))},
  @{N='Steam';         I="$jelly\steam_jelly.png";     T=(Find-Lnk @('Steam.lnk'))},
  @{N='Edge';          I='__INSTALL_DIR__\scripts\icons\edge_jelly.png'; T=(Find-Lnk @('Microsoft Edge.lnk'))},
  @{N='Premiere';      I='__INSTALL_DIR__\scripts\icons\premiere_jelly.png'; T=(Find-Lnk @('Adobe Premiere Pro*.lnk','premiere*.lnk'))},
  @{N='Vegas';         I='__INSTALL_DIR__\scripts\icons\vegas_jelly.png'; T=(Find-Lnk @('VEGAS*.lnk'))},
  @{N='Audition';      I='__INSTALL_DIR__\scripts\icons\audition_jelly.png'; T=(Find-Lnk @('Adobe Audition*.lnk'))},
  @{N='Bluetooth';     I="$jelly\bluetooth_jelly.png"; T='ms-settings:bluetooth'},
  @{N='Volumen';       I="$jelly\volume_jelly.png";    T='sndvol.exe'},
  @{N='Configuracion'; I='__INSTALL_DIR__\scripts\icons\config_jelly.png'; T='ms-settings:'}
) | Where-Object { $_.T }
# etiqueta con tilde sin depender de la codificacion del archivo
$apps[-1].N = 'Configuraci' + [char]0xF3 + 'n'

# Fondo: wallpaper muy difuminado (reduccion fuerte) + velo oscuro elegante
$wall = (Get-ItemProperty 'HKCU:\Control Panel\Desktop').WallPaper
$bgPath = '__INSTALL_DIR__\scripts\launchpad_bg_blur.png'
try {
  $needBlur = -not (Test-Path $bgPath)
  if (-not $needBlur -and $wall -and (Test-Path $wall)) {
    $needBlur = (Get-Item $wall).LastWriteTime -gt (Get-Item $bgPath).LastWriteTime
  }
  if ($needBlur -and $wall -and (Test-Path $wall)) {
    $src = [System.Drawing.Image]::FromFile($wall)
    $small = New-Object System.Drawing.Bitmap 40, 23
    $gs = [System.Drawing.Graphics]::FromImage($small)
    $gs.InterpolationMode = 'HighQualityBicubic'
    $gs.DrawImage($src, 0, 0, 40, 23); $gs.Dispose()
    $big = New-Object System.Drawing.Bitmap 1280, 720
    $g = [System.Drawing.Graphics]::FromImage($big)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($small, 0, 0, 1280, 720)
    $veil = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(105,8,12,28))
    $g.FillRectangle($veil, 0, 0, 1280, 720)
    $g.Dispose(); $src.Dispose(); $small.Dispose()
    $big.Save($bgPath, [System.Drawing.Imaging.ImageFormat]::Png); $big.Dispose()
  }
} catch {}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" ResizeMode="NoResize" Topmost="True"
        ShowInTaskbar="False" WindowState="Maximized" Opacity="0"
        Background="#10182E" FontFamily="Segoe UI">
  <Grid x:Name="Root">
    <Image x:Name="Bg" Stretch="UniformToFill"/>
    <Rectangle>
      <Rectangle.Fill>
        <RadialGradientBrush Center="0.5,0.45" RadiusX="0.85" RadiusY="0.85">
          <GradientStop Color="#00000000" Offset="0.55"/>
          <GradientStop Color="#66000000" Offset="1"/>
        </RadialGradientBrush>
      </Rectangle.Fill>
    </Rectangle>
    <Grid x:Name="Content" RenderTransformOrigin="0.5,0.5">
      <Grid.RenderTransform><ScaleTransform x:Name="ContentScale" ScaleX="0.965" ScaleY="0.965"/></Grid.RenderTransform>
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <Border Grid.Row="0" Width="360" Height="40" Margin="0,52,0,0" HorizontalAlignment="Center"
              CornerRadius="20" Background="#38FFFFFF" BorderBrush="#59FFFFFF" BorderThickness="1">
        <Border.Effect><DropShadowEffect BlurRadius="18" ShadowDepth="2" Opacity="0.35"/></Border.Effect>
        <Grid>
          <TextBlock Text="&#xE721;" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" FontSize="15"
                     Foreground="#E6FFFFFF" VerticalAlignment="Center" Margin="18,0,0,0"/>
          <TextBlock x:Name="Placeholder" Text="Buscar" FontSize="15" Foreground="#CCFFFFFF"
                     VerticalAlignment="Center" Margin="52,0,0,1" IsHitTestVisible="False"/>
          <TextBox x:Name="Search" FontSize="15" Foreground="White" CaretBrush="White"
                   Background="Transparent" BorderThickness="0" VerticalContentAlignment="Center"
                   Margin="50,0,16,0" Padding="0"/>
        </Grid>
      </Border>
      <WrapPanel x:Name="Apps" Grid.Row="1" Width="1160" HorizontalAlignment="Center" VerticalAlignment="Center"/>
      <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,0,0,42">
        <Ellipse Width="8" Height="8" Fill="#E6FFFFFF"/>
      </StackPanel>
    </Grid>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$win = [Windows.Markup.XamlReader]::Load($reader)
$bg = $win.FindName('Bg'); $panel = $win.FindName('Apps')
$search = $win.FindName('Search'); $placeholder = $win.FindName('Placeholder')
if (Test-Path $bgPath) {
  $bmp = New-Object Windows.Media.Imaging.BitmapImage
  $bmp.BeginInit(); $bmp.UriSource = [Uri]$bgPath; $bmp.CacheOption = 'OnLoad'; $bmp.DecodePixelWidth = 1600; $bmp.EndInit()
  $bg.Source = $bmp
}

$script:openedAt = Get-Date
$script:tiles = @()
foreach ($a in $apps) {
  $border = New-Object Windows.Controls.Border
  $border.Width = 232; $border.Height = 198
  $border.CornerRadius = New-Object Windows.CornerRadius 26
  $border.Background = [Windows.Media.Brushes]::Transparent
  $border.Cursor = [Windows.Input.Cursors]::Hand
  $border.Tag = $a
  $border.RenderTransformOrigin = New-Object Windows.Point 0.5,0.5
  $border.RenderTransform = New-Object Windows.Media.ScaleTransform 1,1

  $stack = New-Object Windows.Controls.StackPanel
  $stack.HorizontalAlignment = 'Center'; $stack.VerticalAlignment = 'Center'
  $img = New-Object Windows.Controls.Image
  $img.Width = 126; $img.Height = 126; $img.HorizontalAlignment = 'Center'
  $img.Effect = New-Object Windows.Media.Effects.DropShadowEffect -Property @{BlurRadius=22; ShadowDepth=5; Opacity=0.45}
  if ($a.I -and (Test-Path $a.I)) {
    $bi = New-Object Windows.Media.Imaging.BitmapImage
    $bi.BeginInit(); $bi.UriSource = [Uri]$a.I; $bi.CacheOption = 'OnLoad'; $bi.DecodePixelWidth = 252; $bi.EndInit()
    $img.Source = $bi
  }
  $lbl = New-Object Windows.Controls.TextBlock
  $lbl.Text = $a.N; $lbl.FontSize = 15.5
  $lbl.FontWeight = [Windows.FontWeights]::SemiBold
  $lbl.Foreground = [Windows.Media.Brushes]::White
  $lbl.HorizontalAlignment = 'Center'; $lbl.Margin = New-Object Windows.Thickness 0,12,0,0
  $lbl.Effect = New-Object Windows.Media.Effects.DropShadowEffect -Property @{BlurRadius=8; ShadowDepth=1; Opacity=0.8}
  [void]$stack.Children.Add($img); [void]$stack.Children.Add($lbl)
  $border.Child = $stack

  $border.Add_MouseEnter({
    $this.Background = New-Object Windows.Media.SolidColorBrush ([Windows.Media.Color]::FromArgb(38,255,255,255))
    $anim = New-Object Windows.Media.Animation.DoubleAnimation 1.07, ([TimeSpan]::FromMilliseconds(160))
    $anim.EasingFunction = New-Object Windows.Media.Animation.QuadraticEase -Property @{EasingMode='EaseOut'}
    $this.RenderTransform.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $anim)
    $this.RenderTransform.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $anim)
  })
  $border.Add_MouseLeave({
    $this.Background = [Windows.Media.Brushes]::Transparent
    $anim = New-Object Windows.Media.Animation.DoubleAnimation 1.0, ([TimeSpan]::FromMilliseconds(160))
    $this.RenderTransform.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $anim)
    $this.RenderTransform.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $anim)
  })
  $border.Add_MouseLeftButtonUp({
    $win.Hide()
    try { Start-Process $this.Tag.T } catch {}
  })
  [void]$panel.Children.Add($border)
  $script:tiles += $border
}

$search.Add_TextChanged({
  $placeholder.Visibility = if ($search.Text) { 'Collapsed' } else { 'Visible' }
  $q = $search.Text.ToLower()
  foreach ($t in $script:tiles) {
    $t.Visibility = if ($q -eq '' -or $t.Tag.N.ToLower().Contains($q)) { 'Visible' } else { 'Collapsed' }
  }
})
$win.Add_KeyDown({ if ($_.Key -eq 'Escape') { $win.Hide() } })
$win.Add_MouseLeftButtonUp({
  # clic en el fondo cierra (con gracia inicial para no cerrar al abrir desde la barra)
  if (((Get-Date) - $script:openedAt).TotalMilliseconds -gt 450 -and $_.OriginalSource -isnot [Windows.Controls.TextBox]) {
    $src = $_.OriginalSource
    $inTile = $false
    while ($src -and $src -ne $win) { if ($script:tiles -contains $src) { $inTile = $true; break }; $src = [Windows.Media.VisualTreeHelper]::GetParent($src) }
    if (-not $inTile) { $win.Hide() }
  }
})
$script:scale = $win.FindName('ContentScale')
function Show-Launchpad {
  if ($search.Text) { $search.Text = '' }
  $script:openedAt = Get-Date
  $win.Opacity = 0
  $script:scale.ScaleX = 0.97; $script:scale.ScaleY = 0.97
  $win.Show()
  [void]$win.Activate()
  $fade = New-Object Windows.Media.Animation.DoubleAnimation 0, 1, ([TimeSpan]::FromMilliseconds(150))
  $win.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
  $zoom = New-Object Windows.Media.Animation.DoubleAnimation 0.97, 1.0, ([TimeSpan]::FromMilliseconds(180))
  $zoom.EasingFunction = New-Object Windows.Media.Animation.QuadraticEase -Property @{EasingMode='EaseOut'}
  $script:scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $zoom)
  $script:scale.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $zoom)
  [void]$search.Focus()
}
$win.Add_Closing({ $_.Cancel = $true; $win.Hide() })

# Pre-render casi invisible: la primera apertura real ya sale dibujada
$win.Opacity = 0.01
$win.Show()
$win.UpdateLayout()
$frame = New-Object Windows.Threading.DispatcherFrame
$warmTimer = New-Object Windows.Threading.DispatcherTimer
$warmTimer.Interval = [TimeSpan]::FromMilliseconds(350)
$warmTimer.Add_Tick({ $warmTimer.Stop(); $frame.Continue = $false })
$warmTimer.Start()
[Windows.Threading.Dispatcher]::PushFrame($frame)
$win.Hide()
$win.Opacity = 1

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(15)
$timer.Add_Tick({
  if ($script:showEvent.WaitOne(0)) {
    if ($win.IsVisible) { $win.Hide() } else { Show-Launchpad }
  }
})
$timer.Start()
if ($ShowFirst) { Show-Launchpad }
try {
  $app = New-Object Windows.Application
  $app.ShutdownMode = 'OnExplicitShutdown'
  [void]$app.Run()
} catch { $_ | Out-File '__INSTALL_DIR__\scripts\launchpad_error.log' -Append }
