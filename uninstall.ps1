# Jelly Mac Dock uninstaller — removes shortcuts, tasks and install folder.
# Your backed-up Nexus/Rainmeter config stays in %USERPROFILE%\jelly-mac-dock\backup
# until you delete it. Nexus/Rainmeter/AutoHotkey/Flow Launcher are NOT removed.
$dst = Join-Path $env:USERPROFILE 'jelly-mac-dock'
$startup = [Environment]::GetFolderPath('Startup')
foreach ($n in 'JellyWinLaunchpad','JellyDockAutohide') {
    Remove-Item (Join-Path $startup "$n.lnk") -Force -ErrorAction SilentlyContinue
}
foreach ($t in 'JellyLaunchpadResidente','JellyMacStats','JellyMacWatchdogX','JellyBootSplash') {
    Unregister-ScheduledTask -TaskName $t -Confirm:$false -ErrorAction SilentlyContinue
}
Remove-Item (Join-Path $env:USERPROFILE 'Documents\Rainmeter\Skins\JellyMac') -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Shortcuts, tasks and skins removed."
Write-Host "Delete $dst manually when you no longer need the config backup inside it."
