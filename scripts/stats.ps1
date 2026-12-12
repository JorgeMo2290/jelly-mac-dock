# FPS (PresentMon Intel stdout) + GPU (nvidia-smi) + CPU -> stats.txt
$exe=(Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "presentmon.exe" -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
$lastFps='-'
while($true){
  $psi=New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName=$exe
  $psi.Arguments="--output_stdout --session_name JellyFPS$(Get-Date -Format 'HHmmss')"
  $psi.UseShellExecute=$false
  $psi.RedirectStandardOutput=$true
  $psi.CreateNoWindow=$true
  $p=New-Object System.Diagnostics.Process
  $p.StartInfo=$psi
  $queue=[System.Collections.Concurrent.ConcurrentQueue[string]]::new()
  $handler={ if($EventArgs.Data){ $Event.MessageData.Enqueue($EventArgs.Data) } }
  Register-ObjectEvent -InputObject $p -EventName OutputDataReceived -Action $handler -MessageData $queue | Out-Null
  [void]$p.Start()
  $p.BeginOutputReadLine()
  $end=(Get-Date).AddSeconds(50)
  while((Get-Date) -lt $end -and -not $p.HasExited){
    Start-Sleep -Seconds 1
    try{
      $byApp=@{}; $line=$null
      while($queue.TryDequeue([ref]$line)){
        if($line -like 'Application,*'){ continue }
        $f=$line.Split(',')
        if($f.Count -gt 10){ $ms=0.0
          if([double]::TryParse($f[10],[System.Globalization.NumberStyles]::Float,[System.Globalization.CultureInfo]::InvariantCulture,[ref]$ms) -and $ms -gt 0){
            if(-not $byApp.ContainsKey($f[0])){ $byApp[$f[0]]=@() }; $byApp[$f[0]]+=$ms } }
      }
      $best='dwm.exe';$bestFps=0
      foreach($k in $byApp.Keys){ if($byApp[$k].Count -ge 5){ $a=($byApp[$k]|Measure-Object -Average).Average; if($a -gt 0 -and (1000/$a) -gt $bestFps){$bestFps=1000/$a;$best=$k} } }
      $fps=$lastFps
      if($byApp.ContainsKey($best)){
        $avg=($byApp[$best] | Measure-Object -Average).Average
        if($avg -gt 0){ $fps=[math]::Round(1000/$avg); $lastFps=$fps }
      }
      $gline=(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>$null | Select-Object -First 1)
      $gparts=$gline -split ','
      $gpu=$gparts[0].Trim()
      $gtemp='-'
      $gt=0.0
      if($gparts.Count -gt 1 -and [double]::TryParse($gparts[1].Trim(),[System.Globalization.NumberStyles]::Float,[System.Globalization.CultureInfo]::InvariantCulture,[ref]$gt)){ $gtemp=[math]::Round($gt) }
      $cpu=[math]::Round((Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average)
      "FPS $fps   GPU $gpu% ${gtemp}$([char]0x00B0)C   CPU $cpu%" | Set-Content '__INSTALL_DIR__\scripts\stats.txt' -Encoding UTF8
    }catch{ $_ | Out-File '__INSTALL_DIR__\scripts\stats_error.log' -Append }
  }
  try{ $p.CancelOutputRead() }catch{}
  if(-not $p.HasExited){ Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  Get-EventSubscriber | Unregister-Event -Force -ErrorAction SilentlyContinue
}
