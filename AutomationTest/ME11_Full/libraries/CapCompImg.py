import threading
import time
import cv2
import numpy as np
import os
from mss import mss
from datetime import datetime


class CapCompImg:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'  # RF中导入Lib时使用

    def __init__(self):
        self.img = None
        self.cap = None
        self.start_monitor = threading.Event()  # 控制目标字符串监测
        self.stop_event = threading.Event()    # 控制整个程序退出
        self.camera_recording_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'camera_recording/')
        
    def open_webcamera(self,cam_id=0):
        
        try:
            for i in range(3):
                # 打开摄像头,默认id=1
                self.cap = cv2.VideoCapture(cam_id)
                if self.cap.isOpened():
                    print(f"尝试第{i+1}次打开摄像头成功")
                    self.set_camera_properties()
                    time.sleep(1)
                    break
                else:
                    print(f"尝试第{i+1}次打开摄像头失败")
                    continue
        except Exception as e:
            print(e)

    
    def close_webcamera(self):
        '''
        close webcamera, only one instance 
        param: None
        '''
        try:
            if self.cap:
                self.cap.release()
        except:
            print(f"关闭摄像头失败，请检查！")


    # 1. 拍照并保存图片 A
    def capture_image(self, output_path):
        now = time.strftime("%m%d%H%M%S", time.localtime(time.time()))
        file_name = f"screenshot_{now}.png"
        screenshot_local_path = os.path.join(output_path,file_name)
        # 检测摄像头状态
        if not self.cap:
            print ("摄像头未开启，请检查！")
            return
        # cap = cv2.VideoCapture(1)
        # if not secap.isOpened():
        #     raise Exception("无法打开摄像头")
        '''
        10	cv2.CAP_PROP_BRIGHTNESS	亮度	0-100
        11	cv2.CAP_PROP_CONTRAST	对比度	0-100
        12	cv2.CAP_PROP_SATURATION	饱和度	0-100
        13	cv2.CAP_PROP_HUE	色调	0-100
        14	cv2.CAP_PROP_GAIN	增益	
        15	cv2.CAP_PROP_EXPOSURE	曝光	
        16	cv2.CAP_PROP_CONVERT_RGB	布尔值，指示图像是否应转换为RGB	
        17	cv2.CAP_PROP_WHITE_BALANCE	白平衡	
        18	cv2.CAP_PROP_RECTIFICATION	立体摄像机的校正标志
        '''
        # self.set_camera_properties(cap)
        # time.sleep(1)
        # 拍照
        ret, frame = self.cap.read()
        if not ret:
            raise Exception("无法捕获图像")

        # 保存图片 A
        cv2.imwrite(screenshot_local_path, frame)
        print(f"截图已保存为: {screenshot_local_path}")

        # 释放摄像头
        # cap.release()
        time.sleep(0.5)
        return screenshot_local_path

    # 2. 判断图片 B 是否包含在图片 A 中
    def is_image_contained(self, image_a_path, image_b_path, threshold=0.8):
        # 读取图片 A 和图片 B
        print(f"{image_a_path},{image_b_path}")
        image_a = cv2.imread(image_a_path, cv2.IMREAD_COLOR)
        image_b = cv2.imread(image_b_path, cv2.IMREAD_COLOR)

        if image_a is None or image_b is None:
            raise Exception("无法读取图片")

        # 使用模板匹配算法
        result = cv2.matchTemplate(image_a, image_b, cv2.TM_CCOEFF_NORMED)
        min_val, max_val, min_loc, max_loc = cv2.minMaxLoc(result)

        # 判断匹配度是否超过阈值
        if max_val >= threshold:
            print(f"图片 B 包含在图片 A 中，匹配度为: {max_val:.2f}")
            return True
        else:
            print(f"图片 B 不包含在图片 A 中，匹配度为: {max_val:.2f}")
            return False

    
    def set_camera_properties(self):
        properties = [
            ("CAP_PROP_POS_MSEC", cv2.CAP_PROP_POS_MSEC),
            ("CAP_PROP_POS_FRAMES", cv2.CAP_PROP_POS_FRAMES),
            ("CAP_PROP_POS_AVI_RATIO", cv2.CAP_PROP_POS_AVI_RATIO),
            ("CAP_PROP_FRAME_WIDTH", cv2.CAP_PROP_FRAME_WIDTH),
            ("CAP_PROP_FRAME_HEIGHT", cv2.CAP_PROP_FRAME_HEIGHT),
            ("CAP_PROP_FPS", cv2.CAP_PROP_FPS),
            ("CAP_PROP_FOURCC", cv2.CAP_PROP_FOURCC),
            ("CAP_PROP_FRAME_COUNT", cv2.CAP_PROP_FRAME_COUNT),
            ("CAP_PROP_FORMAT", cv2.CAP_PROP_FORMAT),
            ("CAP_PROP_MODE", cv2.CAP_PROP_MODE),
            ("CAP_PROP_BRIGHTNESS", cv2.CAP_PROP_BRIGHTNESS),
            ("CAP_PROP_CONTRAST", cv2.CAP_PROP_CONTRAST),
            ("CAP_PROP_SATURATION", cv2.CAP_PROP_SATURATION),
            ("CAP_PROP_HUE", cv2.CAP_PROP_HUE),
            ("CAP_PROP_GAIN", cv2.CAP_PROP_GAIN),
            ("CAP_PROP_EXPOSURE", cv2.CAP_PROP_EXPOSURE),
            ("CAP_PROP_CONVERT_RGB", cv2.CAP_PROP_CONVERT_RGB),
            # ("CAP_PROP_WHITE_BALANCE", cv2.CAP_PROP_WHITE_BALANCE),
            ("CAP_PROP_RECTIFICATION", cv2.CAP_PROP_RECTIFICATION),
            ("CAP_PROP_AUTO_EXPOSURE", cv2.CAP_PROP_AUTO_EXPOSURE),
            ("CAP_PROP_AUTOFOCUS", cv2.CAP_PROP_AUTOFOCUS),
            ("CAP_PROP_AUTO_WB", cv2.CAP_PROP_AUTO_WB),
            ("CAP_PROP_TEMPERATURE", cv2.CAP_PROP_TEMPERATURE),
        ]
        
        set_properties = [
            ("CAP_PROP_FRAME_WIDTH", cv2.CAP_PROP_FRAME_WIDTH,1280),
            ("CAP_PROP_FRAME_HEIGHT", cv2.CAP_PROP_FRAME_HEIGHT,720),
            ("CAP_PROP_BRIGHTNESS", cv2.CAP_PROP_BRIGHTNESS,88),
            ("CAP_PROP_CONTRAST", cv2.CAP_PROP_CONTRAST,32),
            ("CAP_PROP_EXPOSURE", cv2.CAP_PROP_EXPOSURE,-6),
            # # ("CAP_PROP_WHITE_BALANCE", cv2.CAP_PROP_WHITE_BALANCE),
            # ("CAP_PROP_AUTO_EXPOSURE", cv2.CAP_PROP_AUTO_EXPOSURE),
            # ("CAP_PROP_AUTOFOCUS", cv2.CAP_PROP_AUTOFOCUS),
            # ("CAP_PROP_AUTO_WB", cv2.CAP_PROP_AUTO_WB),
            # ("CAP_PROP_TEMPERATURE", cv2.CAP_PROP_TEMPERATURE,6800),
        ]

        for name, prop,target_value in set_properties:
            value = self.cap.get(prop)
            # print(f"before: {name}: {value}")
            # if not cap.set(cv2.CAP_PROP_FRAME_WIDTH, 1920):
            #     print("⚠️ 设置宽度失败，摄像头可能不支持该分辨率！")
            if not self.cap.set(prop,target_value):
                print(f"⚠️ 设置{name}:{target_value} 失败！")
            value = self.cap.get(prop)
            print(f"after set: {name}: {value}")
        
    def _screen_recording(self):
        # Set monitor resolution
        monitor = {"top": 0, "left": 0, "width": 2560, "height": 1600}

        # Specify codec and create VideoWriter
        codec = cv2.VideoWriter_fourcc(*"XVID")
        screen_recording_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'screen_recording/')
        if not os.path.exists(screen_recording_dir):
            os.makedirs(screen_recording_dir)
        filename = os.path.join(screen_recording_dir,f"screen_recording_{datetime.now().strftime('%Y%m%d_%H%M%S')}.avi")
        print(f"Screen recording startted！")
        
        fps = 30.0
        # Lower resolution scale factor (0.5 = half size)
        scale_factor = 0.6
        scaled_width = int(monitor["width"] * scale_factor)
        scaled_height = int(monitor["height"] * scale_factor)

        with mss() as sct:
            out = cv2.VideoWriter(
                filename, 
                codec, 
                fps, 
                (scaled_width, scaled_height),
                isColor=False  # Grayscale output
            )
            
            while True:
                if self.stop_event.is_set():
                    print(f"Screen recording stopped,file saved as {filename}")
                    break
                # Capture screen
                img = sct.grab(monitor)
                frame = np.array(img)
                
                # Convert to grayscale (reduces data by 2/3)
                frame = cv2.cvtColor(frame, cv2.COLOR_BGRA2GRAY)
                # frame = cv2.cvtColor(frame, cv2.COLOR_BGRA2BGR)
                
                # Resize (reduces data significantly)
                frame = cv2.resize(frame, (scaled_width, scaled_height))
                
                # Write frame
                out.write(frame)
                
                # Display preview (optional)
                # cv2.imshow("Live", frame)
                
                if cv2.waitKey(1) == ord('q'):
                    break

        out.release()
        cv2.destroyAllWindows()
    
    def start_screen_recording(self):
        """触发屏幕录制"""
        self.stop_event.clear()
        self.thread_start_screen_recording = threading.Thread(
            target=self._screen_recording, 
            daemon=True,
            name="ScreenRecorder"
        )
        self.thread_start_screen_recording.start()
        
    def stop_screen_recording(self):
        """停止屏幕录制"""
        self.stop_event.set()

    def start_camera_record(self,timeout):
        """
        start camera recording, save as avi file
        para: timeout, recording length
        return: recorded file name or None
        """
        timeout = float(timeout)
        if not os.path.exists(self.camera_recording_dir):
            os.makedirs(self.camera_recording_dir)
        output_filename = os.path.join(self.camera_recording_dir,f"camera_recording_{datetime.now().strftime('%Y%m%d_%H%M%S')}.avi")
        # 设置视频参数
        fps = 30.0  # 帧率
        frame_size = (1280, 720)  # 视频分辨率

        # 创建VideoWriter对象
        fourcc = cv2.VideoWriter_fourcc(*'XVID')  # 编码格式
        out = cv2.VideoWriter(output_filename, fourcc, fps, frame_size)
        actual_fps = self.cap.get(cv2.CAP_PROP_FPS)
        print(f"实际帧率: {actual_fps}")
        # 打开摄像头
        # cap = cv2.VideoCapture(0)  # 0表示默认摄像头

        # 检查摄像头是否成功打开
        if not self.cap.isOpened():
            print("摄像头未开启！")
            return  None
        print(f"Camera recording startted！")
        # 录制视频
        start_time = time.time()
        while True:
            ret, frame = self.cap.read()
            if not ret:
                print("无法获取帧")
                break
            
            # 可以在这里对帧进行处理
            
            # 写入帧
            out.write(frame)
            
            # 显示帧
            # cv2.imshow('Recording', frame)
            
            # 按'q'键停止录制
            # if cv2.waitKey(1) == ord('q'):
                # break

        # 释放资源
        # cap.release()
            if time.time() - start_time > timeout:
                out.release()
                print(f"Camera has record video for {timeout} seconds,file saved as:{output_filename}")
                return(output_filename)
        # cv2.destroyAllWindows()
        
if __name__ == "__main__":
    from pathlib import Path
    import os 
    A = CapCompImg()
    A.open_webcamera(1)
    A.start_camera_record(10)

    # '''文件保存路径'''
    # root_dir = Path(os.path.dirname(__file__)).parent
    # # 拍照并保存图片 A
    # image_a_path = os.path.join(root_dir, 'screencaputre/') 
    # image_a= A.capture_image(image_a_path)

    # # 图片 B 路径
    # image_b_path = os.path.join(root_dir, 'targetimages', 'DSTRearCameraPart.png') 

    # # 判断图片 B 是否包含在图片 A 中
    # is_contained = A.is_image_contained(image_a, image_b_path)
    # if is_contained:
    #     print("图片 B 包含在图片 A 中！")
    # else:
    #     print("图片 B 不包含在图片 A 中。")