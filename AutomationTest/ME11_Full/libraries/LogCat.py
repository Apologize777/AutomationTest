import subprocess
import time
import psutil


class LogCat:
    
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        self.process = None

    def start_logcat(self, file_path, test_name, method = "w"):
        """
        启动logcat日志抓取

        :param file_path: 日志保持的路径

        :param test_name: 测试用例名称
        """
        output_file = f"{file_path}{test_name}_logcat.log"
        print(output_file)
        try:
            # 打开文件用于写入日志
            with open(output_file, method) as log_file:
                # 启动logcat进程
                self.process = subprocess.Popen(
                    ["adb", "logcat"],
                    stdout=log_file,
                    stderr=subprocess.PIPE,
                    shell=True,
                    universal_newlines=True
                )
            print(f"Logcat capture started. Logs are being written to {output_file}")
        except Exception as e:
            print(f"Failed to start logcat capture: {e}")

    def stop_logcat(self):
        """停止logcat日志抓取"""
        time.sleep(1) # 等待1s后再停止抓取进程
        if self.process:
            try:
                parent_proc = psutil.Process(self.process.pid)
                for child_proc in parent_proc.children(recursive=True):
                    child_proc.kill()
                parent_proc.kill()
                print("Logcat capture stopped successfully.")
            except Exception as e:
                print(f"Failed to stop logcat capture: {e}")
        else:
            print("No logcat capture process is running.")

if __name__ == "__main__":
    pass
##    CaseLogsPath = "D:\\SmokeTest\\EV48Smoke\\logs\\"
##    TestName = "test"
##    
##    logcat_capture = LogCat()
##
##    # 启动日志抓取
##    logcat_capture.start_logcat(CaseLogsPath, TestName)
##
##    # 模拟日志抓取一段时间
##    time.sleep(10)
##
##    # 停止日志抓取
##    logcat_capture.stop_logcat()
