# src/Config.ps1 - Constants, colors, API URLs, box-drawing characters

$script:Config = @{
    # API
    WeatherApiUrl      = 'https://api.met.no/weatherapi/locationforecast/2.0/compact'
    GeocodingUrl       = 'https://nominatim.openstreetmap.org/search'
    UserAgent          = 'PsTUI-Weather/1.0 github.com/Nightlurker/PsTUI'

    # Timing
    RefreshIntervalSec = 1800   # 30 minutes
    FrameDelayMs       = 33     # ~30 fps
    GeoDebounceMs      = 500

    # Layout
    MinWidth           = 120
    MinHeight          = 34

    # Colors (RGB arrays)
    Colors = @{
        Background = @(24,  24,  36)
        Borders    = @(68,  71,  90)
        Titles     = @(137, 180, 250)
        Text       = @(205, 214, 244)
        Dim        = @(108, 112, 134)
        TempIcy    = @(116, 199, 236)
        TempCool   = @(137, 180, 250)
        TempMild   = @(166, 227, 161)
        TempWarm   = @(249, 226, 175)
        TempHot    = @(243, 139, 168)
        Precip     = @(116, 199, 236)
        Wind       = @(166, 227, 161)
        Accent     = @(203, 166, 247)
        Red        = @(243, 139, 168)
        Green      = @(166, 227, 161)
        Yellow     = @(249, 226, 175)
    }

    # Box-drawing characters (stored as strings so * repetition works)
    Box = @{
        TL   = [string][char]0x250C  # ┌
        TR   = [string][char]0x2510  # ┐
        BL   = [string][char]0x2514  # └
        BR   = [string][char]0x2518  # ┘
        H    = [string][char]0x2500  # ─
        V    = [string][char]0x2502  # │
        TT   = [string][char]0x252C  # ┬
        TB   = [string][char]0x2534  # ┴
        TL2  = [string][char]0x251C  # ├
        TR2  = [string][char]0x2524  # ┤
    }

    # Sparkline blocks (8 levels)
    Sparkline = @([char]0x2581,[char]0x2582,[char]0x2583,[char]0x2584,
                  [char]0x2585,[char]0x2586,[char]0x2587,[char]0x2588)

    # Default location
    DefaultLocation = @{
        Name = 'Oslo, Norway'
        Lat  = 59.9139
        Lon  = 10.7522
    }
}
