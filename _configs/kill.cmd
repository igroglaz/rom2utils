@echo off
cls
taskkill /F /T /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq Administrator:  a2_server*"
taskkill /F /T /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq Administrator:  a2_hat"
taskkill /F /T /FI "IMAGENAME eq cmd.exe" /FI "WINDOWTITLE eq Administrator:  a2_launcher"
taskkill /F /T /IM redhat.exe
taskkill /F /T /FI "IMAGENAME eq a2serv*"
exit