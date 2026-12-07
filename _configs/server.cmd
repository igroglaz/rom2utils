TITLE a2_server %1
cd /d C:\Allods2
if not exist logs mkdir logs

rem --- if this server is already running, wait until it exits instead of starting a second copy
call :wait_free %1

del /q time.info 2>nul
cd Server%1
set attempt=0

:run
call :wait_free %1
set /a attempt+=1
del /q time.info 2>nul
del /q chr\*.sck 2>nul
del /q chr\info.map 2>nul
del /q ctl\* 2>nul
echo "[%date%, %time%] Allods Server # %1 is starting (attempt %attempt%)" >> ..\logs\allods2.log
start /BELOWNORMAL /w a2serv%1.exe -cfg"C:\Allods2\Server%1\server.cfg" --cfg2="srvmgr.cfg"
echo "[%date%, %time%] Allods Server # %1 stopped (exit code %errorlevel%), restart in 15 sec" >> ..\logs\allods2.log
timeout /t 15 /nobreak >nul
goto run

:wait_free
rem blocks while a2serv<N>.exe is running (nothing is deleted or started meanwhile)
tasklist /FI "IMAGENAME eq a2serv%1.exe" 2>nul | find /I "a2serv%1.exe" >nul
if errorlevel 1 exit /b 0
timeout /t 15 /nobreak >nul
goto wait_free