TITLE a2_launcher
rem launch_servers

rem --- hat: start only if not running
tasklist /FI "IMAGENAME eq redhat.exe" 2>nul | find /I "redhat.exe" >nul
if errorlevel 1 (
    start /BELOWNORMAL hat2.cmd
    sleep 15
)

rem --- servers 1..10: start only if neither the exe nor its server.cmd window exists
for /L %%i in (1,1,10) do call :start_server %%i
goto :eof

:start_server
tasklist /FI "IMAGENAME eq a2serv%1.exe" 2>nul | find /I "a2serv%1.exe" >nul
if not errorlevel 1 (
    echo Server %1 is already running, skip
    exit /b 0
)
tasklist /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq *a2_server %1" 2>nul | find /I "cmd.exe" >nul
if not errorlevel 1 (
    echo Launcher window for server %1 already exists, skip
    exit /b 0
)
start /BELOWNORMAL server.cmd %1
sleep 5
exit /b 0

rem start /LOW itemlog.cmd
rem sleep 5