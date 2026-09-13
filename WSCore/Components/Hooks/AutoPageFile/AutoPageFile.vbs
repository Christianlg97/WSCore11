Option Explicit

Dim Shell
Dim FSO
Dim TempFile
Dim Command
Dim Result
Dim File
Dim Data
Dim Parts
Dim RamGB
Dim PagefileMB
Dim RegCommand

Set Shell = CreateObject("WScript.Shell")
Set FSO   = CreateObject("Scripting.FileSystemObject")

TempFile = Shell.ExpandEnvironmentStrings("%TEMP%") & _
           "\WinSlim_PageFile.tmp"

' ============================================================
' 1. Eliminar temporal anterior
' ============================================================

On Error Resume Next

If FSO.FileExists(TempFile) Then
    FSO.DeleteFile TempFile, True
End If

On Error GoTo 0


' ============================================================
' 2. Detectar RAM y calcular PageFile
'
' Pagefile = RAM x 1.5
' Minimo   = 8192 MB
' Maximo   = 32768 MB
' ============================================================

Command = _
    "powershell.exe -NoLogo -NoProfile -NonInteractive " & _
    "-ExecutionPolicy Bypass -Command " & Chr(34) & _
    "$ramGB=[int][math]::Round(" & _
    "(Get-CimInstance -ClassName Win32_ComputerSystem)." & _
    "TotalPhysicalMemory/1GB);" & _
    "$pf=$ramGB*1536;" & _
    "if($pf -lt 8192){$pf=8192};" & _
    "if($pf -gt 32768){$pf=32768};" & _
    "Set-Content -LiteralPath '" & TempFile & "' " & _
    "-Value ($ramGB.ToString()+' '+$pf.ToString()) " & _
    "-Encoding ASCII" & _
    Chr(34)

Result = Shell.Run(Command, 0, True)

If Result <> 0 Then
    WScript.Quit 10
End If

If Not FSO.FileExists(TempFile) Then
    WScript.Quit 11
End If


' ============================================================
' 3. Leer resultado
' ============================================================

Set File = FSO.OpenTextFile(TempFile, 1, False)

Data = Trim(File.ReadAll)

File.Close

On Error Resume Next
FSO.DeleteFile TempFile, True
On Error GoTo 0

If Len(Data) = 0 Then
    WScript.Quit 12
End If

Parts = Split(Data, " ")

If UBound(Parts) < 1 Then
    WScript.Quit 13
End If

RamGB      = CLng(Parts(0))
PagefileMB = CLng(Parts(1))


' ============================================================
' 4. Desactivar administracion automatica de Windows
' ============================================================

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


' ============================================================
' 5. Configurar UNICAMENTE:
'
' C:\pagefile.sys
'
' InitialSize = MaximumSize
' ============================================================

RegCommand = _
    "reg.exe add " & _
    Chr(34) & _
    "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\" & _
    "Memory Management" & _
    Chr(34) & _
    " /v PagingFiles" & _
    " /t REG_MULTI_SZ" & _
    " /d " & Chr(34) & _
    "C:\pagefile.sys " & _
    CStr(PagefileMB) & " " & _
    CStr(PagefileMB) & _
    Chr(34) & _
    " /f"

Result = Shell.Run(RegCommand, 0, True)

If Result <> 0 Then
    WScript.Quit 30
End If


' ============================================================
' 6. Finalizacion correcta
' ============================================================

WScript.Quit 0