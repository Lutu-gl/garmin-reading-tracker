# Reading Tracker - Garmin Forerunner 255 Music

Monkey C **device app** that tracks reading time and syncs sessions (pages + minutes).

## Features

- **Timer**: Press **Select** to start a reading session; elapsed time (MM:SS) updates every second. Press **Select** again to stop.
- **Pages input**: After stopping, a screen lets you set **pages read** with **Up/Down**. Press **Select** only when you are ready to send.
- **Sync**: One POST request per session.

---

## Storing API URL and API key (secrets)

The app needs `API_URL` and `API_KEY` at **build time** (they are compiled into the watch app).

### .env file

1. Copy the example env file:
   ```bash
   cp .env.example .env
   ```
2. Edit `.env` and set your values:
   ```bash
   API_KEY=your_supabase_anon_or_service_role_key
   API_URL=https://YOUR_PROJECT_REF.supabase.co/functions/v1/reading-sessions
   ```
3. Generate the config module (required before building):
   ```bash
   chmod +x scripts/generate_config.sh
   ./scripts/generate_config.sh
   ```
   This creates `source/ApiConfig.mc` from `.env`.

---

## Adding the app to your Garmin watch

### Prerequisites

- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) installed (includes compiler and simulator).
- Your watch (e.g. Forerunner 255 Music).

### 1. Configure secrets

Use Option above so that `source/ApiConfig.mc` exists and contains your `API_KEY` and `API_URL`.

### 2. Add a launcher icon (if missing)

Place a PNG (e.g. 48×48 or 64×64) at `resources/LauncherIcon.png`. The project references it in `resources/drawables.xml`.

### 3. Build the app

**From command line**

The `monkeyc` compiler is in the Connect IQ SDK. If you get **`command not found: monkeyc`**:

1. **Install the SDK** (if needed): [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) — download and install.
2. **Add the SDK `bin` folder to your `PATH`.** Typical macOS path:
   ```bash
   export PATH="$PATH:$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa/bin"
   ```
3. **Run the build script**:
   ```bash
   ./scripts/build.sh
   ```

4. **SDK requires a developer key** to build. Generate one (once) and pass it when building:
   - **VS Code:** Command Palette → **Monkey C: Generate a Developer Key** → save the `.der` file.
   - Then run:
     ```bash
     DEVELOPER_KEY=/path/to/your.der ./scripts/build.sh
     ```
   Or add to your `monkeyc` command: `-y /path/to/your.der`

Then build:

```bash
# From the project root (GarminReadingApp)
mkdir -p bin
monkeyc -f monkey.jungle -o bin/ReadingTracker.prg -d fr255m
```

- `-d fr255m` targets the Forerunner 255 Music.
- For device deployment, add your developer key: `-y path/to/developer_key.der`

### 4. Run in the simulator

- Open the Connect IQ **Simulator** and choose a device (e.g. Forerunner 255 Music).
- Use the IDE’s **Run** to build and load in one step.

### 5. Install on your physical watch

**Via USB (MTP):**
   - After executing `./scripts/build.sh`, Copy the `.prg` to the watch’s `GARMIN/APPS` folder when the watch is mounted. This depends on your SDK version and device.

After installation, the app appears in the watch’s app list. Open it, start/stop the timer, enter pages, and press **Select** on the pages screen to send the session to your Supabase Edge Function. The watch must be paired with Garmin Connect Mobile for the HTTP request to reach the internet.

---

## Project layout

```
GarminReadingApp/
├── .env.example           # Example env vars (copy to .env, do not commit .env)
├── .gitignore             # .env, source/ApiConfig.mc, bin, etc.
├── manifest.xml           # App config and Communications permission
├── source/
│   ├── ReadingApp.mc       # App entry, session state
│   ├── ReadingView.mc     # Main timer view + pages input view
│   ├── ReadingDelegate.mc # Input handling + sync (makeWebRequest)
│   ├── ApiConfig.mc.template  # Template for API config (copy or generate from .env)
│   └── ApiConfig.mc       # Generated or manual; do not commit
├── scripts/
│   └── generate_config.sh # Builds ApiConfig.mc from .env
├── resources/
│   ├── drawables.xml
│   ├── strings.xml
│   └── LauncherIcon.png   # App icon (48×48)
└── README.md
```

## Communications permission

The app uses `Toybox.Communications.makeWebRequest`. The manifest must include:

```xml
<iq:permissions>
  <iq:uses-permission id="Communications"/>
</iq:permissions>
```

(See `manifest.xml`.)

## Button mapping (Forerunner 255 Music)

- **Select** – Start session / Stop session / **Confirm pages and send**.
- **Up / Down** – Change pages on the “Pages read?” screen.
- **Back** – Leave the pages screen without sending.

## Technical notes

- **View–Delegate pattern**: `ReadingView` + `ReadingDelegate` for the main screen; `PagesInputView` + `PagesInputDelegate` for pages input.
- **Timer**: `Timer.Timer` every 1000 ms and `WatchUi.requestUpdate()` so the main view updates every second while the session is running.
- **Sync**: `Communications.makeWebRequest` POST with JSON body, `Content-Type: application/json`, and `x-api-key` header.
