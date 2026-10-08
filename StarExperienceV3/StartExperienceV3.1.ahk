#NoTrayIcon
#SingleInstance Force


; ============================
;  RUTAS Y ENTORNO
; ============================
sysDrive     := EnvGet("SystemDrive")
customPath   := sysDrive "\WSCore"
components   := customPath "\Components"
logoPath     := components "\Visuals\Logo\logo.png"
depsPath     := customPath "\Dependencies"
windir       := EnvGet("windir")
programFiles := EnvGet("ProgramFiles")
programFilesX86 := EnvGet("ProgramFiles(x86)")
if (programFilesX86 = "")
    programFilesX86 := programFiles ; Fallback para x86 puro

appData      := EnvGet("APPDATA")
userName     := EnvGet("USERNAME")
localApp     := EnvGet("LOCALAPPDATA")
tempDir      := EnvGet("TEMP")
programData  := EnvGet("PROGRAMDATA")
sysRoot      := EnvGet("SystemRoot")
logsDir      := customPath "\Logs"
logFile      := logsDir "\StarExperience_Log.txt"
; NSudoLC v9.0 requiere NSudoAPI.dll, NSudoDM.dll y NSudo.json en la misma carpeta
nsudo        := components "\Hooks\NSudo\NSudoLC.exe"

; Asegurar carpeta de Logs e inicializar archivo
if !DirExist(logsDir)
    DirCreate(logsDir)
if FileExist(logFile)
    FileDelete(logFile)

LogMsg(process, status, msg) {
    global logFile
    timeStamp := A_YYYY "-" A_MM "-" A_DD " " A_Hour ":" A_Min ":" A_Sec
    FileAppend(timeStamp " | [" process "] | [" status "] | " msg "`n", logFile)
}

LogMsg("INIT", "START", "=== LOG DE INSTALACION STAREXPERIENCE V3 ===")

; ============================
;  AUTO-ELEVACIÓN
; ============================
if !A_IsAdmin {
    LogMsg("ELEVATION", "INFO", "Reiniciando script con privilegios de Administrador...")
    Run '*RunAs "' A_ScriptFullPath '"'
    ExitApp
}

; Aplicar al usuario real que ha iniciado sesión
try {
    RegWrite(
        "1",
        "REG_SZ",
        "HKCU\Control Panel\Desktop",
        "AutoEndTasks"
    )
    LogMsg("PRESETUP", "OK", "HKCU AutoEndTasks configurado a 1")
} catch as e {
    LogMsg("PRESETUP", "ERROR", "Fallo al configurar HKCU AutoEndTasks: " e.Message)
}


; ============================
;  HELPERS
; ============================
; Determinar ruta correcta de System32 (evitar redirección SysWOW64 en x64)
sys32 := (FileExist(A_WinDir "\SysNative")) ? A_WinDir "\SysNative" : A_WinDir "\System32"

; Función para ejecución con privilegios máximos (TrustedInstaller)
RunTI(cmd) {
    global nsudo
    cleanCmd := cmd
    
    ; 1. Resolver comandos de sistema de forma atómica (AHK v2 syntax: m["name"])
    if RegExMatch(cmd, "i)^(?<exe>regedit|reg|dism|schtasks|bcdedit|powercfg|msiexec|xcopy|rundll32)(\.exe)?(?<args>.*)$", &m) {
        if (m["exe"] = "regedit")
            cleanCmd := A_WinDir "\regedit.exe" m["args"]
        else
            cleanCmd := A_WinDir "\System32\" m["exe"] ".exe" m["args"]
    }

    ; 2. Ejecutar con NSudo o CMD (Sintaxis simplificada del Paso 480 - Status 0)
    if FileExist(nsudo)
        fullCmd := '"' nsudo '" -U:T -P:E -Wait ' A_ComSpec ' /c "' cleanCmd '"'
    else
        fullCmd := A_ComSpec ' /c "' cleanCmd '"'
    
    try {
        exitCode := RunWait(fullCmd, , "Hide")
    } catch {
        exitCode := -1
    }
    statusStr := (exitCode = 0) ? "OK" : "ERROR"
    LogMsg("RunTI", statusStr, "Status: " exitCode " | CMD: " cmd)
    return exitCode
}

; Función para ejecución como Administrador actual
RunAdmin(cmd) {
    cleanCmd := cmd
    
    if RegExMatch(cmd, "i)^(?<exe>regedit|reg|dism|schtasks|bcdedit|powercfg|msiexec|xcopy|rundll32)(\.exe)?(?<args>.*)$", &m) {
        if (m["exe"] = "regedit")
            cleanCmd := A_WinDir "\regedit.exe" m["args"]
        else
            cleanCmd := A_WinDir "\System32\" m["exe"] ".exe" m["args"]
    }

    ; Sintaxis simple para CMD (User), funciona con Status 0
    fullCmd := A_ComSpec ' /c "' cleanCmd '"'
    try {
        exitCode := RunWait(fullCmd, , "Hide")
    } catch {
        exitCode := -1
    }
    statusStr := (exitCode = 0) ? "OK" : "ERROR"
    LogMsg("RunAdmin", statusStr, "Status: " exitCode " | CMD: " cmd)
    return exitCode
}



ProgressStep := 0
ProgressMaxSteps := 44  ; nº real de fases hasta "Hemos terminado."

UpdateStep(desc := "") {
    global ProgressStep, ProgressMaxSteps, MyProgress, StepText

    if (desc != "") {
        StepText.Value := desc
        LogMsg("UPDATE_STEP", "PHASE", "[" ProgressStep + 1 "/" ProgressMaxSteps "] " desc)
    }

    ProgressStep += 1

    percent := Round((ProgressStep / ProgressMaxSteps) * 100)

    if (percent > 100 || desc = "Hemos terminado.")
        percent := 100

    MyProgress.Value := percent
    Sleep 2500  ; tiempo para leer el mensaje antes de seguir con la fase
}


; ==========================================================
;  WINSLIM 11 - GDI+ PILL PROGRESS ENGINE
; ==========================================================

global WS_GuiCleaned := false
global WS_GuiClosing := false
global WS_GdipToken := 0
global WinSlimWaveDotsTimer := ""

if !Gdip_Startup(&WS_GdipToken) {
    ; Si GDI+ fallara, la GUI no podría usar la barra redondeada.
    ; En Windows 10/11 normal no debería fallar.
    LogMsg("GDI+", "ERROR", "No se pudo iniciar GDI+ para la barra de progreso WinSlim.")
    MsgBox("No se pudo iniciar GDI+ para la barra de progreso WinSlim.")
    ExitApp
} else {
    LogMsg("GDI+", "OK", "GDI+ iniciado correctamente. Token: " WS_GdipToken)
}

OnExit(WinSlimGuiCleanup)
 
class GdiPillProgress {
    __New(gui, x, y, w, h) {
        this.gui := gui
        this.x := x
        this.y := y
        this.w := w
        this.h := h
        this._value := 0
        this.hbm := 0

        this.Pic := gui.AddPicture("x" x " y" y " w" w " h" h)
        this.Draw()
    }

    Value {
        get => this._value
        set {
            value := Max(0, Min(100, value))
            this._value := value
            this.Draw()
        }
    }

    Draw() {
        global WS_GuiClosing

        if WS_GuiClosing
            return

        w := this.w
        h := this.h
        value := this._value

        pBitmap := Gdip_CreateBitmap(w, h)
        if !pBitmap
            return

        g := Gdip_GraphicsFromImage(pBitmap)
        if !g {
            Gdip_DisposeImage(pBitmap)
            return
        }

        Gdip_SetSmoothingMode(g, 4)
        Gdip_GraphicsClear(g, 0x00000000)

        ; Fondo de barra
        trackBrush := Gdip_BrushCreateSolid(0xFF222222)
        Gdip_FillRoundedRectangle(g, trackBrush, 0, 0, w, h, h / 2)
        Gdip_DeleteBrush(trackBrush)

        ; Relleno verde
        fillW := Round(w * value / 100)

        if (fillW > 0) {
            fillBrush := Gdip_BrushCreateSolid(0xFF00FF00)

            if (fillW >= w - 1) {
                ; Al 100%, toda la barra redondeada.
                Gdip_FillRoundedRectangle(g, fillBrush, 0, 0, w, h, h / 2)
            } else if (fillW <= h) {
                ; Progreso muy pequeño: píldora pequeña.
                Gdip_FillRoundedRectangle(g, fillBrush, 0, 0, fillW, h, Min(fillW / 2, h / 2))
            } else {
                ; Progreso normal:
                ; izquierda redondeada, extremo derecho recto.
                Gdip_FillEllipse(g, fillBrush, 0, 0, h, h)
                Gdip_FillRectangle(g, fillBrush, h / 2, 0, fillW - (h / 2), h)
            }

            ; Brillo superior sutil
            glowBrush := Gdip_BrushCreateSolid(0x22FFFFFF)

            if (fillW >= w - 1) {
                Gdip_FillRoundedRectangle(g, glowBrush, 2, 2, w - 4, Round(h * 0.34), Round(h * 0.17))
            } else if (fillW > 8) {
                Gdip_FillRectangle(g, glowBrush, 6, 2, Max(1, fillW - 10), Round(h * 0.30))
            }

            Gdip_DeleteBrush(glowBrush)
            Gdip_DeleteBrush(fillBrush)
        }

        hbmNew := Gdip_CreateHBITMAPFromBitmap(pBitmap)
        oldHbm := this.hbm

        if hbmNew {
            this.Pic.Value := "HBITMAP:" hbmNew
            this.hbm := hbmNew
        }

        if oldHbm
            DeleteObject(oldHbm)

        Gdip_DeleteGraphics(g)
        Gdip_DisposeImage(pBitmap)
    }

