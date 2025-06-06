import os
import re
import cantools
import numpy as np
import pandas as pd 

class DbcParser:
    
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        self.database = None

    # 加载DBC文件
    def load_dbc(self, dbc_file):
        """
        加载DBC文件
        
        :param dbc_file: 待加载的DBC文件的完整路径
        """
        self.database = cantools.db.load_file(dbc_file, encoding='gbk')

    def verify_signal_value_from_received_message(self, can_id:str, can_datas:list, signal_name:str, expected_signal_value:int,expected_value_counts:int=0):
        """
        从 CAN 报文中获取指定信号名称的值并进行验证。
        
        :param can_id: 要过滤出来的消息id, 16进制字符串形式，0x不用写，比如：1A0
        
        :param can_datas: 接收到的 CAN 报文（bytes 或 bytearray）组成的列表
        
        :param signal_name: 期望获取的信号名称（str）

        :param expected_signal_value: 期望信号值

        :param expected_value_counts: 期望信号值出现的次数
        
        :return: 找打对应的信号名称的期望值返回True，否则返回False
        """
        frame_id = eval('0x' + can_id)

        singal_values = []
        
        for data in can_datas:
            # 解码 CAN 报文
            decoded_message = self.database.decode_message(frame_id, data, decode_choices=False) # type: ignore
            # print(decoded_message)

            # 获取指定信号的值
            if signal_name in decoded_message:
                singal_values.append(int(decoded_message[signal_name]))# type: ignore
            else:
                raise ValueError(f"信号名称 '{signal_name}' 不存在于报文中")

        print(f'got {signal_name}:{singal_values} in target messages,expected value :{expected_signal_value}')
        if not expected_value_counts:
            if int(expected_signal_value) in singal_values:
                print(f'found {signal_name} = {expected_signal_value} in target messages')
                return True
            else:
                print(f'Not found {signal_name} = {expected_signal_value} in target messages:\n{can_datas}')
                return False
        else:
            if singal_values.count(expected_signal_value) == expected_value_counts:
                print(f'found {signal_name} = {expected_signal_value} {expected_value_counts} times in target messages')
                return True
            else:
                print(f'Not found {signal_name} = {expected_signal_value} {expected_value_counts} times in target messages:\n{can_datas}')
                return False
    

    def get_signal_value_from_message(self, can_id:str,can_datas:list, signal_name:str):
        """
        从 CAN 报文中获取指定信号名称的值。
        
        :param can_id: 消息id, 16进制字符串形式，0x不用写，比如：1A0
        
        :param can_datas: 接收到的 CAN 报文（bytes 或 bytearray）组成的列表
        
        :param signal_name: 期望获取的信号名称（str）
        
        :return: 找打对应的信号名称的值
        """
        frame_id = eval('0x' + can_id)
        
        for data in can_datas:
            # 解码 CAN 报文
            decoded_message = self.database.decode_message(frame_id, data, decode_choices=False) # type: ignore
            # print(decoded_message)

            # 获取指定信号的值
            if signal_name in decoded_message:
                return decoded_message[signal_name]# type: ignore
            else:
                print(f"信号名称 '{signal_name}' 不存在于报文中")
                return  None

    def generate_can_message_by_signal_name(self, *args):
        """
        通过信号名和信号值来生成待发送的报文。

        有2种情况：
        一、只提供1组信号名和信号值；
        二、提供2组或以上信号名和信号值，这种情况下，信号名必须是同一报文ID下面的，否则会报错
        
        :param args: 信号名称和值的键值对，例如：'signal1', value1, 'signal2', value2, ...
        信号要发送的物理值，必需是十进制数
        
        :return: 封装后的消息id, 数据，周期值
        """
        msg_data = {}
        message = None
        
        # 遍历所有报文，查找包含该信号的报文
        for msg in self.database.messages:# type: ignore
            if args[0] in msg.signal_tree:
                message = msg
                break
        
        if not message:
            # print(f"信号名{signal_name}未找到")
            raise Exception("信号名未找到")

