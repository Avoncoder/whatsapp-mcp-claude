# WhatsApp MCP for Claude Desktop

Lets Claude Desktop read and send WhatsApp messages on your behalf, through a small bridge that runs on your own computer. Built on top of [lharries/whatsapp-mcp](https://github.com/lharries/whatsapp-mcp), packaged here with a one-click Windows installer, automatic Claude config wiring, auto-start at login, and a handful of reliability fixes.

## Why this has to run on your own computer

Personal WhatsApp accounts have no official API a third party can call from the cloud. This project instead uses [`whatsmeow`](https://github.com/tulir/whatsmeow), an unofficial library that connects the same way WhatsApp Web does — by registering as a "linked device" on your account and holding a live, continuously-open connection.

That live connection, and the session credentials that authenticate it, are sensitive — functionally equivalent to being logged into your WhatsApp. Running the bridge locally keeps that session, and your message history, on your own machine instead of on someone else's server.

## Architecture

```mermaid
flowchart TD
    A["Claude Desktop<br/>the app you chat in"] -- "spawns locally (stdio)" --> B["Python MCP server<br/>translates Claude's tool calls"]
    B -- "SQLite reads / HTTP POST" --> C["Go bridge<br/>whatsapp-bridge.exe"]
    C -- "persistent connection" --> D["WhatsApp's servers<br/>same ones WhatsApp Web uses"]
    D -- "linked once via QR" --> E["Your phone"]
```

- **Claude Desktop** reads `claude_desktop_config.json`, and for every entry under `mcpServers` starts that program and keeps a pipe open to it.
- **Python MCP server** (`whatsapp-mcp-server/`) exposes tools like `search_contacts`, `list_chats`, `send_message`. It reads chat history directly from two local SQLite files, and sends outgoing messages via a local HTTP call to the bridge.
- **Go bridge** (`whatsapp-bridge/`) is the only piece that actually talks to WhatsApp. It keeps the live connection open, writes incoming messages to the SQLite files, and forwards outgoing ones when asked.
- Your **phone** authorizes the bridge once, via the same QR-based "linked device" flow as WhatsApp Web.

## What's included (fixes over a plain setup)

- Fixed a timestamp-parsing crash on Go-formatted timestamps (`datetime.fromisoformat` can't read them; a fallback parser handles both formats)
- 45-second timeout on every bridge call, so a stuck send fails cleanly instead of hanging forever (this was the root cause of duplicate-process pileups and endless "sending..." states)
- Contact search now also checks WhatsApp's full contacts list (`whatsmeow_contacts`), not just chats you've already synced history for — fixes contacts that exist on WhatsApp but have no local chat history yet
- `SETUP.bat` installs Go and `uv` automatically (via winget), builds the bridge from source, and writes the Claude Desktop config entry itself — no manual JSON editing
- Automatically detects and patches whichever `claude_desktop_config.json` your Claude Desktop build actually uses (different builds keep it in different places)
- Sets the bridge to start silently at every Windows login, after the one-time pairing

## Quick start

1. Download and unzip this repo anywhere.
2. Right-click `SETUP.bat` → **Run as administrator**. Takes a few minutes; installs Go and `uv`, builds the bridge, and wires up Claude's config.
   - If a Windows permission prompt appears a second time partway through (for "Microsoft Visual C++ Redistributable" — unrelated to the Visual Studio Code editor despite the similar name), click **Yes**. Missing this is the most common setup failure.
3. Double-click `start-bridge.bat`. A QR code appears — scan it with WhatsApp on your phone (**Settings → Linked devices → Link a device**). One-time only.
4. Close that window, fully quit Claude Desktop (system tray → Quit), and reopen it.
5. Ask Claude something like *"list my WhatsApp chats"*.

From then on, nothing further is needed — the bridge starts automatically and silently at every login.

## Requirements

- Windows 10/11
- Internet access (setup installs Go and `uv` via `winget`)
- WhatsApp on a phone, able to scan a QR code

## Privacy and security

- Your messages and session credentials are stored only on your own computer, in `whatsapp-bridge/store/` — never uploaded anywhere by this project.
- This uses an **unofficial** connection method, not WhatsApp's sanctioned Business API. Use at your own judgment; WhatsApp's terms of service don't officially endorse third-party clients like this one.
- To disconnect at any time: on your phone, **WhatsApp → Linked devices → log out this device**.

## Troubleshooting

- **Setup fails with "You cancelled the installation" / exit code 1602**: a second permission prompt appeared (for the Visual C++ Redistributable dependency) and was missed or dismissed. Run `SETUP.bat` again and watch for it.
- **Claude doesn't see WhatsApp after setup**: make sure you fully quit Claude from the system tray (not just closed the window) before reopening. If it still doesn't show, open Claude → Settings → Desktop app → Extensions → "Edit config" to see which config file your build actually reads, and compare it against `claude-config-snippet.json` (generated next to `SETUP.bat` after setup runs).
- **Build fails**: copy the red error text from the setup window and open an issue.

## Credits

Built on [lharries/whatsapp-mcp](https://github.com/lharries/whatsapp-mcp) (MIT licensed), which does the real work of talking to WhatsApp via `whatsmeow`. This repo adds Windows packaging, automatic configuration, auto-start, and the reliability fixes above.

## License

MIT — see [LICENSE](LICENSE).
