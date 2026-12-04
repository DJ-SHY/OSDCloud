# ==============================================================================
# File: 08.InstallSoft-TMF.ps1
# Path: C:\Windows\Setup\Scripts\08.Installsoft-TMF.ps1
# ==============================================================================
Write-Host "[!] Installing Software Packages..." -ForegroundColor Yellow

$AppsDir = "$PSScriptRoot\Apps"

if (-not (Test-Path $AppsDir)) {
    Write-Host " [!] Local Apps directory not found ($AppsDir). Skipping..." -ForegroundColor Red
    exit 0
}

# ------------------------------------------------------------------------------
# 0. Microsoft VC++ AIO
# ------------------------------------------------------------------------------
Write-Host "  [+] Fetching & Installing Latest VC++ AIO directly from GitHub..." -ForegroundColor Cyan

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$TempExe = "$env:TEMP\VisualCppRedist_AIO_x86_x64.exe"

try {
    $GithubApiUrl = "https://api.github.com/repos/abbodi1406/vcredist/releases/latest"
    $ReleaseInfo  = Invoke-RestMethod -Uri $GithubApiUrl -UseBasicParsing -ErrorAction Stop

    $DownloadUrl  = ($ReleaseInfo.assets | Where-Object { $_.name -like "*x86_x64*.exe" } | Select-Object -First 1).browser_download_url

    if (-not $DownloadUrl) {
        throw "Could not find .exe asset in latest GitHub release."
    }

    Write-Host "      -> Downloading from GitHub API..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempExe -UseBasicParsing -ErrorAction Stop

    Write-Host "      -> Executing silent installation (/y)..." -ForegroundColor Gray
    Start-Process -FilePath $TempExe -ArgumentList "/y" -Wait -NoNewWindow

    Remove-Item -Path $TempExe -Force -ErrorAction SilentlyContinue
    Write-Host "  [OK] VC++ Runtimes successfully installed from GitHub!" -ForegroundColor Green

} catch {
    Write-Host "  [!] Failed to fetch/install VC++ AIO online: $_" -ForegroundColor Red
}

# ==========================================
# 5. Install .NET 8 Desktop Runtime (x64)
# ==========================================

Write-Host "[!] Installing .NET Desktop Runtime..." -ForegroundColor Cyan

$TempDir = "$env:TEMP\DotNet8"
if (-not (Test-Path $TempDir)) { 
    New-Item -Path $TempDir -ItemType Directory -Force | Out-Null 
}

# Replace with your self-hosted R2 URL or Microsoft direct link
$DotNet8Url = "https://chows.cloud/MSNET/windowsdesktopruntime8x64.exe"
$InstallerPath = Join-Path -Path $TempDir -ChildPath "dotnet8-desktop-runtime.exe"

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
$ProgressPreference = 'SilentlyContinue'

$TempDir = "$env:TEMP\DotNetInstall"
if (-not (Test-Path $TempDir)) { New-Item -Path $TempDir -ItemType Directory -Force | Out-Null }

try {
    Write-Host "  [+] Downloading .NET 8 Desktop Runtime..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $DotNet8Url -OutFile $InstallerPath -UseBasicParsing -ErrorAction Stop
    Write-Host "  [OK] Download completed successfully." -ForegroundColor Green
    
    Write-Host "  [+] Running silent installation..." -ForegroundColor Gray
    # Microsoft official silent flags: /install /quiet /norestart
    Start-Process -FilePath $InstallerPath -ArgumentList "/install /quiet /norestart" -Wait -NoNewWindow
    Write-Host "  [OK] .NET 8 Desktop Runtime installed successfully." -ForegroundColor Green
} catch {
    Write-Host "  [!] Failed to install .NET 8 Desktop Runtime: $_" -ForegroundColor Red
} finally {
    Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
}

# ==========================================
# Install .NET 10 Desktop Runtime (x64)
# ==========================================

Write-Host "[!] Installing .NET 10 Desktop Runtime..." -ForegroundColor Cyan

$TempDir = "$env:TEMP\DotNet10"
if (-not (Test-Path $TempDir)) { 
    New-Item -Path $TempDir -ItemType Directory -Force | Out-Null 
}

# Replace with your self-hosted R2 URL or Microsoft direct link
$DotNet10Url = "https://chows.cloud/MSNET/windowsdesktopruntime10x64.exe"
$InstallerPath = Join-Path -Path $TempDir -ChildPath "dotnet10-desktop-runtime.exe"

try {
    Write-Host "  [+] Downloading .NET 10 Desktop Runtime..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $DotNet10Url -OutFile $InstallerPath -UseBasicParsing -ErrorAction Stop
    Write-Host "  [OK] Download completed successfully." -ForegroundColor Green
    
    Write-Host "  [+] Running silent installation..." -ForegroundColor Gray
    # Microsoft official silent flags: /install /quiet /norestart
    Start-Process -FilePath $InstallerPath -ArgumentList "/install /quiet /norestart" -Wait -NoNewWindow
    Write-Host "  [OK] .NET 10 Desktop Runtime installed successfully." -ForegroundColor Green
} catch {
    Write-Host "  [!] Failed to install .NET 10 Desktop Runtime: $_" -ForegroundColor Red
} finally {
    Remove-Item -Path $TempDir -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host " -> All software installation tasks completed!" -ForegroundColor Green
