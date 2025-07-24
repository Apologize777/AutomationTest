import subprocess
import time
import threading

class AdbLib:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self, device_serial=None, check_interval=10, max_retries=3):
        self.device_id = device_serial
        self.check_interval = check_interval
        self.max_retries = max_retries

    def is_adb_running(self):
        try:
            result = subprocess.run(
                ["adb", "devices"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                timeout=5
            )
            return "List of devices attached" in result.stdout
        except:
            return False

    def ensure_adb_running(self):
        """确保ADB服务正在运行"""
         # 检查ADB是否正在运行
        while not self.is_adb_running():
            # 如果ADB未运行，尝试启动
            print("ADB server not running. Starting...")
            subprocess.run(["adb", "start-server"])
            time.sleep(30)
        
    def set_device_id(self, device_id):
        """
        设置要操作的设备ID
        """
        self.device_id = device_id
    def adb_start_server (self):

        command = f'adb start-server'
        result = subprocess.run(command, shell=False, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if result.returncode != 0:
            print (f"ADB command failed: {result.stderr}")
        return result.stdout
    def connect_adb (self, ip_port):

        command = f'adb connect {ip_port}'
        result = subprocess.run(command, shell=False, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if result.returncode != 0:
            print (f"ADB command failed: {result.stderr}")
        return result.stdout
    def set_adb_mode(self, adb_mode='usb'):
        """
        设置adb 模式 u
        param:adb_mode :sb/tcpip 5555，default : usb， default tcpip port: 5555 
        """
        command = f'adb {adb_mode} '
        result = subprocess.run(command, shell=False, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if result.returncode != 0:
            raise Exception(f"ADB command failed: {result.stderr}")
        return result.stdout

    def run_adb_command(self, command):
        """
        执行ADB命令
        """
        if self.device_id:
            command = f'adb -s {self.device_id} {command}'
        else:
            command = f'adb {command}'
        result = subprocess.run(command, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        if result.returncode != 0:
            raise Exception(f"ADB command failed: {result.stderr}")
        return result.stdout

    def adb_shell(self, command):
        """
        执行 adb shell 命令
        
        :param command: 待执行的命令
        """
        return self.run_adb_command(f'shell {command}')

    def install_app(self, apk_path):
        """
        安装APK
        
        :param apk_path: 待安装的apk的完整路径
        """
        return self.run_adb_command(f'install {apk_path}')

    def uninstall_app(self, package_name):
        """
        卸载应用
        
        :param package_name: 待卸载的包名
        """
        return self.run_adb_command(f'uninstall {package_name}')

    def pull_file(self, remote_path, local_path):
        """
        从设备拉取文件
        
        :param remote_path: 待拉取的设备中的文件完整路径
        
        :param local_path: 保存到本地的文件完整路径
        """
        return self.run_adb_command(f'pull {remote_path} {local_path}')

    def push_file(self, local_path, remote_path):
        """
        推送文件到设备
        
        :param local_path: 待推送的本地文件的完整路径
        
        :param remote_path: 保存到设备的文件完整路径
        """
        return self.run_adb_command(f'push {local_path} {remote_path}')

    def reboot_device(self):
        """
        重启设备
        """
        return self.run_adb_command('reboot')
    
    def get_device_mcu_version(self) -> str:
        """
        get target device mcu version
        """
        ret =  self.run_adb_command('shell getprop gecko.mcu.version')
        return  ret.strip()

if __name__ == "__main__":
   d = AdbLib()
   d.get_device_mcu_version()