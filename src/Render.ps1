# src/Render.ps1 - Render orchestrator (StringBuilder buffer -> single Console.Write flush)

function Invoke-Render {
    param($State)

    $w = $State.TermWidth
    $h = $State.TermHeight
    if ($w -lt 10 -or $h -lt 10) { return }

    $buf = [System.Text.StringBuilder]::new($w * $h * 16)
    $bg  = Get-BgColor 'Background'
    $bfg = Get-FgColor 'Borders'
    $b   = $script:Config.Box

    # ── Full clear ──────────────────────────────────────────────────────────
    $blank = ' ' * $w
    $null  = $buf.Append("${bg}`e[2J")
    for ($r = 1; $r -le $h; $r++) {
        $null = $buf.Append("$(Move-Cursor $r 1)${bg}${blank}")
    }

    # ── Layout geometry ─────────────────────────────────────────────────────
    $leftW   = [int](($w - 3) / 2)
    $rightW  = $w - $leftW - 3
    $midCol  = $leftW + 2   # column of the vertical divider │

    # ── Row 1: outer top border ─────────────────────────────────────────────
    $null = $buf.Append("$(Move-Cursor 1 1)${bg}${bfg}$($b.TL)$($b.H * ($w-2))$($b.TR)")

    # ── Row 2: header side borders (content filled by Render-Header) ────────
    $null = $buf.Append("$(Move-Cursor 2 1)${bg}${bfg}$($b.V)$(Move-Cursor 2 $w)$($b.V)")

    # ── Row 3: mid-section separator with vertical split ────────────────────
    $null = $buf.Append("$(Move-Cursor 3 1)${bg}${bfg}$($b.TL2)$($b.H * $leftW)$($b.TT)$($b.H * $rightW)$($b.TR2)")

    # ── Rows 4-13: middle panel borders + divider ───────────────────────────
    for ($r = 4; $r -le 13; $r++) {
        $null = $buf.Append("$(Move-Cursor $r 1)${bg}${bfg}$($b.V)")
        $null = $buf.Append("$(Move-Cursor $r $midCol)${bg}${bfg}$($b.V)")
        $null = $buf.Append("$(Move-Cursor $r $w)${bg}${bfg}$($b.V)")
    }

    # ── Row 14: lower separator joining left/right ──────────────────────────
    $null = $buf.Append("$(Move-Cursor 14 1)${bg}${bfg}$($b.TL2)$($b.H * $leftW)$($b.TB)$($b.H * $rightW)$($b.TR2)")

    # ── Rows 15 to h-3: daily section side borders ──────────────────────────
    $dailyEnd = $h - 3
    if ($dailyEnd -ge 15) {
        for ($r = 15; $r -le $dailyEnd; $r++) {
            $null = $buf.Append("$(Move-Cursor $r 1)${bg}${bfg}$($b.V)")
            $null = $buf.Append("$(Move-Cursor $r $w)${bg}${bfg}$($b.V)")
        }
    }

    # ── Row h-2: status separator ───────────────────────────────────────────
    $null = $buf.Append("$(Move-Cursor ($h-2) 1)${bg}${bfg}$($b.TL2)$($b.H * ($w-2))$($b.TR2)")

    # ── Row h-1: status side borders (content filled by Render-StatusBar) ───
    $null = $buf.Append("$(Move-Cursor ($h-1) 1)${bg}${bfg}$($b.V)$(Move-Cursor ($h-1) $w)$($b.V)")

    # ── Row h: outer bottom border ──────────────────────────────────────────
    $null = $buf.Append("$(Move-Cursor $h 1)${bg}${bfg}$($b.BL)$($b.H * ($w-2))$($b.BR)")

    # ── Terminal too-small warning ───────────────────────────────────────────
    if ($w -lt $script:Config.MinWidth -or $h -lt $script:Config.MinHeight) {
        $warnFg  = Get-FgColor 'Red'
        $warnMsg = " Terminal too small! Need $($script:Config.MinWidth)x$($script:Config.MinHeight), got ${w}x${h} "
        $null    = $buf.Append("$(Move-Cursor 2 2)${bg}${warnFg}${warnMsg}")
    } else {
        # ── Panel content ────────────────────────────────────────────────────
        Render-Header         $buf $State
        Render-CurrentWeather $buf $State
        Render-HourlyForecast $buf $State
        Render-DailyForecast  $buf $State
        Render-StatusBar      $buf $State

        if ($State.Mode -eq 'search') {
            Render-SearchOverlay $buf $State
        }
    }

    # Hide cursor
    $null = $buf.Append("`e[?25l")

    [Console]::Write($buf.ToString())

    # Clear dirty flags
    $State.DirtyAll    = $false
    $State.DirtyHeader = $false
    $State.DirtyMain   = $false
    $State.DirtyStatus = $false
}
