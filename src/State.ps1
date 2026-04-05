# src/State.ps1 - Centralized application state

function New-AppState {
    return @{
        # Location
        LocationName = 'Oslo, Norway'
        Lat          = 59.9139
        Lon          = 10.7522

        # Weather data
        Current  = $null
        Hourly   = @()
        Daily    = @()

        # UI mode
        Mode            = 'weather'   # 'weather' | 'search'
        HourlyOffset    = 0
        SelectedDay     = 0

        # Search state
        SearchQuery     = ''
        SearchResults   = @()
        SearchSelection = 0
        SearchGeoTimer  = $null

        # Status
        Running      = $true
        Loading      = $false
        Error        = $null
        LastUpdated  = $null
        LastRefresh  = [datetime]::MinValue

        # Terminal dimensions
        TermWidth    = 0
        TermHeight   = 0

        # Dirty flags
        DirtyAll     = $true
        DirtyHeader  = $false
        DirtyMain    = $false
        DirtyStatus  = $false
    }
}
