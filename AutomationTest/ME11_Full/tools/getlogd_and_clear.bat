@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo trying to get logd ...

adb wait-for-device
echo [SUCCESS] adb device connected

adb root
adb remount

:: 调用PowerShell获取格式化时间
for /f "delims=" %%a in ('powershell -command "Get-Date -Format 'yyyy-MM-dd_HHmmss'"') do (
	set datetime=%%a
)
adb pull /data/misc/logd ./logd_!datetime!

echo compressing logd
7z a -t7z "logd_!datetime!.7z" "./logd_!datetime!" > nul

echo clomplete get logd: logd_!datetime!.7z

adb shell rm -rf /data/misc/logd/*
echo clomplete clear system logd

pause