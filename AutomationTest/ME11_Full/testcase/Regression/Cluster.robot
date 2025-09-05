*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC
Suite Teardown    Disconnect TSMaster
Default Tags      Cluster-EV48with
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Keywords ***

*** Test Cases ***

2.4.1 AEB状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    FCM_AEBS_Sts 0x0:系统初始化灯灭
    ${message}=    Generate Can Message By Signal Name    FCM_AEBS_Sts    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Off}    
    Should Not Be True    ${res}  
    
    Log    0x1:系统暂不可用点亮灯 ；文字提示：AEB系统关闭（A级，3秒后文字消失）
    ${message}=    Generate Can Message By Signal Name    FCM_AEBS_Sts    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s 
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    AEB系统关闭
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Off}
    Should Be True    ${res} 
    
    Log    0x2:系统关闭点亮灯；文字提示：AEB系统关闭（A级，3秒后文字消失）
    ${message}=    Generate Can Message By Signal Name    FCM_AEBS_Sts    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s 
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    AEB系统关闭
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Off}
    Should Be True    ${res}   
    
    ${value} =    Evaluate    random.randint(3,7)    random
    Log    ${value}
    Log    0x3~7:灭灯
    ${message}=    Generate Can Message By Signal Name    FCM_AEBS_Sts    ${value}    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Off}
    Should Not Be True    ${res}  

    Log    0xE：故障提醒点亮灯；文字提示：AEB系统故障（A级，3秒后文字消失）

    ${message}=    Generate Can Message By Signal Name    FCM_AEBS_Sts    14    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    AEB系统故障
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Error}
    Should Be True    ${res}  
    Sleep    2s

    Log    FCM节点丢失500ms 1.文本提示“辅助驾驶系统故障”，等级B.1 2.点亮灯 
    Delete Last Cyclic Can Message
    Sleep    3s
    ${res}=    Find Target Image    ${Img_AEBS_Ststus_Error}
    Should Be True    ${res}
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    辅助驾驶系统故障
    should Be True    ${res}

    [Teardown]    Stop All Signals And Stop Logcat

2.4.2. AEB车道线
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    左右车道线未被有效识别
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    0    FCM_TrackingR    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_FCM_TrackingNone}    
    Should Be True    ${res}  

    Log    右车道线被有效识别
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    0    FCM_TrackingR    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_FCM_TrackingR}    
    Should Be True    ${res}  

    Log    左车道线被有效识别
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    1    FCM_TrackingR    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_FCM_TrackingL}    
    Should Be True    ${res}  

    Log    左右车道线被有效识别
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    1    FCM_TrackingR    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_FCM_TrackingLR}    
    Should Be True    ${res}  

    [Teardown]    Stop All Signals And Stop Logcat

2.4.3.1 车道偏离预警（LDW）
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    左偏离报警
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    1    FCM_TrackingR    1    FCM_LDW_L    1    FCM_LDW_R    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    ${Img_SpdLineLeft_Id}    
    Should Be True    ${res}  

    Log    右偏离报警
    ${message}=    Generate Can Message By Signal Name    FCM_TrackingL    1    FCM_TrackingR    1    FCM_LDW_L    0    FCM_LDW_R    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    ${Img_SpdLineRight_Id}    
    Should Be True    ${res}  
    [Teardown]    Stop All Signals And Stop Logcat

2.4.3.2 LDW系统状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    指示灯： 显示黄色常 文字提示：车道偏离系统关闭（A级，3秒后文字消失）
    ${message}=    Generate Can Message By Signal Name    FCM_LDW_Sts    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    ${value}=    Evaluate    random.randint(1,2)    random
    ${message}=    Generate Can Message By Signal Name    FCM_LDW_Sts    ${value}    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    车道偏离系统关闭    
    Should Be True    ${res}  
    ${res}=    Find Target Image    ${Img_LDW_Status_0x1}
    Should Be True    ${res}
    Sleep    3s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    车道偏离系统关闭    
    Should Not Be True    ${res}  
    
    Log    指示灯：显示黄色常亮;文字提示：车道偏离系统故障（A级，3秒后文字消失）
    ${message}=    Generate Can Message By Signal Name    FCM_LDW_Sts    14    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    车道偏离系统故障    
    Should Be True    ${res}  
    ${res}=    Find Target Image    ${Img_LDW_Status_0xe}
    Should Be True    ${res}
    Sleep    3s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    车道偏离系统故障    
    Should Not Be True    ${res}  

    [Teardown]    Stop All Signals And Stop Logcat