    Dispose() {
        try this.Pic.Value := ""

        if this.hbm {
            DeleteObject(this.hbm)
            this.hbm := 0
        }
    }
}

WinSlimGuiCleanup(*) {
    global WS_GuiCleaned, WS_GuiClosing, WS_GdipToken, MyProgress, WinSlimWaveDotsTimer

    if WS_GuiCleaned
        return

    WS_GuiCleaned := true
    WS_GuiClosing := true

    try SetTimer(WinSlimWaveDotsTimer, 0)
    try MyProgress.Dispose()

    if WS_GdipToken {
        Gdip_Shutdown(WS_GdipToken)
        WS_GdipToken := 0
        LogMsg("GDI+", "INFO", "GDI+ finalizado correctamente.")
    }
}

; ==========================================================
;  FUNCIONES GDI+
; ==========================================================

Gdip_Startup(&token) {
    token := 0

    si := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("UInt", 1, si, 0)

    status := DllCall(
        "gdiplus\GdiplusStartup",
        "Ptr*", &token,
        "Ptr", si.Ptr,
        "Ptr", 0,
        "UInt"
    )

    return (status = 0)
}

Gdip_Shutdown(token) {
    if token
        DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
}

Gdip_CreateBitmap(w, h) {
    pBitmap := 0

    status := DllCall(
        "gdiplus\GdipCreateBitmapFromScan0",
        "Int", w,
        "Int", h,
        "Int", 0,
        "Int", 0x26200A,
        "Ptr", 0,
        "Ptr*", &pBitmap,
        "UInt"
    )

    return (status = 0) ? pBitmap : 0
}

Gdip_GraphicsFromImage(pBitmap) {
    g := 0

    status := DllCall(
        "gdiplus\GdipGetImageGraphicsContext",
        "Ptr", pBitmap,
        "Ptr*", &g,
        "UInt"
    )

    return (status = 0) ? g : 0
}

Gdip_SetSmoothingMode(g, mode) {
    return DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", mode, "UInt")
}

Gdip_GraphicsClear(g, argb) {
    return DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", argb, "UInt")
}

Gdip_BrushCreateSolid(argb) {
    brush := 0

    status := DllCall(
        "gdiplus\GdipCreateSolidFill",
        "UInt", argb,
        "Ptr*", &brush,
        "UInt"
    )

    return (status = 0) ? brush : 0
}

Gdip_DeleteBrush(brush) {
    if brush
        return DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush, "UInt")
}

Gdip_FillRectangle(g, brush, x, y, w, h) {
    if (!g || !brush || w <= 0 || h <= 0)
        return

    return DllCall(
        "gdiplus\GdipFillRectangle",
        "Ptr", g,
        "Ptr", brush,
        "Float", x,
        "Float", y,
        "Float", w,
        "Float", h,
        "UInt"
    )
}

Gdip_FillEllipse(g, brush, x, y, w, h) {
    if (!g || !brush || w <= 0 || h <= 0)
        return

    return DllCall(
        "gdiplus\GdipFillEllipse",
        "Ptr", g,
        "Ptr", brush,
        "Float", x,
        "Float", y,
        "Float", w,
        "Float", h,
        "UInt"
    )
}

Gdip_FillRoundedRectangle(g, brush, x, y, w, h, r) {
    if (!g || !brush || w <= 0 || h <= 0)
        return

    r := Min(r, w / 2, h / 2)

    if (r < 1) {
        return Gdip_FillRectangle(g, brush, x, y, w, h)
    }

    pPath := Gdip_CreateRoundedRectPath(x, y, w, h, r)

    if pPath {
        DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", pPath, "UInt")
        Gdip_DeletePath(pPath)
    }
}

Gdip_CreateRoundedRectPath(x, y, w, h, r) {
    pPath := 0

    status := DllCall(
        "gdiplus\GdipCreatePath",
        "Int", 0,
        "Ptr*", &pPath,
        "UInt"
    )

    if (status != 0 || !pPath)
        return 0

    d := r * 2

    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x,     "Float", y,     "Float", d, "Float", d, "Float", 180, "Float", 90, "UInt")
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x+w-d, "Float", y,     "Float", d, "Float", d, "Float", 270, "Float", 90, "UInt")
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x+w-d, "Float", y+h-d, "Float", d, "Float", d, "Float", 0,   "Float", 90, "UInt")
    DllCall("gdiplus\GdipAddPathArc", "Ptr", pPath, "Float", x,     "Float", y+h-d, "Float", d, "Float", d, "Float", 90,  "Float", 90, "UInt")
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", pPath, "UInt")

    return pPath
}

Gdip_DeletePath(pPath) {
    if pPath
        return DllCall("gdiplus\GdipDeletePath", "Ptr", pPath, "UInt")
}

Gdip_CreateHBITMAPFromBitmap(pBitmap) {
    hbm := 0

    status := DllCall(
        "gdiplus\GdipCreateHBITMAPFromBitmap",
        "Ptr", pBitmap,
        "Ptr*", &hbm,
        "UInt", 0x00000000,
        "UInt"
    )

    return (status = 0) ? hbm : 0
}

Gdip_DeleteGraphics(g) {
    if g
        return DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g, "UInt")
}

Gdip_DisposeImage(pBitmap) {
    if pBitmap
        return DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap, "UInt")
}

DeleteObject(hObj) {
    if hObj
        return DllCall("gdi32\DeleteObject", "Ptr", hObj)
}

; ============================
;  GUI FULLSCREEN
; ============================
ScreenW := A_ScreenWidth
ScreenH := A_ScreenHeight

; Ventana completamente sólida, sin transparencia, sin interacción, sin barra, sin nada.
; Método original WinSlim 10 conservado.
MyGui := Gui("+AlwaysOnTop -Caption +ToolWindow +Owner +E0x20 -DPIScale")
MyGui.BackColor := "000000"   ; Negro opaco 100%

; Mostrar ventana inmediatamente sin fades ni transparencias
MyGui.Show("x0 y0 w" ScreenW " h" ScreenH " NA")
hwnd := MyGui.Hwnd

; Fuerza opacidad absoluta (255)
WinSetTransparent(255, "ahk_id " hwnd)

; Fuentes WinSlim 11
FontDisplay := "Segoe UI Variable Display"
FontText    := "Segoe UI Variable Text"

; LOGO
LogoW := Round(ScreenW * 0.27)
LogoH := Round(LogoW * 0.28)
LogoX := (ScreenW - LogoW)//2
LogoY := Round(ScreenH * 0.09)

if FileExist(logoPath)
    MyGui.AddPicture("x" LogoX " y" LogoY " w" LogoW " h" LogoH " BackgroundTrans", logoPath)

; TEXTOS SUPERIORES
Sep1 := Round(ScreenH * 0.06)
yOffset := LogoY + LogoH + Sep1

MyGui.SetFont("s" Round(ScreenH*0.062/2) " Bold cFFFFFF", FontDisplay)
MyGui.AddText("x0 y" yOffset " w" ScreenW " Center BackgroundTrans", "Optimizando tu experiencia en WinSlim")
yOffset += Round(ScreenH * 0.082)

MyGui.SetFont("s" Round(ScreenH*0.049/2) " Bold cFFFFFF", FontText)
MyGui.AddText("x0 y" yOffset " w" ScreenW " Center BackgroundTrans", "Esto puede llevar unos minutos...")
yOffset += Round(ScreenH * 0.062)

MyGui.AddText("x0 y" yOffset " w" ScreenW " Center BackgroundTrans", " ")
yOffset += Round(ScreenH * 0.03)

MyGui.SetFont("s" Round(ScreenH*0.040/2) " Bold cAAAAAA", FontText)
MyGui.AddText("x0 y" yOffset " w" ScreenW " Center BackgroundTrans", "(Tu PC se reiniciará cuando el proceso termine).")

yOffset += Round(ScreenH * 0.15)

; BARRA MODERNA REDONDEADA
ProgW := Round(ScreenW * 0.788)
ProgH := Round(ScreenH * 0.044)
ProgX := (ScreenW - ProgW)//2

; Compatible con tu UpdateStep():
; MyProgress.Value := percent
MyProgress := GdiPillProgress(MyGui, ProgX, yOffset, ProgW, ProgH)

; TEXTO BAJO BARRA
yOffset += ProgH + Round(ScreenH * 0.065)
MyGui.SetFont("s" Round(ScreenH*0.041/2) " Bold cFFFFFF", FontText)
StepText := MyGui.AddText("x0 y" yOffset " w" ScreenW " Center BackgroundTrans", "Preparando entorno...")

; ==============================
;  ANIMACIÓN DE PUNTOS "WAVE BOUNCE" - WINSLIM 11
; ==============================
dotCount := 5
dotSize := Round(ScreenH * 0.014)
dotSpacing := Round(dotSize * 1.45)
dotBoxH := Round(dotSize * 3.6)
dotAmp := Round(dotSize * 0.90)

dots := []

; Separación vertical respecto al texto inferior
dotAreaY := yOffset + Round(ScreenH * 0.085)

; Alias de compatibilidad: más abajo el bloque de Thorium usa dotYBase.
dotYBase := dotAreaY

dotXStart := (ScreenW - (((dotSize + dotSpacing) * dotCount) - dotSpacing)) // 2

MyGui.SetFont("s" dotSize " Bold c333333", FontText)

Loop dotCount {
    x := dotXStart + (A_Index - 1) * (dotSize + dotSpacing)

    ; Caja alta para que el rebote no se corte
    dots.Push(MyGui.AddText("x" x " y" dotAreaY " w" dotSize " h" dotBoxH " Center BackgroundTrans", "●"))
}

wavePhase := 0

