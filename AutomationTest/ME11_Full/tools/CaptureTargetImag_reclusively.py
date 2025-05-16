import time
import uiautomator2 as u2
from libraries.can_test import TSMasterController
from libraries.can_test import DbcParser
import os
root_dir = os.path.join(os.path.dirname(__file__), '../')


# 目标图片
TarImagePath = os.path.join(root_dir, 'targetimages/') 

# 目标图片变量文件
VarFilePath = os.path.join(root_dir, 'variables/target_images.py') 

# 要抓拍的元素的resourceId
EleResId = "com.android.systemui:id/tiv_rate_limiting"


def get_image():
    t = TSMasterController.TSMasterController()
    t.connect_tsmaster()
    dbc = DbcParser.DbcParser()
    dbc.load_dbc('./dbc/ME11.dbc')
    data = dbc.generate_can_message_by_signal_name("CRRR_A_Chksum1",0)
    t.send_tsmaster_can_message_cyclic(data[0], data[1], data[2])
    time.sleep(1)
    d = u2.connect()
    for i in range(1, 32):
        ImageName = f"TSRSpdLimit_{i}"
        signal_name = f"FCM_TSRSpdLim"
        data = dbc.generate_can_message_by_signal_name(signal_name,i)
        t.send_tsmaster_can_message_cyclic(data[0], data[1], data[2])
        time.sleep(1)
        m = d(resourceId=EleResId).exists
        if m:
            image_name = f"{ImageName}.png"
            image_path = TarImagePath + image_name
            d(resourceId=EleResId).screenshot().save(image_path)
            # 打开 test.py 文件，以追加模式 ('a') 打开
            with open(VarFilePath, "a") as file:
                # 在文件末尾追加内容
                file.write(f'Img_{ImageName} = "{image_name}"\n')
            print(f"保存目标图片{image_name}并添加变量Img_{ImageName}成功")
        else:
            print(f"未找到该元素{EleResId}")
    t.stop_tsmaster_cyclic_can_message()

if __name__ == "__main__":
    get_image()
