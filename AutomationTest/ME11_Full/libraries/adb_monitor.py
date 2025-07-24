import os
import subprocess
import time
import uiautomator2 as u2
from datetime import datetime

class ADBMonitor:
    def __init__(self, check_interval=30, max_retries=3):
        """
        ADB 状态监控器
        
        :param check_interval: 检查间隔(秒)
        :param max_retries: 最大重试次数
        """
        self.check_interval = check_interval
        self.max_retries = max_retries
        self.device_serial = None  # 可设置为特定设备序列号
        self.u2_device = None
    
    def check_adb_status(self):
        """检查ADB服务是否正常运行"""
        try:
            # 使用基本adb命令测试
            cmd = ['adb', 'devices']
            if self.device_serial:
                cmd.extend(['-s', self.device_serial])
            
            result = subprocess.run(
                cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                timeout=10
            )
            
            # 检查输出中是否包含设备列表
            return 'List of devices attached' in result.stdout.decode('utf-8')
        except:
            return False
    
    def restart_adb_server(self):
        """重启ADB服务"""
        for attempt in range(self.max_retries):
            try:
                self._log(f"尝试重启ADB服务 (第 {attempt + 1} 次)")
                subprocess.run(['adb', 'kill-server'], check=True)
                time.sleep(1)
                subprocess.run(['adb', 'start-server'], check=True)
                time.sleep(3)  # 等待服务完全启动
                
                if self.check_adb_status():
                    self._log("ADB服务重启成功")
                    return True
            except Exception as e:
                self._log(f"ADB重启失败: {str(e)}")
        
        return False
    
    def monitor_uiautomator2_connection(self):
        """监控uiautomator2连接"""
        while True:
            try:
                # 检查ADB基础功能
                if not self.check_adb_status():
                    self._log("检测到ADB服务不可用")
                    if not self.restart_adb_server():
                        self._log("ADB恢复失败，等待下次检查")
                        time.sleep(self.check_interval)
                        continue
                
                # 检查uiautomator2连接
                if not self._check_u2_connection():
                    self._log("uiautomator2连接异常，尝试重新连接")
                    self._reconnect_u2()
                
                time.sleep(self.check_interval)
                
            except Exception as e:
                self._log(f"监控循环异常: {str(e)}")
                time.sleep(self.check_interval)
    
    def _check_u2_connection(self):
        """检查uiautomator2连接状态"""
        if not self.u2_device:
            return False
        
        try:
            # 执行一个简单的u2命令测试连接
            self.u2_device.info
            return True
        except:
            return False
    
    def _reconnect_u2(self):
        """重新连接uiautomator2"""
        try:
            if self.u2_device:
                try:
                    self.u2_device.service("uiautomator").stop()
                    time.sleep(1)
                except:
                    pass
            
            self.u2_device = u2.connect(self.device_serial)
            self._log("uiautomator2重新连接成功")
            return True
        except Exception as e:
            self._log(f"uiautomator2重连失败: {str(e)}")
            return False
    
    def _log(self, message):
        """记录日志"""
        timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        print(f"[{timestamp}] {message}")

def main():
    # 使用示例
    monitor = ADBMonitor(
        check_interval=30,  # 每30秒检查一次
        max_retries=3      # 最多重试3次
    )
    
    # 可指定设备序列号(可选)
    # monitor.device_serial = "123456abc"
    
    # 初始连接uiautomator2
    monitor.u2_device = u2.connect(monitor.device_serial)
    
    # 开始监控
    monitor._log("开始ADB和uiautomator2状态监控")
    monitor.monitor_uiautomator2_connection()

if __name__ == "__main__":
    main()