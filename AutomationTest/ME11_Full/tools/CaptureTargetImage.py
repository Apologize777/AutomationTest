import uiautomator2 as u2
import os
root_dir = os.path.join(os.path.dirname(__file__), '../')


# 目标图片
TarImagePath = os.path.join(root_dir, 'targetimages/') 

# 目标图片变量文件
VarFilePath = os.path.join(root_dir, 'variables/target_images.py') 

# 要抓拍的元素的resourceId
EleResId = "com.android.systemui:id/iv_ldw_status"

# 目标图片的名称
ImageName = "LDW_Status_0xe"
# 是否将图片名称写入变量文件
writetofile = True

d = u2.connect()
    
m = d(resourceId=EleResId).exists
    
if m:
    image_name = f"{ImageName}.png"
    image_path = TarImagePath + image_name
    d(resourceId=EleResId).screenshot().save(image_path)
    if writetofile:
        # 打开 test.py 文件，以追加模式 ('a') 打开
        with open(VarFilePath, "a") as file:
            # 在文件末尾追加内容
            file.write(f'Img_{ImageName} = "{image_name}"\n')
        print(f"保存目标图片{image_name}并添加变量Img_{ImageName}成功")
else:
    print(f"未找到该元素{EleResId}")

    
