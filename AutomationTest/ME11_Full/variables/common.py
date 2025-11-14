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

for _ in [CaseLogsPath,SerialLogsPath,ScreenshotPath,TarImagePath]:
    if not os.path.exists(_):
        os.makedirs(_)

# dbc文件
DbcFilePath = os.path.join(root_dir, 'dbc/E99项目整车网络通信协议-V6.7-EVCAN_CCM.dbc')
DbcFilePath2 = os.path.join(root_dir, 'dbc/E99项目整车网络通信协议-V6.7-BodyCAN_CCM.dbc')
DbcFilePath3 = os.path.join(root_dir, 'dbc/E99项目整车网络通信协议-V6.7-ChassisCAN_CCM.dbc')

#WAN-ipaddress
IpAddressPort = '172.20.210.158:5555'


# serial port
SOCSerialPort = 9 
SOCSerialBoundrate = 1500000 
MCUSerialPort = 8 
MCUSerialBoundrate = 115200 
RelaySerialPort = 3 
RelaySerialBoundrate = 115200 
