TITLE a2_hat
if not exist C:\Allods2\logs mkdir C:\Allods2\logs

tasklist /FI "IMAGENAME eq redhat.exe" 2>nul | find /I "redhat.exe" >nul
if not errorlevel 1 (
    echo "[%date%, %time%] A2 hat is already running, not starting" >> C:\Allods2\logs\allods2.log
    exit
)

echo "[%date%, %time%] Starting A2 hat" >> C:\Allods2\logs\allods2.log
start /BELOWNORMAL /w C:\Allods2\redhat.exe
echo "[%date%, %time%] A2 hat stopped" >> C:\Allods2\logs\allods2.log