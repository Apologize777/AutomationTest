import threading
import time
import cv2
import numpy as np
import os
from mss import mss
from datetime import datetime
import os
os.environ["OPENCV_VIDEOIO_MSMF_ENABLE_HW_TRANSFORMS"] = "0"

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
                # self.cap = cv2.VideoCapture(cam_id,cv2.CAP_DSHOW)
                if self.cap.isOpened():
                    print(f"尝试第{i+1}次打开摄像头成功")
                    self.set_camera_properties()
                    self.cap.grab()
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
                self.cap =  None
        except:
            print(f"关闭摄像头失败，请检查！")


    # 1. 拍照并保存图片 A
    def capture_image(self, output_path):
        now = time.strftime("%m%d%H%M%S", time.localtime(time.time()))
        file_name = f"screenshot_{now}.png"
        screenshot_local_path = os.path.join(output_path,file_name)

        # 检测摄像头状态
        if not self.cap or not self.cap.isOpened():
            self.open_webcamera()
            if not self.cap.isOpened():
                raise Exception("无法初始化摄像头")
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
        # image_a = cv2.imread(image_a_path, cv2.IMREAD_COLOR)
        # image_b = cv2.imread(image_b_path, cv2.IMREAD_COLOR)
        image_a = cv2.imread(image_a_path, cv2.COLOR_BGR2GRAY)
        image_b = cv2.imread(image_b_path, cv2.COLOR_BGR2GRAY)
        
        # large_image_frame_gray = cv2.cvtColor(large_image_frame, cv2.COLOR_BGR2GRAY)
        # small_image_frame_gray = cv2.cvtColor(small_image_frame, cv2.COLOR_BGR2GRAY)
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
            ("CAP_PROP_EXPOSURE", cv2.CAP_PROP_EXPOSURE,-7),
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

    def start_camera_record(self, timeout):
        """改进版的视频录制方法"""
        out = None
        try:
            timeout = float(timeout)
            if timeout <= 0:
                raise ValueError("录制时长必须大于0")

            # 准备输出目录和文件名
            os.makedirs(self.camera_recording_dir, exist_ok=True)
            output_filename = os.path.join(
                self.camera_recording_dir,
                f"camera_recording_{datetime.now().strftime('%Y%m%d_%H%M%S')}.avi"
            )

            # 验证摄像头状态
            if not self.cap or not self.cap.isOpened():
                self.open_webcamera()
                if not self.cap.isOpened():
                    raise RuntimeError("无法初始化摄像头")

            # 获取实际摄像头参数
            fps = self.cap.get(cv2.CAP_PROP_FPS) or 30.0
            width = int(self.cap.get(cv2.CAP_PROP_FRAME_WIDTH))
            height = int(self.cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
            
            # 设置视频写入器
            fourcc = cv2.VideoWriter_fourcc(*'MJPG')  # MJPG通常有更好的兼容性
            out = cv2.VideoWriter(output_filename, fourcc, fps, (width, height))
            if not out.isOpened():
                raise RuntimeError("无法创建视频文件")

            # 清空缓冲区
            # for _ in range(int(fps * 2)):  # 清空2秒的缓冲区
            #     self.cap.grab()

            print(f"开始录制: {output_filename} (目标时长: {timeout}秒)")
            start_time = time.time()
            frame_count = 0
            target_frames = int(fps * timeout)

            while frame_count < target_frames:
                ret, frame = self.cap.read()
                if not ret:
                    print("获取帧失败，尝试恢复...")
                    time.sleep(0.1)
                    continue

                out.write(frame)
                frame_count += 1

                # 计算剩余时间
                remaining = max(0, timeout - (time.time() - start_time))
                if frame_count % 30 == 0:
                    print(f"进度: {frame_count}/{target_frames} 帧 | 剩余: {remaining:.1f}秒")

            print(f"录制完成: {output_filename}")
            if 'out' in locals() and out.isOpened():
                out.release()
            return output_filename

        except Exception as e:
            print(f"录制失败: {str(e)}")
            if out.isOpened():
                out.release()
            return None
        finally:
            if 'out' in locals() and out.isOpened():
                out.release()
            # 保持摄像头开启状态
            if self.cap and self.cap.isOpened():
                self.cap.grab()  # 清空缓冲区
        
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