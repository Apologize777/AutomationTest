
import os
from pathlib import Path
import pandas as pd
import numpy as np
from lxml import etree

abs_path = Path(__file__).parent.absolute()


def get_signal_name(sig:str)-> str:
    """get corresponding value at the same row

    Args:
        sig (str): CAN signal

    Returns:
        str: CAN signal name in Chinese
    """
    df = pd.read_excel(os.path.join(abs_path,"company_standard_output.xlsx"),sheet_name="Sheet1",usecols= 'A,B', header=0)
    row_idx, col_idx = np.where(df == sig)
    signal_name = df.loc[row_idx]["企标名称"]
    if len(signal_name):
        return signal_name.values[0]
    else:
        raise Exception(f"Can not find signal{sig}")

def main():
    print (f'current working path: {abs_path}')
    xml_file_lst = os.listdir("./Parsed")
    df = pd.read_excel(os.path.join(abs_path,"company_standard_output.xlsx"),sheet_name="Sheet1",usecols= 'A,B', header= 0)
    for xml_file in xml_file_lst:
        if not xml_file.endswith('.xvp'):
            continue
        new_xfile = os.path.join("Parsed",(xml_file.replace(".xvp","_chinese_named.xvp")))
        tree = etree.parse(os.path.join("Parsed",xml_file))
        root = tree.getroot()
        for s_grand_child in root.xpath("/Panel/Object/Object/Object"):
            # 查找 Location 属性节点,并修改
            t = s_grand_child.xpath('./Property[@Name="Text"]')
            if len(t)>0:
                txt = t[0].text
                if txt not in list(df['信号名称']):
                    continue
                row_idx, col_idx = np.where(df == txt)
                signal_name = df.loc[row_idx]["企标名称"].values[0]
                newname = f'{txt}\r\n{signal_name}'
                t[0].text = newname
        # append 新节点后保存到文件
        updated_xml = etree.tostring(tree, pretty_print=True, encoding='utf-8')
        with open(new_xfile, "wb") as f:
            f.write('<?xml version="1.0" encoding="utf-8"?>\n'.encode('utf-8'))
            f.write(updated_xml)    
if __name__ == "__main__":
    prase_excel()
    # main()