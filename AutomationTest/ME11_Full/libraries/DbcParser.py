import logging
import cantools
class DbcParser:
    
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        print("[INFO] Dbcparset loaded from:",__file__)
        self.logger = logging.getLogger(self.__class__.__name__)
        self.database = None
        self.database1 = None
        self.database2 = None
        self.database3 = None
        self.channel_id = None
        
    # 加载DBC文件
    def load_dbc(self, dbc_file, dbc_file2, dbc_file3 = None):
        """
        加载DBC文件
        
        :param dbc_file: 待加载的DBC文件的完整路径
        """
        self.database1 = cantools.db.load_file(dbc_file, encoding='gbk')
        self.database2 = cantools.db.load_file(dbc_file2, encoding='gbk')
        self.database3 = cantools.db.load_file(dbc_file3, encoding='gbk')

    def verify_signal_value_from_received_message(self, can_id: str, can_datas: list, signal_name: str,
                                                  expected_signal_value: int, expected_value_counts: int = 0):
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
            decoded_message = self.database.decode_message(frame_id, data, decode_choices=False)  # type: ignore
            # print(decoded_message)

            # 获取指定信号的值
            if signal_name in decoded_message:
                singal_values.append(int(decoded_message[signal_name]))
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
                print(
                    f'Not found {signal_name} = {expected_signal_value} {expected_value_counts} times in target messages:\n{can_datas}')
                return False

    def verify_signal_value_from_received_message_NEW(
            self,
            can_id: str,
            can_datas: list,
            signal_name: str,
            expected_signal_value: int,
            expected_value_counts: int = 0
        ):
        """
        从 CAN 报文中获取指定信号名称的值并进行验证。
        说明：
        - 保持原有参数和功能不变（expected_value_counts=0/统计次数）。
        - 改为从最后一条（最新）开始遍历匹配。
        - 增加报文数据格式转换，确保 decode_message 输入为 bytes。
        """
        print(
            f"[DEBUG] 开始验证: CAN_ID={can_id}, 信号={signal_name}, "
            f"期望值={expected_signal_value}, 期望次数={expected_value_counts}"
        )

        if not can_datas:
            print("[ERROR] CAN数据列表为空")
            return False

        # ====== CAN ID 解析：兼容 "330" / "0x330" ======
        can_id_str = str(can_id).strip().lower()
        if can_id_str.startswith("0x"):
            can_id_str = can_id_str[2:]
        try:
            frame_id = int(can_id_str, 16)
        except Exception as e:
            print(f"[ERROR] CAN_ID 解析失败: can_id={can_id}, err={e}")
            return False

        # ====== 报文数据格式转换工具 ======
        def _normalize_can_data(d):
            """
            将各种可能的 CAN 数据格式统一成 bytes（供 cantools decode_message 使用）
            支持：
            - bytes / bytearray
            - list[int] / tuple[int]
            - "01 02 0A FF ..."（带空格）
            - "01020AFF"（纯 hex 字符串）
            - "0x01 0x02 ..." 或 "0x0102..."（含0x）
            """
            if d is None:
                return None

            # 已是 bytes/bytearray
            if isinstance(d, (bytes, bytearray)):
                return bytes(d)

            # list/tuple of int
            if isinstance(d, (list, tuple)):
                try:
                    return bytes(int(x) & 0xFF for x in d)
                except Exception:
                    return None

            # 字符串形式
            if isinstance(d, str):
                s = d.strip().lower()

                # 去掉常见分隔符
                s = s.replace(",", " ").replace(";", " ").replace("\t", " ")
                s = s.replace("0x", "")  # 统一去掉 0x
                s = s.replace(" ", "")

                # 现在 s 应该是纯 hex，例如 "01020aff"
                if len(s) == 0 or len(s) % 2 != 0:
                    return None
                try:
                    return bytes.fromhex(s)
                except Exception:
                    return None

            # 其他类型尝试 bytes()
            try:
                return bytes(d)
            except Exception:
                return None

        singal_values = []

        # ====== 核心改变：从最后一条开始处理（最新优先） ======
        reversed_datas = list(reversed(can_datas))

        for i, raw_data in enumerate(reversed_datas):
            data = _normalize_can_data(raw_data)
            if not data:
                print(f"[WARNING] 第{i}条数据格式无法转换，跳过。raw={raw_data}")
                continue

            # 仅打印前8字节，避免太长
            print(f"[DEBUG] 处理(从后往前)第{i}条数据: {data[:8].hex()} (len={len(data)})")

            try:
                # 解码 CAN 报文
                decoded_message = self.database.decode_message(frame_id, data, decode_choices=False)
                print(f"[DEBUG]  解码结果: {decoded_message}")

                # 获取指定信号的值
                if signal_name in decoded_message:
                    signal_value = decoded_message[signal_name]
                    print(f"[DEBUG]  提取到{signal_name}: {signal_value} (类型: {type(signal_value)})")

                    # 确保是整数
                    if not isinstance(signal_value, int):
                        signal_value = int(signal_value)

                    singal_values.append(signal_value)

                    # ====== 保持原功能：expected_value_counts==0 时，出现一次即可 True ======
                    # 这里做一个“早返回优化”：因为我们是从最新往旧找，
                    # expected_value_counts==0 时，匹配到的会优先是最新附近的。
                    if not expected_value_counts and signal_value == expected_signal_value:
                        print(f"✅ 找到匹配(最新优先): {signal_name} = {signal_value}")
                        return True
                else:
                    print(f"[WARNING] 信号名称 '{signal_name}' 不存在于报文中")
                    print(f"[DEBUG]   可用信号: {list(decoded_message.keys())}")

            except Exception as e:
                print(f"[ERROR] 解码失败: {e}")
                import traceback
                traceback.print_exc()

        print(f"[DEBUG] 提取到的信号值列表(最新->最旧): {singal_values}")
        print(f"[DEBUG] 期望的信号值: {expected_signal_value} (类型: {type(expected_signal_value)})")

        for i, val in enumerate(singal_values):
            try:
                print(f"  值[{i}]: {val} (类型: {type(val)}, int(val)={int(val)})")
            except Exception:
                print(f"  值[{i}]: {val} (类型: {type(val)})")

        # ====== 保持原功能：统计/比较 ======
        if not expected_value_counts:
            print(f"❌ 未找到 {signal_name} = {expected_signal_value} in target messages")
            return False
        else:
            count = 0
            for val in singal_values:
                if val == expected_signal_value:
                    count += 1

            if count == expected_value_counts:
                print(f"✅ 找到 {signal_name} = {expected_signal_value} {expected_value_counts} 次")
                return True
            else:
                print(f"❌ 只找到 {signal_name} = {expected_signal_value} {count} 次，期望 {expected_value_counts} 次")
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
                print(f'信号名称 {signal_name} 不存在于报文中')
                return  None

    def generate_can_message_by_signal_name(self,  *args, **kwargs):
        """
        通过信号名和信号值来生成待发送的报文。

        有2种情况：
        一、只提供1组信号名和信号值；
        二、提供2组或以上信号名和信号值，这种情况下，信号名必须是同一报文ID下面的，否则会报错
        
        :param args: 信号名称和值的键值对，例如：'signal1', value1, 'signal2', value2, ...
        信号要发送的物理值，必需是十进制数
        
        :param kwargs: SysPwrMode=True ,当messageID = 416 且SysPwrMode不在信号列表内时,是否设置系统电源模式为ON, default:True
        
        :return: 封装后的消息id, 数据，周期值,channel_id
        """
        msg_data = {}
        message = None
        channel_id = 0
        signal_name = args[0] # 第一个信号名，用于查找报文
        self.database = None
        # 遍历所有报文，查找包含该信号的报文
        for database in [self.database1, self.database2, self.database3]:
            for msg in database.messages:# type: ignore
                if signal_name in msg.signal_tree and 'CCM' in msg.receivers:
                    self.database = database  
                    message  = msg
                    self.logger.info(f'{signal_name} found in database{channel_id+1}, message id is {hex(message.frame_id)}')
                    break
            if message:
                break
            else:
                channel_id += 1
        if not self.database or not message:  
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
        powermode = True
        if message.frame_id == 816: # 0x330，EV48电源模式
            if not "BCM_PowerSts" in args[::2]  and powermode: 
                msg_data["BCM_PowerSts"] = 2

        # 编码报文
        encoded_data = message.encode(msg_data)

        return message.frame_id, encoded_data, message.cycle_time, channel_id

   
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
    DbcFilePath = "AutomationTest\ME11_Full\dbc\E99项目整车网络通信协议-V6.7-EVCAN_CCM.dbc"
    DbcFilePath2 = "AutomationTest\ME11_Full\dbc\E99项目整车网络通信协议-V6.7-BodyCAN_CCM.dbc"
    DbcFilePath3 = "AutomationTest\ME11_Full\dbc\E99项目整车网络通信协议-V6.7-ChassisCAN_CCM.dbc"
    dbparser = DbcParser()
    dbparser.load_dbc(DbcFilePath, DbcFilePath2, DbcFilePath3)
    print(dbparser.generate_can_message_by_signal_name('BCM_PowerSts',2))
    


