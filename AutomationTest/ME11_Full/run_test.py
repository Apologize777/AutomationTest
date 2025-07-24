import os
import signal
import sys
from robot import run
import shutil
import time
class TestRunner:
    def __init__(self):
        self.interrupted = False
        # 注册信号处理
        signal.signal(signal.SIGINT, self._handle_interrupt)
        signal.signal(signal.SIGTERM, self._handle_interrupt)

    def _handle_interrupt(self, signum, frame):
        """处理中断信号"""
        print("\n检测到中断信号，正在优雅地停止...")
        self.interrupted = True

    def run_multiple_tests(self, test_path, testcase_name, runs=3, output_base_dir="results"):
        """多次执行测试并生成独立报告
        
        Args:
            test_path (str): 测试套件路径
            runs (int): 执行次数
            output_base_dir (str): 结果输出基础目录
        """
        try:
            os.makedirs(output_base_dir, exist_ok=True)
            
            for i in range(1, runs + 1):
                # shutil.rmtree('./screenshots/')
                if self.interrupted:
                    print(f"测试执行被中断，已完成 {i-1} 次执行")
                    break
                str_time =  time.strftime("%Y_%m_%d_%H%M", time.localtime())
                output_dir = os.path.join(output_base_dir, f"run_{i}_{str_time}")
                print(f"\n开始第 {i}/{runs} 次执行，结果保存到: {output_dir}")
                
                # 执行测试
                run(test_path,
                    test = testcase_name,
                    outputdir=output_dir,
                    output=f'output_{i}.xml',
                    report=f'report_{i}.html',
                    log=f'log_{i}.html',
                    loglevel= 'DEBUG:INFO',
                    console='verbose',      # 增加控制台输出详细程度
                    stdout=sys.stdout,     # 确保输出到标准输出
                    stderr=sys.stderr,     # 确保错误输出到标准错误
                    consolecolors='ansi')
                
                print(f"第 {i} 次执行完成")
        
        except Exception as e:
            print(f"执行过程中发生错误: {str(e)}", file=sys.stderr)
            sys.exit(1)
        
        finally:
            if self.interrupted:
                print("\n测试执行已被用户中断")
            else:
                print(f"\n所有 {runs} 次执行已完成")

if __name__ == '__main__':
    # 使用示例
    runner = TestRunner()
    
    # 配置参数
    TEST_PATH = 'testcase\Performance\Perf_BTSwitch.robot'  # 替换为你的测试路径
    TEST_CASE = 'BTSwitchPressure_Random'  # 替换为你的测试用例名称
    RUN_TIMES = 3                         # 执行次数
    OUTPUT_DIR = 'results'                # 输出目录
    print(f"开始执行测试套件: {TEST_PATH}")
    print(f"将执行 {RUN_TIMES} 次，按CTRL+C可中断执行\n")
    
    runner.run_multiple_tests(
        test_path=TEST_PATH,
        testcase_name=TEST_CASE,
        runs=RUN_TIMES,
        output_base_dir=OUTPUT_DIR
    )