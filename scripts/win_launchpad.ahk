#Requires AutoHotkey v2.0
#SingleInstance Force
; Tecla Windows sola -> Launchpad gelatina (en vez del menu Inicio oscuro)
; Win+tecla sigue funcionando normal. Inicio clasico: Ctrl+Esc.
; En juego fullscreen: no abre nada encima (la tecla queda neutralizada).

IsFullscreenGame() {
    try {
        hwnd := WinExist("A")
        if !hwnd
            return false
        proc := WinGetProcessName(hwnd)
        if (proc = "explorer.exe" || proc = "Rainmeter.exe")
            return false
        WinGetPos(&x, &y, &w, &h, hwnd)
        return (w >= A_ScreenWidth && h >= A_ScreenHeight)
    } catch {
        return false
    }
}

OpenLaunchpad() {
    if IsFullscreenGame()
        return
    ; Senal directa al Launchpad residente pre-cargado: apertura casi instantanea
    h := DllCall("OpenEventW", "UInt", 0x0002, "Int", 0, "Str", "JellyLaunchpadShow", "Ptr")
    if (h) {
        DllCall("SetEvent", "Ptr", h)
        DllCall("CloseHandle", "Ptr", h)
    } else {
        Run('powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File "__INSTALL_DIR__\scripts\Launchpad.ps1" -ShowFirst', , "Hide")
    }
}

; Mascara para que Windows no abra Inicio al soltar la tecla
~LWin::Send("{Blind}{vkE8}")
~RWin::Send("{Blind}{vkE8}")

LWin Up:: {
    if (A_PriorKey = "LWin")
        OpenLaunchpad()
}
RWin Up:: {
    if (A_PriorKey = "RWin")
        OpenLaunchpad()
}
