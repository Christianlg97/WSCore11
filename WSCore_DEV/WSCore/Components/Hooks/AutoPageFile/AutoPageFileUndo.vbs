Option Explicit

Dim Shell
Dim SystemDrive
Dim Command
Dim Result
Dim RegPath

Set Shell = CreateObject("WScript.Shell")

' ============================================================
' WinSlim - Rollback PageFile
' ============================================================
'
' Resultado:
'
'   AutomaticManagedPagefile = False
'
'   PageFile UNICAMENTE en:
'   %SystemDrive%\pagefile.sys
'
'   Tamaño:
'   0 0 = Administrado por Windows
'
' ============================================================


' ------------------------------------------------------------
' 1. Obtener unidad del sistema
' ------------------------------------------------------------

SystemDrive = Shell.ExpandEnvironmentStrings("%SystemDrive%")

If Len(SystemDrive) = 0 Then
    WScript.Quit 10
End If


' ------------------------------------------------------------
' 2. Desactivar administracion automatica global
'
' Esto evita que Windows cree PageFiles automaticamente
' en otras unidades.
' ------------------------------------------------------------

Command = _
    "powershell.exe -NoLogo -NoProfile -NonInteractive " & _
    "-ExecutionPolicy Bypass -Command " & Chr(34) & _
    "$ErrorActionPreference='Stop';" & _
    "$cs=Get-CimInstance -ClassName Win32_ComputerSystem;" & _
    "Set-CimInstance -InputObject $cs " & _
    "-Property @{AutomaticManagedPagefile=$false} | Out-Null" & _
    Chr(34)

Result = Shell.Run(Command, 0, True)

If Result <> 0 Then
    WScript.Quit 20
End If


' ------------------------------------------------------------
' 3. Configurar PageFile UNICAMENTE en SystemDrive
'
' 0 0 = tamaño administrado por Windows
'
' Ejemplo:
'
' C:\pagefile.sys 0 0
' ------------------------------------------------------------

RegPath = _
    "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\" & _
    "Memory Management"

Command = _
    "reg.exe add " & _
    Chr(34) & RegPath & Chr(34) & _
    " /v PagingFiles" & _
    " /t REG_MULTI_SZ" & _
    " /d " & Chr(34) & _
    SystemDrive & "\pagefile.sys 0 0" & _
    Chr(34) & _
    " /f"

Result = Shell.Run(Command, 0, True)

If Result <> 0 Then
    WScript.Quit 30
End If


' ------------------------------------------------------------
' 4. Eliminar ExistingPageFiles
'
' Se mantiene el mismo comportamiento que tu CMD original.
' Si el valor no existe, se ignora.
' ------------------------------------------------------------

Command = _
    "reg.exe delete " & _
    Chr(34) & RegPath & Chr(34) & _
    " /v ExistingPageFiles /f"

Result = Shell.Run(Command, 0, True)


' ------------------------------------------------------------
' 5. Finalizacion correcta
' ------------------------------------------------------------

WScript.Quit 0