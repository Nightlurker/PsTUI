# src/UI/SearchOverlay.ps1 - Modal: text input + geocoding results list

function Render-SearchOverlay {
    param([System.Text.StringBuilder]$Buf, $State)

    $w        = $State.TermWidth
    $h        = $State.TermHeight
    $overlayW = [Math]::Min(50, $w - 4)
    $overlayH = 12
    $startCol = [int](($w - $overlayW) / 2)
    $startRow = [int](($h - $overlayH) / 2)

    $bg      = Get-BgColor 'Background'
    $selBg   = Get-Bg 38 38 55
    $bfg     = Get-FgColor 'Titles'
    $fg      = Get-FgColor 'Text'
    $dim     = Get-FgColor 'Dim'
    $titleFg = Get-FgColor 'Titles'
    $b       = $script:Config.Box

    # Fill overlay area with background
    for ($r = $startRow; $r -lt ($startRow + $overlayH); $r++) {
        $null = $Buf.Append("$(Move-Cursor $r $startCol)${bg}$(' ' * $overlayW)")
    }

    # Top border with title text
    $titleText  = "$($b.H)$($b.H)$($b.H) Search Location "
    $remainDash = $overlayW - 2 - $titleText.Length
    if ($remainDash -lt 0) { $remainDash = 0; $titleText = $titleText.Substring(0, $overlayW - 2) }
    $topLine = "${bfg}$($b.TL)${titleText}$($b.H * $remainDash)$($b.TR)"
    $null    = $Buf.Append("$(Move-Cursor $startRow $startCol)${bg}${topLine}")

    # Side borders
    for ($r = ($startRow + 1); $r -lt ($startRow + $overlayH - 1); $r++) {
        $null = $Buf.Append("$(Move-Cursor $r $startCol)${bg}${bfg}$($b.V)")
        $null = $Buf.Append("$(Move-Cursor $r ($startCol + $overlayW - 1))${bg}${bfg}$($b.V)")
    }

    # Bottom border
    $innerH = $b.H * ($overlayW - 2)
    $null   = $Buf.Append("$(Move-Cursor ($startRow + $overlayH - 1) $startCol)${bg}${bfg}$($b.BL)${innerH}$($b.BR)")

    # Input line (row startRow+2)
    $inputRow = $startRow + 2
    $cursor   = [char]0x2588  # █
    $query    = $State.SearchQuery
    $maxQLen  = $overlayW - 6
    if ($query.Length -gt $maxQLen) { $query = $query.Substring($query.Length - $maxQLen) }
    $null = $Buf.Append("$(Move-Cursor $inputRow ($startCol + 2))${bg}${titleFg}> ${fg}${query}${titleFg}${cursor}")

    # Results (up to 5, starting row startRow+4)
    $resStart = $startRow + 4
    $maxName  = $overlayW - 8
    for ($i = 0; $i -lt [Math]::Min($State.SearchResults.Count, 5); $i++) {
        $rRow = $resStart + $i
        $name = $State.SearchResults[$i].DisplayName
        if ($name.Length -gt $maxName) { $name = $name.Substring(0, $maxName - 1) + [char]0x2026 }

        if ($i -eq $State.SearchSelection) {
            $pad  = $overlayW - 6 - $name.Length
            $pad  = [Math]::Max(0, $pad)
            $null = $Buf.Append("$(Move-Cursor $rRow ($startCol+2))${selBg}${titleFg}  ${name}$(' ' * $pad) $([char]0x25C4)")
        } else {
            $null = $Buf.Append("$(Move-Cursor $rRow ($startCol+2))${bg}${fg}  ${name}")
        }
    }

    # Help row
    $helpRow = $startRow + $overlayH - 2
    $null    = $Buf.Append("$(Move-Cursor $helpRow ($startCol + 2))${bg}${dim}  Enter: Select  Esc: Close")
}
