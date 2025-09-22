from robot.api import ExecutionResult, ResultWriter
def find_suite_by_path(suite, path_parts):
    """递归查找子套件"""
    if not path_parts:
        return suite
    for child in suite.suites:
        if child.name == path_parts[0]:
            return find_suite_by_path(child, path_parts[1:])
    return None
def generate_individual_reports(input_file='output.xml'):
    result = ExecutionResult(input_file)
    
    # 定义要提取的子套件路径
    suite_paths = [
        'Perf AirConditioner & Perf VehicleControl & Regression.Perf AirConditioner',
        'Perf AirConditioner & Perf VehicleControl & Regression.Perf VehicleControl',
        'Perf AirConditioner & Perf VehicleControl & Regression.Regression'
    ]
    
    for path in suite_paths:
        # 查找套件
         # 分割路径
        parts = path.split('.')
        # 查找套件
        suite = find_suite_by_path(result.suite, parts)
        if suite:
            # 生成报告
            base_name = path.split('.')[-1]
            ResultWriter(suite).write_results(
                output=f"{base_name}_output.xml",
                report=f"{base_name}_report.html",
                log=f"{base_name}_log.html"
            )
            print(f"Generated reports for: {base_name}")
        else:
            print(f"Suite not found: {path}")

if __name__ == '__main__':
    generate_individual_reports()