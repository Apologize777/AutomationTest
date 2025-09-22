import time
from robot.api import ExecutionResult
from openpyxl import Workbook

def export_failed_cases_to_excel(output_xml='', excel_file=''):
    result = ExecutionResult(output_xml)
    wb = Workbook()
    for suit in result.suite.suites:
        ws = wb.create_sheet(title=suit.name)
        # ws.append(["Test Case Name", "Status", "Message", "Fail Reason", "Comment", "BUG-ID"])
        ws.append(["Test Case Name", "Status", "Fail Reason", "Comment", "BUG-ID"])
        for test in suit.tests:
            if test.status == "FAIL":
                message = test.message if test.message else "No error message"
                ws.append([test.name, test.status])

    wb.save(excel_file)
    print(f"Failed cases exported to: {excel_file}")

if __name__ == "__main__":
    VERSION = "B655"
    date = time.strftime("%Y-%m-%d", time.localtime())
    export_failed_cases_to_excel('results\AutoTestReport_ME11_B655_Regression_2025-09-11_1405\merged.xml', f"ME11_{VERSION}_CDC_AutoTestReport_failed_cases_{date}.xlsx")