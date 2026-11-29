TITLE a2_hat
if not exist C:\Allods2\logs mkdir C:\Allods2\logs
echo "[%date%, %time%] Starting A2 hat" >> C:\Allods2\logs\allods2.log
start /BELOWNORMAL /w C:\Allods2\redhat.exe
echo "[%date%, %time%] A2 hat stopped" >> C:\Allods2\logs\allods2.log