2.4.4.1 前碰撞预警（FCW）
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    二轮车紧急制动：前方车模：红色；红色扇形距离闪烁提醒;小图标+红色文本提示：碰撞危险，自动紧急制动！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   9  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    碰撞危险，自动紧急制动！
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_FCW_FrontMotoRed}
    Should Be True    ${res}
    
    Log    RCW二级预警：前方车模：红色；灰色扇形距离闪烁提醒；小图标+橙色文本提示：前方车辆，碰撞危险！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   8  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，碰撞危险！ 
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_FCW_FrontMotoRed}
    Should Be True    ${res}
    
    Log    RCW一级预警：前方车模：白色；灰色扇形距离闪烁提醒；蓝色文本提示：前方车辆，请保持安全距离！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   7  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，请保持安全距离！  
    Should Be True    ${res} 
    ${res}=    Find Target Image    ${Img_FCW_FrontMotoWhite}
    Should Be True    ${res}
    
    Log    行人紧急制动：前方行人：不显示；红色扇形距离闪烁提醒；小图标+红色文本提示：“碰撞危险，自动紧急制动！”
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   6  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    碰撞危险，自动紧急制动！  
    Should Be True    ${res}  
    
    Log    PCW二级预警：前方行人：不显示；灰色扇形距离闪烁提醒;小图标+橙色文本提示：“前方行人，碰撞危险！”
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   5  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方行人，碰撞危险！  
    Should Be True    ${res}  
    
    Log    PCW一级预警：前方行人：不显示；灰色扇形距离闪烁提醒;蓝色文本提示：“前方行人，请保持安全距离人！”
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   4  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方行人，请保持安全距离人！  
    Should Be True    ${res}  
    
    Log    AEB紧急制动：前方车模：红色;红色扇形距离闪烁提醒;小图标+红色文本提示：碰撞危险，自动紧急制动！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   3  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    碰撞危险，自动紧急制动！  
    Should Be True    ${res}  
    ${res}=    Find Target Image    ${Img_FCW_FrontCarRed}
    Should Be True    ${res}
    
    Log    FCW二级预警：前方车模：红色；灰色扇形距离闪烁提醒；小图标+橙色文本提示：前方车辆，碰撞危险！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   2  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，碰撞危险！  
    Should Be True    ${res}  
    ${res}=    Find Target Image    ${Img_FCW_FrontCarRed}
    Should Be True    ${res}
    
    Log    FCW一级预警;前方车模：白色灰色扇形距离闪烁提醒;蓝色文本提示：前方车辆，请保持安全距离！
    ${message}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   1  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，请保持安全距离！    
    Should Be True    ${res}  
    ${res}=    Find Target Image    ${Img_FCW_FrontCarWhite}
    Should Be True    ${res}

    [Teardown]    Stop All Signals And Stop Logcat

2.4.4.2 AEB目标状态-车辆目标距离
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    车辆目标距离
    ${value}=    Evaluate    random.randint(1,250)    random
    ${message}=    Generate Can Message By Signal Name    FCM_RelVeh_Dis   ${value}  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_FCM_RelVeh_Dis_Id}
    Should Be Equal As Strings    ${res}    ${value}m 
    
    Log    车辆目标距离
    ${value}=    Evaluate    random.randint(1,250)    random
    ${message}=    Generate Can Message By Signal Name    FCM_RelVeh_Dis   0  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_FCM_RelVeh_Dis_Id}
    Should Not Be True    ${res}
    
    [Teardown]    Stop All Signals And Stop Logcat

