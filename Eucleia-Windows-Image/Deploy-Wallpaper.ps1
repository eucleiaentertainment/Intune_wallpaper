
$ErrorActionPreference = "Stop"

# Eucleia Entertainment Corporate Wallpaper
$URL = "https://raw.githubusercontent.com/eucleiaentertainment/Intune_wallpaper/main/Eucleia-Windows-Image/E2_wallpaper.png"

$Folder = "$env:LOCALAPPDATA\Eucleia\Branding"
$Wallpaper = "$Folder\E2_wallpaper.png"
$TempFile = "$Folder\wallpaper.tmp"
$LogFile = "$Folder\Deployment.log"

New-Item -ItemType Directory -Path $Folder -Force | Out-Null

try {
    # Download wallpaper from GitHub
    Invoke-WebRequest -Uri $URL `
        -OutFile $TempFile `
        -UseBasicParsing `
        -ErrorAction Stop

    Move-Item -Path $TempFile `
        -Destination $Wallpaper -Force

    # Configure wallpaper layout
    Set-ItemProperty `
        -Path "HKCU:\Control Panel\Desktop" `
        -Name Wallpaper -Value $Wallpaper

    Set-ItemProperty `
        -Path "HKCU:\Control Panel\Desktop" `
        -Name WallpaperStyle -Value "10"

    Set-ItemProperty `
        -Path "HKCU:\Control Panel\Desktop" `
        -Name TileWallpaper -Value "0"

    # Apply wallpaper
    if (-not ("WallpaperManager" -as [type])) {
        Add-Type @"
using System.Runtime.InteropServices;
public class WallpaperManager {
    [DllImport("user32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    public static extern bool SystemParametersInfo(
        int action, int param, string path, int flags);
}
"@
    }

    $Result = [WallpaperManager]::SystemParametersInfo(
        20, 0, $Wallpaper, 3
    )

    if (-not $Result) {
        throw "Windows failed to apply wallpaper."
    }

    Add-Content -Path $LogFile `
        -Value "$(Get-Date) - Wallpaper applied successfully"

    Write-Host "Wallpaper deployed successfully" -ForegroundColor Green
}
catch {
    Add-Content -Path $LogFile `
        -Value "$(Get-Date) - ERROR: $_"

    Write-Host "Wallpaper deployment failed: $_" -ForegroundColor Red
    exit 1
}
