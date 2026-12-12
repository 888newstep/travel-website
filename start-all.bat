@echo off
chcp 65001 >nul
setlocal
set NACOS_HOME=backend\nacos\nacos
set NACOS_STARTUP=%NACOS_HOME%\bin\startup.cmd
REM 与 backend/pom.xml 及模块 pom 的 version 保持一致（当前为 0.0.1-SNAPSHOT）
set APP_VERSION=0.0.1-SNAPSHOT

echo ========================================
echo   智慧旅游系统 - 一键启动脚本
echo ========================================

REM 加载环境变量
if exist deploy\.env (
    echo [1/6] 加载环境配置...
    REM 只作为默认值：当前会话已设置的环境变量优先，避免覆盖 PowerShell 里显式导出的配置
    for /f "usebackq tokens=1,* delims==" %%a in ("deploy\.env") do (
        if "%%b" neq "" if not defined %%a set "%%a=%%b"
    )
) else (
    echo [警告] 未找到 deploy\.env 配置文件
    echo 请复制 deploy\.env.example 为 deploy\.env 并配置
    pause
    exit /b 1
)

echo [2/6] 检查 Nacos 服务...
curl -s http://localhost:8848/nacos/v1/console/health/readiness >nul 2>&1
if errorlevel 1 (
    if not exist "%NACOS_STARTUP%" (
        echo [ERROR] 未找到 Nacos 启动脚本: %NACOS_STARTUP%
        pause
        exit /b 1
    )
    echo [INFO] Nacos 未就绪，正在启动: %NACOS_STARTUP%
    start "Nacos" "%NACOS_STARTUP%" -m standalone
    set /a NACOS_WAIT_COUNT=0
    :wait_nacos
    timeout /t 2 /nobreak >nul
    curl -s http://localhost:8848/nacos/v1/console/health/readiness >nul 2>&1
    if not errorlevel 1 goto nacos_ready
    set /a NACOS_WAIT_COUNT+=1
    if %NACOS_WAIT_COUNT% GEQ 20 (
        echo [ERROR] Nacos 启动超时: %NACOS_STARTUP%
        pause
        exit /b 1
    )
    goto wait_nacos
)
echo [OK] Nacos 运行正常

:nacos_ready
echo [3/6] 检查 MySQL 服务...
sc query MySQL80 | find "RUNNING" >nul
if errorlevel 1 (
    echo [错误] MySQL 服务未运行
    pause
    exit /b 1
)
echo [OK] MySQL 运行正常

echo [4/6] 检查 Redis 服务...
sc query redis6379 | find "RUNNING" >nul
if errorlevel 1 (
    echo [警告] Redis 服务未运行，部分功能可能受影响
) else (
    echo [OK] Redis 运行正常
)

echo [5/6] 编译后端项目...
cd backend
call mvn clean package -DskipTests
if errorlevel 1 (
    echo [错误] 编译失败
    cd ..
    pause
    exit /b 1
)
cd ..
echo [OK] 编译成功

echo [6/6] 启动微服务...
echo.
echo 正在启动服务，请稍候...
echo.

REM 启动各个微服务（后台运行）
start "User Service" java -jar backend\user-service\target\user-service-%APP_VERSION%.jar
timeout /t 5 /nobreak >nul

start "Attraction Service" java -jar backend\attraction-service\target\attraction-service-%APP_VERSION%.jar
timeout /t 5 /nobreak >nul

start "Route Service" java -jar backend\route-service\target\route-service-%APP_VERSION%.jar
timeout /t 5 /nobreak >nul

start "Collection Service" java -jar backend\collection-service\target\collection-service-%APP_VERSION%.jar
timeout /t 5 /nobreak >nul

start "File Service" java -jar backend\file-service\target\file-service-%APP_VERSION%.jar
timeout /t 5 /nobreak >nul

start "Gateway" java -jar backend\gateway\target\gateway-%APP_VERSION%.jar
timeout /t 10 /nobreak >nul

echo.
echo ========================================
echo   所有服务已启动!
echo ========================================
echo.
echo Nacos 控制台: http://localhost:8848/nacos
echo   默认账号: nacos / nacos
echo.
echo 微服务端口:
echo   - User Service:       8091
echo   - Attraction Service: 8092
echo   - Route Service:      8093
echo   - Collection Service: 8094
echo   - File Service:       8095
echo   - Gateway:            8090
echo.
echo 前端开发服务器:
echo   cd frontend ^&^& npm run dev
echo   访问: http://localhost:3000
echo.
echo 按任意键查看服务状态...
pause >nul

echo.
echo 检查服务状态...
curl -s http://localhost:8090/actuator/health >nul 2>&1
if errorlevel 1 (
    echo [警告] Gateway 可能还在启动中，请稍等片刻
) else (
    echo [OK] Gateway 运行正常
)

echo.
pause