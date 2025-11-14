import random
import re
import subprocess
import threading
import uiautomator2 as u2
import os
import time
import math
from PIL import Image
import numpy as np


class UiAutomatorLib:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self,init_flag = True, device_serial= None):
        self.device = None
        if init_flag:
            self.u2_connect_device(device_serial)
            
    def u2_connect_device(self, device_serial=None):
        """
        连接到指定设备
        :param device_serial: 设备序列号，如果为None则连接默认设备
        """
        try:
            print(f"Start connect Device {device_serial} by uiautomator2...")
            if device_serial:
                self.device = u2.connect(device_serial)
            else:
                self.device = u2.connect()
            u2.debug = True
        except Exception as e:
            print(f"Connect failed: {e}")
            subprocess.run(["adb", "kill-server"])
            time.sleep(1)
            subprocess.run(["adb", "start-server"])
            self.device = u2.connect()  # Retry
            
    def check_u2_connection(self, device_serial=None):
        """检查uiautomator2连接状态"""
        try:
            ret = None
            if self.device is None:
                print("=== 尝试直接连接设备 ===")
                self.u2_connect_device(device_serial)
                
            ret = self.device.info  # 尝试获取设备信息
            if ret is None:
                self.u2_connect_device(device_serial)
                
            ret = self.device.info  # 尝试获取设备信息
            if ret is None:
                print("无法获取设备信息，uiautomator2连接失败！")
                return False
            else:
                print(f"设备信息: {self.device.info}")
                print(f"屏幕状态: {'开启' if self.device.info.get('screenOn') else '关闭'}")
                print(f"设备序列号: {self.device.serial}")
                # 尝试简单的UI操作
                current_app = self.device.app_current()
                print(f"当前应用: {current_app}")
                print("✅ uiautomator2连接正常")
                return True
        except Exception as e:
            print(f"❌ uiautomator2连接失败: {e}")
            return False
    def start_app(self, package_name):
        """
        启动指定应用
        
        :param package_name: 应用包名
        """
        try:
            self.device.app_start(package_name)
            print(f"成功启动应用: {package_name}")
        except Exception as e:
            print(f"启动应用失败: {e}")

    def stop_app(self, package_name):
        """
        停止指定应用
        
        :param package_name: 应用包名
        """
        try:
            self.device.app_stop(package_name)
            print(f"成功停止应用: {package_name}")
        except Exception as e:
            print(f"停止应用失败: {e}")

    
    def text_matchs(self, re_text):
        """
        试图寻找text和正则表达式匹配的元素
        :param text: 正则表达式
        """
        # 使用正则表达式匹配文本
        element = self.device(textMatches=re_text)  # 匹配文本
        if element.exists:
            print(f"目标文本: {re_text} 匹配成功")
            return True
        else:
            print(f"目标文本: {re_text} 匹配失败")
            return False

    def _wrapper_element_locator(self, locator):
        """
        解析元素定位器的格式，目前仅支持resourceId和Text
        
        :param locator: 元素定位器
        """
        if ":id" in locator:
            return self.device(resourceId = locator)
        else:
            return self.device(text = locator)

    def click_element(self, locator):
        """
        查找元素并点击
        
        :param locator: 元素定位器，如resourceId或text
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                element.click()
                print(f"成功点击元素: {locator}")
            else:
                print(f"元素不存在: {locator}")
        except Exception as e:
            print(f"点击元素失败: {e}")
    
    def reliable_click_element(self, locator, retries=2):
        """
        查找元素并点击
        
        :param locator: 元素定位器，如resourceId或text
        :param retries: 尝试次数
        """
        for attamp in range(retries):
            try:
                element = self._wrapper_element_locator(locator)
                if element.exists(timeout=2):
                    element.click()
                    print(f"成功点击元素: {locator}")
                else:
                    print(f"元素不存在: {locator}")

            except Exception as e:
                print(f"点击元素失败: {e}")
            time.sleep(0.3)
    
    def click_element_by_xpath(self, locator):
        """
        查找元素并点击
        
        :param locator: 元素定位器，如resourceId或text
        """
        try:
            self.device.xpath(locator).click()
            print(f"成功点击元素: {locator}")
        except Exception as e:
            print(f"点击元素失败: {e}")
    
    
    def get_element_text_by_xpath(self, locator):
        """
        find xpath locator and get correspond text
        
        :param locator: 元素定位器，xpath
        """
        try:
            txt = self.device.xpath(locator).get_text()
            print(f"get xpath: {locator} succeed!")
            return  txt
        except Exception as e:
            print(f"Fail to get text by xpath: {e}")
    
    def get_element_image_by_xpath(self, locator,img_name):
        """
        find xpath locator and get correspond text
        
        :param locator: 元素定位器，xpath:d.xpath('//*[@resource-id="com.android.systemui:id/layer_dialog"
        ]/android.widget.FrameLayout[1]/android.widget.FrameLayout[1]/android.widget.LinearLayout[1]/android.widget.ImageView[1]')

        """
        try:
            # 通过XPath查找图片控件
            image = self.device.xpath(locator).get()
            if image:
                # 打印属性
                print("Resource ID:", image.info["resourceName"])
                print("Content Desc:", image.info["contentDescription"])
                
                # 截取控件区域
                bounds = image.info["bounds"]
                screenshot = self.device.screenshot()
                cropped_img = screenshot.crop((bounds["left"], bounds["top"], bounds["right"], bounds["bottom"]))
                cropped_img.save(img_name + ".png")
            else:
                print("未找到图片控件")
        except Exception as e:
            print(f"Fail to get text by xpath: {e}")
    
    
    

    def random_click(self):
        """
        """
        x = random.randint(1, 1260)
        y = random.randint(1, 700)
        self.click_coordinate(x,y)
        time.sleep (0.5)


    def click_coordinate(self, x, y):
        """
        点击坐标
        
        :param x, y: 要点击的坐标
        """
        self.device.click(int(x), int(y))

    def long_click_element(self, locator, duration=1.0):
        """
        长按元素
        
        :param locator: 元素定位器，如resourceId或text
        
        :param duration: 长按持续时间，默认为1.0秒
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                element.long_click(duration=duration)
                print(f"成功长按元素: {locator}")
            else:
                print(f"元素不存在: {locator}")
        except Exception as e:
            print(f"长按元素失败: {e}")

    def swipe_coordinates(self, x1, y1, x2, y2, duration=0.1):
        """
        从 (x1, y1) 滑动到 (x2, y2)
        
        :param x1, y1: 要移动的初始坐标

        :param x2, y2: 初始坐标要移动到的位置
        
        :param duration: 长按持续时间，默认为0.1秒
        """
        self.device.swipe(int(x1), int(y1), int(x2), int(y2), float(duration))

    def slide_seekbar_to_position(self, locator, min_value, max_value, pos_value):
        """
        横向滑动滑动条到随机位置。
        滑块Cusor无法定位时，只能通过点击实现
        
        :param locator: Seekbar元素定位器，如resourceId
        
        :param min_value: Seekbar元素可以显示的最小值，比如1~8，那么这个值就是1
        
        :param max_value: Seekbar元素可以显示的最大值，比如1~8，那么这个值就是8
        
        :param pos_value: 滑动到要显示的值的位置，比如从1~8中选一个数
        """
        min_value = int(min_value)
        max_value = int(max_value)
        pos_value = int(pos_value)
        
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                bounds = element.info['bounds']
                x1, y1, x2, y2 = bounds['left'], bounds['top'], bounds['right'], bounds['bottom']
                delta = 15
                x1 = x1 + delta
                x2 = x2 - delta
                width = x2 - x1
                # if min_value <= 1:
                #     step = math.ceil(width / (max_value - min_value))
                # else:
                #     step = round(width / (max_value - min_value))
                step = width / (max_value - min_value)
                # print(f"step is: {step}")
                center_y = (y1 + y2) // 2
                if pos_value >= min_value and pos_value <= max_value:
                    delta_step = 0
                    # if pos_value >= 15 and pos_value < :
                    #     delta_step = 7
                    # elif pos_value >= 50:
                    #     delta_step = 13
                    # else:
                    #     delta_step = 17
                    self.device.click(x1 + delta_step + round(step * (pos_value - min_value)), center_y)
                    # print(f"成功点击元素: {locator}")
                else:
                    raise ValueError("要设置的位置数据错误")
            else:
                print(f"元素不存在: {locator}")
        except Exception as e:
            print(f"点击元素失败: {e}")

    def slide_seekbar_to_value(self, locator,  target_progress = 70):
        """
        横向滑动滑动条到对应位置。
        滑块Cusor无法定位时，只能通过点击实现
        
        :param locator: Seekbar元素定位器，如resourceId
        
        :param min_value: Seekbar元素可以显示的最小值，比如1~8，那么这个值就是1
        
        :param max_value: Seekbar元素可以显示的最大值，比如1~8，那么这个值就是8
        
        :param pos_value: 滑动到要显示的值的位置，比如从1~8中选一个数
        """
        # min_value = int(min_value)
        # max_value = int(max_value)
        # pos_value = int(pos_value)
        
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                bounds = element.info['bounds']  # 例如 [100, 500, 900, 600] (left, top, right, bottom)
                start_x = bounds['left']    # 起始点 X（稍微偏移避免边缘）
                end_x = bounds['right']     # 结束点 X
                y = (bounds['top'] + bounds['bottom']) // 2  # Y 轴中心

                # 滑动到指定进度（例如 70%）
                target_x = start_x + (end_x - start_x) * target_progress / 100
                # element.swipe(start_x, y, duration=0.5)  # 滑动操作
                # self.click_coordinate(target_x, y)  # 滑动操作
                # seekbar.drag_to(target_x, y, duration=0.5)  # 从当前位置拖拽到目标位置
                element.set_text(target_progress)
            else:
                print(f"元素不存在: {locator}")
        except Exception as e:
            print(f"点击元素失败: {e}")


    def input_text(self, locator, text):
        """
        查找元素并输入文本
        
        :param locator: 元素定位器，如resourceId或text
        
        :param text: 要输入的文本
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                element.set_text(text)
                print(f"成功输入文本: {text}")
            else:
                print(f"元素不存在: {locator}")
        except Exception as e:
            print(f"输入文本失败: {e}")

    def wait_for_element(self, locator, timeout=5):
        """
        等待元素出现
        
        :param locator: 元素定位器，如resourceId或text
        
        :param timeout: 超时时间，默认为3秒
        
        :return: 元素对象，如果超时返回None
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.wait(timeout=timeout):
                print(f"元素已出现: {locator}")
                return element
            else:
                print(f"元素未在{timeout}秒内出现: {locator}")
                return None
        except Exception as e:
            print(f"等待元素出现失败: {e}")
            return None

    def take_screenshot(self, dir_path):
        """
        截图并保存到指定路径
        
        :param dir_path: 截图要保存到的文件夹路径

        :return: 截图保存的完整路径名称
        """
        now = time.strftime("%m%d%H%M%S", time.localtime(time.time()))
        file_name = f"screenshot_{now}.png"
        try:
            if not os.path.exists(dir_path):
                os.makedirs(dir_path)
            screenshot_local_path = dir_path + file_name
            self.device.screenshot(screenshot_local_path)
            time.sleep(0.5)
            # print(f"截图已保存为: {screenshot_local_path}")
            return screenshot_local_path
        except Exception as e:
            print(f"截图失败: {e}")

    
    def get_image_by_id(self, locator, dir_path):
        """
        get image by id
        """
        try:
            now = time.strftime("%m%d%H%M%S", time.localtime(time.time()))
            file_name = f"screenshot_{now}.png"
            if not os.path.exists(dir_path):
                os.makedirs(dir_path)
            found_image = os.path.join(dir_path,file_name)
            # Find element by resource-id (e.g., "com.example:id/button")
            element = self.device(resourceId=locator)
            if element.exists:
                # Get element bounds (x1, y1, x2, y2)
                bounds = element.bounds()
                # array = np.zeros((5, 5))
                # full_img = Image.fromarray(array)
                # Take a full screenshot
                full_img = self.device.screenshot()  # May return PIL.Image or np.ndarray

                # Ensure full_img is a PIL Image
                if not hasattr(full_img, "crop"):
                    if isinstance(full_img, np.ndarray):
                        full_img = Image.fromarray(full_img)
                    else:
                        raise TypeError("Screenshot is not a PIL Image or NumPy array.")

                # Crop to the element's position
                cropped_img = full_img.crop(bounds) # type: ignore
                cropped_img.save(found_image)
                return  found_image
            else:
                print(f"Element: {locator} not found!")
                return None
        except Exception as e:
            print(f"Fail to get image by id: {e}")
            return None

    def is_element_exist(self, locator):
        """
        判断元素是否存在
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 存在返回True，否则返回False
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2): #在2s内出现
                print(f"元素存在:{locator}")
                return True
            else:
                print(f"元素不存在:{locator}")
                return False
        except Exception as e:
            print(f"判断元素存在失败: {e}")
            return False

    def get_element_text(self, locator):
        """
        获取元素的文本内容
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 元素的文本内容
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                text = element.get_text()
                print(f"元素的文本内容: {text}")
                return text
            else:
                print(f"元素不存在: {locator}")
                return None
        except Exception as e:
            print(f"获取元素文本内容失败: {e}")
            return None

    def get_element_text_and_match(self, locator,target_txt):
        """
        获取元素的文本内容并做比较
        :param locator: 元素定位器，如resourceId或text
        :param target_txt: 查找目标文本，作为pattern
        :return: boolean
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                text = element.get_text()
                print(f"元素的文本内容: {text}")
                # chinese_pattern =  '[\u4e00-\u9fff]+'
                # filteredtext = re.findall(chinese_pattern,text)
                # if not filteredtext:
                #     print(f"元素文本内容不含中文: {text}")
                #     return False
                # filteredtext = filteredtext.join(",")
                # pattern = re.compile(target_txt)
                if re.match(target_txt, text):
                    return True
                else:
                    print(f"元素文本内容不匹配: {text} != {target_txt}")
                    return False
            else:
                print(f"元素不存在: {locator}")
                return False
        except Exception as e:
            print(f"获取元素文本内容失败: {e}")
            return False

    def is_element_checked(self, locator):
        """
        获取元素的勾选状态
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 元素被选中返回True，否则返回False
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                checked = element.info['checked']
                print(f"元素的选中状态: {checked}")
                return checked
            else:
                print(f"元素不存在: {locator}")
                return False
        except Exception as e:
            print(f"获取元素选中状态失败: {e}")
            return False

    def get_child_elements(self, locator):
        """
        获取元素的子元素
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 子元素列表
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                children = element.child(index=0)
                print(f"获取到{len(children)}个子元素")
                return children
            else:
                print(f"元素不存在: {locator}")
                return []
        except Exception as e:
            print(f"获取子元素失败: {e}")
            return []


    def get_child_element_text(self, locator):
        """
        获取元素的子元素
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 子元素列表
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                second_item = element.child(className="android.widget.TextView")
                if second_item.exists:
                    print("Second wind speed item text:", second_item.get_text())
                else:
                    print("Second item not found!")
            else:
                print(f"元素不存在: {locator}")
                return []
        except Exception as e:
            print(f"获取子元素失败: {e}")
            return []

    def get_sibling_elements(self, locator):
        """
        获取元素的兄弟元素
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 兄弟元素列表
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                siblings = element.sibling()
                print(f"获取到{len(siblings)}个兄弟元素")
                return siblings
            else:
                print(f"元素不存在: {locator}")
                return []
        except Exception as e:
            print(f"获取兄弟元素失败: {e}")
            return []

    def get_element_description(self, locator):
        """
        获取元素的描述信息
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 元素的描述信息
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                description = element.info['contentDescription']
                print(f"元素的描述信息: {description}")
                return description
            else:
                print(f"元素不存在: {locator}")
                return None
        except Exception as e:
            print(f"获取元素描述信息失败: {e}")
            return None

    def get_element_class_name(self, locator):
        """
        获取元素的类名
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: 元素的类名
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2):
                class_name = element.info['className']
                print(f"元素的类名: {class_name}")
                return class_name
            else:
                print(f"元素不存在: {locator}")
                return None
        except Exception as e:
            print(f"获取元素类名失败: {e}")
            return None

    def get_seek_bar_range(self, locator):
        """
        获取seekbar 的range
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: tuple (cur, min, max)
        """
        try:
            seekbar = self._wrapper_element_locator(locator)
            if seekbar.exists(timeout=2):
                # 获取当前进度
                current_progress = seekbar.info

                # 获取最大值
                max_progress = seekbar.info["max"]

                # 获取最小值（通常为 0）
                min_progress = 0
                return (current_progress,min_progress,max_progress)
            else:
                print(f"元素不存在: {locator}")
                return None
        except Exception as e:
            print(f"获取Seekbar range 失败: {e}")
            return None
        
    def swipe_seek_bar(self, locator, direction, steps=5):  
        """
        swipe seek bar
        
        :param locator: 元素定位器，如resourceId或text
        :param direction: "left", "right", "up", "down"
        :param steps: 1 step =5ms
        
        :return: None
        """
        try:
            seekbar = self._wrapper_element_locator(locator)
            if seekbar.exists(timeout=2):
                # # 模拟滑动操作
                # bounds = seekbar.info["bounds"]
                # start_x = bounds["top"] + (bounds["bottom"] - bounds["top"]) // 2
                # start_y = bounds["left"] + 10
                # end_x = bounds["top"] - 10
                # end_y = start_y
                seekbar.swipe(direction,steps)
            else:
                print(f"元素不存在: {locator}")
                return None
        except Exception as e:
            print(f"获取元素失败: {e}")
            return None
    
    def is_element_clickable(self, locator):
        """
        判断元素是否存在
        
        :param locator: 元素定位器，如resourceId或text
        
        :return: True if clickable else False
        """
        try:
            element = self._wrapper_element_locator(locator)
            if element.exists(timeout=2): #在2s内出现
                element_info = element.info
                clickable = element_info['clickable']
                if clickable == True:
                    return True
                else:
                    return False
            else:
                print(f"元素不存在: {locator}")
                return False
        except Exception as e:
            print(f"Failed to geet element 'CLICKABLE' attribute: {e}")
            return False
    
    def dail_given_number (self, s):
        """
        dial by number list 
        
        :param s: number list (str)
        
        :return: 
        """
        numbers = [str(i) for i in range(1, 10)]
        words = ["one", "two", "three", "four", "five", 
                "six", "seven", "eight", "nine"]
        number_words = dict(zip(numbers, words))
        for i in s:
            locator = f"com.jh.btphone:id/{number_words[i]}"
            self.click_element(locator=locator) 
            time.sleep (0.5)

    def dump_current_xml(self):
        # 获取当前界面 XML
        xml = self.device.dump_hierarchy()
        # 保存到文件
        with open("ui_dump.xml", "w", encoding="utf-8") as f:
            f.write(xml)

    def get_airconditionar_windspeed(self,index=1):
        second_item = self.device.xpath(f'//*[@resource-id="com.android.car.carlauncher:id/rv_wind_speed"]/android.widget.TextView[{index}]')
        if second_item.exists:
            print("AC wind speed :", second_item.get_text())
            return second_item.get_text()
        else:
            print("AC wind speed not found!")
            return None

    def get_airconditionar_temp(self,index=1):
        second_item = self.device.xpath(f'//*[@resource-id="com.android.car.carlauncher:id/rv_me_temp"]/android.widget.TextView[{index}]')
        if second_item.exists:
            print("AC current temperature :", second_item.get_text())
            return second_item.get_text()
        else:
            print("AC current temperature not found!")
            return None
        
    def get_charg_remaing_time(self):
        '''
        Get hour and mins of remaing charing time as tuple
        return:  (hour,mins)
        '''
        try:
            locator = 'com.android.car.carlauncher:id/tv_charge_state_detail'
            element = self._wrapper_element_locator(locator)
            #剩余时间：65小时20分钟
            pattern = '剩余时间：(\d+)小时(\d+)分钟'
            if element.exists(timeout=2):
                text = element.get_text()
                hour = re.match(pattern,text).group(1)
                min = re.match(pattern,text).group(2)
                print (f'got remaing charing time hour:{hour}, min:{min}')
                return  hour,min
            else:
                print(f"元素不存在: {locator}")
                return []
        except Exception as e:
            print(f"获取子元素失败: {e}")
            return []
if __name__ == "__main__":
    # pass
    dev = UiAutomatorLib()
    dev.u2_connect_device('')
    dev.check_u2_connection()
    dev.get_element_image_by_xpath('com.bihu.carcontrol:id/seek_bar_driving','drvingenery')
    print(dev.get_airconditionar_windspeed(2))