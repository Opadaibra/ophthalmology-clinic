@echo off
REM يبني نسخة العيادة العظمية لويندوز.
REM عيادة عينية: flutter build windows --release --dart-define=CLINIC_TYPE=eye
call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64
if errorlevel 1 exit /b 1
flutter build windows --release --dart-define=CLINIC_TYPE=ortho