; Color independiente del rebote:
; recorrido zig-zag 1 -> 2 -> 3 -> 4 -> 5 -> 4 -> 3 -> 2
; No altera la altura del wave-bounce.
colorTick := 0
colorIndex := 1
colorDir := 1

; Cuanto mayor, más lenta la transición de color.
colorEvery := 13

; Callback persistente para evitar warning de variable local al compilar.
WinSlimWaveDotsTimer := WaveDotsAnimation.Bind()
SetTimer(WinSlimWaveDotsTimer, 45)

Sleep 3000 ; espera inicial

; ==========================================================
;  ANIMACIÓN WAVE-BOUNCE + COLOR ZIG-ZAG
; ==========================================================

WaveDotsAnimation(*) {
    global wavePhase, dots, dotAreaY, dotAmp, dotSize, FontText, WS_GuiClosing
    global colorTick, colorIndex, colorDir, colorEvery

    if WS_GuiClosing
        return

    ; Movimiento wave-bounce lento
    wavePhase += 0.115

    ; Color zig-zag lento independiente del rebote
    colorTick += 1

    if (colorTick >= colorEvery) {
        colorTick := 0
        colorIndex += colorDir

        if (colorIndex >= dots.Length) {
            colorIndex := dots.Length
            colorDir := -1
        } else if (colorIndex <= 1) {
            colorIndex := 1
            colorDir := 1
        }
    }

    Loop dots.Length {
        i := A_Index - 1

        ; Desfase secuencial entre puntos para formar una ola suave
        phase := wavePhase - (i * 0.82)

        ; Rebote vertical: sube y baja sin caer por debajo de la base
        power := Abs(Sin(phase))
        bounce := -Round(power * dotAmp)

        ; Color zig-zag independiente del rebote
        distance := Abs(A_Index - colorIndex)

        if (distance = 0) {
            dots[A_Index].SetFont("s" dotSize " Bold c00FF00", FontText)
        } else if (distance = 1) {
            dots[A_Index].SetFont("s" dotSize " Bold cFFFFFF", FontText)
        } else {
            dots[A_Index].SetFont("s" dotSize " Bold c333333", FontText)
        }

        dots[A_Index].Move(, dotAreaY + bounce)
    }
}

Sleep 3000 ; espera inicial

