import os
import re
import subprocess
import sys
from xml.etree import ElementTree as ET
from lxml import etree
from pathlib import Path
import pandas as pd
ControlType_Count_map = {
    "GroupBoxControl":0,
    "RadioButtonControl":0,
    "ComboBoxControl":0,
    "StaticTextControl":0,
    "TrackBarControl556":0
}
def prase_xml(xml_file, grouplist,new_xfile, groupname):
    s = []
    notmatch_l = []
    
    # Parse XML
    print (f"prasing file :{xml_file}")
    tree = etree.parse(xml_file)
    root = tree.getroot()
    lastdeleted_flag = False
    prior_loc = "5,17"
    for s_grand_child in root.xpath("/Panel/Object/Object/Object"):
       
        parent = s_grand_child.getparent()
        '''
        print(etree.tostring(s_grand_child, pretty_print=True, encoding='unicode'))
        print("s_grand_child Attributes:", s_grand_child.attrib.keys()) 
        print("s_grand_child Element:", s_grand_child.tag)
        '''
        c = s_grand_child.xpath('./Property[@Name="SymbolConfiguration"]/text()')
        t = s_grand_child.xpath('./Property[@Name="Text"]/text()')

        if len(c) >0:
            signal = c[0].split(";")[-1]
            if signal not in grouplist:
                parent.remove(s_grand_child)
                s.append(f"SymbolConfiguration 的值为:{signal}\n")
                lastdeleted_flag = True
                # prior_loc = location_props[0].text
            else:
                # #替换先前元素的位置
                # temploc = location_props[0].text
                # location_props[0].text = prior_loc
                # prior_loc = temploc
                lastdeleted_flag = False
        elif len(t) >0:
            txt = t[0]
            if txt not in grouplist:
                #keep the node if it's a symble of an kept signal
                if  "_" not in txt and lastdeleted_flag == False:
                    continue
                parent.remove(s_grand_child)
                s.append(f"s_grand_child_text 的值为:{txt}\n")
                lastdeleted_flag = True
                # prior_loc = location_props[0].text
            else:
                # #替换先前元素的位置
                # temploc = location_props[0].text
                # location_props[0].text = prior_loc
                # prior_loc = temploc
                lastdeleted_flag = False
        else:
            notmatch_l.append(etree.tostring(s_grand_child, pretty_print=True, encoding='utf-8'))
    
    # 更新后的数据保存到文件
    updated_xml = etree.tostring(tree, pretty_print=True, encoding='utf-8')

    
    with open(new_xfile, "wb") as f:
        f.write(updated_xml)
    #write deleted signals 
    with open(f'{xml_file.replace(".xvp","")}_deleted_sigs.txt',"w") as f:
        for item in s:
            f.write (item)
    #write  not match nodes         
    with open(f'{xml_file.replace(".xvp","")}_notmatch_nodes.txt',"wb") as f:
        for item in notmatch_l:
            f.write (item)

def renew_max_control(controltype,count):
    ControlType_Count_map[controltype] = count
def mk_new_empty_xml(new_xml):

    # 创建根元素
    root = etree.Element("Panel")

    # 创建 ElementTree 对象
    tree = etree.ElementTree(root)

    # 写入文件
    tree.write(new_xml, pretty_print=True, encoding='unicode', xml_declaration=True)
