import os

# 获取当前脚本的绝对路径
current_file_path = os.path.abspath(__file__)
# 获取当前脚本所在的文件夹路径
current_dir = os.path.dirname(current_file_path)
# 获取上级文件夹路径
parent_dir = os.path.dirname(current_dir)


'''文件保存路径'''
# 车机截图
ScreenshotPath = parent_dir + "\\screenshots\\"

# 目标图片
TarImagePath = parent_dir + "\\targetimages\\"

# 车机日志
CaseLogsPath = parent_dir + "\\logs\\"

# dbc文件
DbcFilePath = parent_dir + "\\dbc\\ME11.dbc"
