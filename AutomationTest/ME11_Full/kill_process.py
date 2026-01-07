# kill_process.py - 无emoji版本
import os
import subprocess
import time
import sys


def kill_all_python_processes():
    """杀死所有Python相关进程，包括python32、pythonw等"""
    print("=" * 70)
    print("开始强力清理所有Python相关进程...")
    print("=" * 70)

    # 所有可能的Python进程名称
    python_processes = [
        'python.exe', 'pythonw.exe',
        'python3.exe', 'python3.9.exe', 'python3.10.exe', 'python3.11.exe', 'python3.12.exe',
        'python(32位)', 'pythonw(32位).exe',
        'python-embedded.exe','python(32位)(3)','python(32位)(4)'
        'py.exe', 'pyw.exe','python(32位)(5)','python(32位)(2)'
    ]

    # 其他需要清理的测试相关进程
    test_processes = [
        'adb.exe',
        'uiautomator2.exe',
        'atx-agent.exe',
        'scrcpy.exe',
        'chromedriver.exe',
        'geckodriver.exe',
        'IEDriverServer.exe',
        'robot.exe',
        'java.exe',
        'conhost.exe',
    ]

    # 第一步：使用taskkill终止所有已知进程
    print("第一步：终止已知进程...")
    all_processes = python_processes + test_processes

    for proc in all_processes:
        try:
            cmd = f'taskkill /F /IM {proc} 2>nul'
            result = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=2)

            if result.returncode == 0:
                print(f"  [OK] 已终止: {proc}")
            elif "没有运行" not in result.stdout and "No tasks" not in result.stderr:
                if result.stderr:
                    print(f"  [WARN] {proc}: {result.stderr.strip()}")
        except subprocess.TimeoutExpired:
            print(f"  [TIMEOUT] {proc}: 命令超时")
        except Exception as e:
            print(f"  [ERROR] {proc}: 未知错误 - {str(e)}")

    time.sleep(1)

    # 第二步：使用WMIC深度清理所有Python进程
    print("\n第二步：深度清理所有Python进程（使用WMIC）...")
    try:
        wmic_cmd = 'wmic process where "name like \'%python%\'" get ProcessId,Name /format:csv'
        result = subprocess.run(wmic_cmd, shell=True, capture_output=True, text=True, encoding='utf-8', timeout=5)

        if result.returncode == 0 and result.stdout:
            lines = result.stdout.strip().split('\n')
            for line in lines[1:]:
                if line.strip() and ',' in line:
                    parts = line.strip().split(',')
                    if len(parts) >= 3:
                        pid = parts[-2].strip()
                        name = parts[-1].strip()
                        try:
                            kill_cmd = f'taskkill /F /PID {pid}'
                            subprocess.run(kill_cmd, shell=True, capture_output=True, timeout=2)
                            print(f"  [WMIC] 终止: {name} (PID: {pid})")
                        except:
                            pass
        print("  [OK] WMIC清理完成")
    except Exception as e:
        print(f"  [WARN] WMIC执行失败: {e}")

    # 第三步：清理所有包含"python"的进程
    print("\n第三步：强力模式 - 清理所有名称包含python的进程...")
    try:
        tasklist_cmd = 'tasklist /FI "IMAGENAME eq python*" /FO CSV /NH'
        result = subprocess.run(tasklist_cmd, shell=True, capture_output=True, text=True, encoding='gbk', timeout=5)

        if result.returncode == 0 and result.stdout:
            lines = result.stdout.strip().split('\n')
            for line in lines:
                if line.strip() and ',' in line:
                    parts = line.strip().split(',')
                    if len(parts) >= 2:
                        name = parts[0].replace('"', '')
                        pid = parts[1].replace('"', '')

                        if pid == str(os.getpid()):
                            continue

                        try:
                            kill_cmd = f'taskkill /F /PID {pid}'
                            subprocess.run(kill_cmd, shell=True, capture_output=True, timeout=2)
                            print(f"  [FORCE] 终止: {name} (PID: {pid})")
                        except:
                            pass
    except Exception as e:
        print(f"  [WARN] 强力模式失败: {e}")

    # 第四步：清理ADB相关进程
    print("\n第四步：清理ADB相关进程...")
    adb_cleanup_cmds = [
        'taskkill /F /IM adb.exe 2>nul',
        'taskkill /F /IM uiautomator2.exe 2>nul',
        'taskkill /F /IM atx-agent.exe 2>nul',
        'adb kill-server 2>nul',
    ]

    for cmd in adb_cleanup_cmds:
        try:
            subprocess.run(cmd, shell=True, timeout=3)
            print(f"  [ADB] 执行: {cmd.split()[2]}")
        except:
            pass

    time.sleep(1)

    # 第五步：检查是否还有残留
    print("\n第五步：检查清理结果...")
    try:
        check_cmd = 'tasklist | findstr /i python'
        result = subprocess.run(check_cmd, shell=True, capture_output=True, text=True, encoding='gbk', timeout=3)

        if result.stdout:
            print("  [WARN] 发现以下Python进程残留:")
            for line in result.stdout.strip().split('\n'):
                if line.strip():
                    print(f"    {line.strip()}")
            print("  [TIP] 建议：可能需要重启计算机以彻底清理")
        else:
            print("  [OK] 所有Python进程已清理干净！")
    except:
        print("  [WARN] 检查过程出错")

    print("=" * 70)
    print("清理完成！")
    print("=" * 70)


def main():
    """主函数"""
    try:
        kill_all_python_processes()

        # 如果从命令行运行且有参数，保持窗口打开
        if len(sys.argv) > 1 and sys.argv[1] in ['pause', 'wait']:
            input("\n按Enter键退出...")
    except KeyboardInterrupt:
        print("\n\n[STOP] 用户中断操作")
    except Exception as e:
        print(f"\n[ERROR] 发生错误: {e}")
        input("\n按Enter键退出...")


if __name__ == "__main__":
    main()