@echo off
setlocal enabledelayedexpansion

:: 检查adb是否可用
where adb >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误：adb未找到，请确保已添加到PATH环境变量
    pause
    exit /b 1
)

:: 获取Android设备时间（完整格式示例：Fri Aug 15 18:26:58 CST 2025）
for /f "tokens=4 delims= " %%a in ('adb shell date 2^>^&1') do (
    set device_time=%%a
)

:: 提取设备时间的小时、分钟、秒
for /f "tokens=1-3 delims=:" %%a in ("%device_time%") do (
    set device_h=%%a
    set device_m=%%b
    set device_s=%%c
)

:: 获取本地PC时间（处理小时个位数前的空格）
for /f "tokens=1-3 delims=:." %%a in ("%time%") do (
    set pc_h=%%a
    set pc_m=%%b
    set pc_s=%%c
)

:: 清理时间格式（去除小时前的空格）
set pc_h=%pc_h: =%

:: 转换为总秒数
set /a device_total = !device_h! * 3600 + !device_m! * 60 + !device_s!
set /a pc_total = !pc_h! * 3600 + !pc_m! * 60 + !pc_s!
set /a diff_sec = !device_total! - !pc_total!

:: 计算时分秒差值
set /a diff_h = !diff_sec! / 3600
set /a diff_m = (!diff_sec! %% 3600) / 60
set /a diff_s = !diff_sec! %% 60

:: 处理负数情况
set sign=
if !diff_sec! lss 0 (
    set /a diff_h = -!diff_h!
    set /a diff_m = -!diff_m!
    set /a diff_s = -!diff_s!
    set sign=-
)

:: 显示结果
echo.
echo Android设备时间: !device_h!:!device_m!:!device_s!
echo 本地PC时间:    !pc_h!:!pc_m!:!pc_s!
echo.
echo 时间差值: %sign%!diff_h!小时 !diff_m!分钟 !diff_s!秒
echo 总秒数差: %sign%!diff_sec!秒
echo.

pause