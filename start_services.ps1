# ==============================================================================
# Fundoo Notes - Start All Background Services and Application
# ==============================================================================

Write-Host ">>> Checking MySQL service..." -ForegroundColor Cyan
$mysqlService = Get-Service -Name "MySQL80" -ErrorAction SilentlyContinue
if ($mysqlService -and $mysqlService.Status -ne "Running") {
    Start-Service -Name "MySQL80"
}
Write-Host "MySQL is running on port 3306." -ForegroundColor Green

Write-Host ">>> Checking Redis service..." -ForegroundColor Cyan
$redisService = Get-Service -Name "Redis" -ErrorAction SilentlyContinue
if ($redisService -and $redisService.Status -ne "Running") {
    Start-Service -Name "Redis"
}
Write-Host "Redis is running on port 6379." -ForegroundColor Green

Write-Host ">>> Starting Erlang Port Mapper Daemon (epmd)..." -ForegroundColor Cyan
$epmdProcess = Get-Process -Name "epmd" -ErrorAction SilentlyContinue
if (-not $epmdProcess) {
    Start-Process -FilePath "D:\Tools\Erlang\erts-15.1.2\bin\epmd.exe" -ArgumentList "-address 127.0.0.1 -relaxed_command_check" -WindowStyle Hidden
    Start-Sleep -Seconds 1
}
Write-Host "epmd is running on port 4369." -ForegroundColor Green

Write-Host ">>> Starting RabbitMQ Server..." -ForegroundColor Cyan
$rabbitCheck = Test-NetConnection -ComputerName localhost -Port 5672 -WarningAction SilentlyContinue
if (-not $rabbitCheck.TcpTestSucceeded) {
    $env:ERLANG_HOME = "D:\Tools\Erlang"
    $env:RABBITMQ_NODENAME = "rabbit@$env:COMPUTERNAME"
    Start-Process -FilePath "D:\Tools\RabbitMQ\rabbitmq_server-4.0.4\sbin\rabbitmq-server.bat" -ArgumentList "-detached" -WindowStyle Hidden
    Start-Sleep -Seconds 10
}
Write-Host "RabbitMQ is running on port 5672." -ForegroundColor Green

Write-Host ">>> Starting Apache ActiveMQ..." -ForegroundColor Cyan
$activemqCheck = Test-NetConnection -ComputerName localhost -Port 61616 -WarningAction SilentlyContinue
if (-not $activemqCheck.TcpTestSucceeded) {
    $env:JAVA_HOME = "C:\Program Files\Java\jdk-25.0.5.0.3"
    $env:ACTIVEMQ_OPTS = "-Xms256M -Xmx512M -Djava.util.logging.config.file=logging.properties -Djava.security.auth.login.config=`"D:\Tools\ActiveMQ\apache-activemq-6.2.10\conf\login.config`""
    Start-Process -FilePath "D:\Tools\ActiveMQ\apache-activemq-6.2.10\bin\activemq.bat" -ArgumentList "start" -WindowStyle Hidden
    Start-Sleep -Seconds 8
}
Write-Host "ActiveMQ is running on port 61616." -ForegroundColor Green

Write-Host ">>> Starting Fundoo Notes Spring Boot App (Port 8082)..." -ForegroundColor Cyan
if (Test-Path "$PSScriptRoot\.mail_credentials.ps1") {
    . "$PSScriptRoot\.mail_credentials.ps1"
}
$appCheck = Test-NetConnection -ComputerName localhost -Port 8082 -WarningAction SilentlyContinue
if (-not $appCheck.TcpTestSucceeded) {
    $env:JAVA_HOME = "C:\Program Files\Java\jdk-25.0.5.0.3"
    Start-Process -FilePath "$env:JAVA_HOME\bin\java.exe" -ArgumentList "-jar target\fundoo-notes-0.0.1-SNAPSHOT.jar"
    Write-Host "Application launched in a new window on port 8082." -ForegroundColor Green
} else {
    Write-Host "Application is already running on port 8082." -ForegroundColor Green
}