def merge_xml(groupname):
    # abs_path = os.path.abspath(__file__)
    group_path = os.path.join(abs_path, groupname)
    group_xfile_path = os.path.join(abs_path, groupname, "parsedPannel")
    # new created xvp file
    new_xfile = os.path.join(group_path, f"{groupname}.xvp")
    if  os.path.exists(new_xfile):
        os.remove(new_xfile)
        
    #start parse default xvp file
    xml_file_lst = os.listdir(group_xfile_path)
    if not xml_file_lst[0].endswith('.xvp'):
        raise ValueError(f"There is none-xvp file in {group_xfile_path}, Please check!")
    
    tree = etree.parse(os.path.join(group_xfile_path,xml_file_lst[0]))
    root = tree.getroot()
    print (f'set {os.path.join(group_xfile_path,xml_file_lst[0])} as group {groupname}\'s default pannel')
    max_x = 0
    max_y = 0
        
    # search last node
    last_node =        root.xpath("/Panel/Object/Object/Object[last()]")[0]
    last_node_parent = root.xpath("/Panel/Object/Object")[0]

    #last node index 
    idx = last_node_parent.index(last_node)
    
    # get max x position 
    max_x = max_x + int(root.xpath('/Panel/Object/Property[@Name="Size"]/text()')[0].split(",")[0])
    max_y = max_y + int(root.xpath('/Panel/Object/Property[@Name="Size"]/text()')[0].split(",")[1])
    
    max_area_x = 100
    max_area_y = 100
    
    # get origional area x ,y 
    for sub_child in root.xpath("/Panel/Object/Object"):
        area_props = sub_child.xpath('./Property[@Name="Size"]') 
        #cal max size 
        max_area_x = int(area_props[0].text.split(",")[0])
        max_area_y = int(area_props[0].text.split(",")[1])
     

    for xml_file in xml_file_lst[1:]:
        
        print(f"start merging {xml_file} of group {groupname}")
        xml_file =os.path.join(group_xfile_path,xml_file)
        temp_tree = etree.parse(xml_file)
        temp_root = temp_tree.getroot()
        
        # refresh max_area x y:
        for sub_child in temp_root.xpath("/Panel/Object/Object"):
            area_props = sub_child.xpath('./Property[@Name="Size"]') 
            if area_props:
                area_x = int(area_props[0].text.split(",")[0])
                area_y = int(area_props[0].text.split(",")[1])
                if area_x > max_area_x:
                    max_area_x = area_x
                if area_y > max_area_y:
                    max_area_y = area_y
            else:
                raise ValueError("未找到 size 属性节点")
        
        # reclusive parse every nodes 
        for s_grand_child in temp_root.xpath("/Panel/Object/Object/Object"):
            parent = s_grand_child.getparent()

            print(f'node of {xml_file}  before changed:', etree.tostring(s_grand_child, pretty_print=True, encoding='unicode'))
            # 查找 Location 属性节点,并修改
            location_props = s_grand_child.xpath(".//Property[@Name='Location']")
            if location_props:
                old_x = int(location_props[0].text.split(",")[0])
                old_y = location_props[0].text.split(",")[1]
                new_x= old_x + max_x
                new_location = f"{new_x},{old_y}"
                # 修改 Location 属性的文本值
                location_props[0].text = new_location
            else:
                raise ValueError("未找到 Location 属性节点")
            #skip ccu idu send once
            t = s_grand_child.xpath('./Property[@Name="Text"]/text()')
            if len(t)>0:
                txt = t[0]
                if len(re.findall("X node",txt))> 0 or len(re.findall ("Event Timing", txt))> 0:
                    continue
            print(f'node of {xml_file} after changed:', etree.tostring(s_grand_child, pretty_print=True, encoding='utf-8'))
            last_node_parent.insert(idx +1, s_grand_child)  
            last_node = s_grand_child
            idx += 1
            print(f'node inserted to positon: {idx}')
        
        # update max x position after append all nodes of temp xml
        max_x = max_x + int(temp_root.xpath('/Panel/Object/Property[@Name="Size"]/text()')[0].split(",")[0])
        max_y = max_y + int(temp_root.xpath('/Panel/Object/Property[@Name="Size"]/text()')[0].split(",")[1])  

    # refreh area text and size
    for sub_child in root.xpath("/Panel/Object/Object"):
        t=  sub_child.xpath('./Property[@Name="Text"]') 
        t[0].text =  f'Signals of Message {groupname}'
        #cal max location 
        loc = sub_child.xpath('./Property[@Name="Size"]') 
        max_area_x = max_x + 210
        max_area_y = max_area_y + 30
        new_size = f"{max_area_x},{max_area_y}"
        loc[0].text = new_size
      
    # refresh tittle and retangel size
    for child in root.xpath("/Panel/Object"):
        child.attrib["ControlName"] = groupname
        size = child.xpath('./Property[@Name="Size"]') 
        #cal max location 
        max_retangel_x = max_area_x + 10
        max_retangel_y = max_area_y + 10
        new_size = f"{max_retangel_x},{max_retangel_y}"
        size[0].text = new_size



    # append 新节点后保存到文件
    updated_xml = etree.tostring(tree, pretty_print=True, encoding='utf-8')
    with open(new_xfile, "wb") as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n'.encode('utf-8'))
        f.write(updated_xml)    
    print (f'all group {groupname}\'s pannel file was merged as {new_xfile}')



