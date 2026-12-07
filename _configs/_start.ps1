$restart_hour = 03
$restart_minute = 30
$num_servers = 10

$Host.UI.RawUI.WindowTitle = "a2_start"

# --- single-instance guard: a second copy of this script exits immediately
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\A2_start_ps1", [ref]$createdNew)
if (-not $createdNew) {
    Write-Host "_start.ps1 is already running in another window. Exiting." -ForegroundColor Red
    Start-Sleep -Seconds 10
    exit
}

try {
    while ($true) {
        # Step 0: Kill existing processes
        Set-Location "C:\Allods2\"
        Start-Process -FilePath "cmd.exe" -ArgumentList "/c kill.cmd" -Wait

        # Delay to close existing servers
        Start-Sleep -Seconds 11

        # Delay to prevent double restart
        Start-Sleep -Seconds 60

        # Step 1: Start allods.cmd
        Start-Process -FilePath "cmd.exe" -ArgumentList "/c allods.cmd"

        # Step 2: Wait for the set time
        $current_hour = (Get-Date).Hour
        $current_minute = (Get-Date).Minute
        $current_time = $current_hour * 60 + $current_minute
        $restart_time = $restart_hour * 60 + $restart_minute
        $waiting_time = ($restart_time - $current_time + 24 * 60) % (24 * 60)
        Start-Sleep -Seconds ($waiting_time * 60)

        # Step 3: Server restart notice
        $msgCmd = "C:\Allods2\msg.cmd"

        for ($j = 30; $j -ge 11; $j -= 5) {
            for ($i = 1; $i -le $num_servers; $i++) {
                & $msgCmd $i "Server will restart in $j minutes"
            }
            Start-Sleep -Seconds 300
        }

        for ($j = 10; $j -ge 2; $j -= 1) {
            for ($i = 1; $i -le $num_servers; $i++) {
                & $msgCmd $i "Server will restart in $j minutes"
            }
            Start-Sleep -Seconds 60
        }

        for ($j = 60; $j -ge 1; $j -= 10) {
            for ($i = 1; $i -le $num_servers; $i++) {
                & $msgCmd $i "Server will restart in $j seconds"
            }
            Start-Sleep -Seconds 10
        }
    }
}
finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}