import os
import shutil
from robot.api import ExecutionResult

def run_tests():
    # 第一次执行
    # os.system("robot --outputdir first_run testcase/Regression")
    
    # 解析失败用例
    result = ExecutionResult("./output.xml")
    failed_tests = [test.name for test in result.suite.tests if test.status == "FAIL"]
    
    if not failed_tests:
        print("所有用例通过，无需重试")
        return
    
    # 重试失败用例
    retry_cmd = f"robot --outputdir retry_run --test {' --test '.join(failed_tests)} testcase/Regression"
    os.system(retry_cmd)
    
    # 合并报告
    os.system("rebot --outputdir merged --merge ./output.xml retry_run/output.xml")

if __name__ == "__main__":
    run_tests()