import os
import uiautomator2 as u2
from PIL import Image
root_dir = os.path.dirname(os.path.dirname(__file__))
# 目标图片
TarImagePath = os.path.join(root_dir, 'targetimages/') 
d = u2.connect()
VarFilePath = os.path.join(root_dir, 'variables/target_images.py') 


img_name = "LKA_Hand_On_Wheel_Warning.png"


locator = '//*[@resource-id="com.android.systemui:id/layer_dialog"]/' \
'android.widget.FrameLayout[1]/android.widget.FrameLayout[1]/android.widget.LinearLayout[1]/android.widget.ImageView[1]'




# 通过XPath查找图片控件
image = d.xpath(locator).get()

if image:
    # 打印属性
    print("Resource ID:", image.info["resourceName"])
    print("Content Desc:", image.info["contentDescription"])
    
    # 截取控件区域
    bounds = image.info["bounds"]
    screenshot = d.screenshot()
    cropped_img = screenshot.crop((bounds["left"], bounds["top"], bounds["right"], bounds["bottom"]))
    cropped_img.save(os.path.join(TarImagePath, img_name))
    var_img_name = img_name.replace('.png','')
    with open(VarFilePath, "a") as file:
        # 在文件末尾追加内容
        file.write(f'Img_{var_img_name} = "{img_name}"\n')
    print(f"保存目标图片{img_name}并添加变量Img_{var_img_name}成功")
else:
    print("未找到图片控件")