# src/UI/HourlyForecast.ps1 - Right panel: 24h sparkline, precip bars, wind arrows

function Render-HourlyForecast {
    param([System.Text.StringBuilder]$Buf, $State)

    $w          = $State.TermWidth
    $leftW      = [int](($w - 3) / 2)
    $midCol     = $leftW + 2
    $rightStart = $midCol + 1  # first content col of right panel
    $rightEnd   = $w - 1       # last content col
    $rightInnerW = $rightEnd - $rightStart + 1

    $bg       = Get-BgColor 'Background'
    $dim      = Get-FgColor 'Dim'
    $titleFg  = Get-FgColor 'Titles'
    $precipFg = Get-FgColor 'Precip'
    $windFg   = Get-FgColor 'Wind'

    # Row 4: panel title
    $null = $Buf.Append("$(Move-Cursor 4 ($rightStart+2))${bg}${titleFg}24-HOUR FORECAST")

    if (-not $State.Hourly -or $State.Hourly.Count -eq 0) { return }

    $labelW  = 12    # "  Temp °C   " prefix
    $sparkW  = [Math]::Max(1, $rightInnerW - $labelW - 1)
    $hours   = $State.Hourly
    $maxOff  = [Math]::Max(0, $hours.Count - $sparkW)
    $offset  = [Math]::Min([Math]::Max(0, $State.HourlyOffset), $maxOff)

    $visible  = @($hours | Select-Object -Skip $offset -First $sparkW)
    if ($visible.Count -eq 0) { return }

    $visCount = $visible.Count
    $temps    = [double[]]($visible | ForEach-Object { $_.Temp })
    $precips  = $visible | ForEach-Object { $_.Precip }
    $windDirs = $visible | ForEach-Object { $_.WindDir }

    # Row 6: Temp sparkline
    $spark = Get-Sparkline $temps $visCount
    $null  = $Buf.Append("$(Move-Cursor 6 ($rightStart+1))${bg}${dim}  Temp C   ${titleFg}${spark}")

    # Row 7: Hour labels (every 3 hours)
    $lblLine = '             '  # align with label prefix
    for ($i = 0; $i -lt $visCount; $i += 3) {
        $idx = $i + $offset
        if ($idx -lt $hours.Count) {
            $lbl     = $hours[$idx].Time.ToString('HH')
            $lblLine += $lbl
            if (($i + 3) -lt $visCount) {
                $lblLine += ' '
            }
        }
    }
    $null = $Buf.Append("$(Move-Cursor 7 ($rightStart+1))${bg}${dim}${lblLine}")

    # Row 9: Precip bars
    $precipStr = ''
    foreach ($p in $precips) { $precipStr += Get-PrecipBar $p }
    $null = $Buf.Append("$(Move-Cursor 9 ($rightStart+1))${bg}${dim}  Precip   ${precipFg}${precipStr}")

    # Row 10: Hour labels (repeat)
    $null = $Buf.Append("$(Move-Cursor 10 ($rightStart+1))${bg}${dim}${lblLine}")

    # Row 12: Wind direction arrows
    $windStr = ''
    foreach ($wd in $windDirs) { $windStr += Get-WindArrow $wd }
    $null = $Buf.Append("$(Move-Cursor 12 ($rightStart+1))${bg}${dim}  Wind     ${windFg}${windStr}")

    # Scroll hint if offset > 0 or more hours available
    if ($offset -gt 0 -or ($offset + $sparkW) -lt $hours.Count) {
        $hint = ''
        if ($offset -gt 0) { $hint += '< ' }
        $hint += "hr $([int]$offset+1)-$([int]($offset+$visCount))"
        if (($offset + $sparkW) -lt $hours.Count) { $hint += ' >' }
        $null = $Buf.Append("$(Move-Cursor 13 ($rightStart+1))${bg}${dim}  $hint")
    }
}
