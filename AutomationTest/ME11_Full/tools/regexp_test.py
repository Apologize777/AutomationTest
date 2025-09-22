
import re
pattern = '[0-9]{1,3}\.[0-9]{1,1}MHz'
text = '107.6MHz'
print( re.match(pattern,text))