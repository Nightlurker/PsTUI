# src/UI/CurrentWeather.ps1 - Left panel: icon art, temp, wind, humidity, pressure

function Render-CurrentWeather {
    param([System.Text.StringBuilder]$Buf, $State)

    $w      = $State.TermWidth
    $bg     = Get-BgColor 'Background'
    $fg     = Get-FgColor 'Text'
    $dim    = Get-FgColor 'Dim'
    $titleFg = Get-FgColor 'Titles'

    # Row 4: panel title
    $null = $Buf.Append("$(Move-Cursor 4 3)${bg}${titleFg}CURRENT CONDITIONS")

    if ($State.Loading) {
        $spinChars = @([char]0x280B,[char]0x2819,[char]0x2839,[char]0x2838,
                       [char]0x283C,[char]0x2834,[char]0x2826,[char]0x2827,
                       [char]0x2807,[char]0x280F)
        $frame = $spinChars[[int]([datetime]::UtcNow.Millisecond / 100) % 10]
        $null  = $Buf.Append("$(Move-Cursor 8 5)${bg}${dim}${frame} Loading weather data...")
        return
    }

    if (-not $State.Current) { return }

    $cur     = $State.Current
    $icon    = Get-WeatherIcon $cur.Symbol
    $iconFg  = Get-TempFg $cur.Temp
    $iconCol = 5

    # Icon: 5 lines, rows 5-9, 11 chars wide
    for ($i = 0; $i -lt 5; $i++) {
        $line = if ($i -lt $icon.Count) { $icon[$i] } else { '           ' }
        if ($line.Length -gt 11) { $line = $line.Substring(0, 11) }
        $line = $line.PadRight(11)
        $null = $Buf.Append("$(Move-Cursor (5+$i) $iconCol)${bg}${iconFg}${line}")
    }

    # Temp and description — col 18 (gap after icon)
    $dataCol = $iconCol + 13
    $tempFg  = Get-TempFg $cur.Temp
    $tempStr = "$([Math]::Round($cur.Temp, 1))°C"
    $null    = $Buf.Append("$(Move-Cursor 5 $dataCol)${bg}${tempFg}$(Get-Bold)${tempStr}$(Get-Reset)${bg}")

    $desc = Format-WeatherDesc $cur.Symbol
    $null = $Buf.Append("$(Move-Cursor 6 $dataCol)${bg}${fg}${desc}")

    $feelsFg = Get-TempFg $cur.FeelsLike
    $null    = $Buf.Append("$(Move-Cursor 7 $dataCol)${bg}${dim}Feels like ${feelsFg}$([Math]::Round($cur.FeelsLike,1))°C")

    # Row 9: Wind
    $arrow  = Get-WindArrow $cur.WindDir
    $windFg = Get-FgColor 'Wind'
    $dirStr = Get-WindDir $cur.WindDir
    $wsStr  = [Math]::Round($cur.WindSpeed, 1)
    $null   = $Buf.Append("$(Move-Cursor 9 3)${bg}${dim}Wind   ${windFg}${arrow} ${wsStr} m/s (${dirStr})")

    # Row 10: Humidity bar
    $humFrac = [Math]::Min(1.0, $cur.Humidity / 100.0)
    $bar     = Get-HBar $humFrac 12
    $null    = $Buf.Append("$(Move-Cursor 10 3)${bg}${dim}Humid  ${bar}${dim} $([int]$cur.Humidity)%")

    # Row 11: Pressure
    $null = $Buf.Append("$(Move-Cursor 11 3)${bg}${dim}Press  ${fg}$([int]$cur.Pressure) hPa")

    # Row 12: Cloud cover
    $null = $Buf.Append("$(Move-Cursor 12 3)${bg}${dim}Cloud  ${fg}$([int]$cur.CloudCover)%")
}