; Desbloquear archivos de WSCore para evitar advertencias de seguridad
RunAdmin('powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem `'C:\WSCore`' -Recurse -File | Unblock-File"')

; ==========================================================
;   FASE BACKEND - REG, DEFENDER, BOOT, POWERPLAN, NET, ETC
; ==========================================================

; --- REG principal ---
UpdateStep("Aplicando Optimizaciones en el registro base... (WinSlim BrainBoost® Engine)")
RunTI('reg import "' components '\Hooks\REGops\Reg-ops.reg"')
RunTI('regedit /s "' components '\Hooks\REGops\Reg-ops.reg"')

; --- Timers y TSC / boot (El sistema lo gestiona automaticamente, solo eliminamos los conflictos) ---
UpdateStep("Optimizando temporizadores del sistema y Kernel... (WinSlim BrainBoost® Engine)")
RunTI('bcdedit /deletevalue useplatformclock 2>nul')
RunTI('bcdedit /deletevalue useplatformtick 2>nul')
RunTI('bcdedit /deletevalue tscsyncpolicy 2>nul')
RunTI('bcdedit /deletevalue disabledynamictick 2>nul')
RunTI('bcdedit /set hypervisorlaunchtype off 2>nul')
RunTI('bcdedit /set disabledynamictick yes 2>nul')
RunTI('bcdedit /set nointegritychecks yes 2>nul')

; --- Power plan WinSlim Boost ---
UpdateStep("Activando plan de energía WinSlim Boost®...")
RunTI('powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61')
RunTI('powercfg -delete a9c34a38-bef0-42b4-ab79-fc25b39377e5')
RunTI('powercfg -import "' components '\PowerPlan\WinSlimBoost.pow" a9c34a38-bef0-42b4-ab79-fc25b39377e5')
RunTI('powercfg -setactive a9c34a38-bef0-42b4-ab79-fc25b39377e5')

; --- Default user hive ---
UpdateStep("Aplicando optimizaciones del registro al usuario predeterminado... (WinSlim BrainBoost® Engine)")
RunAdmin('reg load HKU\DefUser "' sysDrive '\Users\Default\NTUSER.DAT"')

; Adaptamos dinámicamente el .reg para que apunte a DefUser
psRegFix := "Get-Content -Path '" components "\Hooks\REGops\Reg-ops.reg' | ForEach-Object { $_ -replace '\[HKEY_CURRENT_USER', '[HKEY_USERS\DefUser' } | Set-Content -Path '" tempDir "\DefUser-ops.reg' -Encoding Unicode"
RunWait('powershell.exe -NoProfile -Command "' psRegFix '"', , "Hide")

RunAdmin('regedit /s "' tempDir '\DefUser-ops.reg"')
RunAdmin('reg unload HKU\DefUser')
RunAdmin('del /f /q "' tempDir '\DefUser-ops.reg"')

; --- Reg redundante usuario actual ---
UpdateStep("Replicando optimizaciones al usuario actual... (WinSlim BrainBoost® Engine)")
RunAdmin('regedit /s "' components '\Hooks\REGops\Reg-ops.reg"')

UpdateStep("Optimizando barra de tareas y efectos visuales... (WinSlim BrainBoost® Engine)")
; Ocultar Searchbox (0=Oculto, 1=Icono, 2=Cuadro)
RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 0 /f')
; Ocultar Task View
RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f')
; Ocultar Chat (Win11) / Meet Now
RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarMn /t REG_DWORD /d 0 /f')
; Ocultar Cortana
RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCortanaButton /t REG_DWORD /d 0 /f')
; Efectos visuales: Optimizado (Custom) para permitir Wallpaper + Suavizado
RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f')
RunAdmin('reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d 2 /f')
RunAdmin('reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f')
RunAdmin('reg add "HKCU\Control Panel\Desktop" /v LogPixels /t REG_DWORD /d 96 /f')

; --- Desactivar telemetría de Windows Search ---
UpdateStep("Desactivando la telemetría del sistema... (WinSlim BrainBoost® Engine)")
RunTI('schtasks /Delete /TN "\Microsoft\Windows\Search\GatherNotifications" /F')
RunTI('schtasks /Delete /TN "\Microsoft\Windows\Search\GatherSearchOperatorTelemetry" /F')
RunTI('schtasks /Delete /TN "\Microsoft\Windows\Search\WindowsSearch" /F')
RunTI('schtasks /Delete /TN "\Microsoft\Windows\Search\DataCollectionTask" /F')

; --- Políticas para desactivar búsqueda web, indexación y Cortana ---
RunTI('reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v DisableWebSearch /t REG_DWORD /d 1 /f')
RunTI('reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v ConnectedSearchUseWeb /t REG_DWORD /d 0 /f')
RunTI('reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f')
RunTI('reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowSearchToUseLocation /t REG_DWORD /d 0 /f')
RunTI('reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowIndexingEncryptedStoresOrItems /t REG_DWORD /d 0 /f')

; --- Hibernación y Fast Startup ---
UpdateStep("Desactivando hibernación y arranque rápido (mejora la estabilidad del sistema)...")
RunAdmin('powercfg -h off')
RunTI('powercfg.exe /hibernate off')


; --- Algoritmo de Auto PageFile ---
UpdateStep("Optimizando archivo de paginación... (WinSlim BrainBoost® Engine)")
pagefileVbs := components "\Hooks\AutoPageFile\AutoPageFile.vbs"
if FileExist(pagefileVbs) {
    exitCode := RunAdmin('wscript.exe "' pagefileVbs '"')
    if (exitCode = 0)
        LogMsg("AutoPageFile", "OK", "AutoPageFile.vbs ejecutado correctamente")
    else
        LogMsg("AutoPageFile", "ERROR", "AutoPageFile.vbs falló con código " exitCode)
    
    ; Establecer RUN en el registro para ejecutar AutoPageFile.vbs en cada arranque
    RunAdmin('reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "WinSlim_AutoPageFile" /t REG_SZ /d "wscript.exe \"' pagefileVbs '\"" /f')
} else {
    LogMsg("AutoPageFile", "ERROR", "CRÍTICO: AutoPageFile.vbs NO ENCONTRADO en " pagefileVbs)
}
Sleep(2500)

; --- Algoritmo dinámico de SvcHost Split ---
UpdateStep("Optimizando el consumo de RAM de los procesos del sistema... (WinSlim BrainBoost® Engine)")

svcHostSplitCmd := components "\Hooks\SvcHostSplit\SvcHostSplit.cmd"

if FileExist(svcHostSplitCmd) {
    exitCode := RunAdmin('"' svcHostSplitCmd '"')

    if (exitCode = 0) {
        LogMsg("SvcHostSplit", "OK", "SvcHostSplit aplicado correctamente desde: " svcHostSplitCmd)
    } else {
        LogMsg("SvcHostSplit", "ERROR", "SvcHostSplit.cmd falló con código " exitCode)
    }
} else {
    LogMsg("SvcHostSplit", "ERROR", "CRÍTICO: SvcHostSplit.cmd NO ENCONTRADO en " svcHostSplitCmd)
}


; ====================================================================
; --- OPTIMIZACIÓN DE SERVICIOS (WinSlim11 - WSSE Certified V11) ---
; ====================================================================
UpdateStep("Optimizando servicios del sistema... (WinSlim BrainBoost® Engine)")

servicesAuto := [
    "AudioEndpointBuilder", "Audiosrv", "BFE", "BrokerInfrastructure", "camsvc",
    "CDPUserSvc", "CoreMessagingRegistrar", "CryptSvc", "DcomLaunch", "Dhcp",
    "DispBrokerDesktopSvc", "Dnscache", "DPS", "EventLog", "EventSystem",
    "FontCache", "gpsvc", "iphlpsvc", "LanmanServer", "LanmanWorkstation",
    "LSM", "mpssvc", "NlaSvc", "nsi", "Power",
    "ProfSvc", "RpcEptMapper", "RpcSs", "SamSs", "Schedule",
    "SENS", "StateRepository", "SystemEventsBroker", "TextInputManagementService", "Themes",
    "UserManager", "VGAuthService", "VM3DService", "VMTools", "Wcmsvc",
    "Winmgmt", "WlanSvc", "WpnUserService"
]

servicesAutoDelayed := [
    "CDPSvc", "DoSvc", "InventorySvc", "MapsBroker", "sppsvc", "Spooler"
]

servicesManual := [
    "AarSvc", "ADPSvc", "ALG", "AppIDSvc", "Appinfo",
    "AppMgmt", "AppReadiness", "AppXSvc", "ApxSvc", "autotimesvc",
    "AxInstSV", "BcastDVRUserService", "BITS", "BluetoothUserService", "BTAGService",
    "BthAvctpSvc", "bthserv", "CaptureService", "cbdhsvc", "CertPropSvc",
    "ClipSVC", "CloudBackupRestoreSvc", "cloudidsvc", "COMSysApp", "ConsentUxUserSvc",
    "CredentialEnrollmentManagerUserSvc", "CscService", "dcsvc", "defragsvc", "DeviceAssociationBrokerSvc",
    "DeviceAssociationService", "DeviceInstall", "DevicePickerUserSvc", "DevicesFlowUserSvc", "DevQueryBroker",
    "diagsvc", "DisplayEnhancementService", "DmEnrollmentSvc", "dot3svc", "DsmSvc",
    "DsSvc", "EapHost", "EFS", "embeddedmode", "EntAppSvc",
    "fdPHost", "FDResPub", "fhsvc", "FrameServer", "FrameServerMonitor",
    "GameInputSvc", "hidserv", "hpatchmon", "HvHost", "icssvc",
    "IKEEXT", "InstallService", "IpxlatCfgSvc", "KeyIso", "KtmRm",
    "lfsvc", "LicenseManager", "LocalKdc", "LxpSvc", "McmSvc",
    "McpManagementService", "midisrv", "MSiSCSI", "msiserver", "NaturalAuthentication",
    "NcaSvc", "NcbService", "NcdAutoSetup", "Netlogon", "Netman",
    "netprofm", "NetSetupSvc", "NgcCtnrSvc", "NgcSvc", "NPSMSvc",
    "P9RdrService", "PcaSvc", "PeerDistSvc", "PenService", "perceptionsimulation",
    "PerfHost", "PhoneSvc", "pla", "PlugPlay", "PolicyAgent",
    "PrintDeviceConfigurationService", "PrintNotify", "PrintScanBrokerService", "PrintWorkflowUserSvc", "PushToInstall",
    "QWAVE", "RasAuto", "RasMan", "refsdedupsvc", "RmSvc",
    "RpcLocator", "SCardSvr", "ScDeviceEnum", "SCPolicySvc", "SDRSVC",
    "seclogon", "SEMgrSvc", "SensorDataService", "SensorService", "SessionEnv",
    "SharedAccess", "smphost", "SmsRouter", "SNMPTrap", "SSDPSRV",
    "SstpSvc", "StiSvc", "StorSvc", "svsvc", "swprv",
    "TapiSrv", "TermService", "TieringEngineService", "TimeBrokerSvc", "TokenBroker",
    "TroubleshootingSvc", "TrustedInstaller", "UdkUserSvc", "UmRdpService", "UnistoreSvc",
    "upnphost", "UserDataSvc", "UsoSvc", "VaultSvc", "vds",
    "VSS", "W32Time", "WalletService", "WarpJITSvc", "wbengine",
    "WbioSrvc", "wcncsvc", "WdiSystemHost", "WebClient", "webthreatdefsvc",
    "Wecsvc", "WEPHOSTSVC", "WFDSConMgrSvc", "WiaRpc", "WinHttpAutoProxySvc",
    "WinRM", "wisvc", "wlidsvc", "wlpasvc", "WManSvc",
    "wmiApSrv", "WpcMonSvc", "WPDBusEnum", "wuauserv", "WwanSvc",
    "XblAuthManager", "XblGameSave", "XboxGipSvc", "XboxNetApiSvc", "ZTHELPER",
    "GraphicsPerfSvc"
]

servicesDisabled := [
    "AppVClient", "AssignedAccessManagerSvc", "DiagTrack", "DialogBlockingService", "dmwappushservice",
    "DusmSvc", "lltdsvc", "lmhosts", "MessagingService", "MSDTC",
    "MsKeyboardFilter", "NetTcpPortSharing", "RemoteAccess", "RemoteRegistry", "SensrSvc",
    "ShellHWDetection", "shpamsvc", "ssh-agent", "SysMain", "TrkWks",
    "tzautoupdate", "UevAgentService", "vmicguestinterface", "vmicheartbeat", "vmickvpexchange",
    "vmicrdv", "vmicshutdown", "vmictimesync", "vmicvmsession", "vmicvss",
    "WaaSMedicSvc", "WdiServiceHost", "webthreatdefusersvc", "wercplsupport", "WerSvc",
    "WMPNetworkSvc", "WpnService", "WSAIFabricSvc", "WSearch", "PimIndexMaintenanceSvc",
    "FontCache3.0.0.0"
]

; Generar y ejecutar lote de comandos atómicos con privilegios de TrustedInstaller
servicesBatch := tempDir "\WS_Services_Config.cmd"
try FileDelete(servicesBatch)

batchContent := "@echo off`r`n"

; 1. Configurar servicios automáticos (Start=2, DelayedAutoStart=0)
for _, svc in servicesAuto {
    batchContent .= 'sc config "' svc '" start= auto >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v Start /t REG_DWORD /d 2 /f >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v DelayedAutoStart /t REG_DWORD /d 0 /f >nul 2>&1' "`r`n"
}

; 2. Configurar servicios en inicio automático retrasado (Start=2, DelayedAutoStart=1)
for _, svc in servicesAutoDelayed {
    batchContent .= 'sc config "' svc '" start= delayed-auto >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v Start /t REG_DWORD /d 2 /f >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v DelayedAutoStart /t REG_DWORD /d 1 /f >nul 2>&1' "`r`n"
}

; 3. Configurar servicios manuales (Start=3, DelayedAutoStart=0)
for _, svc in servicesManual {
    batchContent .= 'sc config "' svc '" start= demand >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v Start /t REG_DWORD /d 3 /f >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v DelayedAutoStart /t REG_DWORD /d 0 /f >nul 2>&1' "`r`n"
}

; Parámetro especial para servicio de geolocalización (lfsvc)
batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\lfsvc\Service\Configuration" /v Status /t REG_DWORD /d 1 /f >nul 2>&1' "`r`n"

; 4. Desactivar y detener servicios innecesarios (Start=4, DelayedAutoStart=0)
for _, svc in servicesDisabled {
    batchContent .= 'sc stop "' svc '" >nul 2>&1' "`r`n"
    batchContent .= 'sc config "' svc '" start= disabled >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v Start /t REG_DWORD /d 4 /f >nul 2>&1' "`r`n"
    batchContent .= 'reg add "HKLM\SYSTEM\CurrentControlSet\Services\' svc '" /v DelayedAutoStart /t REG_DWORD /d 0 /f >nul 2>&1' "`r`n"
}

FileAppend(batchContent, servicesBatch, "CP0")

if FileExist(servicesBatch) {
    exitCode := RunTI('"' servicesBatch '"')
    if (exitCode = 0) {
        LogMsg("Services", "OK", "Configuración de servicios aplicada correctamente (227 servicios sincronizados con Reg-ops.reg).")
    } else {
        LogMsg("Services", "WARN", "Configuración de servicios finalizó con código " exitCode)
    }
    try FileDelete(servicesBatch)
} else {
    LogMsg("Services", "ERROR", "CRÍTICO: No se pudo generar " servicesBatch)
}




; ========================================================================
; --- WinSlim BrainBoost® Network Engine (Gaming + Throughput Balanced) ---
; Objetivo: ping estable, máximo throughput por Ethernet, navegación rápida,
;           torrents/updates sin penalizar ancho de banda ni compatibilidad.
; ========================================================================

UpdateStep("Aplicando optimizaciones de red... (WinSlim BrainBoost® Engine)")


; ------------------------------------------------------------------------
; TCP/IP STACK — THROUGHPUT Y COMPATIBILIDAD
; ------------------------------------------------------------------------

; AutoTuning Normal:
; Permite que Windows adapte dinámicamente la ventana de recepción TCP.
; Es el valor adecuado para navegación, descargas, torrents y conexiones rápidas.
;
; ScalingHeuristics Disabled:
; Impide que Windows reduzca automáticamente el nivel de AutoTuning debido
; a heurísticas antiguas de compatibilidad.
RunTI('powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-NetTCPSetting -SettingName Internet -AutoTuningLevelLocal Normal -ScalingHeuristics Disabled -ErrorAction SilentlyContinue"')


; TCP Fast Open:
; Puede reducir el tiempo de establecimiento de conexiones TCP compatibles.
;
; Fast Open Fallback:
; Si un servidor, router, firewall o ISP no gestiona correctamente TFO,
; Windows vuelve automáticamente al establecimiento TCP convencional.
RunAdmin('netsh int tcp set global fastopen=enabled')
RunAdmin('netsh int tcp set global fastopenfallback=enabled')


; ECN y TCP Timestamps no se fuerzan.
;
; Motivo:
; Sus valores predeterminados pueden variar según la versión de Windows,
; el perfil TCP y las capacidades de la conexión. Forzarlos globalmente no
; garantiza menor latencia y puede limitar futuras mejoras del stack TCP.


; ------------------------------------------------------------------------
; OFFLOADS GLOBALES — THROUGHPUT Y BAJA CARGA DE CPU
; ------------------------------------------------------------------------
; RSS Enabled:
; Distribuye el procesamiento de recepción entre varios procesadores.
;
; RSC Enabled:
; Agrupa segmentos recibidos y reduce interrupciones, DPC y carga de CPU.
; Se mantiene activo en el perfil equilibrado para no penalizar throughput.
RunTI('powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-NetOffloadGlobalSetting -ReceiveSideScaling Enabled -ReceiveSegmentCoalescing Enabled -ErrorAction SilentlyContinue"')


; ------------------------------------------------------------------------
; OFFLOADS POR ADAPTADOR FÍSICO
; ------------------------------------------------------------------------

; Habilitar RSS en todos los adaptadores físicos compatibles.
RunTI('powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Enable-NetAdapterRss -NoRestart -ErrorAction SilentlyContinue"')

; Habilitar RSC en todos los adaptadores físicos compatibles.
RunTI('powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Enable-NetAdapterRsc -NoRestart -ErrorAction SilentlyContinue"')

; Habilitar Checksum Offload.
; Reduce carga de CPU y permite el funcionamiento correcto de otros offloads.
RunTI('powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Enable-NetAdapterChecksumOffload -NoRestart -ErrorAction SilentlyContinue"')


; ------------------------------------------------------------------------
; AHORRO ENERGÉTICO DE ETHERNET
; ------------------------------------------------------------------------

; Deshabilitar Energy Efficient Ethernet mediante su palabra de registro
; estandarizada cuando el controlador la exponga.
;
; No se utiliza Disable-NetAdapterPowerManagement porque desactivaría también
; funciones como Wake-on-LAN, ARP/NS Offload, suspensión selectiva y otras
; capacidades cuya disponibilidad depende del equipo.
RunTI("powershell -NoProfile -ExecutionPolicy Bypass -Command `"Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object { Set-NetAdapterAdvancedProperty -Name $_.Name -RegistryKeyword '*EEE' -RegistryValue 0 -NoRestart -ErrorAction SilentlyContinue }`"")

; ------------------------------------------------------------------------
; MMCSS / NETWORK THROTTLING
; ------------------------------------------------------------------------

RunAdmin('reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d 4294967295 /f')


; ------------------------------------------------------------------------
; UX DE RED — SIN VENTANA DE NUEVA RED
; ------------------------------------------------------------------------

; Evita que Windows muestre la ventana de detección/configuración al conectar
; una red nueva. No modifica el rendimiento ni la pila de red.
RunTI('reg add "HKLM\System\CurrentControlSet\Control\Network" /v "NewNetworkWindowOff" /t REG_DWORD /d 1 /f')


; ------------------------------------------------------------------------
; BINDINGS DE RED NO NECESARIOS
; ------------------------------------------------------------------------
; Microsoft Network Adapter Multiplexor Protocol:
; Componente utilizado para escenarios de agrupación de adaptadores.
;
; No es necesario en un PC doméstico/gaming convencional que no utilice
; NIC Teaming. Se mantienen intactos IPv4, IPv6, descubrimiento de red
; y componentes SMB para preservar compatibilidad.
;
; Se aplica únicamente a adaptadores físicos activos.
RunTI("powershell -NoProfile -ExecutionPolicy Bypass -Command `"$adapters = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -ne 'Disabled' }; foreach ($a in $adapters) { Disable-NetAdapterBinding -Name $a.Name -ComponentID 'ms_implat' -Confirm:$false -ErrorAction SilentlyContinue | Out-Null }`"")


; ------------------------------------------------------------------------
; FINALIZACIÓN
; ------------------------------------------------------------------------

; Limpiar caché DNS
RunAdmin('ipconfig /flushdns')





; --- Desactivar escaneos programados Defender ---
UpdateStep("Optimizando el antivirus Defender (Menor impacto en el rendimiento)...")
RunTI('schtasks /Change /TN "\Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan" /Disable')
RunTI('schtasks /Change /TN "\Microsoft\Windows\Windows Defender\Windows Defender Verification" /Disable')

; --- Limpieza de tareas programadas innecesarias (Integrado) ---
UpdateStep("Limpiando tareas programadas innecesarias...")
extraTasks := [
    "Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "Microsoft\Windows\Application Experience\StartupAppScan",
    "Microsoft\Windows\Autochk\Proxy",
    "Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "Microsoft\Windows\DiskFootprint\Diagnostics",
    "Microsoft\Windows\FileHistory\File History (maintenance mode)",
    "Microsoft\Windows\Maintenance\WinSAT",
    "Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem",
    "Microsoft\Windows\Shell\FamilySafetyMonitor",
    "Microsoft\Windows\Speech\SpeechModelDownloadTask",
    "Microsoft\Windows\Windows Error Reporting\QueueReporting",
    "Microsoft\Windows\WorkFolders\WorkFolders Maintenance Work",
    "Microsoft\Windows\UpdateOrchestrator\ReportPolicies",
    "Microsoft\Windows\UpdateOrchestrator\Schedule Scan"
]

for _, task in extraTasks {
    RunTI('schtasks /Change /TN "' task '" /Disable')
}

; Eliminación de tareas de EdgeUpdate (Precisión quirúrgica + Genéricas)
RunTI('schtasks /Delete /TN "MicrosoftEdgeUpdateTaskMachineUA{DF5659E9-42B8-432F-958D-509265A5049D}" /F')
RunTI('schtasks /Delete /TN "MicrosoftEdgeUpdateTaskMachineCore{B0AA8BC4-E0C1-4A51-84AA-E552C39616BA}" /F')
RunTI('schtasks /Delete /TN "\MicrosoftEdgeUpdateTaskMachineCore" /F')
RunTI('schtasks /Delete /TN "\MicrosoftEdgeUpdateTaskMachineUA" /F')

; Fallback genérico simplificado (sin caracteres problemáticos para el compilador)
RunTI("powershell -Command `"Get-ScheduledTask -TaskName MicrosoftEdgeUpdateTaskMachine* | Unregister-ScheduledTask -Confirm:`$false`"")



; ==========================================================
;   DEPENDENCIAS (.NET, VC++, DX, JAVA)
; ==========================================================
UpdateStep("Instalando dependencias .NET...")
RunAdmin('"' depsPath '\NDP481-x86-x64-AllOS-ENU.exe" /q /norestart')

UpdateStep("Instalando .NET Framework 3.5...")
RunAdmin('DISM /Online /Enable-Feature /FeatureName:NetFx3 /All /Source:' depsPath '\sxs\ /LimitAccess /Quiet /NoRestart')

UpdateStep("Instalando todos los Visual C++ (x86)...")
RunAdmin('"' depsPath '\vcredist2005_x86.exe" /q')
RunAdmin('"' depsPath '\vcredist2008_x86.exe" /q')
RunAdmin('"' depsPath '\vcredist2010_x86.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2012_x86.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2013_x86.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2015_2017_2019_2022_x86.exe" /quiet /norestart')

UpdateStep("Instalando todos los Visual C++ (x64)...")
RunAdmin('"' depsPath '\vcredist2005_x64.exe" /q')
RunAdmin('"' depsPath '\vcredist2008_x64.exe" /q')
RunAdmin('"' depsPath '\vcredist2010_x64.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2012_x64.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2013_x64.exe" /quiet /norestart')
RunAdmin('"' depsPath '\vcredist2015_2017_2019_2022_x64.exe" /quiet /norestart')

UpdateStep("Instalando .NET Desktop Runtime 8.0, 9.0 y 10.0...")
RunAdmin('"' depsPath '\runtime-8.0.26x64.exe" /install /quiet /norestart')
RunAdmin('"' depsPath '\runtime-9.0.10x64.exe" /install /quiet /norestart')
RunAdmin('"' depsPath '\runtime-10.0.7x64.exe" /install /quiet /norestart')

UpdateStep("Instalando librerias DirectX necesarias para gaming...")
RunAdmin('"' depsPath '\DXSETUP.exe" /silent')

UpdateStep("Instalando Java de 64 bits...")
RunAdmin('"' depsPath '\Java_x64.exe" /s INSTALL_SILENT=Enable AUTO_UPDATE=Disable REBOOT=Disable')

UpdateStep("Limpiando paquetes de dependencias instaladas...")
if DirExist(depsPath) {
    RunAdmin('rd /s /q "' depsPath '"')
    DirCreate(depsPath)
    LogMsg("Dependencies", "OK", "Contenido de la carpeta Dependencies borrado correctamente.")
}



; ==========================================================
; Ajuste de brillo de pantalla (Twinkle Tray)
; ==========================================================

UpdateStep("Instalando herramienta de ajuste de brillo (Twinkle Tray)...")

resDir := components "\Bright\"
brightInstaller := ""

if FileExist(resDir "Bright.exe") {
    brightInstaller := resDir "Bright.exe"
} else if FileExist(A_ScriptDir "\Bright.exe") {
    brightInstaller := A_ScriptDir "\Bright.exe"
}

if (brightInstaller != "") {
    LogMsg("TwinkleTray", "INFO", "Instalando Twinkle Tray desde: " brightInstaller)

    ; Ejecutar el instalador directamente, sin pasarlo por cmd.exe
    try {
        exitCode := RunWait('"' brightInstaller '" /S', , "Hide")
    } catch as e {
        exitCode := -1
        LogMsg("TwinkleTray", "ERROR", "Excepción instalando Twinkle Tray: " e.Message)
    }

    LogMsg("TwinkleTray", "INFO", "Instalador Twinkle Tray finalizado con código: " exitCode)

    ; Si el instalador intenta abrir Twinkle Tray al terminar y crashea,
    ; lo cerramos limpiamente
    Sleep 1500

    try ProcessClose("Twinkle Tray.exe")
    try ProcessClose("TwinkleTray.exe")
} else {
    LogMsg("TwinkleTray", "WARN", "AVISO: No se encontró Bright.exe ni en " resDir " ni en " A_ScriptDir)
}


UpdateStep("Configurando Twinkle Tray...")

twinkleExe := localApp "\Programs\twinkle-tray\Twinkle Tray.exe"

; Esperar unos segundos por si el instalador tarda en crear la carpeta
Loop 20 {
    if FileExist(twinkleExe)
        break

    Sleep 500
}

if FileExist(twinkleExe) {
    ; Mejor HKCU Run que HKLM RunOnce para una app instalada en LocalAppData
    try {
        RegWrite(
            '"' twinkleExe '"',
            "REG_SZ",
            "HKCU\Software\Microsoft\Windows\CurrentVersion\Run",
            "TwinkleTray"
        )
        LogMsg("TwinkleTray", "OK", "Twinkle Tray configurado en inicio de usuario: " twinkleExe)
    } catch as e {
        LogMsg("TwinkleTray", "ERROR", "No se pudo escribir el inicio de Twinkle Tray: " e.Message)
    }
} else {
    LogMsg("TwinkleTray", "WARN", "Twinkle Tray no encontrado tras instalar: " twinkleExe)
}


UpdateStep("Integrando Twinkle Tray en la barra de tareas...")

; Limpieza de accesos directos sin cmd.exe
try {
    if FileExist(A_DesktopCommon "\Twinkle Tray.lnk")
        FileDelete(A_DesktopCommon "\Twinkle Tray.lnk")

    if FileExist(A_Desktop "\Twinkle Tray.lnk")
        FileDelete(A_Desktop "\Twinkle Tray.lnk")

    if FileExist("C:\Users\Public\Desktop\Twinkle Tray.lnk")
        FileDelete("C:\Users\Public\Desktop\Twinkle Tray.lnk")
}



; ==========================================================
;    FRONTEND: TEMA, BOOTSOUND, OPENSHELL, THORIUM, STORE
; ==========================================================

UpdateStep("Aplicando el tema visual WinSlim-Style®...")
; Usamos RunAdmin que ya contiene RunWait interno para asegurar la persistencia del registro
RunAdmin('start /wait "" "' components '\Visuals\Theme\SlimBlack.deskthemepack"')
RunAdmin('regedit /s "' components '\Hooks\REGops\Reg-ops.reg"')
RunAdmin('rundll32.exe user32.dll,UpdatePerUserSystemParameters')

UpdateStep("Integrando los nuevos sonidos del sistema...")
RunAdmin('reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "WinSlim_BootSound" /t REG_SZ /d "wscript.exe \"' components '\Hooks\StartupSoundHook\StartupSound.vbs\"" /f')





; ==========================================================
;   OPTIMIZACIÓN DE NAVEGADOR: DETECCIÓN E INSTALACIÓN
; ==========================================================

UpdateStep("¿Qué tipo de PC tienes? (Para optimizar el navegador)")

thoriumDir := components . "\Browser"
; Fallback si se está ejecutando desde el entorno de desarrollo/fuente
if !DirExist(thoriumDir) {
    sourceThorium := A_ScriptDir . "\..\WSCore\Components\Browser"
    if DirExist(sourceThorium) {
        thoriumDir := sourceThorium
    } else {
        sourceThorium := A_ScriptDir . "\..\..\WSCore(Dev)\WSCore\Components\Browser"
        if DirExist(sourceThorium)
            thoriumDir := sourceThorium
    }
}

targetInstaller := ""
cpuGrade := ""

; --- OCULTAR PUNTOS Y MOSTRAR RECORDATORIO ---
for dot in dots
    dot.Visible := false

MyGui.SetFont("s" Round(ScreenH*0.035/2) " cAAAAAA italic", "Segoe UI")
ReminderText := MyGui.AddText("x0 y" dotYBase " w" ScreenW " Center BackgroundTrans", "(debes elegir una opción para continuar):")

; --- CONFIGURACIÓN DE BOTONES ---
WinSetExStyle("-0x20", "ahk_id " MyGui.Hwnd)

BtnW := Round(ScreenW * 0.185)
BtnH := Round(ScreenH * 0.048)
Spacing := Round(ScreenW * 0.010)
TotalW := (BtnW * 4) + (Spacing * 3)
StartX := (ScreenW - TotalW) // 2
BtnY := dotYBase + Round(ScreenH * 0.12)

MyGui.SetFont("s" Round(ScreenH*0.022/2) " cFFFFFF", "Segoe UI")

btn1 := MyGui.AddButton("x" StartX " y" BtnY " w" BtnW " h" BtnH, "PC/Portatil gaming potente")
btn2 := MyGui.AddButton("x" StartX + (BtnW + Spacing) " y" BtnY " w" BtnW " h" BtnH, "PC/portatil estandard")
btn3 := MyGui.AddButton("x" StartX + (BtnW + Spacing) * 2 " y" BtnY " w" BtnW " h" BtnH, "PC/Portátil antiguo")
btn4 := MyGui.AddButton("x" StartX + (BtnW + Spacing) * 3 " y" BtnY " w" BtnW " h" BtnH, "PC con AMD Zen 4 / Intel Skylake-X o posteriores")

DllCall("uxtheme\SetWindowTheme", "Ptr", btn1.Hwnd, "Str", "DarkMode_Explorer", "Ptr", 0)
DllCall("uxtheme\SetWindowTheme", "Ptr", btn2.Hwnd, "Str", "DarkMode_Explorer", "Ptr", 0)
DllCall("uxtheme\SetWindowTheme", "Ptr", btn3.Hwnd, "Str", "DarkMode_Explorer", "Ptr", 0)
DllCall("uxtheme\SetWindowTheme", "Ptr", btn4.Hwnd, "Str", "DarkMode_Explorer", "Ptr", 0)

global thoriumChoice := ""
ThoriumChoice_Set(choice) {
    global thoriumChoice
    thoriumChoice := choice
}
btn1.OnEvent("Click", (*) => ThoriumChoice_Set("AVX2"))
btn2.OnEvent("Click", (*) => ThoriumChoice_Set("AVX"))
btn3.OnEvent("Click", (*) => ThoriumChoice_Set("SSE3"))
btn4.OnEvent("Click", (*) => ThoriumChoice_Set("AVX512"))

; Esperar selección
While (thoriumChoice = "") {
    Sleep 100
}

; --- RESTAURAR ESTADO ---
btn1.Visible := false
btn2.Visible := false
btn3.Visible := false
btn4.Visible := false
ReminderText.Visible := false

for dot in dots
    dot.Visible := true

; Restaurar click-through
WinSetExStyle("+0x20", "ahk_id " MyGui.Hwnd)

if (thoriumChoice = "AVX512") {
    targetInstaller := "thorium_AVX512_mini_installer.exe"
    cpuGrade := "AVX-512 (Rendimiento Extremo)"
} else if (thoriumChoice = "AVX2") {
    targetInstaller := "thorium_AVX2_mini_installer.exe"
    cpuGrade := "AVX2 (Máximo Rendimiento)"
} else if (thoriumChoice = "AVX") {
    targetInstaller := "thorium_AVX_mini_installer.exe"
    cpuGrade := "AVX (Alto Rendimiento)"
} else {
    targetInstaller := "thorium_SSE3_mini_installer.exe"
    cpuGrade := "SSE3 (Compatibilidad Básica)"
}

UpdateStep("Instalando el navegador Thorium optimizado para " cpuGrade "...")

installerPath := thoriumDir . "\" . targetInstaller
if FileExist(installerPath) {
    LogMsg("Thorium", "INFO", "Iniciando instalación de Thorium: " targetInstaller)
    exitCode := RunAdmin('"' . installerPath . '" --system-level --silent --do-not-launch-chrome')
    LogMsg("Thorium", "INFO", "Instalador de Thorium finalizado con código: " exitCode)
} else {
    LogMsg("Thorium", "WARN", "No se encontró el instalador: " targetInstaller ". Intentando fallback SSE3...")
    fallbackPath := thoriumDir . "\thorium_SSE3_mini_installer.exe"
    if (targetInstaller != "thorium_SSE3_mini_installer.exe" && FileExist(fallbackPath)) {
        RunAdmin('"' . fallbackPath . '" --system-level --silent --do-not-launch-chrome')
    }
}

; --- Generación dinámica de optimizaciones WinSlim para Thorium ---
destDir := programFiles . "\Thorium\Application"
if DirExist(destDir) {
    prefsJSON := 
    (
    '{
      "distribution": {
        "show_welcome_page": false,
        "show_first_run_bubble": false,
        "import_bookmarks": false,
        "skip_first_run_ui": true,
        "disable_logging": true,
        "make_all_browsers_default": true
      },
      "perf_efficiency": {
        "high_efficiency_mode_enabled": true,
        "memory_saver_mode_enabled": true
      },
      "sync_setup": { "use_sync_service": false },
      "metrics": { "reporting_enabled": false }
    }'
    )
    
    try {
        if FileExist(destDir "\initial_preferences")
            FileDelete(destDir "\initial_preferences")
            
        FileAppend(prefsJSON, destDir "\initial_preferences", "UTF-8-RAW")
        LogMsg("Thorium", "OK", "Perfil optimizado Thorium generado dinámicamente.")
    }
}

