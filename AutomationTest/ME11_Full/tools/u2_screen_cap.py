import subprocess
import uiautomator2 as u2
import os
root_dir = os.path.join(os.path.dirname(__file__), '../')


# 目标图片
TarImagePath = os.path.join(root_dir, 'screenshots/') 


# 目标图片的名称
ImageName = "TARGET_MAIN"


d = u2.connect()
    
# m = d(resourceId=EleResId).exists
    
image_name = f"{ImageName}.png"
image_path = TarImagePath + image_name
d.screenshot().save(image_path)

    
