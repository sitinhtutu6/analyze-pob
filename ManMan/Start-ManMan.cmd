@echo off
setlocal EnableExtensions DisableDelayedExpansion
title ManMan VN - Path of Building 2
set "HERE=%~dp0"
set "ROOT="
set "BIN="
if not exist "%HERE%ManManVN.lua" goto incomplete
if not exist "%HERE%ManManVN\engine.lua" goto incomplete
if not exist "%HERE%ManManVN\report.html" goto incomplete
if "%~1"=="" goto automatic
if /i "%~x1"==".exe" (
  call :check "%~dp1."
) else (
  call :check "%~f1"
)
if defined ROOT goto launch
goto missing
:automatic
call :check "%HERE%."
call :check "%HERE%.."
call :check "%APPDATA%\Path of Building Community (PoE2)"
call :check "%ProgramData%\Path of Building Community (PoE2)"
for /f "tokens=2,*" %%A in ('reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Path of Building Community (PoE2)" /v InstallLocation 2^>nul') do call :check "%%B"
if not defined ROOT goto missing
:launch
echo PoB2: "%BIN%"
echo Lua:  "%ROOT%"
if /i "%HERE%"=="%ROOT%\" goto run
if exist "%ROOT%\ManManVN.lua" if not exist "%ROOT%\ManManVN\installed-by-manman.txt" goto conflict
if exist "%ROOT%\ManManVN" if not exist "%ROOT%\ManManVN\installed-by-manman.txt" goto conflict
if not exist "%ROOT%\ManManVN" mkdir "%ROOT%\ManManVN"
if not exist "%ROOT%\ManManVN" goto failed
> "%ROOT%\ManManVN\installed-by-manman.txt" echo ManMan VN 1.2.0
if errorlevel 1 goto failed
for %%L in (build copy view close hint) do (
  copy /y "%HERE%ManManVN\f7-%%L.png" "%ROOT%\ManManVN\f7-%%L.png" >nul || goto failed
)
copy /y "%HERE%ManManVN\engine.lua" "%ROOT%\ManManVN\engine.lua" >nul || goto failed
copy /y "%HERE%ManManVN\report.html" "%ROOT%\ManManVN\report.html" >nul || goto failed
copy /y "%HERE%ManManVN.lua" "%ROOT%\ManManVN.lua" >nul || goto failed
:run
start "" /D "%ROOT%" "%BIN%" "%ROOT%\ManManVN.lua"
if errorlevel 1 goto failed
exit /b 0

:check
if defined ROOT exit /b
set "LOC=%~f1"
if not exist "%LOC%\" exit /b
set "CAND="
if exist "%LOC%\Launch.lua" set "CAND=%LOC%"
if exist "%LOC%\src\Launch.lua" set "CAND=%LOC%\src"
if exist "%LOC%\..\src\Launch.lua" if exist "%LOC%\SimpleGraphic.dll" for %%Z in ("%LOC%\..\src") do set "CAND=%%~fZ"
if not defined CAND exit /b
if not exist "%CAND%\Modules\Calcs.lua" exit /b
if not exist "%CAND%\Classes\CalcsTab.lua" exit /b
for %%X in ("%LOC%\Path of Building-PoE2.exe" "%LOC%\Path of Building (PoE2).exe" "%LOC%\Path{space}of{space}Building-PoE2.exe" "%LOC%\runtime\Path{space}of{space}Building-PoE2.exe" "%LOC%\runtime\Path of Building-PoE2.exe" "%LOC%\Path*Building*PoE2*.exe") do if exist "%%~fX" if not defined BIN set "BIN=%%~fX"
if defined BIN set "ROOT=%CAND%"
exit /b
:missing
echo Khong tim thay ca Launch.lua va Path of Building-PoE2.exe.
echo Hay chay PoB2 goc mot lan de cap nhat day du. Sau do keo file exe
echo hoac thu muc PoB2 vao Start-ManMan.cmd. Xem HUONG-DAN.md neu can.
goto stop
:failed
echo Khong the chep file hoac khoi dong. Thu ban PoB2 portable o thu muc co quyen ghi.
goto stop
:conflict
echo Da co ManManVN khac trong thu muc PoB2. Hay kiem tra va sao luu truoc khi thay the.
goto stop
:incomplete
echo Can giai nen day du thu muc ManMan truoc khi chay.
:stop
pause
exit /b 1
