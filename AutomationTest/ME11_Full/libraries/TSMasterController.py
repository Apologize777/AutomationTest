from TSMasterAPI import *
from ctypes import *
import time
from UiAutomatorLib import  UiAutomatorLib as   UiAutomatorLib2
import threading
from queue import Queue
class TSMasterController:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        self.dev = None
        self.appname = b'TSMaster'
        self.message = None
        try:
            self.dev = UiAutomatorLib2()
            print("UI设备初始化成功")
        except Exception as e:
            print(f"UI设备初始化失败: {e}")
            self.dev = None
        self.filtered_msg_data = []
        self.raw_msg_buffer = Queue()
        self.stop_event = threading.Event()
        self.collection_done = threading.Event()
        
        # CAN Interface
        self.msg_buffer = (TLIBCANFD * 500)()
        self.msg_count = c_int32(500)


    def can_capture_thread(self, canchn: int=0, canfd: bool=True):
        """High-speed thread to capture ALL CAN messages"""
            # Blocking receive to ensure no messages are missed
        with self.raw_msg_buffer.mutex:
            self.raw_msg_buffer.queue.clear()
        if canfd:
            # self.msg_buffer = (TLIBCANFD * 500)()
            tsfifo_clear_canfd_receive_buffers(canchn)
            time.sleep(1.2) # 先等1.2s更新一下通道中的消息
            while not self.stop_event.is_set():
                # self.msg_buffer = (TLIBCANFD * 500)()
                self.msg_count = c_int32(500)
                # Blocking receive to ensure no messages are missed
                result = tsfifo_receive_canfd_msgs(self.msg_buffer, self.msg_count, canchn, 1)
            
                if result == 0 and self.msg_count.value > 0:
                    for i in range(self.msg_count.value):
                        self.raw_msg_buffer.put(self.msg_buffer[i])
                
                if self.collection_done.is_set():
                    break
        else:
            tsfifo_clear_can_receive_buffers(canchn)
            time.sleep(1.2) # 先等1.2s更新一下通道中的消息
            while not self.stop_event.is_set():
                self.msg_count = c_int32(500)
                # Blocking receive to ensure no messages are missed
                result = tsfifo_receive_can_msgs(self.msg_buffer, self.msg_count, canchn, 1)
                if result == 0 and self.msg_count.value > 0:
                    for i in range(self.msg_count.value):
                        self.raw_msg_buffer.put(self.msg_buffer[i])
                
                if self.collection_done.is_set():
                    break
    def  click_element_with_sync_state(self,filtered_id:str, element_locator,*args):
        
        btn = self.dev._wrapper_element_locator(element_locator)
        # Start CAN capture BEFORE clicking
        can_thread = threading.Thread(
            target=self.can_capture_thread
            # daemon=True
        )
        can_thread.start()
        
        # Wait for CAN thread to initialize
        time.sleep(0.1)  
        
        # Execute the click
        btn.click()
        print("Button clicked - capturing messages...")
        
        # Allow time for all messages to arrive
        time.sleep(1)  # Adjust based on your CAN traffic
        
        # Stop collection
        self.collection_done.set()
        self.stop_event.set()
        can_thread.join()
        self.filter_received_message_by_id_new(filtered_id)
    

    def filter_received_message_by_id_new(self, frameid: str):
        """
        通过报文ID来过滤TSMaster收到的CAN消息

        :param frameid: 要过滤出来的消息id, 16进制字符串形式，0x不用写，比如：1A0  

        :param canchn: 消息要送入的CAN硬件通道所对应的应用程序通道，序号默认从0开始
        
        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        """
        msgid = eval('0x' + frameid)
        messages = []
        while not self.raw_msg_buffer.empty():
            messages.append(self.raw_msg_buffer.get())
        if not len(messages):
            print ('Not got any message')
        print(f"Captured {len(messages)} messages:")
        for msg in messages:
            if msg.FIdentifier == msgid:
                self.filtered_msg_data.append(bytearray(msg.FData))
            # print(f"0x{msg.FIdentifier:08X}: {bytes(msg.FData[:msg.FDLC]).hex()}")
        

    def capture_can_messages_and_click_element_parallel_new(self, filtered_id, element_locator, operation_type:str="click", *args):
        """
        并行执行关键字函数
        使用自定义函数filter_received_message_by_id抓取日志的同时，点击界面上的元素，然后检查下发信号
        
        :param filtered_id: 用来过滤CAN信号的ID
        
        :param element_locator: 要点击元素的定位器
        
        :param operation_type: 对于元素执行的动作，可以选择click或者slide，默认click。
        click：对应的函数是UiAutomatorLib中的click_element
        slide：对应的函数是UiAutomatorLib中的slide_seekbar_to_position

        :param *args: 如果operation_type是slide，该参数用来给函数slide_seekbar_to_position传参
        """        
       
        # 创建并启动线程
        if operation_type == "slide":
            click_thread = threading.Thread(target=self.dev.slide_seekbar_to_position, args=(element_locator, args[0], args[1], args[2]))
        else:
            click_thread = threading.Thread(target=self.click_element_with_sync_state, args=(filtered_id, element_locator,))

        click_thread.start()

        # 等待两个线程结束
        click_thread.join()
    

    def _get_enumerate_hw_devices(self):
        ACount = c_int32(0)
        r = tsapp_enumerate_hw_devices(ACount)
        return r, ACount

    def connect_tsmaster(self, canfd: bool=False, can_channel_count: int = 2):
        """
        连接TSmaster CAN控制器
        在TSMaster管理界面配置好，代码中不做配置
        默认使能1路
        以TC1014为例，默认从CANFD1通道开始，脚本设计时连接的是CANFD1

        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        """
        # 初始化TSMaster lib库
        initialize_lib_tsmaster(self.appname)
        
        ret, ACount = self._get_enumerate_hw_devices()
        if (ACount.value - 1) == 0:
            raise Exception("未发现已连接的TSMaster设备")
        else:
            # 设置can通道数（1路）
            if (tsapp_set_can_channel_count(can_channel_count) == 0):
                print("CAN通道设置成功")
            else:
                print("CAN通道设置失败", tsapp_set_can_channel_count(can_channel_count))

