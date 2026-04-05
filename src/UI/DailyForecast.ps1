# src/UI/DailyForecast.ps1 - Full-width 7-day forecast rows with range bars

function Render-DailyForecast {
    param([System.Text.StringBuilder]$Buf, $State)

    $w       = $State.TermWidth
    $bg      = Get-BgColor 'Background'
    $fg      = Get-FgColor 'Text'
    $dim     = Get-FgColor 'Dim'
    $titleFg = Get-FgColor 'Titles'
    $precipFg = Get-FgColor 'Precip'

    # Row 15: section title
    $null = $Buf.Append("$(Move-Cursor 15 3)${bg}${titleFg}7-DAY FORECAST")

    if (-not $State.Daily -or $State.Daily.Count -eq 0) { return }

    # Global temp range for proportional range bar
    $allMin = ($State.Daily | ForEach-Object { $_.MinTemp } | Measure-Object -Minimum).Minimum
    $allMax = ($State.Daily | ForEach-Object { $_.MaxTemp } | Measure-Object -Maximum).Maximum
    $range  = $allMax - $allMin
    if ($range -le 0) { $range = 1 }

    $barW = 12

    for ($i = 0; $i -lt [Math]::Min($State.Daily.Count, 7); $i++) {
        $day = $State.Daily[$i]
        $row = 16 + $i

        # Background: highlight selected day
        $rowBg = $bg
        $rowFg = $fg
        if ($i -eq $State.SelectedDay) {
            $selBg = Get-Bg 38 38 55
            $rowBg = $selBg
            $rowFg = $titleFg
        }

        # Clear the row (inner width)
        $null = $Buf.Append("$(Move-Cursor $row 2)${rowBg}$(' ' * ($w - 3))")

        $dayName  = $day.Date.ToString('ddd')
        $emoji    = Get-WeatherEmoji $day.Symbol
        $desc     = Format-WeatherDesc $day.Symbol
        # Fixed width: 15 chars, truncate if needed
        if ($desc.Length -gt 15) { $desc = $desc.Substring(0, 14) + [char]0x2026 }
        $desc = $desc.PadRight(15)

        $spark    = Get-Sparkline $day.TempCurve 5
        $minFrac  = ($day.MinTemp - $allMin) / $range
        $maxFrac  = ($day.MaxTemp - $allMin) / $range
        $rangeBar = Get-RangeBar $minFrac $maxFrac $barW
        $minFg    = Get-TempFg $day.MinTemp
        $maxFg    = Get-TempFg $day.MaxTemp
        $minStr   = "$([int][Math]::Round($day.MinTemp))°".PadLeft(4)
        $maxStr   = "$([int][Math]::Round($day.MaxTemp))°".PadLeft(4)
        $precipStr = "$([Math]::Round($day.Precip,1))mm".PadLeft(6)

        $precipBar = ''
        if ($day.Precip -gt 0) {
            $bars = [Math]::Min([int](($day.Precip / 2.0) + 0.5) + 1, 5)
            $precipBar = [string]([char]0x2588) * $bars
        }

        # Build the row string (no emoji width calculation; leave 2 spaces after emoji)
        $line = "  ${rowFg}${dayName} ${emoji}  ${dim}${desc} ${titleFg}${spark}  ${minFg}${minStr}  ${rowBg}${rangeBar}  ${maxFg}${maxStr}  ${dim}${precipStr} ${precipFg}${precipBar}"
        $null = $Buf.Append("$(Move-Cursor $row 2)${rowBg}${line}")
    }
}
