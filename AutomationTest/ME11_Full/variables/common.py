import os
'''文件保存路径'''
root_dir = os.path.dirname(os.path.dirname(__file__))

# 车机截图
ScreenshotPath = os.path.join(root_dir, 'screenshots/') 

# 目标图片
TarImagePath = os.path.join(root_dir, 'targetimages/') 

# 车机日志
CaseLogsPath = os.path.join(root_dir, 'logs/logcat/') 
#串口日志
SerialLogsPath = os.path.join(root_dir, 'logs/serial/') 

# dbc文件
DbcFilePath = os.path.join(root_dir, 'dbc/ME11_CMX_BACCANFD_PPVCar_V01.12_20250324.dbc') 

# serial port
SOCSerialPort = 8 
SOCSerialBoundrate = 1500000 
MCUSerialPort = 6 
MCUSerialBoundrate = 115200 
RelaySerialPort = 7 
