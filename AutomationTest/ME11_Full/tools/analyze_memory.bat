@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion


echo.
echo [INFO] 正在检查设备连接...
adb wait-for-device
echo [SUCCESS] 设备已连接.

echo.
echo [STEP 1] 正在分析系统总内存情况, 并输出到 system_mem.txt...
adb shell dumpsys meminfo > system_mem.txt
echo [SUCCESS] 系统内存分析完成.

echo.
echo [STEP 2] 正在查找 pkg_list.txt 文件...
if not exist "pkg_list.txt" (
    echo [ERROR] 在当前目录下未找到 pkg_list.txt 文件.
    echo [ERROR] 请创建该文件, 每行写入一个需要分析的包名.
    pause
    exit /b
)
echo [SUCCESS] 找到 pkg_list.txt 文件.


echo.
echo [INFO] 开始逐个分析和处理应用...
echo =================================================

for /f "tokens=*" %%P in (pkg_list.txt) do (
    set "pkg_name=%%P"
    
    echo.
    echo [INFO] 正在处理包名: !pkg_name!

    echo   [--> STEP 3] 正在分析 !pkg_name! 的内存, 输出到 !pkg_name!.txt
    adb shell dumpsys meminfo !pkg_name! > !pkg_name!.txt
    echo   [SUCCESS] !pkg_name! 内存分析完成.


    set "remote_heap_path=/data/local/tmp/!pkg_name!.hprof"
    set "local_heap_file=!pkg_name!.hprof"

    echo   [--> STEP 4] 正在为 !pkg_name! 生成 heap dump 文件...
    adb shell am dumpheap !pkg_name! !remote_heap_path!
    
    echo   [--> STEP 4] 正在将 heap 文件从设备拉取到电脑: !local_heap_file!
    adb pull !remote_heap_path! !local_heap_file!
    
    echo   [--> STEP 4] 正在清理设备上的临时 heap 文件...
    adb shell rm !remote_heap_path!
    
    echo   [SUCCESS] !pkg_name! 的 heap 文件已成功导出.
    echo -------------------------------------------------
)

echo.
echo =================================================
echo [COMPLETE] 所有任务已完成.
echo.
pause