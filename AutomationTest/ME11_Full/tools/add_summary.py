import os
import time
from openpyxl import load_workbook
from openpyxl.utils.dataframe import dataframe_to_rows
import pandas as pd
output_path = 'results\B637_Full'
xls_file = 'D:\git_src\Gecko\AutomationTest\ME11_Full\ME11_B639_CDC_AutoTestReport_failed_cases_2025-07-17.xlsx'
new_xls_file = xls_file.replace('.xlsx', '_added_summary.xlsx')
# test_result_file = os.path.join(output_path,new_xls_file)
test_result_file = new_xls_file
def add_summary(xls_file=xls_file, output_path=output_path):
   
    wb = load_workbook(xls_file)
    # 初始化统计结果
    results = []
    failed_sig_lst = []
    # 遍历每个 sheet (round_0 ~ round_9)
    print(f'tring to add summary to test temp file: {xls_file}')
    for sheet_name in wb.sheetnames:
        
        df = pd.read_excel(xls_file, sheet_name=sheet_name)
        # testsuit_failed_sig_lst = ''
        testsuit_failed_sig_lst = []
        # 统计 Pass 和 Fail 的数量
        pass_count = (df["Fail Reason"] == "CDC").sum()
        fail_count = (df["Fail Reason"] == "TestCode").sum()
        
        # 计算百分比（避免除以零）
        total_relevant = pass_count + fail_count
        pass_percentage = (pass_count / total_relevant * 100) if total_relevant > 0 else 0.0
        
        # 保留2位小数
        pass_percentage = round(pass_percentage, 2)
        # 记录结果
        results.append({
            "Module": sheet_name,
            "Fail Count (CDC)": pass_count,
            "Fail Count (TestCode)": fail_count,
            "Total Fail Count": total_relevant,
            
        })

    # 创建统计结果的 DataFrame
    summary_df = pd.DataFrame(results)

    # 将结果写入 Excel 文件（新增 summary sheet）
    if "Summary" in wb.sheetnames:
        del wb["Summary"]  # 删除已存在的 summary sheet

    summary_sheet = wb.create_sheet("Summary")

    # 将 DataFrame 写入 sheet
    for r_idx, row in enumerate(dataframe_to_rows(summary_df, index=False, header=True), 1):
        for c_idx, value in enumerate(row, 1):
            summary_sheet.cell(row=r_idx, column=c_idx, value=value)

    # savefile to new name
    # file = file.replace('.xlsx','_' + time.strftime("%Y_%m_%d_%H%M", time.localtime()) +'.xlsx')
    wb.save(test_result_file)
    print(f'finished summary generation, saved summary to file: {test_result_file}')


if __name__ == "__main__":
    add_summary()