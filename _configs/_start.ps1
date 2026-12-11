$Host.UI.RawUI.WindowTitle = "a2_start"

# --- single-instance guard: a second copy of this script exits immediately
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\A2_start_ps1", [ref]$createdNew)
if (-not $createdNew) {
    Write-Host "_start.ps1 is already running in another window. Exiting." -ForegroundColor Red
    Start-Sleep -Seconds 10
    exit
}

# True while any server / hat process or any of our cmd windows still exists
function Test-A2Running {
    if (Get-Process -Name 'a2serv*', 'redhat' -ErrorAction SilentlyContinue) { return $true }
    $win = Get-Process -Name cmd -ErrorAction SilentlyContinue |
           Where-Object { $_.MainWindowTitle -like '*a2_server*' -or
                          $_.MainWindowTitle -like '*a2_hat*' -or
                          $_.MainWindowTitle -like '*a2_launcher*' }
    return [bool]$win
}

try {
    Set-Location "C:\Allods2\"

    # Step 0: Kill existing processes (skipped entirely on a clean start),
    # then wait only as long as it actually takes for them to disappear.
    for ($try = 1; ($try -le 3) -and (Test-A2Running); $try++) {
        Start-Process -FilePath "cmd.exe" -ArgumentList "/c kill.cmd" -Wait
        $deadline = (Get-Date).AddSeconds(30)
        while ((Test-A2Running) -and ((Get-Date) -lt $deadline)) {
            Start-Sleep -Milliseconds 500
        }
    }
    if (Test-A2Running) {
        Write-Host "WARNING: some A2 processes are still alive after kill, continuing anyway" -ForegroundColor Yellow
    }

    # Step 1: Start allods.cmd
    # (double start is prevented by the mutex above, by the process / window-title
    #  checks in allods.cmd and by wait_free in server.cmd)
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c allods.cmd"
    Write-Host "Servers are starting (allods.cmd launched)."
}
finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}