; --- FASE DE LIMPIEZA WinSlim ---
UpdateStep("Limpiando paquetes de instalación de Thorium...")
if DirExist(thoriumDir) {
    ; Usamos RunAdmin directamente para evitar recursividad innecesaria de CMD
    RunAdmin('del /f /q "' thoriumDir '\*.exe"')
}




; Instalación de Microsoft Store (WinSlim AppX Deployment)
UpdateStep("Instalando Microsoft Store...")
LogMsg("Store", "INFO", "Iniciando integración de la Tienda de Windows...")

storeScript := components "\Store\Add-Store.cmd"
if FileExist(storeScript) {
    ; Ejecutamos el instalador y esperamos a que termine
    storeExitCode := RunAdmin('cmd.exe /c "' storeScript '"')
    LogMsg("Store", "OK", "Proceso de instalación finalizado con Status: " storeExitCode)
} else {
    LogMsg("Store", "ERROR", "CRÍTICO: No se encontró Add-Store.cmd en " storeScript)
}


; ==========================================================
;   INSTALACIÓN DE LIGHTSHOT (Herramienta de captura)
; ==========================================================
UpdateStep("Instalando la herramienta de captura de pantalla (Lightshot)...")

lightshotDir := components "\ScreenShot"

; Fallback para entorno de desarrollo (DEV)
if !DirExist(lightshotDir) {
    sourceLightshot := A_ScriptDir "\..\..\WSCore(Dev)\WSCore\Components\ScreenShot"
    if DirExist(sourceLightshot)
        lightshotDir := sourceLightshot
}

