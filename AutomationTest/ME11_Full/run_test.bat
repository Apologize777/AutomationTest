@echo off
setlocal enabledelayedexpansion

chcp 65001 > nul

set TESTCASE=D:\work_auto\UI_AutomationTest_48\AutomationTest\ME11_Full\testcase\Performance\Perf_RVC_With_SleepWakeup.robot
set MAX_RUNS=3

echo #############################################
echo #  开始执行性能测试循环运行（共%MAX_RUNS%次）  #
echo #############################################
set PYTHONUNBUFFERED=1

:: 创建结果目录
set NEW_LOG_DIR=F:\UI_AutomationTest_48\UI_AutomationTest_48\AutomationTest\ME11_Full\log
if not exist "%NEW_LOG_DIR%" (
    mkdir "%NEW_LOG_DIR%"
    echo [INFO] 创建结果目录: %NEW_LOG_DIR%
)

for /l %%x in (1, 1, %MAX_RUNS%) do (
    echo ===== 正在执行第 %%x 次测试 =====
    
    :: 调用PowerShell获取格式化时间
    for /f "delims=" %%a in ('powershell -command "Get-Date -Format 'yyyy-MM-dd_HHmmss'"') do (
        set datetime=%%a
    )

    echo 开始时间: !datetime!
    
    :: 执行测试
    echo [执行中] 正在运行测试用例...
    set "TEMP=run_%%x_!datetime!"
    robot --console verbose --outputdir "%NEW_LOG_DIR%\!TEMP!" "%TESTCASE%"

    :: 打包日志
    echo [打包中] 正在压缩第 %%x 次测试日志...
    7z a -t7z "%NEW_LOG_DIR%\!TEMP!\AutoTestReport_!TEMP!.7z" "%NEW_LOG_DIR%\!TEMP!\*.html" > nul
    
    if errorlevel 1 (
        echo [错误] 第 %%x 次日志打包失败！
    ) else (
        echo [完成] 日志已打包至: "%LOG_DIR%\!TEMP!\AutoTestReport_!TEMP!.7z"
    )
    :: 调用PowerShell获取格式化时间
    for /f "delims=" %%a in ('powershell -command "Get-Date -Format 'yyyy-MM-dd_HHmmss'"') do (
        set datetime=%%a
    )

    echo 完成时间: !datetime!
    echo.
)

echo #############################################
echo #  所有测试执行完成！                        #
echo #                                           #
echo #  各次执行结果已保存在:                     #
echo # %CD%\%NEW_LOG_DIR%\run_* 目录下               #
echo #                                           #
echo #  按任意键退出...                          #
echo #############################################
pause