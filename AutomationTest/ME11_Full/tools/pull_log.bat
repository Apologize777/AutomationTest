@echo off
setlocal enabledelayedexpansion
chcp 65001 > nul

:: 调用PowerShell获取格式化时间
for /f "delims=" %%a in ('powershell -command "Get-Date -Format 'yyyy-MM-dd_HHmmss'"') do (
	set datetime=%%a
)

echo 开始拉取日志，开始时间: !datetime!

:: 提示用户输入文件夹名称
set /p folder_name="enter target folder name:"

:: 构建完整路径
set "TARGET_DIR=!folder_name!\pull_log_!datetime!"

mkdir "%TARGET_DIR%"
echo [INFO] 创建结果目录: %TARGET_DIR%

adb root
adb remount
adb pull data/system/dropbox/ %TARGET_DIR%\dropbox\
adb pull data/anr/ %TARGET_DIR%\anr\
adb pull data/tombstones %TARGET_DIR%\tombstones\
adb pull data/misc/logd %TARGET_DIR%\logd\

7z a -t7z "pull_log_!datetime!.7z" "!TARGET_DIR!" > nul

echo.
echo [INFO] 日志已保存到: !TARGET_DIR!
echo [INFO] 压缩包已创建: pull_log_!datetime!.7z

pause