# coding=utf-8

import cv2
import numpy as np
import logging


class ImageCompare:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'  # RF中导入Lib时使用

    def __init__(self, logger=None):
        self.logger = logger if logger else logging.getLogger(self.__class__.__name__)

    def match_image(self, large_image, small_image, tolerance=0.98):
        """
        使用opencv的matchTemplate做图片匹配. 在large_image上找small_image
        注意：图片路径不能含有中文

        :param str large_image: 大图或者屏幕截图
        :param str small_image: 查找的小图片
        :param float tolerance: 查找结果容忍度，默认要大于0.98，但是可能有个别图形相似度比较低

        :return: 找到返回True，反之False
        """

        """
        # 根据网络上的介绍，固定使用该方法作为匹配算法:TM_CCOEFF_NORMED
        # 归一化的相关性系数匹配方法：正值表示匹配的结果较好，负值则表示匹配的效果较差，也是值越大，匹配效果也好。
        """
        
        method = cv2.TM_CCOEFF_NORMED

        large_image_frame = cv2.imread(large_image)
        small_image_frame = cv2.imread(small_image)

        if isinstance(large_image_frame, type(None)):
            print("主机截图未找到，请检查文件路径是否含有中文")
            raise Exception("主机截图未找到，请检查文件路径是否含有中文")

        if isinstance(small_image_frame, type(None)):
            print("目标图片未找到，请检查文件路径是否含有中文")
            raise Exception("目标图片未找到，请检查文件路径是否含有中文")
        
        # (w, h): small_image在large_image被找到的宽和高
        h, w = small_image_frame.shape[0:2]
        # large_image_frame_gray = cv2.cvtColor(large_image_frame, cv2.COLOR_BGR2GRAY)
        # small_image_frame_gray = cv2.cvtColor(small_image_frame, cv2.COLOR_BGR2GRAY)
        #result = cv2.matchTemplate(large_image_frame_gray, small_image_frame_gray, method)

        # Quit using BGRGRAY cause of Color image comparison needs
        result = cv2.matchTemplate(large_image_frame, small_image_frame, method)

        min_val, max_val, min_loc, max_loc = cv2.minMaxLoc(result)
        self.logger.info(f"min_val is: {min_val}, max_val is: {max_val}")
##        print(f"min_val is: {min_val}, max_val is: {max_val}")

        """
        # top_left: small_image在large_image被找到的左上角坐标(x1, y1)
        # max_val: 误差. 0~1. 越大表示相似度越高
        # 根据算法规则，背景光对比度大，取max_val匹配度最高，对应的坐标是max_loc
        """
##        if abs(min_val) < abs(max_val):
##            top_left = max_loc
##        else:  # 如果背光比较淡，对比度小，取min_val匹配度最高，对应的坐标是min_loc
##            top_left = min_loc
##            max_val = abs(min_val)

        top_left = max_loc

        bottom_right = (top_left[0] + w, top_left[1] + h)
        if max_val > float(tolerance): # 从测试结果来看，一般情况下的相似度都会大于0.97
            self.logger.info("Find small image x_coord: {}, y_coord: {}, width: {}, height: {}".format(top_left[0], top_left[1], w, h))
##            cv2.rectangle(large_image_frame, top_left, bottom_right, (0, 0, 255), 1)
##            # 在原始截图上标记目标图，Debug时注释，正式测试时可以放开
##            cv2.imwrite(large_image, large_image_frame)
            return True
        else:
            self.logger.info("Not find target image!")
            return False


if __name__ == '__main__':
   src_image = r"D:\ME11Smoke\screenshots\screenshot_0310151202.png"
   tar_image = r"D:\ME11Smoke\targetimages\PGearError.png"

   a = ImageCompare()

   ret = a.match_image(src_image, tar_image)
   print(ret)
