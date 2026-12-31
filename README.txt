WhatsApp for Claude - Kondaas

1. Right-click SETUP.bat > Run as administrator (one time, ~10 min; installs Go, uv, builds
   the bridge, points the Claude desktop app at it, and sets it to start automatically at login).
2. Double-click start-bridge.bat > scan the QR with WhatsApp (phone: Settings > Linked
   devices > Link a device). This is the ONE-TIME pairing step.
3. Once paired, close that window. Fully quit Claude (system tray > Quit) and reopen it.
   Then ask Claude: "list my WhatsApp chats"

From here on, you don't need to do anything else: the bridge starts automatically and
silently every time you log in to Windows, and Claude can read and send WhatsApp messages
whenever your PC is on. You never need to double-click start-bridge.bat again unless you
unlink your phone and need to re-pair.

Messages are stored only on this PC, in whatsapp-bridge\store\ - nobody else can see them.
To disconnect: WhatsApp on your phone > Linked devices > log out this device.
To stop the bridge from starting automatically: delete "WhatsApp Bridge.lnk" from the
Windows Startup folder (Win+R, type shell:startup, Enter).
