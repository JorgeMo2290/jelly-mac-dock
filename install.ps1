# Jelly Mac Dock installer — copies to %USERPROFILE%\jelly-mac-dock,
# replaces __INSTALL_DIR__ placeholders, creates Startup shortcuts and
# scheduled tasks. Backs up existing Nexus/Rainmeter config first.
# Run: powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$dst = Join-Path $env:USERPROFILE 'jelly-mac-dock'
$backup = Join-Path $dst 'backup'
New-Item -ItemType Directory -Force $dst, $backup | Out-Null

# Back up current configs (if any)
foreach ($p in @("$env:APPDATA\Rainmeter", "$env:USERPROFILE\Documents\Winstep")) {
    if (Test-Path $p) { Copy-Item $p (Join-Path $backup (Split-Path $p -Leaf)) -Recurse -Force }
}

# Copy payload and substitute install path
foreach ($d in 'scripts','skins','tools','assets') {
    Copy-Item (Join-Path $src $d) $dst -Recurse -Force
}
Get-ChildItem $dst -Recurse -Include *.ps1,*.ahk,*.ini | ForEach-Object {
    (Get-Content $_.FullName -Raw).Replace('__INSTALL_DIR__', $dst) |
        Set-Content $_.FullName -Encoding UTF8
}

# Rainmeter skins
$skinsDst = Join-Path $env:USERPROFILE 'Documents\Rainmeter\Skins\JellyMac'
New-Item -ItemType Directory -Force $skinsDst | Out-Null
Copy-Item (Join-Path $dst 'skins\*') $skinsDst -Recurse -Force

# Startup shortcuts (hidden, no console flash via conhost --headless)
$startup = [Environment]::GetFolderPath('Startup')
$ws = New-Object -ComObject WScript.Shell
function New-Shortcut($name, $target, $args) {
    $lnk = $ws.CreateShortcut((Join-Path $startup "$name.lnk"))
    $lnk.TargetPath = $target; $lnk.Arguments = $args; $lnk.Save()
}
$ahk = 'C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe'
New-Shortcut 'JellyWinLaunchpad' $ahk "`"$dst\scripts\win_launchpad.ahk`""
New-Shortcut 'JellyDockAutohide' $ahk "`"$dst\scripts\dock_autohide.ahk`""

# Scheduled tasks: resident Launchpad, stats, window watchdog, boot splash
function New-JellyTask($name, $script) {
    $action = New-ScheduledTaskAction -Execute 'conhost.exe' `
        -Argument "--headless powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File `"$dst\scripts\$script`""
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
    $settings = New-ScheduledTaskSettingsSet -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit 0
    Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
}
New-JellyTask 'JellyLaunchpadResidente' 'Launchpad.ps1'
New-JellyTask 'JellyMacStats' 'stats.ps1'
New-JellyTask 'JellyMacWatchdogX' 'watchdog_x.ps1'
New-JellyTask 'JellyBootSplash' 'boot_splash.ps1'

Write-Host "Jelly Mac Dock installed to $dst"
Write-Host "Next: start Nexus + Rainmeter, enable the JellyMac skins, edit scripts\Launchpad.ps1 app list."
