# sidviz_u64

Real-time waveform visualizer for the Commodore 64, driven by a Windows, Mac, or Linux machine over the [Ultimate 64 (U64)](https://ultimate64.com) network API. Plays SID files, MP3s/audio files, and streams from YouTube, SoundCloud, and Spotify — and renders the live waveform on a real C64 screen with a scrolling metadata ticker.

```
+------------------------------------------------------+
|  sidviz_u64  v2.0.5  build 2026-11-19                |
+------------------------------------------------------+
|  File: Commando.sid                                  |
|  Title        Commando                               |
|  Author       Rob Hubbard                            |
|  Released     1985 Electric Dreams                   |
|  Speed        CIA                                    |
|  Length       3:30                                   |
|  Format       PSID v2                                |
+------------------------------------------------------+
```

---

## How it works

`sidviz_u64.py` or the compiled executable found in [Releases](https://github.com/sidchoudhuri/sidviz_u64/releases) tab runs on Windows, Linux, or Mac. It reboots the C64 via the U64 API, uploads a small 6502 program (`sidviz.prg`), and then streams waveform frames into C64 screen RAM at up to 10 fps. A scrolling PETSCII ticker on row 1 shows the track metadata. Audio plays on the Mac or on real C64 hardware for SID files.

---

## Requirements

### Hardware
- Ultimate 64 (U64) connected to your local network

### Software

| Tool | Purpose |
|---|---|
| Python 3 | Runtime |
| `ffmpeg` | Waveform frame generation |
| `ffplay` | Audio playback (MP3 / streams) |
| `ffprobe` | Audio file metadata |
| `sidplayfp` | SID emulation and playback |
| `yt-dlp` | YouTube, SoundCloud, and Spotify streaming (optional) |
| `64tass` | Assembles `sidviz.prg` — build time only |

#### macOS

```bash
brew install ffmpeg sidplayfp yt-dlp
brew install 64tass  # build time only
```

#### Linux (Debian / Ubuntu)

```bash
sudo apt install ffmpeg sidplayfp 64tass
pip install yt-dlp          # or: pipx install yt-dlp
```

> **Note:** Package names and availability vary by distro and release. If `sidplayfp` or `64tass` are not in your repos, see the build-from-source notes below.

#### Linux (Fedora / RHEL)

```bash
sudo dnf install ffmpeg      # may require RPM Fusion
sudo dnf install 64tass
pip install yt-dlp
# sidplayfp: build from source (see below)
```

### Linux (Arch)
```
sudo pacman -S --needed ffmpeg sidplayfp yt-dlp 64tass
# sidplayfp and 64tass may need to be installed via AUR:
yay -S sidplayfp 64tass
```

#### IDUN Cartridge Linux (Arch 32-bit)

```bash
sudo pacman -S --needed sidplayfp yt-dlp 64tass
# ffmpeg: 32-bit ARM version needed
wget https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-armhf-static.tar.xz
tar xvf ffmpeg-release-armhf-static.tar.xz
cd ffmpeg-*-armhf-static/
# verify version
./ffmpeg -version
sudo cp ffmpeg ffprobe /usr/local/bin
```

#### Building sidplayfp from source (any Linux)

```bash
sudo apt install libsidplayfp-dev   # or equivalent for your distro
# or build from: https://github.com/libsidplayfp/sidplayfp
```

#### Building 64tass from source (any Linux)

```bash
# https://sourceforge.net/projects/tass64/
./configure && make && sudo make install
```

---

## Setup

### 1. Build the C64 program or use the included .prg file

```bash
64tass -a -B -o sidviz.prg sidviz.asm
```

This only needs to be done if the assembly file has changed.

### 2. Run the Python script or the platform-specific compiled binary

```bash
sidviz_u64-Linux [file | URL] [options]

sidviz_u64-macOS [file | URL] [options]

sidviz_u64-Windows.exe [file | URL] [options]
```
```bash
python3 sidviz_u64.py [file | URL] [options]
```

If no file is given the script prompts for one interactively.

---

## Usage

```
usage: sidviz_u64 [-h] [--ip IP] [--color] [--no-color] [--sid] [--audio]
                  [--c64audio] [--macaudio] [--fps FPS] [--save FILE.mp3]
                  [--yt-search QUERY] [--yt-max YT_MAX]
                  [--cookies-from-browser BROWSER] [--cookies FILE]
                  [--showwaves] [--showfreqs] [--avectorscope]
                  [--showspectrum] [--ahistogram]
                  [--version]
                  [file]

SID/audio waveform visualizer for C64 via U64 API

positional arguments:
  file             Audio/SID file, or YouTube / SoundCloud / Spotify URL

options:
  --ip IP          U64 IP address (default: 192.168.2.64)
  --color          Start with rainbow color mode
  --no-color       Start with white density color mode
  --sid            Force SID file mode
  --audio          Force audio file mode
  --c64audio       Play SID audio on C64 hardware (experimental)
  --macaudio       Play SID audio locally via sidplayfp (default)
  --fps FPS        Waveform frame rate (default: 10)
  --save FILE.mp3  Save stream to MP3 while playing (streaming modes)
  --yt-search QUERY
                   Search YouTube by title/artist and choose a result
  --yt-max YT_MAX  Max YouTube search results (default: 10)
  --cookies-from-browser BROWSER
                   Pull cookies from a browser for yt-dlp auth
                   (chrome, firefox, safari, edge, brave, chromium, …)
  --cookies FILE   Netscape-format cookies file for yt-dlp auth
  --showwaves      Visualization: scrolling waveform (default)
  --showfreqs      Visualization: frequency spectrum bars
  --avectorscope   Visualization: Lissajous vector scope
  --showspectrum   Visualization: scrolling spectrogram
  --ahistogram     Visualization: scrolling amplitude histogram
  --version        Show version and exit
```

### Interactive controls

While streaming, the following keys are active in the terminal:

| Key | Action |
|---|---|
| `c` / `C` | Cycle color mode (rainbow → white → fire → …) |
| `q` / `Q` / Ctrl-C | Stop playback and quit |

---

## Modes

Mode is detected automatically from the file extension or URL. You can override with `--sid` or `--audio`.

### SID files (`.sid`)

```bash
python3 sidviz_u64.py tune.sid
```

`sidplayfp` emulates the SID chip and outputs audio to the Mac speaker. The waveform is generated from the same audio via a named pipe. Song length is read from the SID header and used to stop playback automatically.

When prompted, you can choose to play audio **locally via sidplayfp** (default) or on real **C64 hardware** (see below).

#### C64 hardware audio (experimental)

```bash
python3 sidviz_u64.py tune.sid --c64audio
```

The PSID binary is parsed, uploaded into C64 RAM, and the init/play addresses are wired up via trampoline routines at `$C600`/`$C610`. The C64's CIA1 timer is set to PAL 50 Hz so the SID driver runs at the correct rate. The waveform visualization still comes from `sidplayfp` on the Mac.

Constraints:
- SID code must not overlap `$0810–$0900` or `$C000–$C6FF` (used by sidviz)
- Screen RAM overlap (`$0400–$07E7`) causes artifacts on rows 0–7 only — the waveform area (rows 8–24) is unaffected
- The play routine must end with `RTS` — most PSID files do; some RSID files do not

### Audio files (MP3, FLAC, WAV, etc.)

```bash
python3 sidviz_u64.py track.mp3
```

`ffplay` handles audio playback. `ffmpeg` generates waveform frames directly from the file. Metadata (title, artist, album, duration, etc.) is read via `ffprobe`.

### Streaming (YouTube / SoundCloud / Spotify)

Pass any supported URL and the mode is detected automatically. `yt-dlp` is required for all streaming.

> **Note:** Always quote URLs in the terminal — characters like `?`, `&`, and `=` are interpreted by zsh/bash as glob or special characters and will cause a "no matches found" error if unquoted.

#### YouTube

```bash
python3 sidviz_u64.py 'https://www.youtube.com/watch?v=...'
python3 sidviz_u64.py 'https://youtu.be/...'
python3 sidviz_u64.py --yt-search "artist - title"
```

Two parallel `yt-dlp` processes are opened — one piped to `ffplay` for audio, one piped to `ffmpeg` for waveform generation. `yt-dlp` handles all range requests and DASH segment management internally, so the full track plays correctly.

#### SoundCloud

```bash
python3 sidviz_u64.py 'https://soundcloud.com/artist/track'
```

Works identically to YouTube. `yt-dlp` handles SoundCloud URLs natively — same pipe architecture, no extra steps.

#### Spotify

```bash
python3 sidviz_u64.py 'https://open.spotify.com/track/...'
```

Spotify audio is DRM-protected and cannot be streamed directly. Instead:

1. `yt-dlp` extracts the track title and artist from the Spotify page
2. The best match is found on YouTube using `yt-dlp ytsearch1:"Artist - Title"`
3. The stream plays from that YouTube result

The info box and ticker show the **Spotify metadata** (correct title, artist, album). Only public tracks are supported — private or region-locked tracks will fail before the C64 reboots.

#### Metadata fetched before the C64 reboots

For all streaming modes, metadata is fetched and the URL is validated before the C64 reboots, so a bad URL or missing `yt-dlp` fails fast with a clear error.

#### Age-restricted or sign-in required videos

Some YouTube videos require authentication (age-restricted content, or when YouTube returns a "Sign in to confirm" error). Pass cookies to `yt-dlp` using either flag:

```bash
# Pull cookies directly from an installed browser (no export needed):
python3 sidviz_u64.py 'https://www.youtube.com/watch?v=...' --cookies-from-browser chrome
python3 sidviz_u64.py --yt-search "artist title" --cookies-from-browser firefox

# Or point to a Netscape-format cookies file:
python3 sidviz_u64.py 'https://www.youtube.com/watch?v=...' --cookies ~/cookies.txt
```

Accepted browser names for `--cookies-from-browser`: `chrome`, `firefox`, `safari`, `edge`, `brave`, `chromium`, `opera`, `vivaldi`, `whale`.

When one of these flags is set, the cookies are forwarded to **every** `yt-dlp` call — metadata, search, audio stream, waveform stream, and `--save`.

If you hit the error without having set a cookie flag, sidviz prints a hint:

```
[!] yt-dlp metadata failed: ERROR: [youtube] …: Sign in to confirm your age. …
[!] Hint: re-run with --cookies-from-browser BROWSER (e.g. chrome, firefox, safari)
```

> **Note on exporting YouTube cookies:** YouTube rotates cookies on open browser tabs, so a naively exported file may be stale. For a stable cookie file: open a **private/incognito window**, log into YouTube, navigate to `https://www.youtube.com/robots.txt`, export only the `youtube.com` cookies with a browser extension (e.g. *Get cookies.txt LOCALLY* for Chrome, *cookies.txt* for Firefox), then **close the incognito window immediately**.

#### Save to MP3 while playing

```bash
python3 sidviz_u64.py 'https://www.youtube.com/watch?v=...' --save output.mp3
python3 sidviz_u64.py 'https://soundcloud.com/artist/track' --save output.mp3
```

A third `yt-dlp` process downloads and converts the stream to MP3 in parallel with playback. Works for YouTube and SoundCloud. For Spotify, the saved file comes from the YouTube match.

---
## Camera (webcam PETSCII art)

```bash
python3 sidviz_c64.py --camera
python3 sidviz_c64.py --camera --camera-device 1
```
Live webcam video is captured by ffmpeg, converted to grayscale, scaled to 40×17 character cells, and mapped to PETSCII block characters — then streamed to the C64 at up to 10 fps. The ticker, color cycling, and all audio modes work normally alongside the camera feed.

Without C64 hardware audio, the camera expands to rows 2–24 (22 rows). With C64 audio, it is restricted to rows 8–24 (17 rows) to avoid overwriting SID driver code.

With audio:
```bash
# Webcam + local SID audio
python3 sidviz_c64.py tune.sid --camera

# Webcam + YouTube audio (no waveform overlay)
python3 sidviz_c64.py 'https://youtu.be/...' --camera

# Webcam + YouTube search
python3 sidviz_c64.py --yt-search "artist title" --camera

# Webcam + audio waveform blended into the camera image
python3 sidviz_c64.py tune.mp3 --camera --blend-viz showwaves
```
Options:

| Option | Description |
|---|---|
| --camera | Enable webcam mode |
| --camera-device N	| Select capture device index (default: 0) |
| --blend-viz MODE | Overlay audio waveform on camera image (same modes as --showwaves etc.) |
| --list-cameras | List available camera devices and exit |
| --save-petscii FILE.mp4 | Save the PETSCII rendering itself as an MP4 video (camera and video modes) |

The webcam crop is adaptive — any source aspect ratio (16:9, 4:3, square) is center-cropped to fill the 40-wide C64 character grid without stretching.

---

## Color modes

Three palette modes cycle with `c`:

| Mode | Description |
|---|---|
| **Rainbow** | Each waveform density level gets a different colour, cycling through the spectrum |
| **White** | Brightness mapped to waveform density — brighter = louder |
| **Fire** | Warm fire palette from black through red, orange, and yellow |

Start in a specific mode with `--color` (rainbow) or `--no-color` (white), or choose at the prompt.

---

## Ticker

Metadata is converted to PETSCII and scrolled across row 1 of the C64 screen. Fields are separated by ` * `. Maximum 253 characters.

| Mode | Fields shown |
|---|---|
| SID | Title · Author · Released · Song Speed · Song Length · Format · Addresses |
| Audio / Streaming | Title · Artist · Album · Date · Genre · Duration · Bitrate · Format |

---

## Koalavideo REU videos

`--save-reu FILE.reu` turns a video (a file, a link, or `--yt-search`) into a Koalavideo REU:
real C64 Koala pictures with sampled sound, for daddlerTL's Koalavideo v06 player. It asks for
the shape (16:10, 16:9, 4:3, 2.35:1), the speed (6.25 to 25 fps), the sound (SID 6581/8580
through the Mahoney table, Ultimate Audio, or none), the palette, the dithering and an optional
blended audio visualizer, and takes `--replace-audio` (a .sid or audio file; the video loops
until it ends). A 16 MB REU holds about 2 min 20 s at 16:9 and 12.5 fps with sound.

`--play-reu` sends it to the Ultimate and starts the player (after `--save-reu`, or with a .reu
file), in one of two ways (`--reu-send`):

- `sd` (the default, fast): the .reu goes by FTP to `/SD/viz/` (`--reu-folder` for another place;
  the folder is made if it isn't there), then a small loader (`reuload.asm`) asks the Ultimate,
  through its command interface, to load it into the REU itself. It's deleted from the SD card
  afterwards, unless `--reu-keep`.
- `direct` (slower, nothing on the SD card): the loader copies the video into the REU a block at a
  time, through the C64's memory.

Either way sidviz then compares 32 KB at the start, the middle and the end of the REU with the
video, so an older one can't play instead, and starts the player. For the video it sets, for that
session only (the Ultimate's saved settings are unchanged): the REU on at 16 MB, no cartridge (it
would stop the REU), the command interface on, and Ultimate Audio mapped for an Ultimate Audio
video.

**The song's details.** A scroller can be drawn into the pictures: `--reu-text` (twice for two
rows; `song` takes the title, artist or author, album and year from the .sid or the audio file's
tags, or the video's title), over the video or on a black strip of its own
(`--reu-scroll overlay|strip`; the video shrinks to make room), at the top or bottom
(`--reu-scroll-at`), normal or double size (`--reu-scroll-size 1|2`), in a C64 colour, rainbow,
moving rainbow bands or cycling colours (`--reu-scroll-color 0-15|rainbow|bands|cycle`), with a
shadow colour, `auto` (each spot's darkest video colour, so the video keeps more of its colours)
or none (`--reu-scroll-shadow 0-15|auto|off`), slow, medium or fast
(`--reu-scroll-speed`). A row that fits stays still in the middle; a longer one scrolls.
`--reu-info` (repeat for more lines; `song` for the song's details) fills the player's info
screen, which it shows before the video until a key is pressed on the C64.

**The C64U's lights.** With `--play-reu --reu-leds`, the case strip and keyboard lights flash with
the video's sound while it plays, for a video with Ultimate Audio sound (`--reu-sound ua`). The
lights follow the SID at $D400, so sidviz drives a silent fake SID there (in SID music mode), then
puts the settings back at the end (nothing is saved to flash). The player loops the video, and the
lights loop with it until you stop sidviz. With SID sound the player uses
$D400 itself, so the lights can't follow it.

```bash
python3 sidviz_c64.py clip.mp4 --save-reu clip.reu --replace-audio tune.sid --play-reu
python3 sidviz_c64.py clip.mp4 --save-reu clip.reu --replace-audio song.mp3 --reu-text song \
    --reu-scroll strip --reu-scroll-color rainbow --reu-info song --play-reu --reu-leds
python3 sidviz_c64.py clip.reu --play-reu
```

**Credits.** Koalavideo (the format and `koalavideo.prg`, the player) is by **daddlerTL**,
2022-2026, freeware and open source; as he asks, his name stays with it. The Mahoney sample
tables are from his BREADAMP REUmaker. `koalavideo.prg` is his program, included unchanged and
not covered by this repository's GPL; `koalavideo.py` writes the REU as his Koalavideo v06
REUmaker does. `koalavideo-reu-play.prg` is his player with only its start changed: its SYS line
goes to 7 bytes added at the end that clear $F0 and start it, so on an Ultimate it plays the
video already in the REU instead of opening its file browser. sidviz uses it; on its own, load a
Koalavideo .reu into the REU (REU on at 16 MB), then run it.

---

## Engine mode (for Viz)

`--engine` runs sidviz under Viz, the desktop app, with no terminal:

- **Questions** are answered from `--answers`, a JSON object keyed by each question's wording up
  to its `?`, in any case (for example `{"visualization": "2", "flash the c64u's leds with the
  music": "y"}`). A question it doesn't answer takes its default.
- **Keys** come in on stdin, one per line: `c`, `v`, `w`, `0`-`5`, `q`. When stdin closes,
  sidviz stops.
- **Status** goes out as lines starting `@viz ` followed by JSON: `hello` (version), `question`
  (each question, its answer, and whether it took the default), `info` (the track), `frame`
  (once a second), `state` (after a key), `reu-make` / `reu-send` (progress), `error` and
  `exit` (the exit code).

Everything else prints as usual, so the same run reads the same in a terminal.

---

## Memory map

| Address | Owner | Description |
|---|---|---|
| `$C000` | Python | Frame flag — Python sets 1, ASM clears after display |
| `$C001` | Python | Color flag — 1=white, 2=rainbow, 3=fire |
| `$C002` | Python | C64 audio flag — 0=off, 1=waiting, 2=SID ready |
| `$C003` | ASM | SID play flag — IRQ sets 1, main loop calls play and clears |
| `$C100–$C3A7` | Python | Frame buffer — 680 bytes PETSCII (rows 8–24) |
| `$C500–$C5FB` | Python | Ticker buffer — up to 253 PETSCII chars |
| `$C5FC` | ASM | Color mode — 0=rainbow, 1=white, 2=fire |
| `$C5FD` | ASM | IRQ tick counter |
| `$C5FE` | Python | Ticker length |
| `$C5FF` | ASM | Ticker read position |
| `$C600` | Python | `JMP initAddress` trampoline (C64 audio mode) |
| `$C610` | Python | `JMP playAddress` trampoline (C64 audio mode) |
