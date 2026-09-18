Option Explicit

' WinSlim - CrossDeviceResume Killer
' Wait 15 seconds after script starts.
WScript.Sleep 1000

' Kill the process silently and wait for taskkill to finish.
Dim Shell
Set Shell = CreateObject("WScript.Shell")
Shell.Run "cmd.exe /d /c taskkill /F /IM CrossDeviceResume.exe >nul 2>&1", 0, True
Set Shell = Nothing
