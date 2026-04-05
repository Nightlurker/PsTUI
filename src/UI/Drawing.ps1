# src/UI/Drawing.ps1 - ANSI primitives, color helpers, sparklines, bars

function Get-Fg {
    param([int]$R, [int]$G, [int]$B)
    return "`e[38;2;${R};${G};${B}m"
}

function Get-Bg {
    param([int]$R, [int]$G, [int]$B)
    return "`e[48;2;${R};${G};${B}m"
}

function Get-Reset { return "`e[0m" }
function Get-Bold  { return "`e[1m" }

function Move-Cursor {
    param([int]$Row, [int]$Col)
    return "`e[${Row};${Col}H"
}

function Get-FgColor {
    param([string]$Name)
    $c = $script:Config.Colors[$Name]
    return Get-Fg $c[0] $c[1] $c[2]
}

function Get-BgColor {
    param([string]$Name)
    $c = $script:Config.Colors[$Name]
    return Get-Bg $c[0] $c[1] $c[2]
}

function Get-TempColor {
    param([double]$Temp)
    if     ($Temp -le 0)  { return $script:Config.Colors['TempIcy'] }
    elseif ($Temp -le 10) { return $script:Config.Colors['TempCool'] }
    elseif ($Temp -le 20) { return $script:Config.Colors['TempMild'] }
    elseif ($Temp -le 30) { return $script:Config.Colors['TempWarm'] }
    else                  { return $script:Config.Colors['TempHot'] }
}

function Get-TempFg {
    param([double]$Temp)
    $c = Get-TempColor $Temp
    return Get-Fg $c[0] $c[1] $c[2]
}

function Get-Sparkline {
    param([double[]]$Values, [int]$Width)
    $blocks = $script:Config.Sparkline
    if ($null -eq $Values -or $Values.Count -eq 0) { return ' ' * $Width }

    $min   = ($Values | Measure-Object -Minimum).Minimum
    $max   = ($Values | Measure-Object -Maximum).Maximum
    $range = $max - $min
    if ($range -eq 0) { $range = 1 }

    $sb = [System.Text.StringBuilder]::new($Width)
    for ($i = 0; $i -lt $Width; $i++) {
        $srcIdx = if ($Width -gt 1) { [int]($i * ($Values.Count - 1) / ($Width - 1)) } else { 0 }
        $srcIdx = [Math]::Min($srcIdx, $Values.Count - 1)
        $v   = ($Values[$srcIdx] - $min) / $range
        $bi  = [Math]::Min([int]($v * 7 + 0.5), 7)
        $null = $sb.Append($blocks[$bi])
    }
    return $sb.ToString()
}

function Get-HBar {
    param([double]$Fraction, [int]$Width)
    $filled = [Math]::Max(0, [Math]::Min([int]([Math]::Round($Fraction * $Width)), $Width))
    $fg  = Get-FgColor 'Titles'
    $dim = Get-FgColor 'Dim'
    $full  = [string][char]0x2588  # █
    $empty = [string][char]0x2591  # ░
    return "${fg}$($full * $filled)${dim}$($empty * ($Width - $filled))"
}

function Get-WindArrow {
    param([double]$Degrees)
    # Met.no: wind_from_direction — the direction FROM which wind blows
    # Arrow should point in the direction wind is GOING (opposite)
    $arrows = @([char]0x2193,[char]0x2199,[char]0x2190,[char]0x2196,
                [char]0x2191,[char]0x2197,[char]0x2192,[char]0x2198)
    $idx = [int](($Degrees + 22.5) / 45) % 8
    return $arrows[$idx]
}

function Get-WindDir {
    param([double]$Degrees)
    $dirs = @('N','NE','E','SE','S','SW','W','NW')
    $idx  = [int](($Degrees + 22.5) / 45) % 8
    return $dirs[$idx]
}

function Get-PrecipBar {
    param([double]$Mm)
    if ($Mm -le 0)   { return ' ' }
    if ($Mm -lt 0.5) { return [char]0x2591 }  # ░
    if ($Mm -lt 2)   { return [char]0x2592 }  # ▒
    if ($Mm -lt 5)   { return [char]0x2593 }  # ▓
    return [char]0x2588                        # █
}

function Get-RangeBar {
    param([double]$MinFrac, [double]$MaxFrac, [int]$Width)
    $dim = Get-FgColor 'Dim'
    $fg  = Get-FgColor 'Titles'
    $bar = ''
    for ($i = 0; $i -lt $Width; $i++) {
        $pos = if ($Width -gt 1) { $i / ($Width - 1) } else { 0.5 }
        if ($pos -ge ($MinFrac - 0.04) -and $pos -le ($MaxFrac + 0.04)) {
            $bar += "${fg}$([char]0x25CF)"   # ●
        } else {
            $bar += "${dim}$([char]0x2500)"  # ─
        }
    }
    return $bar
}

function Format-WeatherDesc {
    param([string]$Symbol)
    $map = [ordered]@{
        'clearsky'       = 'Clear Sky'
        'fair'           = 'Fair'
        'partlycloudy'   = 'Partly Cloudy'
        'cloudy'         = 'Cloudy'
        'fog'            = 'Foggy'
        'heavyrainandthunder' = 'Heavy Thunderstorm'
        'rainandthunder' = 'Thunderstorm'
        'rainshowers'    = 'Rain Showers'
        'heavyrain'      = 'Heavy Rain'
        'lightrain'      = 'Light Rain'
        'rain'           = 'Rain'
        'sleet'          = 'Sleet'
        'snow'           = 'Snow'
        'thunder'        = 'Thunder'
    }
    $code = $Symbol -replace '_day$|_night$|_polartwilight$', ''
    foreach ($key in $map.Keys) {
        if ($code -like "${key}*") { return $map[$key] }
    }
    return $Symbol
}
