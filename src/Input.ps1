# src/Input.ps1 - Keyboard handler (weather mode + search mode)

function Invoke-Input {
    param($State)

    while ([Console]::KeyAvailable) {
        $key = [Console]::ReadKey($true)

        # Global: Ctrl+C always quits
        if ($key.Key -eq [ConsoleKey]::C -and ($key.Modifiers -band [ConsoleModifiers]::Control)) {
            $State.Running = $false
            return
        }

        if ($State.Mode -eq 'weather') {
            Handle-WeatherKey $key $State
        } elseif ($State.Mode -eq 'search') {
            Handle-SearchKey $key $State
        }
    }
}

function Handle-WeatherKey {
    param($Key, $State)

    switch ($Key.Key) {
        ([ConsoleKey]::RightArrow) {
            $State.HourlyOffset++
            $State.DirtyMain = $true
        }
        ([ConsoleKey]::LeftArrow) {
            if ($State.HourlyOffset -gt 0) {
                $State.HourlyOffset--
                $State.DirtyMain = $true
            }
        }
        ([ConsoleKey]::DownArrow) {
            if ($State.Daily -and $State.SelectedDay -lt ($State.Daily.Count - 1)) {
                $State.SelectedDay++
                $State.DirtyMain = $true
            }
        }
        ([ConsoleKey]::UpArrow) {
            if ($State.SelectedDay -gt 0) {
                $State.SelectedDay--
                $State.DirtyMain = $true
            }
        }
        default {
            $ch = $Key.KeyChar
            switch -CaseSensitive ($ch) {
                'q' { $State.Running = $false }
                'Q' { $State.Running = $false }
                'r' {
                    $State.LastRefresh = [datetime]::MinValue
                    $State.DirtyAll    = $true
                }
                'R' {
                    $State.LastRefresh = [datetime]::MinValue
                    $State.DirtyAll    = $true
                }
                '/' {
                    $State.Mode            = 'search'
                    $State.SearchQuery     = ''
                    $State.SearchResults   = @()
                    $State.SearchSelection = 0
                    $State.SearchGeoTimer  = $null
                    $State.DirtyAll        = $true
                }
            }
        }
    }
}

function Handle-SearchKey {
    param($Key, $State)

    switch ($Key.Key) {
        ([ConsoleKey]::Escape) {
            $State.Mode     = 'weather'
            $State.DirtyAll = $true
        }
        ([ConsoleKey]::Enter) {
            if ($State.SearchResults -and $State.SearchResults.Count -gt 0) {
                $sel = $State.SearchResults[$State.SearchSelection]
                $State.LocationName    = $sel.DisplayName
                $State.Lat             = $sel.Lat
                $State.Lon             = $sel.Lon
                $State.Mode            = 'weather'
                $State.LastRefresh     = [datetime]::MinValue
                $State.HourlyOffset    = 0
                $State.SelectedDay     = 0
                $State.DirtyAll        = $true
            }
        }
        ([ConsoleKey]::DownArrow) {
            if ($State.SearchResults -and $State.SearchSelection -lt ($State.SearchResults.Count - 1)) {
                $State.SearchSelection++
                $State.DirtyAll = $true
            }
        }
        ([ConsoleKey]::UpArrow) {
            if ($State.SearchSelection -gt 0) {
                $State.SearchSelection--
                $State.DirtyAll = $true
            }
        }
        ([ConsoleKey]::Backspace) {
            if ($State.SearchQuery.Length -gt 0) {
                $State.SearchQuery    = $State.SearchQuery.Substring(0, $State.SearchQuery.Length - 1)
                $State.SearchGeoTimer = [datetime]::UtcNow
                $State.DirtyAll       = $true
            }
        }
        default {
            $ch = $Key.KeyChar
            if ($ch -ge ' ') {
                $State.SearchQuery    += $ch
                $State.SearchGeoTimer  = [datetime]::UtcNow
                $State.DirtyAll        = $true
            }
        }
    }
}
