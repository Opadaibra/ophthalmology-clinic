@echo off
REM Build a Windows app for one clinic type:
REM   build_windows.bat eye
REM   build_windows.bat ortho
REM   build_windows.bat gyn
setlocal
set CLINIC=%~1
if "%CLINIC%"=="" set CLINIC=eye

if /I "%CLINIC%"=="ortho" (
  set EXE_NAME=orthopedic_clinic
  set DART_CLINIC=ortho
) else if /I "%CLINIC%"=="gyn" (
  set EXE_NAME=gynecology_clinic
  set DART_CLINIC=gyn
) else if /I "%CLINIC%"=="eye" (
  set EXE_NAME=eye_clinic
  set DART_CLINIC=eye
) else (
  echo Use: build_windows.bat eye    or    build_windows.bat ortho    or    build_windows.bat gyn
  exit /b 1
)

if exist build\windows rmdir /s /q build\windows
powershell -NoProfile -Command "$p='windows\CMakeLists.txt'; $t=[IO.File]::ReadAllText($p); $t=$t -replace 'set\(BINARY_NAME \"[^\"]+\"\)', ('set(BINARY_NAME \"' + $env:EXE_NAME + '\")'); $utf8=New-Object Text.UTF8Encoding $false; [IO.File]::WriteAllText((Resolve-Path $p), $t, $utf8)"
if errorlevel 1 exit /b 1

copy /Y "windows\runner\resources\app_icon_%DART_CLINIC%.ico" "windows\runner\resources\app_icon.ico" >nul
if errorlevel 1 (
  set BUILD_CODE=1
  goto restore
)

call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64
if errorlevel 1 goto restore
flutter build windows --release --dart-define=CLINIC_TYPE=%DART_CLINIC%
set BUILD_CODE=%ERRORLEVEL%

:restore
copy /Y "windows\runner\resources\app_icon_eye.ico" "windows\runner\resources\app_icon.ico" >nul
powershell -NoProfile -Command "$p='windows\CMakeLists.txt'; $t=[IO.File]::ReadAllText($p); $t=$t -replace 'set\(BINARY_NAME \"[^\"]+\"\)', 'set(BINARY_NAME \"eye_clinic\")'; $utf8=New-Object Text.UTF8Encoding $false; [IO.File]::WriteAllText((Resolve-Path $p), $t, $utf8)"
exit /b %BUILD_CODE%
