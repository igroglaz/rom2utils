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
    while ($true) {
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

        # Step 2: Wait until the next restart time.
        # The target is an absolute moment strictly in the future, so the same
        # restart time can never fire twice in a row.
        $now = Get-Date
        $target = Get-Date -Hour $restart_hour -Minute $restart_minute -Second 0 -Millisecond 0
        if ($target -le $now) { $target = $target.AddDays(1) }
        Start-Sleep -Seconds ([int][math]::Ceiling(($target - $now).TotalSeconds))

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