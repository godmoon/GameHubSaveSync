@echo off
setlocal enabledelayedexpansion

REM =========================================================
REM 存档自动同步脚本（替换 bisync 为安全双向 sync）
REM 适配 OpenList / WebDAV 不支持写 modtime 的情况
REM 同步逻辑：先上传本地→云端，再下载云端→本地
REM =========================================================
REM
REM 功能：
REM
REM 1. 启动游戏前：
REM    自动同步 本地存档 <-> WebDAV 云端存档
REM
REM 2. 启动游戏：
REM    自动运行配置中的 BIN 程序
REM
REM 3. 后台持续同步：
REM    每隔 5 分钟自动同步一次
REM
REM =========================================================
REM 使用方法：
REM =========================================================
REM
REM 假设：
REM
REM   sync.bat
REM   rclone.exe
REM   rclone.conf
REM   ddd.conf
REM
REM 都在同一个目录。
REM
REM 启动：
REM
REM   sync.bat ddd
REM
REM 脚本会自动读取：
REM
REM   ddd.conf
REM
REM =========================================================
REM ddd.conf 配置格式：
REM =========================================================
REM
REM set BIN=C:\ToCS3\bin\x64\ed8_3_PC_JP.exe
REM set LOCAL=C:\Users\xxx\Saved Games\Game
REM set REMOTE=dav:Backup/Game
REM
REM 参数说明：
REM
REM BIN
REM     游戏 EXE 路径
REM
REM LOCAL
REM     本地存档目录
REM
REM REMOTE
REM     rclone 远程路径
REM
REM 注意：
REM
REM 1. dav 是 rclone.conf 中的 remote 名称
REM
REM 2. 路径里有空格时：
REM    不需要写 %20
REM
REM 3. REMOTE 不要加 url
REM
REM 错误示例：
REM    http://xxx/dav/aaa
REM
REM 正确示例：
REM    dav:aaa
REM
REM =========================================================
REM 首次运行说明：
REM =========================================================
REM
REM 第一次运行会自动加：
REM
REM   --resync
REM
REM 用于建立 bisync 数据库。
REM
REM 后续运行会自动去掉，不需要手动处理。
REM
REM =========================================================


REM 进入脚本所在目录
cd /d "%~dp0"


REM =========================================================
REM 功能：
REM 1. 自动读取同名 conf（如 ddd.bat → ddd.conf）
REM 2. 启动前同步一次
REM 3. 游戏运行期间每 5 分钟同步一次
REM 4. 游戏退出后再同步一次
REM =========================================================

REM =========================================================
REM 获取脚本自身名称（去掉扩展名）
REM =========================================================

set "NAME=%~n0"
set "CONF=%NAME%.conf"

echo 当前配置文件: %CONF%

if not exist "%CONF%" (
    echo 配置文件不存在: %CONF%
    pause
    exit /b
)

REM =========================================================
REM 读取配置文件，安全读取 conf（避免 call / BOM / 解析问题）
REM =========================================================

for /f "usebackq tokens=1,* delims==" %%A in ("%CONF%") do (
    if /i "%%A"=="set BIN" set "BIN=%%B"
    if /i "%%A"=="set LOCAL" set "LOCAL=%%B"
    if /i "%%A"=="set REMOTE" set "REMOTE=%%B"
)

echo BIN=[%BIN%]
echo LOCAL=[%LOCAL%]
echo REMOTE=[%REMOTE%]


REM =========================================================
REM 检查配置
REM =========================================================

if "%BIN%"=="" (
    echo BIN 未设置
    pause
    exit /b
)

if "%LOCAL%"=="" (
    echo LOCAL 未设置
    pause
    exit /b
)

if "%REMOTE%"=="" (
    echo REMOTE 未设置
    pause
    exit /b
)

REM =========================================================
REM 同步命令模板（适配 OpenList/WebDAV 只读 ModTime）
REM =========================================================
set "RCLONE_COMMON=--config=rclone.conf --use-server-modtime --update --modify-window 2s -v"

REM =========================================================
REM 【第一次同步：启动游戏前】
REM 本地→网盘  +  网盘→本地
REM =========================================================
echo.
echo =========================================================
echo 【启动游戏前 - 完整双向同步】
echo 1. 本地最新 → 云端覆盖
echo 2. 云端最新 → 本地覆盖
echo =========================================================
echo.

echo 同步：本地 → 云端
rclone sync "%LOCAL%" "%REMOTE%" %RCLONE_COMMON%

echo.
echo 同步：云端 → 本地
rclone sync "%REMOTE%" "%LOCAL%" %RCLONE_COMMON%

echo.
echo =========================================================
echo 启动游戏：%BIN%
echo =========================================================
echo.
start "" "%BIN%"

REM =========================================================
REM 【循环后台同步：每5分钟一次】
REM =========================================================
:loop
timeout /t 300 /nobreak >nul

echo.
echo =========================================================
echo 【后台自动同步 %date% %time%】
echo =========================================================
echo.

echo 同步：本地 → 云端
rclone sync "%LOCAL%" "%REMOTE%" %RCLONE_COMMON%

echo.
echo 同步：云端 → 本地
rclone sync "%REMOTE%" "%LOCAL%" %RCLONE_COMMON%

goto loop
