@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not exist "dados\porto.001" goto falta
if not exist "dados\porto.002" goto falta
if exist "Plant-and-Hunt.pck" for %%F in ("Plant-and-Hunt.pck") do if "%%~zF"=="13355768" goto motor
copy /b /y "dados\porto.001"+"dados\porto.002" "Plant-and-Hunt.pck.tmp" >nul || goto falta
for %%F in ("Plant-and-Hunt.pck.tmp") do if not "%%~zF"=="13355768" goto falta
move /y "Plant-and-Hunt.pck.tmp" "Plant-and-Hunt.pck" >nul || goto falta
:motor
if exist "Plant-and-Hunt.exe" goto jogar
echo Preparando Plant and Hunt pela primeira vez...
for %%i in (001 002 003 004) do if not exist "motor\motor.%%i" goto falta
copy /b /y "motor\motor.001"+"motor\motor.002"+"motor\motor.003"+"motor\motor.004" "motor\Lume.zip" >nul || goto falta
tar.exe -xf "motor\Lume.zip" -C "motor" Lume.exe 2>nul
if errorlevel 1 powershell.exe -NoProfile -NonInteractive -Command "Expand-Archive -LiteralPath 'motor\Lume.zip' -DestinationPath 'motor' -Force -ErrorAction Stop"
if errorlevel 1 goto falta
if not exist "motor\Lume.exe" goto falta
for %%F in ("motor\Lume.exe") do if not "%%~zF"=="104544768" goto falta
move /y "motor\Lume.exe" "Plant-and-Hunt.exe" >nul || goto falta
del /q "motor\Lume.zip"
:jogar
start "" "%CD%\Plant-and-Hunt.exe" --rendering-method gl_compatibility
popd
exit /b 0
:falta
echo Extraia todo o ZIP para uma pasta com permissao de escrita.
echo Mantenha as pastas dados e motor ao lado de jogar.bat.
popd
pause
exit /b 1
