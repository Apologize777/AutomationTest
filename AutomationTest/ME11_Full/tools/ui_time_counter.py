
import time
import can
import uiautomator2 as u2
from datetime import datetime

# 初始化 Android 设备连接
d = u2.connect()  # 默认连接当前设备（需提前安装 atx-agent）

# 初始化 CAN 接口
can_bus = can.interface.Bus(channel='can0', bustype='socketcan')
def send_can_message(can_id, data):
    """发送 CAN 消息并返回发送时间戳"""
    msg = can.Message(
        arbitration_id=can_id,
        data=data,
        is_extended_id=False
    )
    send_time = datetime.now()  # 记录发送时间
    can_bus.send(msg)
    print(f"CAN 消息发送: ID=0x{can_id:X}, Data={data.hex()}, Time={send_time}")
    return send_time

def wait_for_ui_element(element_selector, timeout=10):
    """等待 UI 元素出现，返回出现时间戳"""
    start_time = time.time()
    while time.time() - start_time < timeout:
        if d(**element_selector).exists():
            ui_time = datetime.now()
            print(f"UI 元素出现: {element_selector}, Time={ui_time}")
            return ui_time
        time.sleep(0.1)  # 避免高频轮询
    raise TimeoutError(f"UI 元素未在 {timeout} 秒内出现")

def measure_response_time(can_id, can_data, ui_selector):
    """核心逻辑：测量 CAN 到 UI 的响应时间"""
    # 发送 CAN 消息并记录时间
    t1 = send_can_message(can_id, can_data)
    
    # 等待 UI 元素出现
    t2 = wait_for_ui_element(ui_selector)
    
    # 计算时间差（毫秒）
    delta_ms = (t2 - t1).total_seconds() * 1000
    print(f"响应时间: {delta_ms:.2f} ms")
    return delta_ms

if __name__ == "__main__":
    # 定义测试参数
    CAN_ID = 0x123          # 目标 CAN ID
    CAN_DATA = bytes([0x11, 0x22, 0x33])  # CAN 数据
    UI_SELECTOR = {"text": "信号已更新"}  # UI 元素定位符
    
    # 执行测量
    try:
        response_time = measure_response_time(CAN_ID, CAN_DATA, UI_SELECTOR)
    except Exception as e:
        print(f"测试失败: {e}")
    finally:
        can_bus.shutdown()  # 关闭 CAN 接口