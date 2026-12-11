@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"
title El Ultimo Elfo V10 - MySQL (OPCIONAL)
echo =====================================================
echo  BASE DE DATOS ORIGINAL - 27 TABLAS + V9
 echo  NO borra bases ni cambia contrasenas.
echo =====================================================
echo.
echo Inicia MySQL en XAMPP antes de continuar.
set "MYSQL=C:\xampp\mysql\bin\mysql.exe"
if not exist "%MYSQL%" set "MYSQL=D:\xampp\mysql\bin\mysql.exe"
if not exist "%MYSQL%" (
 where mysql >nul 2>&1
 if errorlevel 1 (
  echo [ERROR] Falta el cliente mysql.exe. Instala o inicia XAMPP.
  pause
  exit /b 2
 )
 set "MYSQL=mysql"
)
set "DEFAULTS="
if exist "%~dp0config\mysql.local.cnf" set "DEFAULTS=--defaults-extra-file=%~dp0config\mysql.local.cnf"
"%MYSQL%" %DEFAULTS% -h 127.0.0.1 -u root --connect-timeout=5 -N -e "SELECT VERSION();" >nul 2>mysql_error.tmp
if errorlevel 1 (
 echo [ERROR] No se pudo conectar. Inicia MySQL en XAMPP.
 type mysql_error.tmp
 del mysql_error.tmp >nul 2>&1
 pause
 exit /b 3
)
del mysql_error.tmp >nul 2>&1
echo [OK] Conexion a MySQL activa.
"%MYSQL%" %DEFAULTS% -h 127.0.0.1 -u root -e "CREATE DATABASE IF NOT EXISTS el_ultimo_elfo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
if errorlevel 1 (echo [ERROR] No se pudo crear la BD. & pause & exit /b 4)
"%MYSQL%" %DEFAULTS% -h 127.0.0.1 -u root -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='el_ultimo_elfo' AND table_name='race';" >"mysql_check.tmp"
set /p TABLES=<"mysql_check.tmp"
del mysql_check.tmp >nul 2>&1
if "!TABLES!"=="0" (
 echo Importando esquema original y datos narrativos...
 "%MYSQL%" %DEFAULTS% -h 127.0.0.1 -u root <"BaseDatos\00_importar_todo_mysql.sql"
 if errorlevel 1 (echo [ERROR] Importacion original incompleta. & pause & exit /b 5)
) else (
 echo Esquema original ya existe: se conservan tus tablas y datos.
)
echo Instalando tablas v9, NPC y edificios...
"%MYSQL%" %DEFAULTS% -h 127.0.0.1 -u root <"BaseDatos\04_extension_v9.sql"
if errorlevel 1 (echo [ERROR] No se pudo completar la extension. & pause & exit /b 6)
if not exist "config" mkdir "config"
echo activado>"config\mysql.enabled"
echo [OK] MySQL conectado. Ejecuta 1_INICIAR_APP.cmd y usa F5.
echo Las partidas offline siguen disponibles aunque MySQL se detenga.
pause
