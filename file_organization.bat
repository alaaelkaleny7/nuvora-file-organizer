@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title File Organization - Safe Version

rem ============================================================
rem  Organizes files in THIS script's folder into subfolders
rem  named by extension (pdf, xlsx, jpg, ...).
rem  - Shows a preview first and asks for confirmation.
rem  - Never moves itself or its log file.
rem  - Handles duplicate names: name (1).ext, name (2).ext ...
rem  - Writes a log of every move.
rem ============================================================

cd /d "%~dp0"

set "LOG=file_organization_log.txt"
set /a TOTAL=0

echo ============================================================
echo  Folder: %CD%
echo ============================================================
echo  Preview - these files will be moved:
echo ------------------------------------------------------------

for %%F in (*) do (
    if /I not "%%~fF"=="%~f0" if /I not "%%~nxF"=="%LOG%" if not "%%~xF"=="" (
        set /a TOTAL+=1
        echo   %%~nxF  [extension: %%~xF]
    )
)

echo ------------------------------------------------------------
if %TOTAL%==0 (
    echo  No files with extensions found. Nothing to do.
    pause
    exit /b 0
)
echo  Total files to move: %TOTAL%
echo  Files without an extension will be left as they are.
echo.
set /p "CONFIRM=Type Y then press Enter to proceed, anything else cancels: "
if /I not "%CONFIRM%"=="Y" (
    echo  Cancelled. Nothing was moved.
    pause
    exit /b 0
)

set /a MOVED=0
set /a FAILED=0

>>"%LOG%" echo ============================================================
>>"%LOG%" echo Run: %DATE% %TIME%  Folder: %CD%

for %%F in (*) do (
    if /I not "%%~fF"=="%~f0" if /I not "%%~nxF"=="%LOG%" if not "%%~xF"=="" (
        call :move_one "%%~nxF"
    )
)

echo ------------------------------------------------------------
echo  Done. Moved: %MOVED%   Failed: %FAILED%
echo  Details saved in: %LOG%
>>"%LOG%" echo Done. Moved: %MOVED%  Failed: %FAILED%
pause
exit /b 0

rem ------------------------------------------------------------
:move_one
set "SRC=%~1"
set "EXT=%~x1"
set "EXT=%EXT:~1%"
set "BASE=%~n1"
set "FULL_EXT=%~x1"

if not exist "%EXT%\" mkdir "%EXT%" 2>nul
if not exist "%EXT%\" (
    echo   [ERROR] Could not create folder "%EXT%" for "%SRC%"
    >>"%LOG%" echo [ERROR] Folder "%EXT%" not created - "%SRC%" not moved
    set /a FAILED+=1
    goto :eof
)

set "DEST=%EXT%\%SRC%"
set /a N=0
:find_free_name
if exist "%DEST%" (
    set /a N+=1
    set "DEST=%EXT%\%BASE% (%N%)%FULL_EXT%"
    goto :find_free_name
)

move "%SRC%" "%DEST%" >nul
if errorlevel 1 (
    echo   [ERROR] Failed to move "%SRC%"
    >>"%LOG%" echo [ERROR] Failed: "%SRC%" -^> "%DEST%"
    set /a FAILED+=1
) else (
    echo   Moved: "%SRC%" -^> "%DEST%"
    >>"%LOG%" echo Moved: "%SRC%" -^> "%DEST%"
    set /a MOVED+=1
)
goto :eof