lightshotInstaller := lightshotDir "\lightshot.exe"

if FileExist(lightshotInstaller) {
    ; Instalación silenciosa con parámetros de Inno Setup
    exitCode := RunAdmin('"' lightshotInstaller '" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-')

    if (exitCode = 0) {
        LogMsg("Lightshot", "OK", "Lightshot instalado correctamente.")
        
        ; Asegurar arranque automático al iniciar Windows
        RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "Lightshot" /t REG_SZ /d "\"' programFilesX86 '\Skillbrains\Lightshot\Lightshot.exe\"" /f')

        LogMsg("Lightshot", "INFO", "Lightshot instalado y configurado con arranque automático.")
    } else {
        LogMsg("Lightshot", "ERROR", "Lightshot finalizó con código " exitCode)
    }
} else {
    LogMsg("Lightshot", "ERROR", "CRÍTICO: Instalador de Lightshot NO ENCONTRADO en " lightshotInstaller)
}


; ==========================================================
;   INSTALACIÓN DE QUICKLOOK (Vista previa rápida)
; ==========================================================
UpdateStep("Instalando la herramienta de vista previa rápida (QuickLook)...")

quicklookDir := components "\QuickLook"

; Fallback para entorno de desarrollo (DEV)
if !DirExist(quicklookDir) {
    sourceQuickLook := A_ScriptDir "\..\..\WSCore(Dev)\WSCore\Components\QuickLook"
    if DirExist(sourceQuickLook)
        quicklookDir := sourceQuickLook
    else {
        sourceQuickLook := A_ScriptDir "\..\WSCore_DEV\WSCore\Components\QuickLook"
        if DirExist(sourceQuickLook)
            quicklookDir := sourceQuickLook
    }
}

