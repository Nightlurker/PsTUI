# src/Data/WeatherIcons.ps1 - symbol_code -> 5-line ASCII art + emoji mapping

$script:WeatherIcons = @{
    'clearsky_day' = @(
        '   \   /   ',
        '    .-.    ',
        '-- (   ) --',
        "    '-'    ",
        '   /   \   '
    )
    'clearsky_night' = @(
        '  *   *    ',
        "    .-.    ",
        '   (   ) * ',
        "    '-'    ",
        ' *         '
    )
    'fair_day' = @(
        '  \  /     ',
        '_ /"".--. ',
        '  \_(    ).',
        ' /(___(__))',
        '           '
    )
    'fair_night' = @(
        '           ',
        "    .-.  * ",
        '   (   )   ',
        "  .-'-'. * ",
        ' (  *  )   '
    )
    'partlycloudy_day' = @(
        '  \  /     ',
        '_ /"".--. ',
        '  \_(    ).',
        ' /(___(__))',
        '           '
    )
    'partlycloudy_night' = @(
        '           ',
        "  .-.  .*  ",
        ' (   )     ',
        "  '-'.--.  ",
        '  (____).  '
    )
    'cloudy' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        '           '
    )
    'fog' = @(
        '           ',
        ' _ - _ - _ ',
        '  _ - _ -  ',
        ' _ - _ - _ ',
        '           '
    )
    'rainshowers_day' = @(
        '  \  /     ',
        '_ /"".--. ',
        '  \_(    ).',
        ' /(___.____))',
        "  ' ' ' '  "
    )
    'rainshowers_night' = @(
        '           ',
        "  .-.      ",
        ' (   ).--. ',
        '(___.(____)',
        "  ' ' '    "
    )
    'rain' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        "  ' ' ' '  "
    )
    'lightrain' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        "   '  '    "
    )
    'heavyrain' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        " '' '' ''  "
    )
    'sleet' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        "  ' * ' *  "
    )
    'snow' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        '  *  *  *  '
    )
    'thunder' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        '   /  /    '
    )
    'rainandthunder' = @(
        '           ',
        '    .--.   ',
        ' .-(    ). ',
        '(___.____))',
        "  '/ '/ '  "
    )
    'default' = @(
        '     .     ',
        '  .  |  .  ',
        ' --[   ]-- ',
        '  .  |  .  ',
        '     .     '
    )
}

function Get-WeatherIcon {
    param([string]$SymbolCode)
    if ($script:WeatherIcons.ContainsKey($SymbolCode)) {
        return $script:WeatherIcons[$SymbolCode]
    }
    # Try stripping suffix
    $base = $SymbolCode -replace '_day$|_night$|_polartwilight$', ''
    foreach ($key in $script:WeatherIcons.Keys) {
        if ($key -ne 'default' -and $SymbolCode -like "${key}*") {
            return $script:WeatherIcons[$key]
        }
    }
    foreach ($key in $script:WeatherIcons.Keys) {
        if ($key -ne 'default' -and $base -like "${key}*") {
            return $script:WeatherIcons[$key]
        }
    }
    return $script:WeatherIcons['default']
}

# Emoji for 7-day rows (display-only, not used for alignment-critical content)
$script:WeatherEmoji = @{
    'clearsky'       = [char]0x2600  # ☀
    'fair'           = [char]0x1F324 # 🌤  (may not render on all terminals)
    'partlycloudy'   = [char]0x26C5  # ⛅
    'cloudy'         = [char]0x2601  # ☁
    'fog'            = [char]0x2601  # ☁
    'rainshowers'    = [char]0x1F326 # 🌦
    'rain'           = [char]0x1F327 # 🌧
    'lightrain'      = [char]0x1F327 # 🌧
    'heavyrain'      = [char]0x1F327 # 🌧
    'sleet'          = [char]0x1F328 # 🌨
    'snow'           = [char]0x2744  # ❄
    'thunder'        = [char]0x26C8  # ⛈
    'rainandthunder' = [char]0x26C8  # ⛈
    'default'        = '?'
}

function Get-WeatherEmoji {
    param([string]$SymbolCode)
    $code = $SymbolCode -replace '_day$|_night$|_polartwilight$', ''
    if ($script:WeatherEmoji.ContainsKey($code)) {
        return $script:WeatherEmoji[$code]
    }
    foreach ($key in $script:WeatherEmoji.Keys) {
        if ($key -ne 'default' -and $code -like "${key}*") {
            return $script:WeatherEmoji[$key]
        }
    }
    return $script:WeatherEmoji['default']
}
