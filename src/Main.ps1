# src/Main.ps1 - Event loop, lifecycle, weather fetch

function Start-WeatherApp {
    $state = New-AppState

    # Detect terminal size
    $state.TermWidth  = [Math]::Max(40, [Console]::WindowWidth)
    $state.TermHeight = [Math]::Max(10, [Console]::WindowHeight)

    # Enter alternate screen buffer, hide cursor, capture Ctrl+C
    [Console]::Write("`e[?1049h`e[?25l")
    [Console]::TreatControlCAsInput = $true

    try {
        # Initial weather fetch
        Invoke-WeatherFetch $state

        $state.DirtyAll = $true

        while ($state.Running) {
            # ── Detect terminal resize ───────────────────────────────────────
            $newW = [Math]::Max(40, [Console]::WindowWidth)
            $newH = [Math]::Max(10, [Console]::WindowHeight)
            if ($newW -ne $state.TermWidth -or $newH -ne $state.TermHeight) {
                $state.TermWidth  = $newW
                $state.TermHeight = $newH
                $state.DirtyAll   = $true
            }

            # ── Process keyboard input ───────────────────────────────────────
            Invoke-Input $state
            if (-not $state.Running) { break }

            # ── Auto-refresh every 30 min ───────────────────────────────────
            $sinceRefresh = ([datetime]::UtcNow - $state.LastRefresh).TotalSeconds
            if ($sinceRefresh -ge $script:Config.RefreshIntervalSec) {
                Invoke-WeatherFetch $state
            }

            # ── Geocoding debounce (search mode) ────────────────────────────
            if ($state.Mode -eq 'search' -and
                $null -ne $state.SearchGeoTimer -and
                $state.SearchQuery.Length -ge 2) {
                $geoMs = ([datetime]::UtcNow - $state.SearchGeoTimer).TotalMilliseconds
                if ($geoMs -ge $script:Config.GeoDebounceMs) {
                    $state.SearchGeoTimer = $null
                    try {
                        $results = @(Invoke-GeocodingApi $state.SearchQuery)
                        $state.SearchResults   = $results
                        $state.SearchSelection = 0
                    } catch {
                        $state.SearchResults = @()
                    }
                    $state.DirtyAll = $true
                }
            }

            # ── Render if any panel is dirty ─────────────────────────────────
            if ($state.DirtyAll -or $state.DirtyHeader -or $state.DirtyMain -or $state.DirtyStatus) {
                Invoke-Render $state
            }

            Start-Sleep -Milliseconds $script:Config.FrameDelayMs
        }
    } finally {
        # Restore terminal: show cursor, exit alternate screen
        [Console]::TreatControlCAsInput = $false
        [Console]::Write("`e[?25h`e[?1049l`e[0m")
    }
}

function Invoke-WeatherFetch {
    param($State)

    $State.Loading    = $true
    $State.Error      = $null
    $State.DirtyAll   = $true

    # Show loading frame immediately
    Invoke-Render $State

    try {
        $raw  = Invoke-WeatherApi $State.Lat $State.Lon
        $data = ConvertFrom-WeatherApi $raw

        $State.Current     = $data.Current
        $State.Hourly      = $data.Hourly
        $State.Daily       = $data.Daily
        $State.LastUpdated = [datetime]::UtcNow
        $State.LastRefresh = [datetime]::UtcNow
        $State.Error       = $null
    } catch {
        $State.Error = "Fetch failed: $($_.Exception.Message)"
    } finally {
        $State.Loading  = $false
        $State.DirtyAll = $true
    }
}
