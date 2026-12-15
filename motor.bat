@echo off
setlocal
rem Motor de CORE NEGRO. Uso: motor.bat usuario [enlace]
rem Codigos: 0 ok, 2 no esta en directo, 3 falta mpv/yt-dlp
set "PATH=%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"
set "DIR=%~dp0"
set "u=%~1"
set "u=%u:@=%"
set "u=%u: =%"
if "%u%"=="" set "u=directo"
set "PAGE=%~2"
if "%PAGE%"=="" set "PAGE=https://www.tiktok.com/@%u%/live"

set "MPV="
for %%P in ("%ProgramFiles%\MPV Player\mpv.exe" "%ProgramFiles%\mpv\mpv.exe" "%LOCALAPPDATA%\Programs\mpv\mpv.exe") do if exist %%P set "MPV=%%~P"
if not defined MPV for /f "delims=" %%M in ('where mpv 2^>nul') do if not defined MPV set "MPV=%%M"
if not defined MPV exit /b 3
where yt-dlp >nul 2>nul || exit /b 3

set "REC=%USERPROFILE%\Videos\TikTok Directos"
if not exist "%REC%" mkdir "%REC%"

rem 1) Pedir directamente el enlace de la senal original (mas rapido que dejar que mpv lo busque)
set "URL="
for /f "delims=" %%L in ('yt-dlp --ignore-config --no-warnings --no-playlist --no-check-formats -f "best[format_id*=origin][ext=flv]/best[ext=flv]/best[protocol!*=m3u8]/best" -g "%PAGE%" 2^>"%DIR%ultimo_error.txt"') do if not defined URL set "URL=%%L"
if not defined URL exit /b 2

rem 2) Actualizar yt-dlp una vez al dia, en segundo plano, mientras ves el directo
set "STAMP=%DIR%ultima_actualizacion.txt"
set "ULT="
if exist "%STAMP%" set /p ULT=<"%STAMP%"
if not "%ULT%"=="%DATE%" (
  >"%STAMP%" echo %DATE%
  start "" /b cmd /c "winget upgrade -e --id yt-dlp.yt-dlp --source winget --silent --disable-interactivity >"%TEMP%\corenegro_update.txt" 2>&1"
)

rem 3) Reproducir en modo baja latencia
"%MPV%" "%URL%" --no-ytdl ^
 --profile=low-latency --cache=yes --cache-pause=no --demuxer-max-bytes=8MiB ^
 --cache-pause-initial=yes --cache-pause-wait=0.3 --audio-buffer=0.15 --audio-pitch-correction=yes ^
 --demuxer-lavf-o-add=fflags=+nobuffer --demuxer-lavf-probe-info=nostreams --demuxer-lavf-analyzeduration=0.1 ^
 --video-sync=audio --interpolation=no --hwdec=auto-safe --vd-lavc-threads=0 ^
 --no-border --ontop --keep-open=no --idle=yes --osd-level=1 --force-window=immediate ^
 --script="%DIR%vivo.lua" --script-opts="vivo-objetivo=0.4,vivo-usuario=%u%,vivo-carpeta=%REC%" ^
 --force-media-title="CORE NEGRO @%u%" --title="CORE NEGRO @%u%"
exit /b 0
