
import re
pattern = '剩余时间：(\d+)小时(\d+)分钟'
text = '剩余时间：65小时20分钟'
print( re.match(pattern,text).group(1))
print( re.match(pattern,text).group(2))