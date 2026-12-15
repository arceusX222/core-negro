@echo off
setlocal
title CORE NEGRO - Instalador
echo.
echo  ============================================
echo     CORE NEGRO - Instalacion de primera vez
echo  ============================================
echo.

where winget >nul 2>nul
if errorlevel 1 (
  echo  [ERROR] No se encontro winget en esta PC.
  echo  Instala "Instalador de aplicacion" desde la Microsoft Store y vuelve a abrir este archivo.
  echo.
  pause
  exit /b 1
)

set "FALLO=0"

echo  [1/3] Instalando mpv (reproductor)...
winget install -e --id shinchiro.mpv --source winget --silent --accept-package-agreements --accept-source-agreements
where mpv >nul 2>nul
if errorlevel 1 if not exist "%LOCALAPPDATA%\Microsoft\WinGet\Links\mpv.exe" if not exist "%ProgramFiles%\MPV Player\mpv.exe" if not exist "%ProgramFiles%\mpv\mpv.exe" if not exist "%LOCALAPPDATA%\Programs\mpv\mpv.exe" (
  echo  [ERROR] mpv no quedo instalado. Descargalo a mano desde https://mpv.io
  set "FALLO=1"
)
echo.

echo  [2/3] Instalando yt-dlp (para sacar la senal del directo)...
winget install -e --id yt-dlp.yt-dlp --source winget --silent --accept-package-agreements --accept-source-agreements
where yt-dlp >nul 2>nul
if errorlevel 1 if not exist "%LOCALAPPDATA%\Microsoft\WinGet\Links\yt-dlp.exe" (
  echo  [ERROR] yt-dlp no quedo instalado. Descargalo desde https://github.com/yt-dlp/yt-dlp/releases
  set "FALLO=1"
)
echo.

echo  [3/3] Creando carpeta de grabaciones...
if not exist "%USERPROFILE%\Videos\TikTok Directos" mkdir "%USERPROFILE%\Videos\TikTok Directos"
echo  Carpeta: %USERPROFILE%\Videos\TikTok Directos
echo.

if "%FALLO%"=="1" (
  echo  Hubo problemas. Lee los mensajes de arriba.
) else (
  echo  ============================================
  echo   Listo. Ahora abre "CORE NEGRO.vbs"
  echo  ============================================
)
echo.
pause