2.4.5.1 交通标识识别（TSR）-限速标识识别
    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    00xFF无效时图标内显示--
    ${message}=    Generate Can Message By Signal Name    FCM_SLIF_Value    255  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Wait For Element    ${Txt_FCM_SpdLimit_Id}
    ${res}=    Get Element Text    ${Txt_FCM_SpdLimit_Id}
    Should Be Equal As Strings    ${res}    -- 
    
    Log    图标闪烁（频率同提示音），直到限速解除或未超速
    ${value}=    Evaluate    random.randint(1,254)    random
    ${message}=    Generate Can Message By Signal Name    FCM_SLIF_Value    ${value}  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Wait For Element    ${Txt_FCM_SpdLimit_Id}
    ${res}=    Get Element Text    ${Txt_FCM_SpdLimit_Id}
    Should Be Equal As Strings    ${res}    ${value} 
    
    Log    解除限速FCM_SLIF_Value0x1~0xFF→FCM_SLIF_Value0x0取消限速指示灯显示5秒后隐藏
    ${message}=    Generate Can Message By Signal Name    FCM_SLIF_Value    0 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_FCM_SLIF_Cancel}
    Should Be True    ${res}

    [Teardown]    Stop All Signals And Stop Logcat

2.4.5.2 交通标识识别（TSR）-限高标识识别
    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    0xFF无效时图标内显示--
    ${message}=    Generate Can Message By Signal Name    FCM_HLI_Value    25.5  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Wait For Element    ${Txt_FCM_HighLimit_Id}
    ${res}=    Get Element Text    ${Txt_FCM_HighLimit_Id}
    Should Be Equal As Strings    ${res}    -- 
    
    Log   仪表显示限高指示灯，常亮
    ${value}=    Evaluate    round(random.randint(10,99)*0.1,2)    random
    # ${display_value}=    Evaluate    '{.1f}'.format(str(${value}))
    Log    期望显示限高值为${value}m
    ${message}=    Generate Can Message By Signal Name    FCM_HLI_Value    ${value}  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Wait For Element    ${Txt_FCM_HighLimit_Id}
    ${res}=    Get Element Text    ${Txt_FCM_HighLimit_Id}
    Should Be Equal As Strings    ${res}    ${value}m 
    
    Log   最大值显示9.9，超过显示--
    ${value}=    Evaluate    random.randint(100,254)*0.1    random
    ${message}=    Generate Can Message By Signal Name    FCM_HLI_Value    ${value}  
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Wait For Element    ${Txt_FCM_HighLimit_Id}
    ${res}=    Get Element Text    ${Txt_FCM_HighLimit_Id}
    Should Be Equal As Strings    ${res}    -- 
    
    Log    取消限高提示FCM_HLI_Value0x0~0xFF→FCM_HLI_Value0x0限高指示灯消失
    ${message}=    Generate Can Message By Signal Name    FCM_HLI_Value    0 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Wait For Element    ${Txt_FCM_HighLimit_Id}
    Should Be True    ${res} is None

    [Teardown]    Stop All Signals And Stop Logcat


2.4.6 摄像头&雷达标定

    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    0x0：Uncalibrated 无提示
    ${message}=    Generate Can Message By Signal Name    FCM_Ext_CalibrationStatus    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Is Element Exist    前智能相机未标定
    Should Not Be True    ${res}  

    Log    0x1：Uncalibrated（未校准）提示“前智能相机未标定”，跟随信号显示，至少显示3秒
    ${message}=    Generate Can Message By Signal Name    FCM_Ext_CalibrationStatus    1   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Is Element Exist    前智能相机未标定
    Should Be True    ${res}  

    Log    0x0：Uncalibrated 无提示
    ${message}=    Generate Can Message By Signal Name    FCM_FRM_CalibrationStatus    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Is Element Exist    前毫米波雷达未标定
    Should Not Be True    ${res}  

    Log    0x1：Uncalibrated（未校准）提示“前毫米波雷达未标定 ”，跟随信号显示，至少显示3秒
    ${message}=    Generate Can Message By Signal Name    FCM_FRM_CalibrationStatus    1   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Is Element Exist    前毫米波雷达未标定
    Should Be True    ${res}  

    [Teardown]    Stop All Signals And Stop Logcat

