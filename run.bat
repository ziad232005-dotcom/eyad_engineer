@echo off
cd /d "%~dp0"
git pull --ff-only || goto end
call flutter pub get || goto end
call flutter run -d windows
:end
pause
