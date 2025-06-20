
import math

class Common:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def __init__(self):
        pass
    def evaluate_temperature (self, temp: float = 0.0):
        temp_abs = math.fabs(temp)
        fractional_part,integer_part =    math.modf(temp_abs)
        fractional_part = float('{:.2f}'.format(fractional_part))
        if fractional_part>=0.0 and fractional_part<=0.2:
            fractional_part = 0.0
        elif fractional_part>=0.3 and fractional_part<=0.7:
            fractional_part = 0.5
        else:
            fractional_part = 1.0
        if temp < 0:
            t = 0.0 - (fractional_part + float(integer_part))
            return '{}℃'.format(t)
        else:
            t = fractional_part + float(integer_part)
            return '{}℃'.format(t)
        
    def get_iterable_data (self, iter_item, index):
        return iter_item[index]
    
    def round_traditional(self, n, decimals=0):
        epsilon = 1e-10  # 防止浮点误差
        return int(round(n + epsilon, decimals))
    
if __name__ == "__main__":
    b = Common()
    print(b.round_traditional(10.5,0))