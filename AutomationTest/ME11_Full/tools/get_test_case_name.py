import os
from robot.api import TestSuiteBuilder

class TestUtils:
    def get_all_test_names(self, suite_path):
        suite = TestSuiteBuilder().build(suite_path)
        return [test.name for test in suite.tests]
    

if __name__ == '__main__':
    T = TestUtils()
    with open('all_test_names.text','a', encoding='utf-8') as f:
        for item in os.listdir('./testcase/NotDone'):
            f.write(item.rstrip('.robot'))
            f.write('\n')
            suite = './testcase/NotDone/' + item
            lst = T.get_all_test_names(suite)
            for name in lst:
                f.write(name)
                f.write('\n')