def get_group_signals(groupname):
    # curdir = os.getcwd()
    df = pd.read_excel(os.path.join(abs_path,"ME11_TBOX.xlsx"),sheet_name=groupname,usecols='A')
    # return df.iloc[:,0]
    return df
def main():
    global  abs_path
    abs_path = Path(__file__).parent.absolute()
    print (f'current working path: {abs_path}')
    GroupName_MessageName_map ={
        'A0':['FCM_B_BAC','FCM_A_BAC'],
        'A1':['SCS_RiSwitchSts_BAC','SCS_LeSwitchSts_BAC','SRS_1_Status_BAC'],
        'A2':['HU_A_BAC','HU_B_BAC'],
        'A3':['CRRR_A_BAC'],
        'A4':['PP_InformAndStatus_BAC'],
        'A5':['EHB_B_BAC','EHB_A_BAC','ESC_A_BAC','ESC_7_FuncStatus_BAC','EPS_3_LatDrvAndEPSSts_BAC','EPS_2_StrWhlAng_BAC','EPS_1_Status_BAC'],
        'A6':['IPU_OBC_3_CP_CC_BAC','IPU_DCC_1_State_BAC','IPU_OBC_1_State_BAC','IPU_DCC_2_ChrgInValue_BAC','IPU_OBC_2_Inlet_BAC','IPU_OBC_4_state_BAC',],
        'A7':['BMS_1_MainState_BAC','BMS_2_BatState_BAC','BMS_3_DC_ChargeState_BAC','BMS_4_AC_ChargeState_BAC','BMS_10_DC_ChargeStates_BAC','BMS_5_BatTemp_BAC',\
              'BMS_6_DischrgRecup_BAC','BMS_8_TempVoltLimit_BAC','BMS_9_BattInfo_BAC','BMS_HMI_BAC'],
        'A8':['BMS_BEM_BAC','BMS_CEM_BAC','BMS_BST_BAC','BMS_CST_BAC'],
        'A9':['AC_ACStatuts_BAC','AC_3_State_BAC'],
        'AA':['BCM_B_Package_BAC','CCU_VehInfo_BAC'],
        'AB':['VCU_10_Torque_BAC','VCU_DispInfo_BAC','CCU_VehInfo_BAC','VCU_D_Status_BAC'],
    }
    for GroupName, msg_lst in GroupName_MessageName_map.items():
        grop_sig_list = list(get_group_signals(GroupName)['SignalName'].values)
        for msg in msg_lst:
            # xfile = os.path.join(abs_path,"../Panels_copy/Message TX BACCANFD_PPVCar CCU FCM_A_BAC.xvp")
            if msg.startswith("HU_") or msg.startswith("ICU_"):
                xfile_name = f"Message RX BACCANFD_PPVCar CCU {msg}.xvp"
            else:
                xfile_name = f"Message TX BACCANFD_PPVCar CCU {msg}.xvp"
            new_xfile_name = xfile_name.replace('.xvp', '_parsed.xvp')

            # xfile = abs_path / r'Panels_copy' / xfile_name
            xfile = os.path.join(abs_path, "Panels_copy", xfile_name)
            group_xml_path =  os.path.join(abs_path, GroupName,"parsedPannel")
            new_xfile = os.path.join( group_xml_path,new_xfile_name)

            if not os.path.exists(group_xml_path):
                os.makedirs(group_xml_path)
            #new_xfile = os.path.join(abs_path,"../Panels_copy/Message TX BACCANFD_PPVCar CCU FCM_A_BAC_updated.xvp")
            # new_xfile = os.path.join(abs_path,GroupName, "parsedPannel", new_xfile_name)
            #remove redundancy signals fromd origin pannel file
            prase_xml(xfile,grop_sig_list,new_xfile,GroupName)
        # group_xml = os.path.join(abs_path,f"../{GroupName}.xvp")
        merge_xml(GroupName)
        # subprocess.run(['start', '.'])

if __name__ == "__main__":
    main()
    # abs_path = Path(__file__).parent.absolute()
    # merge_xml('A7')