import cv2

# 打开摄像头
cap = cv2.VideoCapture(1)  # 0表示默认摄像头

# 检查摄像头是否成功打开
if not cap.isOpened():
    print("无法打开摄像头")
    exit()

# 获取当前亮度值
current_brightness = cap.get(cv2.CAP_PROP_BRIGHTNESS)
print(f"当前亮度: {current_brightness}")

# 设置新的亮度值（通常范围是0-255）
new_brightness = 90  # 根据需要调整这个值
cap.set(cv2.CAP_PROP_BRIGHTNESS, new_brightness)

# 验证设置是否成功
actual_brightness = cap.get(cv2.CAP_PROP_BRIGHTNESS)
print(f"设置后的亮度: {actual_brightness}")

# 显示摄像头画面
while True:
    ret, frame = cap.read()
    if not ret:
        break
        
    cv2.imshow('Camera', frame)
    
    # 按'q'键退出
    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

# 释放资源
cap.release()
cv2.destroyAllWindows()