' Starts the WhatsApp bridge silently in the background (no visible window).
' Used for automatic start at Windows login, once the bridge is already
' paired with your phone (no QR code needed after the first scan).
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
Set WshShell = CreateObject("WScript.Shell")
WshShell.CurrentDirectory = scriptDir & "\whatsapp-bridge"
WshShell.Run """" & scriptDir & "\whatsapp-bridge\whatsapp-bridge.exe""", 0, False
