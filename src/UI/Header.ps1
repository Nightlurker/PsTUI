# src/UI/Header.ps1 - Top bar: app name, location, last-updated time

function Render-Header {
    param([System.Text.StringBuilder]$Buf, $State)

    $w       = $State.TermWidth
    $bg      = Get-BgColor 'Background'
    $fg      = Get-FgColor 'Text'
    $dim     = Get-FgColor 'Dim'
    $titleFg = Get-FgColor 'Titles'

    $appName = ' [sun] PsTUI Weather'

    $locStr = $State.LocationName
    if ($State.Lat -and $State.Lon) {
        $latDir = if ($State.Lat -ge 0) { 'N' } else { 'S' }
        $lonDir = if ($State.Lon -ge 0) { 'E' } else { 'W' }
        $latVal = [Math]::Abs([Math]::Round($State.Lat, 2))
        $lonVal = [Math]::Abs([Math]::Round($State.Lon, 2))
        $locStr = "$($State.LocationName) (${latVal}${latDir}, ${lonVal}${lonDir})"
    }

    $updStr = ''
    if ($State.LastUpdated) {
        $updStr = "Updated $($State.LastUpdated.ToString('HH:mm')) UTC "
    }

    # Compute column widths: [appName | centered locStr | updStr]
    $innerW   = $w - 2
    $leftLen  = $appName.Length
    $rightLen = $updStr.Length
    $midSpace = $innerW - $leftLen - $rightLen

    $midPart = ''
    if ($midSpace -gt 0) {
        if ($locStr.Length -le $midSpace) {
            $pad     = [int](($midSpace - $locStr.Length) / 2)
            $midPart = (' ' * $pad) + $locStr
            $midPart = $midPart.PadRight($midSpace)
        } else {
            $midPart = $locStr.Substring(0, $midSpace - 1) + [char]0x2026  # …
        }
    } elseif ($midSpace -lt 0) {
        $rightLen = [Math]::Max(0, $innerW - $leftLen - 1)
        $updStr   = $updStr.Substring(0, $rightLen)
        $midPart  = ' '
    }

    $content = "${titleFg}${appName}${fg}${midPart}${dim}${updStr}"
    $null    = $Buf.Append("$(Move-Cursor 2 2)${bg}${content}")
}
