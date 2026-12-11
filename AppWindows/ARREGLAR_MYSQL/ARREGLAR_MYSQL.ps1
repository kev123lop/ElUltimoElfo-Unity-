# Arregla MySQL (XAMPP) para El Ultimo Elfo. Ejecutar con ARREGLAR_MYSQL.cmd
$ErrorActionPreference='Stop'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
# Carpeta del juego (donde esta ElUltimoElfo.exe): este script debe estar ahi o en una subcarpeta
$juego = $aqui
if(-not (Test-Path (Join-Path $juego 'ElUltimoElfo.exe'))){
  $p = Split-Path -Parent $aqui
  if(Test-Path (Join-Path $p 'ElUltimoElfo.exe')){ $juego=$p }
  else { $juego = Read-Host 'Ruta de la carpeta del juego (donde esta ElUltimoElfo.exe), ej. D:\UnityProyectos\ElUltimoElfo_V12\AppWindows' }
}
Write-Host "Juego: $juego"
# 1) Buscar XAMPP / mysql.exe
$mysql=$null
foreach($d in (Get-PSDrive -PSProvider FileSystem).Root){
  foreach($rel in 'xampp\mysql\bin\mysql.exe','Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe','Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe'){
    $c=Join-Path $d $rel; if(Test-Path $c){ $mysql=$c; break }
  }
  if($mysql){break}
}
if(-not $mysql){ Write-Host 'No encontre mysql.exe. Instala XAMPP (https://www.apachefriends.org) y vuelve a ejecutar.' -ForegroundColor Red; exit 1 }
$bin = Split-Path $mysql; $base = Split-Path $bin; $xampp = Split-Path $base
Write-Host "MySQL: $mysql"
# 2) Ajustar my.ini (max_allowed_packet 1M era muy chico para partidas en base64)
$ini = Join-Path $bin 'my.ini'
if(Test-Path $ini){
  Copy-Item $ini "$ini.bak_elfo" -Force
  $t = Get-Content $ini -Raw
  $t = [regex]::Replace($t,'(?im)^\s*max_allowed_packet\s*=\s*1M\s*$','max_allowed_packet=64M')
  $t = [regex]::Replace($t,'(?im)^\s*innodb_buffer_pool_size\s*=\s*16M\s*$','innodb_buffer_pool_size=128M')
  $t = [regex]::Replace($t,'(?im)^\s*innodb_log_file_size\s*=\s*5M\s*$','innodb_log_file_size=48M')
  Set-Content $ini $t -Encoding ASCII
  Write-Host 'my.ini ajustado (copia: my.ini.bak_elfo)'
}
# 3) Iniciar MySQL si no corre
function PuertoAbierto { try{ $c=New-Object Net.Sockets.TcpClient; $c.Connect('127.0.0.1',3306); $c.Close(); $true }catch{ $false } }
if(-not (PuertoAbierto)){
  Write-Host 'Iniciando MySQL...'
  $mysqld = Join-Path $bin 'mysqld.exe'
  Start-Process -FilePath $mysqld -ArgumentList "--defaults-file=`"$ini`" --standalone" -WindowStyle Hidden
  for($i=0;$i -lt 40 -and -not (PuertoAbierto);$i++){ Start-Sleep -Milliseconds 500 }
}
if(-not (PuertoAbierto)){
  Write-Host 'MySQL no arranco. Mira el log: ' (Join-Path $base 'data\mysql_error.log') -ForegroundColor Red
  Write-Host 'Causa comun: otro MySQL ya usa el puerto 3306 o falta cerrar XAMPP Control Panel.' ; 
  $log = Join-Path $base 'data\mysql_error.log'; if(Test-Path $log){ Get-Content $log -Tail 25 }
  exit 2
}
Write-Host 'MySQL escuchando en 3306 OK' -ForegroundColor Green
# 4) Archivos de config del juego
$cfg = Join-Path $juego 'config'; New-Item -ItemType Directory $cfg -Force | Out-Null
Set-Content (Join-Path $cfg 'mysql.enabled') 'on' -Encoding ASCII
Set-Content (Join-Path $cfg 'mysql.path') $mysql -Encoding ASCII
$cnf = Join-Path $cfg 'mysql.local.cnf'
if(-not (Test-Path $cnf)){ Set-Content $cnf "[client]`r`nhost=127.0.0.1`r`nport=3306`r`nuser=root`r`n" -Encoding ASCII }
# 5) Probar: crear BD/tablas y hacer ida y vuelta de datos grandes
$sql = @"
CREATE DATABASE IF NOT EXISTS el_ultimo_elfo CHARACTER SET utf8mb4;
USE el_ultimo_elfo;
CREATE TABLE IF NOT EXISTS v9_partidas(perfil_id VARCHAR(64) PRIMARY KEY,nombre_b64 VARCHAR(256),datos_b64 LONGTEXT NOT NULL,actualizado TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET GLOBAL max_allowed_packet=67108864;
SELECT 'OK_ELFO';
"@
$o = $sql | & $mysql --defaults-extra-file="$cnf" -u root --batch --skip-column-names 2>&1
Write-Host ($o -join "`n")
if(($o -join '') -notmatch 'OK_ELFO'){
  Write-Host 'root tiene contrasena. Escribela para guardarla en config\mysql.local.cnf' -ForegroundColor Yellow
  $pw = Read-Host 'Contrasena de root'
  Set-Content $cnf "[client]`r`nhost=127.0.0.1`r`nport=3306`r`nuser=root`r`npassword=$pw`r`n" -Encoding ASCII
  $o = $sql | & $mysql --defaults-extra-file="$cnf" -u root --batch --skip-column-names 2>&1
  Write-Host ($o -join "`n")
}
# prueba de 5 MB
$big = 'A' * 5000000
$t2 = "USE el_ultimo_elfo; REPLACE INTO v9_partidas(perfil_id,nombre_b64,datos_b64) VALUES('__prueba__','dGVzdA==','$big'); SELECT LENGTH(datos_b64) FROM v9_partidas WHERE perfil_id='__prueba__'; DELETE FROM v9_partidas WHERE perfil_id='__prueba__';"
$r = $t2 | & $mysql --defaults-extra-file="$cnf" -u root --batch --skip-column-names --max-allowed-packet=268435456 2>&1
if(($r -join '') -match '5000000'){ Write-Host 'Prueba de 5 MB: OK. MySQL listo para el juego.' -ForegroundColor Green }
else { Write-Host "Prueba de 5 MB fallo: $r" -ForegroundColor Red; exit 3 }
Write-Host "`nSiguiente paso: reemplaza V9Features.cs por el de este zip y recompila el juego (tu INICIAR_EL_ULTIMO_ELFO.cmd), luego pulsa B en el menu."