quicklookInstaller := quicklookDir "\QuickLook.msi"

if FileExist(quicklookInstaller) {
    exitCode := RunAdmin('msiexec /i "' quicklookInstaller '" /qn /norestart')

    if (exitCode = 0 || exitCode = 3010) {
        LogMsg("QuickLook", "OK", "QuickLook instalado correctamente.")

        ; Limpieza de acceso directo en el escritorio (Precisión WinSlim)
        Sleep 3000 ; Dar margen por si el instalador lo crea asíncronamente
        if FileExist(A_DesktopCommon "\QuickLook.lnk")
            FileDelete(A_DesktopCommon "\QuickLook.lnk")
        if FileExist(A_Desktop "\QuickLook.lnk")
            FileDelete(A_Desktop "\QuickLook.lnk")

        ; Copiar acceso directo a la carpeta de Inicio (Startup) de Administrador
        quicklookShortcut := quicklookDir "\QuickLook.lnk"
        if FileExist(quicklookShortcut) {
            startupFolder := "C:\Users\Administrador\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup"
            if !DirExist(startupFolder) {
                try {
                    DirCreate(startupFolder)
                } catch {
                    startupFolder := A_Startup
                }
            }
            try {
                FileCopy(quicklookShortcut, startupFolder "\QuickLook.lnk", true)
                LogMsg("QuickLook", "OK", "Acceso directo QuickLook copiado a Inicio (Startup).")
            } catch as e {
                LogMsg("QuickLook", "ERROR", "No se pudo copiar el acceso directo QuickLook a Inicio (Startup): " e.Message)
            }
        } else {
            LogMsg("QuickLook", "WARN", "No se encontró el acceso directo QuickLook.lnk en " quicklookShortcut)
        }

        ; Borrar el instalador de dentro de su carpeta
        try {
            FileDelete(quicklookInstaller)
            LogMsg("QuickLook", "OK", "Instalador de QuickLook eliminado.")
        } catch as e {
            RunAdmin('del /f /q "' quicklookInstaller '"')
            LogMsg("QuickLook", "INFO", "Eliminación alternativa de QuickLook.msi ejecutada.")
        }
    } else {
        LogMsg("QuickLook", "ERROR", "QuickLook finalizó con código " exitCode)
    }
} else {
    LogMsg("QuickLook", "ERROR", "CRÍTICO: Instalador de QuickLook NO ENCONTRADO en " quicklookInstaller)
}


; ==========================================================
;   INSTALACIÓN DE OPEN SHELL
; ==========================================================
UpdateStep("Instalando el menú de inicio estilo clásico de WinSlim...")

cmdPath := components "\StartMenu\OpenShellInstall.cmd"
msiPath := components "\StartMenu\OpenShellSetup.msi"

if FileExist(cmdPath) {
    ; Ejecutamos el archivo CMD que se encarga de matar explorer, instalar y aplicar configuración
    exitCode := RunAdmin('cmd.exe /c "' cmdPath '"')
    if (exitCode != 0)
        LogMsg("OpenShell", "ERROR", "Instalación de OpenShell falló con código " exitCode)
    else
        LogMsg("OpenShell", "OK", "OpenShell instalado correctamente.")
} else {
    LogMsg("OpenShell", "ERROR", "CRÍTICO: OpenShellInstall.cmd NO ENCONTRADO en " cmdPath)
}


; ==========================================================
;   FASE 26: INSTALACIÓN WinSlim StorageLinker® (V23.3)
; ==========================================================
UpdateStep("Instalando y configurando WinSlim StorageLinker®...")

USBInstaller := components "\Hooks\USBLinker\StorageLinker_Install.ps1"

if FileExist(USBInstaller) {
    ; Ejecución atómica: Se abre, instala, se borra y SE CIERRA.
    ; El .ahk esperará (RunWait) solo lo que dure la instalación.
    RunWait('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' USBInstaller '"', , "Hide")
    
    ; Verificación post-instalación en el Log
    if !FileExist(USBInstaller)
        LogMsg("StorageLinker", "OK", "StorageLinker instalado y limpiado.")
}

; ==========================================================
;   BUSCADOR DE EJECUTABLES (EXEfinder)
; ==========================================================
UpdateStep("Indexando programas instalados en otros discos...")
exeFinderScript := components "\Hooks\EXEfinder\EXEfinder.vbs"
if FileExist(exeFinderScript) {
    exitCode := RunAdmin('wscript.exe "' exeFinderScript '"')
    if (exitCode = 0) {
        LogMsg("EXEfinder", "OK", "EXEfinder ejecutado correctamente.")
    } else {
        LogMsg("EXEfinder", "ERROR", "EXEfinder falló con código " exitCode)
    }
} else {
    LogMsg("EXEfinder", "ERROR", "CRÍTICO: EXEfinder.vbs NO ENCONTRADO en " exeFinderScript)
}

; ==========================================================
;   INSTALACIÓN Y ASOCIACIÓN DE VLC
; ==========================================================