##        # 打印报文信息  
##        print(f"Message Name: {message.name}")  
##        print("Message ID: {}".format(hex(message.frame_id)))
##        print(f"Message Period: {message.cycle_time}")
##        print(f"Message DLC: {message.length}")
        
        # 设置信号值
        for signal in message.signals:
            if signal.name in args[::2]:
                raw_value = args[args.index(signal.name) + 1]
                if "." in str(raw_value):
                    value = float(raw_value)
                else:
                    value = int(raw_value)
            else:
                value = 0
             
            msg_data[signal.name] = value

        if message.frame_id == 416: # 0x1A0，ME11电源模式
            if not "BCM_SysPwrMode" in args[::2]: 
                msg_data["BCM_SysPwrMode"] = 2
            msg_data["BCM_SysPwrModeV"] = 1
        if message.frame_id == 491: # 0x1EB
            if not "HU_vSetDis" in args[::2]:
                msg_data["HU_vSetDis"] = 30 # 该信号的最小值为30
        
        if message.frame_id == 285: # 0x11D
            if not "BMS_PwrTrainConnectSta" in args[::2]:
                msg_data["BMS_PwrTrainConnectSta"] = 1 # set   动力电池断开告警关闭      

        # 编码报文
        encoded_data = message.encode(msg_data)
##        print(f"Message Data: {encoded_data}")

        return message.frame_id, encoded_data, message.cycle_time
  
    def generate_can_message_by_signal_name_power_off(self, *args):
        """
        通过信号名和信号值来生成待发送的报文。

        有2种情况：
        一、只提供1组信号名和信号值；
        二、提供2组或以上信号名和信号值，这种情况下，信号名必须是同一报文ID下面的，否则会报错
        
        :param args: 信号名称和值的键值对，例如：'signal1', value1, 'signal2', value2, ...
        信号要发送的物理值，必需是十进制数
        
        :return: 封装后的消息id, 数据，周期值
        """
        msg_data = {}
        message = None
        
        # 遍历所有报文，查找包含该信号的报文
        for msg in self.database.messages:# type: ignore
            if args[0] in msg.signal_tree:
                message = msg
                break
        
        if not message:
            # print(f"信号名{signal_name}未找到")
            raise Exception("信号名未找到")

##        # 打印报文信息  
##        print(f"Message Name: {message.name}")  
##        print("Message ID: {}".format(hex(message.frame_id)))
##        print(f"Message Period: {message.cycle_time}")
##        print(f"Message DLC: {message.length}")
        
        # 设置信号值
        for signal in message.signals:
            if signal.name in args[::2]:
                raw_value = args[args.index(signal.name) + 1]
                if "." in str(raw_value):
                    value = float(raw_value)
                else:
                    value = int(raw_value)
            else:
                value = 0
             
            msg_data[signal.name] = value

        if message.frame_id == 416: # 0x1A0，ME11电源模式
            if not "BCM_SysPwrMode" in args[::2]: 
                msg_data["BCM_SysPwrMode"] = 0
            msg_data["BCM_SysPwrModeV"] = 1
        if message.frame_id == 491: # 0x1EB
            if not "HU_vSetDis" in args[::2]:
                msg_data["HU_vSetDis"] = 30 # 该信号的最小值为30
        
        if message.frame_id == 285: # 0x11D
            if not "BMS_PwrTrainConnectSta" in args[::2]:
                msg_data["BMS_PwrTrainConnectSta"] = 1 # set   动力电池断开告警关闭      

        # 编码报文
        encoded_data = message.encode(msg_data)
##        print(f"Message Data: {encoded_data}")

        return message.frame_id, encoded_data, message.cycle_time
   
    def get_can_message_id_by_signal_name(self, signal_name:str)->str:
        """
        通过信号名找寻所在的message id。
        :return: message_id: 0xFF, str
        """
        msg_data = {}
        message = None
        
        # 遍历所有报文，查找包含该信号的报文
        for msg in self.database.messages:# type: ignore
            if signal_name in msg.signal_tree:
                message = msg
                break
        
        if not message:
            # print(f"信号名{signal_name}未找到")
            raise Exception("信号名未找到")

##        # 打印报文信息  
##        print(f"Message Name: {message.name}")  
##        print("Message ID: {}".format(hex(message.frame_id)))
##        print(f"Message Period: {message.cycle_time}")
##        print(f"Message DLC: {message.length}")
        
        # 设置信号值
        print (type(message.frame_id))
        return message

if __name__ == "__main__":
    DbcFilePath = "dbc\ME11_CMX_BACCANFD_PPVCar_V01.12_20250324.dbc"
    dbparser = DbcParser()
    dbparser.load_dbc(DbcFilePath)
    print(dbparser.get_can_message_id_by_signal_name("FCM_AccModeHMI"))
    


