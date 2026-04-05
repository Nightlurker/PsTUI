# src/UI/StatusBar.ps1 - Bottom bar: keybindings, attribution, errors

function Render-StatusBar {
    param([System.Text.StringBuilder]$Buf, $State)

    $w         = $State.TermWidth
    $h         = $State.TermHeight
    $bg        = Get-BgColor 'Background'
    $dim       = Get-FgColor 'Dim'
    $errFg     = Get-FgColor 'Red'
    $statusRow = $h - 1

    if ($State.Error) {
        $msg = " $([char]0x26A0) $($State.Error)"
        if ($msg.Length -gt ($w - 2)) { $msg = $msg.Substring(0, $w - 5) + '...' }
        $pad  = [Math]::Max(0, $w - 2 - $msg.Length)
        $null = $Buf.Append("$(Move-Cursor $statusRow 2)${bg}${errFg}${msg}$(' ' * $pad)")
    } else {
        $keys   = '  / Search  <> Scroll hours  ^v Select day  R Refresh  Q Quit'
        $attrib = 'Data: yr.no / MET Norway (CC BY 4.0)  '
        $innerW = $w - 2
        $space  = $innerW - $keys.Length - $attrib.Length
        if ($space -lt 1) { $space = 1 }
        $null   = $Buf.Append("$(Move-Cursor $statusRow 2)${bg}${dim}${keys}$(' ' * $space)${attrib}")
    }
}