; Obtener SID del usuario actual para poder borrar UserChoice correctamente
userSID := ""
Loop Reg, "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList", "K" {
    try {
        profilePath := RegRead("HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\" A_LoopRegName, "ProfileImagePath", "")
        if (StrLower(profilePath) = StrLower(EnvGet("USERPROFILE"))) {
            userSID := A_LoopRegName
            break
        }
    }
}

if (userSID = "") {
    LogMsg("SYSTEM", "ERROR", "No se pudo obtener el SID del usuario actual para UserChoice.")
} else {
    LogMsg("SYSTEM", "INFO", "SID usuario actual: " userSID)
}

UpdateStep("Instalando el reproductor multimedia VLC...")

vlcDir := components "\Media\vlc"

; Fallback para entorno de desarrollo DEV
if !DirExist(vlcDir) {
    sourceVlc := A_ScriptDir "\..\..\WSCore(Dev)\WSCore\Components\Media\vlc"
    if DirExist(sourceVlc) {
        vlcDir := sourceVlc
    } else {
        sourceVlc := A_ScriptDir "\..\WSCore_DEV\WSCore\Components\Media\vlc"
        if DirExist(sourceVlc)
            vlcDir := sourceVlc
    }
}

; En WinSlim, VlcInstall.exe es el instalador oficial de VLC renombrado
vlcInstaller := vlcDir "\VlcInstall.exe"

; Ruta final real del reproductor VLC instalado
vlcInstalledPath := programFiles "\VideoLAN\VLC\vlc.exe"
vlcInstalledPathX86 := programFilesX86 "\VideoLAN\VLC\vlc.exe"

; Instalar solo si VLC no está ya instalado
if !FileExist(vlcInstalledPath) && !FileExist(vlcInstalledPathX86) {

    if FileExist(vlcInstaller) {
        LogMsg("VLC", "INFO", "Instalador VLC encontrado: " vlcInstaller)

        ; Desbloquear archivo por si tiene marca de internet
        RunAdmin("powershell -NoProfile -ExecutionPolicy Bypass -Command `"try { Unblock-File -LiteralPath '" vlcInstaller "' -ErrorAction SilentlyContinue } catch {}`"")

        ; Instalación silenciosa VLC:
        ; /L=1034 = Español España
        ; /S      = Silent install NSIS
        try {
            exitCode := RunWait('"' vlcInstaller '" /L=1034 /S', , "Hide")
        } catch as e {
            exitCode := -1
            LogMsg("VLC", "ERROR", "Excepción instalando VLC: " e.Message)
        }

        LogMsg("VLC", "INFO", "Instalador VLC finalizado con código: " exitCode)

        ; Esperar a que aparezca el ejecutable final
        Loop 30 {
            if FileExist(vlcInstalledPath) || FileExist(vlcInstalledPathX86)
                break
            Sleep 1000
        }

        if FileExist(vlcInstalledPath) || FileExist(vlcInstalledPathX86) {
            LogMsg("VLC", "OK", "VLC instalado correctamente.")

            ; Limpieza de accesos directos creados por VLC
            Sleep 2000

            try {
                if FileExist(A_DesktopCommon "\VLC media player.lnk")
                    FileDelete(A_DesktopCommon "\VLC media player.lnk")
            }

            try {
                if FileExist(A_Desktop "\VLC media player.lnk")
                    FileDelete(A_Desktop "\VLC media player.lnk")
            }

            ; Borrar instalador tras instalación correcta
            try {
                FileDelete(vlcInstaller)
                LogMsg("VLC", "OK", "Instalador VlcInstall.exe eliminado.")
            } catch as e {
                RunAdmin('del /f /q "' vlcInstaller '"')
                LogMsg("VLC", "INFO", "Eliminación alternativa de VlcInstall.exe ejecutada.")
            }

        } else {
            LogMsg("VLC", "ERROR", "VLC no apareció en Program Files tras ejecutar el instalador. ExitCode: " exitCode)
        }

    } else {
        LogMsg("VLC", "ERROR", "CRÍTICO: Instalador de VLC NO ENCONTRADO en " vlcInstaller)
    }

} else {
    LogMsg("VLC", "INFO", "VLC ya estaba instalado. Se omite instalación.")
}

; Resolver ruta final real de VLC
if FileExist(vlcInstalledPath) {
    vlcPath := vlcInstalledPath
} else if FileExist(vlcInstalledPathX86) {
    vlcPath := vlcInstalledPathX86
} else {
    vlcPath := ""
}

UpdateStep("Asignando VLC como reproductor multimedia por defecto...")

if FileExist(vlcPath) {
    LogMsg("VLC", "INFO", "Ruta VLC usada para asociaciones: " vlcPath)

    videoExts := ["mp4","mkv","avi","mov","webm","flv","wmv"]

    for _, ext in videoExts {
        RunAdmin('assoc .' ext '=VLCVideoFile.' ext)
        RunAdmin('ftype VLCVideoFile.' ext '="' vlcPath '" "%1"')

        ; UserChoice requiere privilegios de TrustedInstaller
        if (userSID != "") {
            RunTI('reg delete "HKU\' userSID '\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.' ext '\UserChoice" /f')
            RunTI('reg delete "HKU\' userSID '\Software\Microsoft\Windows\Roaming\OpenWith\FileExts\.' ext '\UserChoice" /f')
        }
    }

    LogMsg("VLC", "OK", "Asociaciones de vídeo aplicadas a VLC.")

} else {
    LogMsg("VLC", "ERROR", "No se pudo asociar VLC porque no existe vlc.exe instalado.")
}

UpdateStep("Asignando el visor potente, optimizado y ultraligero JPEGView como visor de imágenes...")
jpegViewPath := components '\Media\JPEGView\JPEGView.exe'
if FileExist(jpegViewPath) {
    imgExts := ["jpg","jpeg","png","bmp","tif","tiff","gif","webp"]
    for _, ext in imgExts {
        RunAdmin('assoc .' ext '=JPEGViewImageFile.' ext)
        RunAdmin('ftype JPEGViewImageFile.' ext '="' jpegViewPath '" "%1"')
        ; UserChoice requiere privilegios de TI para poder ser borrado (ahora usando el SID real)
        RunTI('reg delete "HKU\' userSID '\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.' ext '\UserChoice" /f')
        RunTI('reg delete "HKU\' userSID '\Software\Microsoft\Windows\Roaming\OpenWith\FileExts\.' ext '\UserChoice" /f')
    }
}

; ==========================================================
;   GADGETS 
; ==========================================================

UpdateStep("Restaurando los gadgets clásicos de escritorio...")
RunAdmin('msiexec /i "' components '\Gadgets\gadgets.msi" /qn /norestart LAUNCHAPP=0')
RunAdmin('del /f /q "' components '\Gadgets\gadgets.msi"')

; ==========================================================
;   FASE FINAL: REFRESCO, RE-REG, LIMPIEZA Y REINICIO
; ==========================================================
UpdateStep("Refrescando interfaz y aplicando ajustes finales...")
; Forzar fondo de pantalla para evitar el color gris
wallpaperPath := components "\Visuals\Theme\img0.jpg"
if FileExist(wallpaperPath) {
    ; Usamos estilo 10 para consistencia universal
    RunAdmin('reg add "HKCU\Control Panel\Desktop" /v Wallpaper /t REG_SZ /d "' wallpaperPath '" /f')
    RunAdmin('reg add "HKCU\Control Panel\Desktop" /v WallpaperStyle /t REG_SZ /d "2" /f')
    
    ; Refuerzo en la política para evitar el fondo negro
    RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v Wallpaper /t REG_SZ /d "' wallpaperPath '" /f')
    RunAdmin('reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v WallpaperStyle /t REG_SZ /d "2" /f')
}
; Refrescar el escritorio para que los cambios sean visibles antes del reinicio
RunAdmin('rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True')
RunAdmin('rundll32.exe user32.dll,UpdatePerUserSystemParameters')
RunAdmin('regedit /s "' components '\Hooks\REGops\Reg-ops.reg"')

; --- Limpieza tipo FinalClean integrada ---
UpdateStep("Realizando limpieza final del sistema...")
RunAdmin('rd /s /q "' components '\Store"')

; Finalizar limpieza
RunAdmin('del /f /q "' components '\StartMenu\OpenShellSetup.msi"')
RunAdmin('del /f /q "' components '\Bright\Bright.exe"')
RunAdmin('del /q /s "' tempDir '\*"')
RunAdmin('del /q /s "' sysRoot '\Temp\*"')

; DISM - Limpieza y optimización de componentes del Kernel
UpdateStep("Limpiando y optimizando componentes del Kernel... (DISM /StartComponentCleanup)")
RunTI('dism /online /cleanup-image /startcomponentcleanup')

; Delivery Optimization
RunAdmin('del /q /s "' sysRoot '\SoftwareDistribution\Download\*"')

; Iconos y thumbnails
RunAdmin('del /q /s "' localApp '\Microsoft\Windows\Explorer\thumbcache_*"')
RunAdmin('del /q /s "' localApp '\IconCache.db"')

; Logs
RunAdmin('del /q /s "' sysRoot '\Logs\*"')
RunAdmin('del /q /s "' sysRoot '\Panther\*"')

; WinRE
; (WinRE se deja intacto por seguridad para garantizar opciones de recuperación)

; --- Registro en RunOnce para eliminar StartExperience de forma oculta tras el reinicio ---
cleanExpVbs := customPath "\Remove_StartExperience.vbs"
vbsCode := 'On Error Resume Next`r`n'
vbsCode .= 'Set fso = CreateObject("Scripting.FileSystemObject")`r`n'
vbsCode .= 'Set shell = CreateObject("WScript.Shell")`r`n'
vbsCode .= 'shell.Run "cmd.exe /c del /f /q /a """ & "' customPath '\StartExperience*""" & " & del /f /q /a """ & "' customPath '\StarExperience*""" & " & rmdir /s /q """ & "' customPath '\StartExperience*""" & " & rmdir /s /q """ & "' customPath '\StarExperience*""", 0, True`r`n'
vbsCode .= 'fso.DeleteFile WScript.ScriptFullName, True`r`n'

try {
    if FileExist(cleanExpVbs)
        FileDelete(cleanExpVbs)
    FileAppend(vbsCode, cleanExpVbs, "UTF-8-RAW")
    
    RunAdmin('reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" /v "WinSlim_CleanStartExperience" /t REG_SZ /d "wscript.exe //B //Nologo \"' cleanExpVbs '\"" /f')
    LogMsg("CLEANUP", "OK", "RunOnce para eliminación de StartExperience registrado exitosamente.")
} catch as e {
    LogMsg("CLEANUP", "ERROR", "Fallo al registrar RunOnce para StartExperience: " e.Message)
}

UpdateStep("Hemos terminado.")
LogMsg("FINISH", "OK", "=== INSTALACIÓN DE STAREXPERIENCE V3 FINALIZADA CON ÉXITO. REINICIANDO SISTEMA ===")
Sleep 3000

StepText.Value := "Reiniciando..."
MyProgress.Value := 100
Sleep 1500

RunAdmin('shutdown /r /t 0')
ExitApp