@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
title El Ultimo Elfo V12 - Iniciador de la APP
if not exist "Logs" mkdir "Logs"
if not exist "Program.cs" (
 echo [ERROR] Falta Program.cs. Instala primero el parche.
 pause
 exit /b 2
)
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
 echo [ERROR] No encuentro el compilador .NET Framework en Windows.
 pause
 exit /b 3
)
echo [INFO] Compilando la V12 mejorada y dejando registro de errores...
"%CSC%" /nologo /codepage:65001 /target:winexe /optimize+ /platform:anycpu /out:"ElUltimoElfo_v12_nuevo.exe" /win32icon:"el_ultimo_elfo.ico" /reference:System.dll /reference:System.Core.dll /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /reference:System.Runtime.Serialization.dll "Program.cs" "V9Features.cs" "V10World.cs" "V12Expansion.cs" >"Logs\compilacion_v12_parche.txt" 2>&1
if errorlevel 1 goto compile_error
if not exist "ElUltimoElfo_v12_nuevo.exe" goto compile_error
if not exist "Respaldos" mkdir "Respaldos"
if exist "ElUltimoElfo.exe" copy /Y "ElUltimoElfo.exe" "Respaldos\ElUltimoElfo_anterior.exe" >nul 2>&1
move /Y "ElUltimoElfo_v12_nuevo.exe" "ElUltimoElfo.exe" >nul
if errorlevel 1 (
 echo [ERROR] No pude actualizar el EXE. Cierra cualquier ventana del juego y reintenta.
 pause
 exit /b 5
)
echo [OK] Compilacion finalizada. Ejecutando...
start "" /D "%~dp0" "%~dp0ElUltimoElfo.exe"
if errorlevel 1 (
 echo [ERROR] Windows impidio abrirlo. Revisa Proteccion de Windows sin desactivarla.
 pause
 exit /b 6
)
exit /b 0
:compile_error
echo [ERROR] No se ha reemplazado el EXE anterior.
type "Logs\compilacion_v12_parche.txt"
echo Registro: "%~dp0Logs\compilacion_v12_parche.txt"
pause
exit /b 4
