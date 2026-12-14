@echo off
title Media File Renamer and Conversion
chcp 65001 >nul
cd /d "%~dp0"

REM --- EXIFTOOL ATTENDANCE CHECK ---
if not exist "data\" goto :EXIFTOOL_MISSING
if not exist "data\exiftool.exe" goto :EXIFTOOL_MISSING
goto :EXIFTOOL_PRESENT

:EXIFTOOL_MISSING

powershell -NoProfile -Command " Write-Host '[ERROR] ExifTool is not installed or is incomplete!' -ForegroundColor Red; Write-Host 'Download the latest .zip version for Windows 64-bit version from the official website: https://exiftool.org/' -ForegroundColor Red; Write-Host 'Extract the package and make sure that ‘exiftool.exe’ file and ‘exiftool_files’ folder are present inside the ‘data’ folder, that you have to create new in the same location as this .bat script.' -ForegroundColor Red"
echo.
pause
exit /b

:EXIFTOOL_PRESENT

echo =======================================================================
powershell -NoProfile -Command "Write-Host 'Renaming Photos and Videos Based on Metadata and iPhone file conversion' -ForegroundColor Yellow; "
echo =======================================================================
echo.

REM --- 1. RENAME IMAGES ---
echo Image renaming...
data\exiftool.exe -r -i data -d "%%Y_%%m_%%d_%%H_%%M_%%S" ^
  "-filename<IMG_${FileModifyDate}%%-c.%%e" ^
  "-filename<IMG_${CreateDate}%%-c.%%e" ^
  "-filename<IMG_${DateTimeOriginal}%%-c.%%e" ^
  -ext jpg -ext jpeg -ext png -ext heic -ext heif -ext webp -ext dng -ext cr2 -ext nef -ext arw -ext raf -ext rw2 -ext orf * 2>nul

echo.

REM --- 2. VIDEO RENAME ---
echo Video renaming...
data\exiftool.exe -r -i data -d "%%Y_%%m_%%d_%%H_%%M_%%S" ^
  "-filename<VID_${FileModifyDate}%%-c.%%e" ^
  "-filename<VID_${MediaCreateDate}%%-c.%%e" ^
  "-filename<VID_${CreationDate}%%-c.%%e" ^
  "-filename<VID_${CreateDate}%%-c.%%e" ^
  -ext mp4 -ext mov -ext avi -ext mkv -ext m4v -ext 3gp -ext mts -ext m2ts * 2>nul | powershell -NoProfile -Command "$input -replace 'image files', 'video files'"

:: 1. Create the output folder if it does not exist
if not exist "data" mkdir "data"

:: 2. Check if FFmpeg is already present locally
if exist "data\ffmpeg.exe" (
  echo.
  echo FFmpeg found locally. Skipping download.
  goto PROCESS_FILES
)

:: 3. If missing, download the latest release essentials directly from GitHub CDN (Blazing Fast)
echo.
echo FFmpeg is missing. Downloading the latest release...
curl -k -L -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" -o "data\ffmpeg.zip" "https://github.com/yt-dlp/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"

if not exist "data\ffmpeg.zip" (
  echo Error: Download failed. Windows 'curl' could not fetch the file.
  pause
  exit /b
)

echo Extracting FFmpeg archive...
if exist "data\temp_extract" rmdir /s /q "data\temp_extract"
mkdir "data\temp_extract"
tar -xf "data\ffmpeg.zip" -C "data\temp_extract"

echo Deploying FFmpeg executable...
for /f "delims=" %%i in ('dir /b /s "data\temp_extract\ffmpeg.exe" 2^>nul') do (
  move /y "%%i" "data\ffmpeg.exe" >nul
)

:: Clean up temporary files and folders
del "data\ffmpeg.zip" >nul 2>&1
rmdir /s /q "data\temp_extract" >nul 2>&1

if not exist "data\ffmpeg.exe" (
  echo Error: Extraction failed or ffmpeg.exe was not found in the archive.
  pause
  exit /b
)
echo FFmpeg successfully installed locally.
echo.