2.5.1 仪表报警优先级AEB>FCW
    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    CREAT FCW message
    ${message1}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   2    FCM_AEBS_Sts    0
    Log    CREAT AEB+FCW message
    ${message2}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   2    FCM_AEBS_Sts    1    
    ${message3}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   1    FCM_AEBS_Sts    1    
    Send Tsmaster Can Message Cyclic    ${message1[0]}    ${message1[1]}    ${message1[2]}    ${message1[3]}
    Sleep    1s
    Log    FCW二级预警：前方车模：红色；灰色扇形距离闪烁提醒；小图标+橙色文本提示：前方车辆，碰撞危险！
    # ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，碰撞危险！  
    # Should Be True    ${res}  
    # ${res}=    Find Target Image    ${Img_FCW_FrontCarRed}
    # Should Be True    ${res}

    Log    AEB优先级高于FCW预警，若预警周期未结束时，AEB到来，优先响应AEB周期；
    Send Tsmaster Can Message Cyclic    ${message2[0]}    ${message2[1]}    ${message2[2]}    ${message2[3]}
    Log    0x1:系统暂不可用点亮灯 ；文字提示：AEB系统关闭（A级，3秒后文字消失）
    Sleep    0.5s 
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    AEB系统关闭
    Should Be True    ${res}    AEB预警未抢占FCW预警
    Sleep    4s
    
    Log    再次触发AEB预警
    Send Tsmaster Can Message Cyclic    ${message1[0]}    ${message1[1]}    ${message1[2]}    ${message1[3]}
    Sleep    0.5s
    Send Tsmaster Can Message Cyclic    ${message2[0]}    ${message2[1]}    ${message2[2]}    ${message2[3]}
    Sleep    1s

    # ${res}=    Find Target Image    ${Img_FCW_FrontCarRed}
    # Should Not Be True    ${res}   

    Log    AEB预警不应被FCW抢占
    Log    触发FCW 一级预警
    Send Tsmaster Can Message Cyclic    ${message3[0]}    ${message3[1]}    ${message3[2]}    ${message3[3]}
    Sleep    1s
    ${res1}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，请保持安全距离！    
    ${res2}=    Find Target Image    ${Img_FCW_FrontCarWhite}
    Should Not Be True    ${res1}    AEB预警被FCW抢占
    Should Not Be True    ${res2}    AEB预警被FCW抢占

    [Teardown]    Stop All Signals And Stop Logcat

2.5.2 仪表报警优先级FCW2>FCW1
    [Setup]    Start Capture Logs And Set System PowerMode On    
    
    Log    FCW二级预警高于FCW一级，若FCW一级周期未结束时，FCW二级到来，优先响应FCW二级预警周期
    ${message1}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   1  
    ${message2}=    Generate Can Message By Signal Name    FCM_ColWarnLevel   2  
    Send Tsmaster Can Message Cyclic    ${message1[0]}    ${message1[1]}    ${message1[2]}    ${message1[3]}
    Sleep    0.5s
    Log    FCW一级预警;前方车模：白色灰色扇形距离闪烁提醒;蓝色文本提示：前方车辆，请保持安全距离！
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，请保持安全距离！    
    Should Be True    ${res}  
    # ${res}=    Find Target Image    ${Img_FCW_FrontCarWhite}
    # Should Be True    ${res}

    Log    FCW二级预警：前方车模：红色；灰色扇形距离闪烁提醒；小图标+橙色文本提示：前方车辆，碰撞危险！
    Send Tsmaster Can Message Cyclic    ${message2[0]}    ${message2[1]}    ${message2[2]}    ${message2[3]}
    Sleep    0.5s
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    前方车辆，碰撞危险！  
    Should Be True    ${res}    FCW一级预警未被二级预警抢占
    # ${res}=    Find Target Image    ${Img_FCW_FrontCarRed}
    # Should Be True    ${res}    FCW一级预警未被二级预警抢占

    [Teardown]    Stop All Signals And Stop Logcat
