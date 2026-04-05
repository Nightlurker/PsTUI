#!/usr/bin/env pwsh
# PsTUI - PowerShell TUI Weather App
# Usage: pwsh ./Start-Weather.ps1
#Requires -Version 7.0

$ErrorActionPreference = 'Stop'
$srcDir = Join-Path $PSScriptRoot 'src'

# Load modules in dependency order
. "$srcDir/Config.ps1"
. "$srcDir/UI/Drawing.ps1"
. "$srcDir/Data/WeatherIcons.ps1"
. "$srcDir/Data/Transform.ps1"
. "$srcDir/Api.ps1"
. "$srcDir/State.ps1"
. "$srcDir/Render.ps1"
. "$srcDir/Input.ps1"
. "$srcDir/UI/Header.ps1"
. "$srcDir/UI/CurrentWeather.ps1"
. "$srcDir/UI/HourlyForecast.ps1"
. "$srcDir/UI/DailyForecast.ps1"
. "$srcDir/UI/SearchOverlay.ps1"
. "$srcDir/UI/StatusBar.ps1"
. "$srcDir/Main.ps1"

Start-WeatherApp
