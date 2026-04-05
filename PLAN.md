# PsTUI Weather App — Plan

## Context
Build a pure PowerShell 7 TUI app that fetches weather from yr.no (api.met.no) and displays it with rich terminal graphics. The goal is to showcase what's possible with PowerShell TUI — sparklines, box drawing, truecolor, interactive input — using a practical weather frontend.

---

## File Structure
```
PsTUI/
  Start-Weather.ps1              # Entry point
  src/
    Main.ps1                     # Event loop, lifecycle, action dispatcher
    Config.ps1                   # Constants, colors, API URLs, box chars
    Api.ps1                      # HTTP fetchers (weather + geocoding)
    State.ps1                    # Centralized app state hashtable
    Render.ps1                   # Render orchestrator (StringBuilder buffer)
    Input.ps1                    # Keyboard handler (weather mode + search mode)
    UI/
      Drawing.ps1                # Primitives: ANSI helpers, box drawing, sparklines, bars
      Header.ps1                 # Top bar: app name, location, last-updated
      CurrentWeather.ps1         # Left panel: icon art, temp, wind, humidity, pressure
      HourlyForecast.ps1         # Right panel: 24h sparkline + precip bars + wind arrows
      DailyForecast.ps1          # Full-width 7-day forecast rows with range bars
      SearchOverlay.ps1          # Modal: text input + geocoding results list
      StatusBar.ps1              # Bottom: keybindings, attribution, errors
    Data/
      WeatherIcons.ps1           # symbol_code -> 5-line Unicode art mapping
      Transform.ps1              # Raw API -> hourly/daily/current display structs
```

---

## UI Layout (120x34 minimum)
```
┌─── PsTUI Weather ──────────────────────────────────────────────────────────────────────────────────────────────────┐
│  ☀ PsTUI Weather              Oslo, Norway (59.91°N, 10.75°E)                        Updated 14:30 UTC           │
├────────────────────────────────────────────────┬───────────────────────────────────────────────────────────────────┤
│  CURRENT CONDITIONS                            │  24-HOUR FORECAST                                               │
│                                                │                                                                 │
│      .--.          12°C                        │  Temp °C  ▅▆▇█▇▆▅▄▃▃▂▂▂▃▄▅▆▇█▇▆▅▄▃                            │
│   .-(    ).    Partly Cloudy                   │           12  15  18  21  00  03  06  09                        │
│  (___.__)__)   Feels like 10°C                 │                                                                 │
│                                                │  Precip   ░░▓█░░░░░░░░░░░░░▒▓░░░░░░                            │
│  Wind   → 4.2 m/s (SW)                        │           12  15  18  21  00  03  06  09                        │
│  Humid  ████████░░░░░ 65%                      │                                                                 │
│  Press  1013 hPa →                             │  Wind     ↗ ↗ → → ↘ ↓ ↓ ↙ ← ← ↖ ↑ ↗ ↗ → → ↘ ↓ ↓ ↙ ← ← ↖ ↑│
│  Cloud  75%                                    │                                                                 │
├────────────────────────────────────────────────┴───────────────────────────────────────────────────────────────────┤
│  7-DAY FORECAST                                                                                                   │
│  Mon  ⛅  Partly cloudy    ▃▅▇▆▄   8°  ───●────────  15°   0.2mm ░                                              │
│  Tue  🌧  Light rain       ▂▄▆▅▃   6°  ──●─────────  14°   3.5mm ▓▓                                             │
│  Wed  ☁  Cloudy            ▄▅▆▅▄   9°  ────●───────  13°   0.8mm ░                                              │
│  Thu  ☀  Clear sky         ▅▇█▇▅  10°  ─────●──────  18°   0.0mm                                                │
│  Fri  ⛅  Partly cloudy    ▄▆▇▆▄   9°  ────●───────  16°   0.1mm ░                                              │
│  Sat  🌧  Rain             ▂▃▅▄▂   5°  ─●──────────  12°   8.2mm ████                                           │
│  Sun  🌧  Light rain       ▃▄▆▅▃   7°  ───●────────  14°   2.1mm ▒▒                                             │
├───────────────────────────────────────────────────────────────────────────────────────────────────────────────────┤
│  / Search  ←→ Scroll hours  ↑↓ Select day  R Refresh  Q Quit           Data: yr.no / MET Norway (CC BY 4.0)    │
└───────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

**Search overlay** (modal, centered on screen):
```
┌─── 🔍 Search Location ───────────────┐
│                                       │
│  > oslo█                              │
│                                       │
│    Oslo, Norway                    ◄  │
│    Oslo, Viken, Norway                │
│    Oslob, Cebu, Philippines           │
│    Oslofjorden, Norway                │
│                                       │
│  Enter: Select  Esc: Close            │
└───────────────────────────────────────┘
```

---

## APIs

**Weather** — `https://api.met.no/weatherapi/locationforecast/2.0/compact?lat={lat}&lon={lon}`
- Custom `User-Agent: PsTUI-Weather/1.0 github.com/Nightlurker/PsTUI` (required)
- Returns GeoJSON timeseries: temp, wind, precip, humidity, pressure, cloud%, symbol_code
- Cache with `If-Modified-Since` / `Expires` headers

