# src/Api.ps1 - HTTP fetchers for weather and geocoding

$script:ApiCache       = @{}
$script:LastGeoRequest = [datetime]::MinValue

function Invoke-WeatherApi {
    param([double]$Lat, [double]$Lon)

    $latStr = [Math]::Round($Lat, 4)
    $lonStr = [Math]::Round($Lon, 4)
    $url    = "$($script:Config.WeatherApiUrl)?lat=${latStr}&lon=${lonStr}"

    $headers = @{ 'User-Agent' = $script:Config.UserAgent }

    # Check cache
    if ($script:ApiCache.ContainsKey($url)) {
        $cached = $script:ApiCache[$url]
        if ($cached.Expires -gt [datetime]::UtcNow) {
            return $cached.Data
        }
        if ($cached.LastModified) {
            $headers['If-Modified-Since'] = $cached.LastModified
        }
    }

    $resp = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing -ErrorAction Stop

    if ($resp.StatusCode -eq 304) {
        $script:ApiCache[$url].Expires = [datetime]::UtcNow.AddMinutes(30)
        return $script:ApiCache[$url].Data
    }

    $data = $resp.Content | ConvertFrom-Json

    $expires = [datetime]::UtcNow.AddMinutes(30)
    try {
        if ($resp.Headers['Expires']) {
            $expires = [datetime]::Parse(($resp.Headers['Expires'] | Select-Object -First 1))
        }
    } catch {}

    $lastMod = ''
    try {
        if ($resp.Headers['Last-Modified']) {
            $lastMod = $resp.Headers['Last-Modified'] | Select-Object -First 1
        }
    } catch {}

    $script:ApiCache[$url] = @{
        Data         = $data
        Expires      = $expires
        LastModified = $lastMod
    }

    return $data
}

function Invoke-GeocodingApi {
    param([string]$Query)

    if ($Query.Length -lt 2) { return @() }

    # Enforce 1 req/sec rate limit
    $elapsed = ([datetime]::UtcNow - $script:LastGeoRequest).TotalMilliseconds
    if ($elapsed -lt 1000) {
        Start-Sleep -Milliseconds ([int](1000 - $elapsed))
    }
    $script:LastGeoRequest = [datetime]::UtcNow

    $encodedQuery = [System.Uri]::EscapeDataString($Query)
    $url     = "$($script:Config.GeocodingUrl)?q=${encodedQuery}&format=json&limit=5&addressdetails=1"
    $headers = @{ 'User-Agent' = $script:Config.UserAgent }

    try {
        $resp    = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing -ErrorAction Stop
        $results = $resp.Content | ConvertFrom-Json

        return @($results | ForEach-Object {
            $parts = $_.display_name -split ', '
            $displayName = if ($parts.Count -gt 3) {
                "$($parts[0]), $($parts[-2]), $($parts[-1])"
            } else {
                $_.display_name
            }
            @{
                DisplayName = $displayName
                Lat         = [double]$_.lat
                Lon         = [double]$_.lon
            }
        })
    } catch {
        return @()
    }
}
