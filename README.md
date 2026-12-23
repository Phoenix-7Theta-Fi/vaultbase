# VaultBase

VaultBase is a dark, native Linux desktop workspace written in [Blood](https://blood-lang.org/). It combines the basic parts of Obsidian and Airtable:

- Markdown-style notes with `[[wiki links]]` and backlinks
- A visual note-connection graph
- Simple bases, tables, columns, rows, cells, and table-to-note links
- Local JSON persistence
- Gemini Live voice conversation, with a Nous/Solar sidekick performing workspace operations

The application logic is written in Blood. Native Linux rendering uses Blood's UI package over Wayland/X11 and wgpu/Vulkan. Microphone capture and speaker playback use the system PulseAudio-compatible `parec` and `paplay` commands.

## Install on Omarchy

Omarchy is Arch-based, so the installer uses `pacman` for missing runtime libraries and installs VaultBase only for the current user.

```sh
git clone https://github.com/Phoenix-7Theta-Fi/vaultbase.git
cd vaultbase
./install.sh
```

Then start **VaultBase** from the Omarchy application launcher, or run:

```sh
vaultbase
```

If `vaultbase` is not found in a terminal, restart the shell so `~/.local/bin` is picked up.

The installer:

- installs missing Omarchy/Arch runtime packages with `sudo pacman` when needed
- verifies the release archive SHA256 when a checksum is available
- installs the binary and bundled `libwgpu_native.so` under `~/.local/share/vaultbase`
- creates `~/.local/bin/vaultbase`
- creates `~/.local/share/applications/vaultbase.desktop`

Use `./install.sh --no-deps` to skip package installation.

## API keys

VaultBase does **not** ship with API keys.

Open the **Assistant** panel in the app, paste your keys into the **Gemini API key** and **Nous API key** fields, then click **Save keys**. Keys are saved locally in:

```text
~/.vaultbase-config.json
```

Environment variables remain supported as fallbacks:

```sh
export GEMINI_API_KEY="your Gemini key"
export NOUS_API_KEY="your Nous key"
vaultbase
```

The Gemini side uses the Gemini Live API. The workspace-operation sidekick uses the OpenAI-compatible Nous endpoint with `upstage/solar-mini-4-5:free`.

## Data storage

Workspace data is stored locally in:

```text
~/.vaultbase-workspace.json
```

No cloud account or VaultBase server is involved. AI requests necessarily send the relevant prompts/workspace context to Google or Nous when you use the assistant.

## Voice

Press **Voice** in the Assistant panel for a five-second push-to-talk turn. A real PulseAudio/PipeWire microphone source is required. On Omarchy this is normally supplied by `pipewire-pulse`.

Known limitation: voice is currently fixed-length push-to-talk, not continuous always-on streaming.

## Uninstall

```sh
./uninstall.sh
```

This removes the application and launcher but intentionally leaves `~/.vaultbase-workspace.json` and `~/.vaultbase-config.json` so notes and settings are not deleted.

## Build from source

The prebuilt x86_64 Linux archive is in `dist/`. The application source is in `src/main.blood`.

Blood's Linux UI package currently builds most reliably inside the upstream Blood workspace:

```sh
git clone https://github.com/anomalyco/blood.git
cd blood
mkdir -p apps/vaultbase
cp /path/to/vaultbase/src/main.blood apps/vaultbase/main.blood
cp /path/to/vaultbase/src/package.blood apps/vaultbase/package.blood
blood check apps/vaultbase/main.blood
blood lint apps/vaultbase/main.blood
blood build vaultbase.main -o apps/vaultbase/vaultbase
```

Native Linux UI builds require the Blood toolchain, Clang 19 or newer, a Vulkan driver/loader, wgpu-native v29, and development libraries for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, and Fontconfig.

## Repository layout

```text
install.sh                         user-level Omarchy/Arch installer
uninstall.sh                       removes app files, preserving user data
dist/vaultbase-linux-x86_64.tar.gz prebuilt binary bundle
src/main.blood                     VaultBase application source
src/package.blood                  Blood package manifest
```

## Status

Blood and VaultBase are early-stage software. Blood's TLS stack is pre-alpha and unaudited. Treat this as a usable experimental desktop application rather than production security-sensitive software.