**Geocoding** — `https://nominatim.openstreetmap.org/search?q={query}&format=json&limit=5`
- 1 req/sec rate limit, requires User-Agent
- Debounce: fire only after 500ms of no typing, minimum 2 chars

---

## Color Scheme (Catppuccin Mocha-inspired, truecolor)

| Element | RGB |
|---|---|
| Background | `24, 24, 36` |
| Borders | `68, 71, 90` |
| Titles | `137, 180, 250` |
| Primary text | `205, 214, 244` |
| Dim text | `108, 112, 134` |
| Temp <=0C | `116, 199, 236` (icy blue) |
| Temp 1-10C | `137, 180, 250` (cool blue) |
| Temp 11-20C | `166, 227, 161` (green) |
| Temp 21-30C | `249, 226, 175` (warm yellow) |
| Temp >30C | `243, 139, 168` (hot red) |
| Precipitation | `116, 199, 236` |
| Wind arrows | `166, 227, 161` |

---

## Event Loop

```
Start-WeatherApp:
  1. Enter alternate screen, hide cursor, TreatControlCAsInput = $true
  2. Fetch default location (Oslo) weather
  3. Loop:
     - [Console]::KeyAvailable -> ReadKey -> dispatch action
     - Action mutates state + sets dirty flags
     - Check terminal resize -> full redraw if changed
     - Check 30-min auto-refresh timer
     - Render dirty panels into StringBuilder -> single [Console]::Write() flush
     - Start-Sleep -Milliseconds 33 (~30 fps)
  4. Finally: show cursor, exit alt screen, restore console
```

Single-threaded. API calls block briefly with a loading indicator. StringBuilder buffer = zero flicker.

---

## Implementation Phases

1. **Foundation** — `Config.ps1`, `Drawing.ps1`, `State.ps1`, `Main.ps1`, `Start-Weather.ps1`
   - App launches, shows bordered empty screen, quits on Q

2. **API + Data** — `Api.ps1`, `Transform.ps1`, `WeatherIcons.ps1`
   - Fetch Oslo weather, transform to hourly/daily/current structs

3. **Weather Display** — All UI panel files + `Render.ps1`
   - Full colored weather display for hardcoded Oslo

4. **Interactivity** — `Input.ps1`, `SearchOverlay.ps1`, Main.ps1 updates
   - Search with geocoding, hourly scroll, daily selection

5. **Polish** — Loading spinner, error display, resize handling, graceful Ctrl+C exit

---

## Verification
- Run `pwsh ./Start-Weather.ps1` in Windows Terminal
- Confirm: boxes render correctly, weather data populates, colors display
- Type `/` -> search overlay appears -> type location -> results appear -> Enter selects -> weather updates
- Arrow keys scroll hourly forecast and select daily rows
- `Q` exits cleanly, terminal restored
- Resize terminal -> layout redraws
