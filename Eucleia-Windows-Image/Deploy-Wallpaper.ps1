$URL = "https://raw.githubusercontent.com/USERNAME/Eucleia-Windows-Policies/main/wallpaper.jpg"

$Folder = "$env:LOCALAPPDATA\Eucleia"
$Wallpaper = "$Folder\wallpaper.jpg"

New-Item -ItemType Directory -Path $Folder -Force | Out-Null

Invoke-WebRequest -Uri $URL -OutFile $Wallpaper -ErrorAction Stop

Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name Wallpaper -Value $Wallpaper

Add-Type @"
using System.Runtime.InteropServices;
public class WallpaperManager {
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    public static extern bool SystemParametersInfo(
        int action, int param, string path, int flags);
}
"@

[WallpaperManager]::SystemParametersInfo(20, 0, $Wallpaper, 3)