##            # 硬件通道映射至软件通道，一共9个参数，分别代表如下：
##            # 第1个：AppName应用程序名称
##            # 第2个：应用程序通道类型，比如APP_CAN = 0，APP_LIN = 1，APP_FlexRay = 2
##            # 第3个：应用程序通道编号，从0开始。0对应TSMaster中的CAN1，1对应TSMaster中的CAN2，依此类推
##            # 第4个：硬件（CAN盒）名称，比如TOSUN, Vector
##            # 第5个：有主流CAN卡硬件类型，比如TS_USB_DEVICE = 3, PEAK_USB_DEVICE = 4，ZLG_USB_DEVICE = 6
##            # 第6个：硬件设备下子设备型号，比如TS_USB_DEVICE下面包含TC1014，TC1016等设备。TC1014 = 8，TC1016 = 11
##            # 第7个：硬件（CAN盒）索引，默认为0，不需要修改
##            # 第8个：子设备硬件通道编号，比如TC1014有4个CANFD硬件通道，从0开始。CANFD1 = 0，CANFD2 = 1，依此类推
##            # 第9个：是否使能该映射，如果设置False，则该通道不能使用。
##            if 0 == tsapp_set_mapping_verbose(self.appname, 0, 0, "TC1014".encode("UTF8"), 3, 8, 0, 0, True):
##                print("1通道映射成功")
##            else:
##                print("1通道映射失败")
##
##            if 0 == tsapp_set_mapping_verbose(self.appname, 0, 1, "TC1014".encode("UTF8"), 3, 8, 0, 2, True):
##                print("2通道映射成功")
##            else:
##                print("2通道映射失败")
##

            # if canfd:
            #    # 设置canfd波特率
            #    if 0 == tsapp_configure_baudrate_canfd(0, 500.0, 2000.0, 1, 0, True):
            #        print("1通道canfd波特率成功")
            #    else:
            #        print("1通道canfd波特率失败")
            # else:
            #     for i in range(0, can_channel_count):
            #         if 0 == tsapp_set_mapping_verbose(self.appname, 0, i, "TC1013".encode("UTF8"), 3, 8, 0, i, True):
            #             print(f"通道{i+1}映射成功")
            #         else:
            #             raise(f"通道{i+1}映射失败")
            #         # 设置can波特率，
            #         # args[0]：channelID
            #         # args[1]：baudrateKbps
            #         # args[2]：AListenOnly
            #         # args[3]：AInstallTermResistor120Ohm
            #         if 0 == tsapp_configure_baudrate_can(i, 500.0, False, False):
            #             print(f"通道{i+1}can波特率成功")
            #         else:
            #             print(f"通道{i+1}can波特率失败")

            # 连接设备
            if 0 == tsapp_connect():
                print("can工具连接成功")
                # 硬件开启成功后，开启fifo接收
                tsfifo_enable_receive_fifo()
            else:
                print("can工具连接失败")
                raise Exception("TSMaster设备连接失败")

    def _wrapper_message(self, msgid: int, data: list, canchn: int=0, canfd: bool=True):
        """
        封装CAN消息，默认都是标准帧
        
        :param msgid: CAN消息ID, 以16进制形式输入
        
        :param data: CAN消息的数据

        :param canchn: 消息要送入的CAN硬件通道所对应的应用程序通道，序号默认从0开始

        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        
        :return: 封装后的消息
        """
        if not data:
            raise ValueError("CAN消息数据不能为空")

        if canfd:
            # CANFD报文
            self.message = TLIBCANFD(FIdxChn=canchn, FIdentifier=msgid, FData=data)
        else:
            # CAN报文
            self.message = TLIBCAN(FIdxChn=canchn, FIdentifier=msgid, FData=data)

        data_length = len(data)

        if not canfd: # 经典CAN最大DLC为8
            self.message.FDLC = min(data_length, 8)
        else: 
            if data_length <= 8:
                self.message.FDLC = data_length
            elif data_length <= 12:
                self.message.FDLC = 9
            elif data_length <= 16:
                self.message.FDLC = 10
            elif data_length <= 20:
                self.message.FDLC = 11
            elif data_length <= 24:
                self.message.FDLC = 12
            elif data_length <= 32:
                self.message.FDLC = 13
            elif data_length <= 48:
                self.message.FDLC = 14
            elif data_length <= 64:
                self.message.FDLC = 15
            else:
                raise ValueError("数据长度超出CAN FD范围")
        
        return self.message
        
    
    def send_tsmaster_can_message(self, msgid: int, data: list, canchn: int=0, canfd: bool=True):
        """
        TSMaster单帧发送CAN消息，默认都是标准帧
        
        :param msgid: CAN消息ID, 以16进制形式输入，如：0x330

        :param data: CAN消息的数据（列表形式，如[0x02, 0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00]）

        :param canchn: 消息要送入的CAN硬件通道所对应的应用程序通道，序号默认从0开始

        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        """
        msg = self._wrapper_message(msgid, data, canchn, canfd)

        if canfd:
            # 发送CANFD报文
            ret = tsapp_transmit_canfd_async(msg)
        else:
            # 发送CAN报文
            ret = tsapp_transmit_can_async(msg)

        if ret == 0:
            print("发送成功")
        else:
            print(ret)

    def send_tsmaster_can_message_cyclic(self, msgid: int, data: list, period: int, canchn: int=0, canfd: bool=False):
        """
        TSMaster循环发送CAN消息，默认都是标准帧
        
        :param can_id: CAN消息ID, 以16进制形式输入，如：0x330
        
        :param data: CAN消息的数据（列表形式，如[0x02, 0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00]）

        :param period: 周期值

        :param canchn: 消息要送入的CAN硬件通道所对应的应用程序通道，序号默认从0开始

        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        """
        msg = self._wrapper_message(msgid, data, canchn, canfd)

        if canfd:
            # 发送CANFD报文
            ret = tsapp_add_cyclic_msg_canfd(msg, period)
        else:
            # 发送CAN消息
            ret = tsapp_add_cyclic_msg_can(msg, period)

        if ret == 0:
            print(f"成功发送CAN消息至通道{canchn}")
        else:
            print(ret)

        '''
        #arg[0] ACAN
        tsapp_transmit_can_async = dll.tsapp_transmit_can_async
        tsapp_transmit_can_async.restype = s32
        tsapp_transmit_can_async.argtypes = [PLIBCAN]

        #arg[0] ACANFD
        tsapp_transmit_canfd_async = dll.tsapp_transmit_canfd_async
        tsapp_transmit_canfd_async.restype = s32
        tsapp_transmit_canfd_async.argtypes = [PLIBCANFD]
        '''

    def stop_tsmaster_cyclic_can_message(self):
        """
        停止所有TSMaster循环发送的CAN消息
        """
        for i in range(3):
            ret = tsapp_delete_cyclic_msgs()
            if ret == 0:
                print("[info] 所有循环消息已停止")
                self.message = None  # 可选：如果这个对象也管理一个消息
                break
            else:
                if i == 2:
                    print(f"[error] 停止所有循环消息失败 {i + 1} 次")
                    raise Exception(f"无法停止循环消息，错误码: {ret}")
                print(f"[warning] 停止所有循环消息失败 {i + 1} 次，重试...")
                time.sleep(1)
    
    def delete_last_cyclic_can_message(self):
        """
        停止TSMaster循环发送的CAN消息
        parameter: args, singnalname 
        """
        # delete systempower on is not allowed:
        if self.message.FIdentifier == 816:  #0x330
            print(f"Delete systempower frame is not allowed:{hex(self.message.FIdentifier)}!")
            return 0
            
        # ret = tsapp_delete_cyclic_msg_canfd(self.message)
        ret = tsapp_delete_cyclic_msg_can(self.message)
        if ret ==0:
            print(f'delete message:{hex(self.message.FIdentifier)} succeed!')
        else:
            print(f'delete message:{hex(self.message.FIdentifier)} failed!')
    
    def receive_tsmaster_can_message(self, canchn: int=0, canfd: bool=True):
        """
        TSMaster收到的CAN消息

        :param canchn: 消息要送入的CAN硬件通道所对应的应用程序通道，序号默认从0开始
        
        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        
        :return: 收到的CAN消息列表
        """
        if canfd:
            tsfifo_clear_canfd_receive_buffers(canchn)
            time.sleep(1.4) # 先等1.2s更新一下通道中的消息
            
            listcanfdmsg = (TLIBCANFD * 500)()
            canfdsize = c_int32(500)
            tsfifo_receive_canfd_msgs(listcanfdmsg, canfdsize, canchn, 1)
            
            return listcanfdmsg
        else:
            tsfifo_clear_can_receive_buffers(canchn)
            time.sleep(1.2) # 先等1.2s更新一下通道中的消息
            
            listcanmsg = (TLIBCAN * 500)()
            canfdsize = c_int32(500)
            tsfifo_receive_can_msgs(listcanmsg, canfdsize, canchn, 1)
            
            return listcanmsg

    def filter_received_message_by_id(self, frameid: str, canfd: bool = True):
        """
        通过报文ID来过滤TSMaster收到的CAN消息，自动从多个通道查找

        :param frameid: 要过滤出来的消息id, 16进制字符串形式，0x不用写，比如：1A0
        :param canfd: 是否是CANFD报文, 默认是True, 即CANFD
        """
        self.filtered_msg_data = []
        msgid = eval('0x' + frameid)
        channels = range(4)
        for canchn in channels:
            msgs = self.receive_tsmaster_can_message(canchn, canfd)
            for i in range(len(msgs)):
                if msgs[i].FIdentifier == msgid:
                    # 找到第一条匹配的消息就添加到列表并立即返回
                    self.filtered_msg_data.append(bytearray(msgs[i].FData))
                    return self.filtered_msg_data
        return self.filtered_msg_data

    def capture_can_messages_and_click_element_parallel(self, filtered_id, element_locator,
                                                        operation_type: str = "click", *args):
        """
        并行执行关键字函数
        使用自定义函数filter_received_message_by_id抓取日志的同时，点击界面上的元素，然后检查下发信号

        :param filtered_id: 用来过滤CAN信号的ID

        :param element_locator: 要点击元素的定位器

        :param operation_type: 对于元素执行的动作，可以选择click或者slide，默认click。
        click：对应的函数是UiAutomatorLib中的click_element
        slide：对应的函数是UiAutomatorLib中的slide_seekbar_to_position

        :param *args: 如果operation_type是slide，该参数用来给函数slide_seekbar_to_position传参
        """
        # 创建并启动线程
        can_thread = threading.Thread(target=self.filter_received_message_by_id, args=(filtered_id,))
        if operation_type == "slide":
            click_thread = threading.Thread(target=self.dev.slide_seekbar_to_position,
                                            args=(element_locator, args[0], args[1], args[2]))
        else:
            click_thread = threading.Thread(target=self.dev.click_element, args=(element_locator,))

        can_thread.start()
        click_thread.start()

        # 等待两个线程结束
        click_thread.join()
        can_thread.join()
        max_retries = 5
        retry_delay = 0.5
        for _ in range(max_retries):
            can_messages = self.get_filtered_message_datas()
            if can_messages:
                return can_messages
            time.sleep(retry_delay)
        raise Exception("Failed to capture CAN messages after multiple retries")


    def capture_can_messages_and_swipe_coordinates_parallel(self, filtered_id, *args):
        """
        并行执行关键字函数
        使用自定义函数filter_received_message_by_id抓取日志的同时，点击界面上的元素，然后检查下发信号
        
        :param filtered_id: 用来过滤CAN信号的ID
        
        :param *args: 如果operation_type是slide，该参数用来给函数slide_seekbar_to_position传参
        """        
        # 创建并启动线程
        can_thread = threading.Thread(target=self.filter_received_message_by_id, args=(filtered_id,))
        click_thread = threading.Thread(target=self.dev.swipe_coordinates, args=(args[0], args[1], args[2],args[3]))

        can_thread.start()
        click_thread.start()

        # 等待两个线程结束
        click_thread.join()
        can_thread.join()

    def get_filtered_message_datas(self):
        """
        返回通过报文ID过滤后的CAN消息
        
        :return filtered_msg_data: 过滤后的含有相同ID的CAN报文数据
        """
        return self.filtered_msg_data
    
    def disconnect_tsmaster(self):
        """
        断开并关闭TSMaster CAN通道
        """
        # 连接设备
        if 0 == tsapp_disconnect():
            print("can工具断开连接成功")
        else:
            print("can工具断开连接失败")
        
        finalize_lib_tsmaster()

    def get_timely_received_message_data(self,frameid: str):
        '''
        get received message data timely
        '''
        self.filter_received_message_by_id(frameid)
        return self.filtered_msg_data
    
    def check_received_messages (self,canchn= 0,canfd = True) -> bool:
        '''
        check if there any received message on canbus
        param canchn: can channel, default 0
        param canfd: canfd or not, default True
        return :bool 
        '''
        msgs = self.receive_tsmaster_can_message(canchn, canfd)
        # if len(msgs) > 0 
        for i in range(len(msgs)):
            if  msgs[i].FIdentifier != 0:
                print(f'Found message {msgs[i].FIdentifier} on can bus!')
                return  True
        return  False       
    
if __name__ == "__main__":
    can_controller = TSMasterController()
    can_controller .connect_tsmaster()
    can_controller.check_received_messages(0,False)
##    Txt_WiprIntlTimeLv2 = "com.bihu.carcontrol:id/tv_wiper_3"
##    
##    try:
##        can_controller.connect_tsmaster()
##        can_controller.send_tsmaster_can_message_cyclic(0x1A0, [0x00, 0x00, 0x00, 0x0C, 0x00, 0x00, 0x00, 0x00], 50) # 左转向灯
##        time.sleep(1)
####        can_controller.send_tsmaster_can_message_cyclic(0x352, [0x00, 0x40, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00], 100, 1)
##        msgs = can_controller.capture_can_messages_and_click_element_parallel("1D0", Txt_WiprIntlTimeLv2)
####        for i in msgs:
####            print(i)
####        for i in range(len(msgs)):
####            print("fifo接收canID=", hex(msgs[i].FIdentifier))
####        can_controller.stop_tsmaster_cyclic_can_message()
##    finally:
##        # 关闭CAN通道
##        can_controller.disconnect_tsmaster()
