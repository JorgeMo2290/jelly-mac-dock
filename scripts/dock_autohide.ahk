#Requires AutoHotkey v2.0
#SingleInstance Force
; Dock gelatina auto-oculto tipo Mac:
; - sin mouse cerca por 2.5 s se esconde
; - mouse al borde inferior lo trae de vuelta
; - en juego fullscreen no aparece ni tocando el borde
Persistent
DetectHiddenWindows True
OnError((e, mode) => (FileAppend(A_Now " ERROR " e.Message " @ " e.Line "`n", "__INSTALL_DIR__\scripts\dock_autohide.log"), 1))

global DockHwnd := 0
global AwaySince := 0
global Hidden := false

Log(msg) {
    try FileAppend(A_Now " " msg "`n", "__INSTALL_DIR__\scripts\dock_autohide.log")
}

FindDock() {
    global DockHwnd
    if (DockHwnd && WinExist("ahk_id " DockHwnd))
        return DockHwnd
    DockHwnd := 0
    best := 0, bestW := 0
    for hwnd in WinGetList("ahk_exe Nexus.exe") {
        try {
            WinGetPos(&x, &y, &w, &h, hwnd)
            if (w > 400 && h >= 35 && h <= 160 && y > A_ScreenHeight - 220 && w > bestW) {
                best := hwnd, bestW := w
            }
        }
    }
    DockHwnd := best
    if (best) {
        WinGetPos(&x, &y, &w, &h, best)
        Log("dock hwnd=" best " rect=" x "," y " " w "x" h " class=" WinGetClass(best))
    }
    return best
}

IsFullscreenGame() {
    try {
        hwnd := WinExist("A")
        if !hwnd
            return false
        proc := WinGetProcessName(hwnd)
        if (proc = "explorer.exe" || proc = "Rainmeter.exe" || proc = "Nexus.exe" || proc = "AutoHotkey64.exe")
            return false
        WinGetPos(&x, &y, &w, &h, hwnd)
        return (w >= A_ScreenWidth && h >= A_ScreenHeight)
    } catch {
        return false
    }
}

ShowDock(hwnd) {
    global Hidden
    DllCall("ShowWindow", "Ptr", hwnd, "Int", 8) ; SW_SHOWNA
    DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13) ; TOPMOST|NOMOVE|NOSIZE|NOACTIVATE
    Hidden := false
    Log("show")
}

HideDock(hwnd) {
    global Hidden
    DllCall("ShowWindow", "Ptr", hwnd, "Int", 0) ; SW_HIDE
    Hidden := true
    Log("hide")
}

Tick() {
    global AwaySince, Hidden
    try {
        hwnd := FindDock()
        if !hwnd
            return
        visible := DllCall("IsWindowVisible", "Ptr", hwnd)
        if IsFullscreenGame() {
            if visible
                HideDock(hwnd)
            AwaySince := 0
            return
        }
        MouseGetPos(&mx, &my)
        WinGetPos(&dx, &dy, &dw, &dh, hwnd)
        overDock := (mx >= dx && mx <= dx + dw && my >= dy - 6 && my <= A_ScreenHeight)
        atEdge := (my >= A_ScreenHeight - 4)
        if (atEdge || overDock) {
            AwaySince := 0
            if !visible
                ShowDock(hwnd)
        } else {
            if !AwaySince
                AwaySince := A_TickCount
            else if (A_TickCount - AwaySince > 2500 && visible)
                HideDock(hwnd)
        }
    } catch as e {
        Log("tick error " e.Message)
    }
}

Log("start")
SetTimer(Tick, 200)
