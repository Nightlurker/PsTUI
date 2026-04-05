# src/Data/Transform.ps1 - Raw API response -> hourly/daily/current display structs

function ConvertFrom-WeatherApi {
    param($ApiResponse)

    $timeseries = $ApiResponse.properties.timeseries
    $now        = [datetime]::UtcNow

    # Current: last entry at or before now, else first entry
    $currentEntry = $timeseries | Where-Object { [datetime]$_.time -le $now } | Select-Object -Last 1
    if (-not $currentEntry) { $currentEntry = $timeseries[0] }

    $current = ConvertTo-CurrentDisplay $currentEntry

    # Hourly: up to 24 future entries
    $futureTs = @($timeseries | Where-Object { [datetime]$_.time -ge $now } | Select-Object -First 24)
    $hourly   = @($futureTs | ForEach-Object { ConvertTo-HourlyDisplay $_ })

    # Daily: next 7 days
    $daily = @(ConvertTo-DailyDisplay $timeseries)

    return @{
        Current = $current
        Hourly  = $hourly
        Daily   = $daily
    }
}

function ConvertTo-CurrentDisplay {
    param($Entry)
    $d     = $Entry.data.instant.details
    $n1h   = $Entry.data.next_1_hours
    $n6h   = $Entry.data.next_6_hours

    $symbol = ''; $precip = 0.0
    if ($n1h)      { $symbol = $n1h.summary.symbol_code; $precip = [double]$n1h.details.precipitation_amount }
    elseif ($n6h)  { $symbol = $n6h.summary.symbol_code; $precip = [double]$n6h.details.precipitation_amount }

    # Simple wind chill approximation
    $ws       = [double]$d.wind_speed
    $temp     = [double]$d.air_temperature
    $feelsLike = $temp
    if ($temp -lt 10 -and $ws -gt 1.3) {
        $feelsLike = 13.12 + 0.6215 * $temp - 11.37 * [Math]::Pow($ws * 3.6, 0.16) + 0.3965 * $temp * [Math]::Pow($ws * 3.6, 0.16)
    }

    return @{
        Time       = [datetime]$Entry.time
        Temp       = $temp
        FeelsLike  = [Math]::Round($feelsLike, 1)
        WindSpeed  = $ws
        WindDir    = [double]$d.wind_from_direction
        Humidity   = [double]$d.relative_humidity
        Pressure   = [double]$d.air_pressure_at_sea_level
        CloudCover = [double]$d.cloud_area_fraction
        Symbol     = $symbol
        Precip     = $precip
    }
}

function ConvertTo-HourlyDisplay {
    param($Entry)
    $d   = $Entry.data.instant.details
    $n1h = $Entry.data.next_1_hours

    $symbol = ''; $precip = 0.0
    if ($n1h) { $symbol = $n1h.summary.symbol_code; $precip = [double]$n1h.details.precipitation_amount }

    return @{
        Time      = [datetime]$Entry.time
        Temp      = [double]$d.air_temperature
        WindSpeed = [double]$d.wind_speed
        WindDir   = [double]$d.wind_from_direction
        Precip    = $precip
        Symbol    = $symbol
    }
}

function ConvertTo-DailyDisplay {
    param($Timeseries)

    $now  = [datetime]::UtcNow
    $days = [System.Collections.Generic.Dictionary[string,object]]::new()

    foreach ($entry in $Timeseries) {
        $dt  = [datetime]$entry.time
        if ($dt.Date -lt $now.Date) { continue }
        $key = $dt.ToString('yyyy-MM-dd')

        if (-not $days.ContainsKey($key)) {
            $days[$key] = @{
                Date       = $dt.Date
                Temps      = [System.Collections.Generic.List[double]]::new()
                Precip     = 0.0
                Symbols    = [System.Collections.Generic.List[string]]::new()
                WindSpeeds = [System.Collections.Generic.List[double]]::new()
            }
        }

        $day = $days[$key]
        $det = $entry.data.instant.details
        $day.Temps.Add([double]$det.air_temperature)
        $day.WindSpeeds.Add([double]$det.wind_speed)

        $n6h = $entry.data.next_6_hours
        $n1h = $entry.data.next_1_hours
        if ($n6h) {
            $day.Precip += [double]$n6h.details.precipitation_amount
            if ($n6h.summary.symbol_code) { $day.Symbols.Add($n6h.summary.symbol_code) }
        } elseif ($n1h) {
            $day.Precip += [double]$n1h.details.precipitation_amount
            if ($n1h.summary.symbol_code) { $day.Symbols.Add($n1h.summary.symbol_code) }
        }
    }

    $sorted = @($days.Keys | Sort-Object | Select-Object -First 7)
    return $sorted | ForEach-Object {
        $day  = $days[$_]
        $mins = ($day.Temps | Measure-Object -Minimum).Minimum
        $maxs = ($day.Temps | Measure-Object -Maximum).Maximum

        $symbol = $day.Symbols |
            Group-Object | Sort-Object Count -Descending |
            Select-Object -First 1 -ExpandProperty Name
        if (-not $symbol) { $symbol = 'clearsky_day' }

        @{
            Date      = $day.Date
            MinTemp   = [Math]::Round($mins, 1)
            MaxTemp   = [Math]::Round($maxs, 1)
            Precip    = [Math]::Round($day.Precip, 1)
            Symbol    = $symbol
            TempCurve = @($day.Temps)
            AvgWind   = [Math]::Round(($day.WindSpeeds | Measure-Object -Average).Average, 1)
        }
    }
}
