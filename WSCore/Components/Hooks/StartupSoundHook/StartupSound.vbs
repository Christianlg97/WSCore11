Dim sound
sound = "powershell -windowstyle hidden -Command Add-Type -AssemblyName presentationCore;Add-Type -AssemblyName System.Media; $player = New-Object System.Media.SoundPlayer; $player.SoundLocation = 'C:\WSCore\Components\Media\StartupSound\BootSound.wav'; $player.Load(); $player.PlaySync();"
CreateObject("Wscript.Shell").Run sound, 0, True