:PROCESS_FILES
:: Count total target files (.heic and .mov combined)
setlocal enabledelayedexpansion
set "TOTAL_FILES=0"
set "CURRENT_FILE=0"
for /r %%f in (*.heic *.webp *.heif *.avif *.bmp *.tif *.tiff *.tga) do (
  set "CHECK_DIR=%%~dpf"
  call :COUNT_ONE_FILE
)
for /r %%f in (*.mov *.m4v *.3gp *.avi *.mkv *.webm *.flv *.wmv) do (
  set "CHECK_DIR=%%~dpf"
  call :COUNT_ONE_FILE
)

if !TOTAL_FILES! EQU 0 (
  echo.
  echo No files found to convert.
  ::echo.
  goto :AFTER_HELPERS
)

:: 4. Start processing specific allowed extensions only (.heic and .mov)
echo Image conversion...
for /r %%f in (*.heic *.webp *.heif *.avif *.bmp *.tif *.tiff *.tga) do (
  set "CHECK_DIR=%%~dpf"
  set "SRC=%%f"
  set "SRC_NAME=%%~nxf"
  set "DST=%%~dpnf.png"
  call :CONVERT_ONE_IMG_TO_PNG
)

echo.
echo Video conversion...
for /r %%f in (*.mov *.m4v *.3gp *.avi *.mkv *.webm *.flv *.wmv) do (
  set "CHECK_DIR=%%~dpf"
  set "SRC=%%f"
  set "SRC_NAME=%%~nxf"
  set "DST=%%~dpnf.mp4"
  call :CONVERT_ONE_VID_TO_MP4
)

goto :AFTER_HELPERS

:COUNT_ONE_FILE
echo "%CHECK_DIR%" | find /i "\data\" >nul
if errorlevel 1 set /a TOTAL_FILES+=1
exit /b

:CONVERT_ONE_IMG_TO_PNG
echo "%CHECK_DIR%" | find /i "\data\" >nul
if not errorlevel 1 exit /b
set /a CURRENT_FILE+=1
call :MAKE_REL
if not exist "%DST%" (
  echo Image [%CURRENT_FILE%/%TOTAL_FILES%] "%REL_PATH%" -^> .png
  "data\ffmpeg.exe" -y -hide_banner -loglevel error -i "%SRC%" -q:v 1 "%DST%"
  if exist "%DST%" del /f /q "%SRC%"
) else (
  echo Image conversion skipped [%CURRENT_FILE%/%TOTAL_FILES%] "%REL_PATH%" (already converted)
)
exit /b

:CONVERT_ONE_VID_TO_MP4
echo "%CHECK_DIR%" | find /i "\data\" >nul
if not errorlevel 1 exit /b
set /a CURRENT_FILE+=1
call :MAKE_REL
if not exist "%DST%" (
  echo Video [%CURRENT_FILE%/%TOTAL_FILES%] "%REL_PATH%" -^> .mp4
  "data\ffmpeg.exe" -y -hide_banner -loglevel error -i "%SRC%" -c:v copy -c:a copy "%DST%"
  if exist "%DST%" del /f /q "%SRC%"
) else (
  echo Video conversion skipped [%CURRENT_FILE%/%TOTAL_FILES%] "%REL_PATH%" (already converted)
)
exit /b

:MAKE_REL
call :STRIP_PREFIX
if /i "%REL_PATH%"=="%SRC%" set "REL_PATH=%SRC_NAME%"
exit /b

:STRIP_PREFIX
setlocal disabledelayedexpansion
set "S=%SRC%"
set "P=%~dp0"
call set "R=%%S:*%P%=%%"
endlocal & set "REL_PATH=%R%"
exit /b

:AFTER_HELPERS

endlocal

echo.
echo =======================================================================
powershell -NoProfile -Command "Write-Host '            Renaming and Conversion operations completed!' -ForegroundColor Green; "
echo =======================================================================
echo.

pause