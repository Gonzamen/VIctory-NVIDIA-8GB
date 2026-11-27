@echo off
rem Starts the title with the 8 GB settings (scripts\play-8gb.ps1). The first time it asks for the path of your own
rem dump's game_scarlett_master.exe and remembers it in game-path.txt (git-ignored). Extra options pass through,
rem for example: PLAY-8GB.cmd -SeriesX   or   PLAY-8GB.cmd -NoWaterLight
setlocal
cd /d "%~dp0"
if not exist game-path.txt (
    set /p GAMEEXE="Full path of your game_scarlett_master.exe: "
    call echo %%GAMEEXE%%> game-path.txt
)
set /p GAMEEXE=<game-path.txt
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\play-8gb.ps1" -Exe "%GAMEEXE%" %*
echo.
pause
