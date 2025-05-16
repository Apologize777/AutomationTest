*** Settings ***
Documentation     巡航控制功能
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      ADAS
Resource          ../resources/CommonUsed.robot
Resource          ../resources/CanCommunication.robot

*** Keywords ***
Clear ACC System Fault
    Log    Clear ACC System Fault by send frame 0x175 FCM_A_Chksum1 and 0x193 CRRR_A_Chksum1    console=yes
    ${message}=    Generate Can Message By Signal Name    FCM_A_Chksum1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_A_Chksum1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

*** Test Cases ***
1.1.1 功能状态指示灯提示-ACC
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    2    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    显示灰色,ACC待激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x2}
    Should Be True    ${ret}    
    Log    send adas FCM_AccModeHMI 0x1 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    1    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    无显示图标,ACC不可激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x2}
    Should Not Be True    ${ret}   
    Log    send adas FCM_AccModeHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    显示绿色,ACC已激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x3}
    Should Be True    ${ret} 
    Log    send adas FCM_AccModeHMI 0x4 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    4    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    显示绿色,ACC已激活，跟停等待
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x4}
    Should Be True    ${ret}    
    Log    send adas FCM_AccModeHMI 0x6 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    6    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    显示绿色,ACC已激活，ACC已激活，跟停可确认起步
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x6}
    Should Be True    ${ret}    
    Log    send adas FCM_AccModeHMI 0x7 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    7    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    显示黄色:ACC功能故障
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x7}
    Should Be True    ${ret}
    Log    send adas FCM_AccModeHMI 0x0 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    0    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    无显示图标
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x7}
    Should Not Be True    ${ret}                 
    [Teardown]    Stop All Signals And Stop Logcat

1.1.2 功能状态指示灯提示-LCC
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_ActDrvAsstStsHMI 0x1 cyclically    INFO 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    1    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    LCC可激活
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x1}
    Should Be True    ${ret}    
    Log    send adas FCM_ActDrvAsstStsHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    2    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    LCC已激活
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x2}
    Should Be True    ${ret}    
    Log    send adas FCM_ActDrvAsstStsHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    3    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    LCC受抑制，无显示图标
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x2}
    Should Not Be True    ${ret} 
    Log    send adas FCM_ActDrvAsstStsHMI 0x4 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    4    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    LCC故障
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x4}
    Should Be True    ${ret}    
    # Log    send adas FCM_ActDrvAsstStsHMI 0x7 cyclically 
    # ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    7    FCM_vSetDis    109    FCM_AccModeHMI    5
    # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    1s
    # Log    ACC灯为绿色，LCC灯为灰色，横向干预(转向盘闪烁2Hz)
    # ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x4}
    # Should Be True    ${ret}
    Log    send adas FCM_ActDrvAsstStsHMI 0x0 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    0    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    显示黄色:ACC功能故障
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x2}
    Should Not Be True    ${ret}                 
    [Teardown]    Stop All Signals And Stop Logcat

1.1.3 功能状态指示灯提示-信号消失指示灯则立即消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_ActDrvAsstStsHMI 0x1 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstStsHMI    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    LCC可激活
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x1}
    Should Be True    ${ret}    
    stop_tsmaster_cyclic_can_message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_FCM_ActDrvAsstStsHMI_0x1}
    Should Not Be True    ${ret}    
    Log    send adas FCM_AccModeHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示灰色,ACC待激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x2}
    Should Be True    ${ret}    
    stop_tsmaster_cyclic_can_message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x2}
    Should Not Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat
1.2.1 目标车速显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    set ACC Cruising Speed Invalid
    ${message}=    Generate Can Message By Signal Name    FCM_vSetDis    14    FCM_AccModeHMI    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_ACC_CruisingSpeed_Invalid}
    Should Be True    ${ret}    
    Log    set ACC Cruising Speed valid
    ${message}=    Generate Can Message By Signal Name    FCM_vSetDis    109    FCM_AccModeHMI    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    显示绿色,ACC已激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x3}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat
    
1.2.2 目标车速显示-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    set ACC Cruising Speed Invalid
    ${message}=    Generate Can Message By Signal Name    FCM_vSetDis    14    FCM_AccModeHMI    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_ACC_CruisingSpeed_Invalid}
    Should Be True    ${ret}    
    Log    set ACC Cruising Speed valid
    ${message}=    Generate Can Message By Signal Name    FCM_vSetDis    109    FCM_AccModeHMI    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    显示绿色,ACC已激活
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x3}
    Should Be True    ${ret}    
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_FCM_AccModeHMI_0x3}
    Should Not Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

1.3.1 车间时距显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_TauGapSet    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_1}
    Should Not Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_TauGapSet    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_1}
    Should Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    4    FCM_TauGapSet    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_3}
    Should Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    5    FCM_TauGapSet    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_2}
    Should Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    6    FCM_TauGapSet    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_4}
    Should Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    6    FCM_TauGapSet    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_4}
    Should Not Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat
       
1.3.2 车间时距显示-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_TauGapSet    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_1}
    Should Not Be True    ${ret}    
    Log    时距显示仅在调节时调出弹窗，连续调节时，弹窗保持内容根据信号跳变 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_TauGapSet    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    显示1段
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_1}
    Should Be True    ${ret}    
    stop_tsmaster_cyclic_can_message  
    Sleep    2s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_1}
    Should Not Be True    ${ret}    
    Log    弹窗都最多显示3s 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    4    FCM_TauGapSet    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    3s
    ${ret}=    Find Target Image    ${Img_FCM_TauGapSet_3}
    Should Not Be True    ${ret}  
    [Teardown]    Stop All Signals And Stop Logcat

1.4.1 主目标显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    #D档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${i}    IN RANGE    1    16
        Log    设置target${i}为主目标 
        ${message}=    Generate Can Message By Signal Name    FCM_TarObjACC    ${i}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1
        FOR    ${j}    IN RANGE    1    4
            ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp${i}    ${j}    FCM_ObjLatDst${i}    0    FCM_ObjLgtDst${i}    10 
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1
            ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_${j}}
            Should Be True    ${ret}    
        END   
    END 
    [Teardown]    Stop All Signals And Stop Logcat

1.4.2 主目标显示-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    #D档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    设置target1为主目标 
    ${message}=    Generate Can Message By Signal Name    FCM_TarObjACC    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    1    FCM_ObjLatDst1    0    FCM_ObjLgtDst1    10 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_1}
    Should Be True    ${ret} 
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    #D档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_1}
    Should Not Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat

1.5.1 ACC激活
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    ${ret}=    Find Target Image    ${Img_ACC_Active_Front_Blue}
    Should Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat

1.5.2 ACC激活-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x3 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    3    FCM_vSetDis    109
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    ${ret}=    Find Target Image    ${Img_ACC_Active_Front_Blue}
    Should Be True    ${ret}   
    Log    信号消失指示灯河蓝色条则立即消失
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_ACC_Active_Front_Blue}
    Should Not Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat

1.6.1 LCC激活
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_ActDrvAsstStsHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    LCC激活时，车道线显示为蓝色   
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    1    FCM_RiLineColorFct    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    1    FCM_RiLineTyp    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_LCC_Active_Lane_Blue}
    Should Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat

1.6.2 LCC激活-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_ActDrvAsstStsHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    LCC激活时，车道线显示为蓝色   
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    1    FCM_RiLineColorFct    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    1    FCM_RiLineTyp    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_LCC_Active_Lane_Blue}
    Should Be True    ${ret}   
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_LCC_Active_Lane_Blue}
    Should Not Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat

1.7.1 不可激活提示    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    分别设置不可激活原因12~1，优先级由低到高，1为最高
    Log   不可激活原因设为12   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    12
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_Wheel}
    Should Be True    ${ret}
    Log   不可激活原因设为10   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    10
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_VehSpd}
    Should Be True    ${ret}
    Log   不可激活原因设为8   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    8
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    Should Be True    ${ret}
    ${ret}=   get element text      ${Txt_ACC_Active_Fail_Reason_ID}
    Should Be Equal    ${ret}   ${Txt_ACC_Active_Fail_Reason_SystemError}
    Log   不可激活原因设为7-系统故障，优先级高于一般提示，显示5s 
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Is Element Exist   ${Txt_ACC_Active_Fail}
    Should Be True    ${ret}
    ${ret}=   get element text      ${Txt_ACC_Active_Fail_Reason_ID}
    Should Be Equal    ${ret}   ${Txt_ACC_Active_Fail_Reason_SystemError}
    Sleep    5s
    Log   不可激活原因设为6   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_HDCOpen}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    Sleep    2s
    Log   不可激活原因设为5   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_ESPClosed}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    Sleep    2s
    Log   不可激活原因设为4   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_HandBrake}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    Sleep    2s
    Log   不可激活原因设为3  
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_NoneD}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    Sleep    2s
    Log   不可激活原因设为2   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_Belt}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    Sleep    2s
    Log   不可激活原因设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASNotAvlReas    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Active_Fail}
    ${ret2}=   Text Matchs    ${Txt_ACC_Active_Fail_Reason_Door}
    Should Be True    ${ret}
    Should Be True    ${ret2}
    [Teardown]    Stop All Signals And Stop Logcat

1.8.1 巡航功能退出提示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    分别设置不可激活原因13~1，优先级由低到高，1为最高
    Log   退出原因设为13   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    13
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    Log   退出原因设为11   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    11
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   get element text      ${Txt_ADAS_Quit_Reason_ID}
    Should Be Equal    ${ret}   ${Txt_ACC_Quit_Reason_SystemError}
    Sleep    3s
    Log   退出原因设为10
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    10  
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_VehSpd}
    Should Be True    ${ret}
    Log   退出原因设为9
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    9  
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_AccelPadle}
    Should Be True    ${ret}
    Log   退出原因设为8   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    8
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_HandBrake}
    Should Be True    ${ret}
    Sleep    3s
    Log   退出原因设为7   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${ret}=   Is Element Exist   ${Txt_ACC_Quit_Prompt}
    Sleep    0.5
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_NoneD}
    Should Be True    ${ret}
    Log   退出原因设为6   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_Door}
    Should Be True    ${ret}
    Log   退出原因设为5   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_Belt}
    Should Be True    ${ret}
    Log   退出原因设为4   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_Brake}
    Should Be True    ${ret}
    Log   退出原因设为2   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_Car_Slip}
    Should Be True    ${ret}
    Sleep    3s
    Log   退出原因设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Reason_ESC_Off}
    Should Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat
    
1.8.2 巡航功能退出提示-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    分别设置退出原因13~1，优先级由低到高，1为最高
    Log    弹窗都最多显示3s
    ${message}=    Generate Can Message By Signal Name    FCM_ADASQuitReas    11
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Text Matchs    ${Txt_ACC_Quit_Prompt}
    Should Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat

1.9.1 工作中提示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    分别设置工作中状态6~1
    Log   工作中状态设为6   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASDrvrReq    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Is Element Exist    ${Txt_ACC_Work_State_0x6}
    Should Be True    ${ret}
    Log   工作中状态设为5   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASDrvrReq    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=   get element text    ${Txt_ADAS_Work_State_ID}
    Should Be Equal    ${ret}    ${Txt_ACC_Work_State_0x5}
    Log   工作中状态设为2   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASDrvrReq    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    ${ret}=   Text Matchs    ${Txt_ACC_Work_State_0x2_1}
    Should Be True    ${ret}
    ${ret}=   Text Matchs    ${Txt_ACC_Work_State_0x2_2}
    Should Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat

1.9.2 工作中提示-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    分别设置工作中状态6~1
    Log   工作中状态设为6   
    ${message}=    Generate Can Message By Signal Name    FCM_ADASDrvrReq    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Is Element Exist    ${Txt_ACC_Work_State_0x6}
    Should Be True    ${ret}
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_Work_State_0x6}
    Should Not Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat
    
1.10.1 接管类型等级
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log   接管类型设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_ACCTakeOverReq    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Is Element Exist    ${Txt_ACC_TakeOver_Req}
    Should Be True    ${ret}
    Log   接管类型设为0   
    ${message}=    Generate Can Message By Signal Name    FCM_ACCTakeOverReq    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log   接管类型设为3   
    ${message}=    Generate Can Message By Signal Name    FCM_TJATakeoverReq    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=   Is Element Exist    ${Txt_ACC_TakeOver_Req}
    Should Be True    ${ret}
    Log   接管类型设为2   
    ${message}=    Generate Can Message By Signal Name    FCM_TJATakeoverReq    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=   Is Element Exist    ${Txt_TJAT_TakeOver_Req_0x2}
    Should Be True    ${ret}
    Log   接管类型设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_TJATakeoverReq    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=   Is Element Exist    ${Txt_TJAT_TakeOver_Req_0x1}
    Should Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat

1.10.2 接管类型等级-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log   接管类型设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_ACCTakeOverReq    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=   Is Element Exist    ${Txt_ACC_TakeOver_Req}
    Should Be True    ${ret}
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_TakeOver_Req}
    Should Not Be True    ${ret}
    Clear ACC System Fault
    Log   接管类型设为1   
    ${message}=    Generate Can Message By Signal Name    FCM_TJATakeoverReq    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=   Is Element Exist    ${Txt_TJAT_TakeOver_Req_0x1}
    Should Be True    ${ret}
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_TJAT_TakeOver_Req_0x1}
    Should Not Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat

1.11.1 超越提醒（预留）
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    踩加速踏板系统无法减速
    ${ret}=    Is element Exist    ${Txt_ACC_Pormpt_0x5}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

1.11.2 超越提醒（预留）-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log    踩加速踏板系统无法减速
    ${ret}=    Is element Exist    ${Txt_ACC_Pormpt_0x5}
    Should Be True    ${ret}   
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_Pormpt_0x5}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
    
1.12.1 跟停倒计时和驶离提醒
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x4 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log   跟停倒计时
    ${ret}=    Is element Exist    ${Txt_ACC_Pormpt_0x4}
    Should Be True    ${ret}   
    Log    驶离提醒 
    ${message}=    Generate Can Message By Signal Name    FCM_ACCStart    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s 
    Log   驶离提醒
    ${ret}=    Is element Exist    ${Txt_ACC_Start_Pormpt_0x1}
    Should Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat
      
1.12.2 跟停倒计时和驶离提醒-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_AccModeHMI 0x4 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log   跟停倒计时
    ${ret}=    Is element Exist    ${Txt_ACC_Pormpt_0x4}
    Should Be True    ${ret} 
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_Pormpt_0x4}
    Should Not Be True    ${ret}   
    Clear ACC System Fault
    Log    驶离提醒 
    ${message}=    Generate Can Message By Signal Name    FCM_ACCStart    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s 
    Log   驶离提醒
    ${ret}=    Is element Exist    ${Txt_ACC_Start_Pormpt_0x1}
    Should Be True    ${ret}   
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_Start_Pormpt_0x1}
    Should Not Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat
       
1.13.1 性能极限提醒
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_Laterallimit 0x1 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_Laterallimit    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log   请立即接管车辆
    ${ret}=    Is element Exist    ${Txt_ACC_Laterallimit_Pormpt_0x1}
    Should Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat
      
1.13.2 性能极限提醒-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_Laterallimit 0x4 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_Laterallimit    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1s
    Log   请立即接管车辆
    ${ret}=    Is element Exist    ${Txt_ACC_Laterallimit_Pormpt_0x1}
    Should Be True    ${ret}  
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=   Is Element Exist    ${Txt_ACC_Laterallimit_Pormpt_0x1} 
    Should Not Be True    ${ret}   
    [Teardown]    Stop All Signals And Stop Logcat
  
1.14.1 LCC车道线显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    send adas FCM_ActDrvAsstSts 0x2 cyclically    INFO 
    # ${message}=    Generate Can Message By Signal Name    FCM_ObjLgtDst1    1
    # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    左侧车道线点亮
    ${ret}=    Find Target Image    ${Img_ACC_Left_Lane_Highlight}
    Should Be True    ${ret}    
    ${message}=    Generate Can Message By Signal Name    FCM_ActDrvAsstSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineColorFct    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineTyp    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    右侧车道线点亮
    ${ret}=    Find Target Image    ${Img_ACC_Right_Lane_Highlight}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

1.15.1 前向目标输出显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    1）显示4条车道线，3条车道，车道为固定宽度 
    Log    只支持直线车道线显示，当车辆转弯时（方向盘转角信号＞45°），车道线和目标物隐藏显示（待定）
    LOG    EPS_SteerWheelAngle> 45，显示右转车模图；
    LOG    EPS_SteerWheelAngle< -45，显示左转车模图。
    [Teardown]    Stop All Signals And Stop Logcat
  
1.15.2.1 车道线显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    1    FCM_RiLineTyp    1    FCM_LeLeLineTyp    1    FCM_RiRiLineTyp    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    4车道线-实线  
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_Solid}
    Should Be True    ${ret}  
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    2    FCM_RiLineTyp    2    FCM_LeLeLineTyp    2    FCM_RiRiLineTyp    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    4车道线-虚线 
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_Dash}    0.95
    Should Be True    ${ret}  
    
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    3    FCM_RiLineTyp    3    FCM_LeLeLineTyp    3    FCM_RiRiLineTyp    3    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    4车道线-道路边界 
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_RoadEdge}
    Should Be True    ${ret}    
    
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    0    FCM_RiLineTyp    0    FCM_LeLeLineTyp    0    FCM_RiRiLineTyp    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    4车道线-无车道线 
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_RoadEdge}
    Should Not Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

1.15.2.2 车道线显示-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    1    FCM_RiLineTyp    1    FCM_LeLeLineTyp    1    FCM_RiRiLineTyp    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    4车道线-实线  
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_Solid}
    Should Be True    ${ret} 
    STOP Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_ACC_4_Lane_Solid}
    Should Not Be True    ${ret}  
    [Teardown]    Stop All Signals And Stop Logcat

1.15.3 目标类型显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    #D档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${i}    IN RANGE    1    16
        Log    设置target${i}为主目标 
        ${message}=    Generate Can Message By Signal Name    FCM_TarObjACC    ${i}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1
        FOR    ${j}    IN RANGE    1    4
            ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp${i}    ${j}    FCM_ObjLatDst${i}    0    FCM_ObjLgtDst${i}    10 
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1
            ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_${j}}
            Should Be True    ${ret}    
        END   
    END 
    [Teardown]    Stop All Signals And Stop Logcat

1.15.4 目标横纵向距离
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    设置target1为主目标 
    ${message}=    Generate Can Message By Signal Name    FCM_TarObjACC    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    lOG    设置target1 位置为6.4,0（左，最近）
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    1    FCM_ObjLatDst1    6.4    FCM_ObjLgtDst1    0 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_left_nearest}
    Should Be True    ${ret}   
    lOG    设置target1 位置为-6.4,120(右，最远)
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    1    FCM_ObjLatDst1    -6.4    FCM_ObjLgtDst1    120 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_ACC_ObjTyp_right_farthest}
    Should Be True    ${ret}     
    [Teardown]    Stop All Signals And Stop Logcat
    
2.1.1 前碰撞预警
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    前向预警激活 
    ${message}=    Generate Can Message By Signal Name    FCM_PCWPreWarn    1    FCM_TarObjACC    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # set target1 as main target:RED CAR
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    1    FCM_ObjLatDst1    0    FCM_ObjLgtDst1    10 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_main_target_RED_CAR}
    Should Be True    ${ret}    
    # set target1 as main target:RED TRUCK
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    2    FCM_ObjLatDst1    0    FCM_ObjLgtDst1    10 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_main_target_RED_TRUCK}
    Should Be True    ${ret}    
    # set target1 as main target:RED TRUCK
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    3    FCM_ObjLatDst1    0    FCM_ObjLgtDst1    10 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_main_target_RED_Motorcycle}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

2.1.2 前碰撞预警-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    前向预警激活 
    ${message}=    Generate Can Message By Signal Name    FCM_PCWPreWarn    1    FCM_TarObjACC    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # set target1 as main target:RED CAR
    ${message}=    Generate Can Message By Signal Name    FCM_ObjTyp1    1    FCM_ObjLatDst1    0    FCM_ObjLgtDst1    10 
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Find Target Image    ${Img_main_target_RED_CAR}
    Should Be True    ${ret}    
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_main_target_RED_CAR}
    Should Not Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat

       
2.2.1 自动紧急制动
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    自动紧急制动激活 
    ${message}=    Generate Can Message By Signal Name    FCM_AEBRecReq    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Auto_Emergency_Brake}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat
      
2.2.2 自动紧急制动-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    自动紧急制动激活 
    ${message}=    Generate Can Message By Signal Name    FCM_AEBRecReq    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Auto_Emergency_Brake}
    Should Be True    ${ret}
    Stop Tsmaster Cyclic Can Message    
    Set System PowerMode On
    ${ret}=    Is Element Exist    ${Txt_ACC_Auto_Emergency_Brake}
    Should Not Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat
       
2.3.1 车道偏离预警
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    左侧车道偏离预警激活 
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    3    FCM_RiLineTyp    3    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Is Element Exist    ${Txt_LCC_Off_Lane_Warning}
    Should Be True    ${ret}    
    ${ret}=    Find Target Image    ${Img_LCC_Off_LaneLineNoticeLeft}
    Should Be True    ${ret} 
    Log    右侧车道偏离预警激活 
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineColorFct    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    3    FCM_RiLineTyp    3    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Is Element Exist    ${Txt_LCC_Off_Lane_Warning}
    Should Be True    ${ret}    
    ${ret}=    Find Target Image    ${Img_LCC_Off_LaneLineNoticeRight}
    Should Be True    ${ret}    
    [Teardown]    Stop All Signals And Stop Logcat
       
2.3.2 车道偏离预警-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    左侧车道偏离预警激活 
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineTyp    3    FCM_RiLineTyp    3    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    ${ret}=    Is Element Exist    ${Txt_LCC_Off_Lane_Warning}
    Should Be True    ${ret}    
    ${ret}=    Find Target Image    ${Img_LCC_Off_LaneLineNoticeLeft}
    Should Be True    ${ret} 
    Stop Tsmaster Cyclic Can Message   
    Set System PowerMode On
    Sleep   0.5 
    ${ret}=    Is Element Exist    ${Txt_LCC_Off_Lane_Warning}
    Should Not Be True    ${ret}
    ${ret}=    Find Target Image    ${Img_LCC_Off_LaneLineNoticeLeft}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
       
2.3.4.1 车道偏离预警-系统状态提醒-LDW
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    LDW standby 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    1    FCM_LDWSetFb    1    FCM_LKASetFb    1        FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    长亮绿灯
    ${ret}=    Find Target Image    ${Img_LDW_standby_Green}
    Should Be True    ${ret} 
    Log    LDW passive 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    2    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    长亮灰灯
    ${ret}=    Find Target Image    ${Img_LDW_passive_Gray}
    Should Be True    ${ret} 
    Log    LDW active 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    3    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    长亮绿灯
    ${ret}=    Find Target Image    ${Img_LDW_active_Green}
    Should Be True    ${ret} 

    Log    LDW fb off 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    3    FCM_LDWSetFb    0    FCM_LKASetFb    1    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 

    Log    LDW off 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    0    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 

    Log    LDW Failure 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    4    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
       
2.3.4.2 车道偏离预警-系统状态提醒-LKA
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    LKA fb off 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    3    FCM_LDWSetFb    1    FCM_LKASetFb    0    FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 
    Log    LKA off 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    3    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 
    Log    LKA failure 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    3    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
       
2.3.4.3 车道偏离预警-系统状态提醒-ELK
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    ELK error 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    6    FCM_LDWSetFb    1    FCM_LKASetFb    1    FCM_LKASts    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    FCM_ELKSts    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    黄色灯
    ${ret}=    Find Target Image    ${Img_ACC_Lan_Orange}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.3.4.4 车道偏离预警-系统状态提醒-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    LDW standby 
    ${message}=    Generate Can Message By Signal Name    FCM_LDWSts    1    FCM_LDWSetFb    1    FCM_LKASetFb    1        FCM_LKASts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name        FCM_ELKSts    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    长亮绿灯
    ${ret}=    Find Target Image    ${Img_LDW_standby_Green}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Sleep    1s
    Set System PowerMode On
    Sleep    0.5
    ${ret}=    Find Target Image    ${Img_LDW_standby_Green}
    Should Not Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat
      
2.4.1.1 车道纠偏辅助-功能激活
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    左侧车道纠偏辅助-功能激活 
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    左侧车道纠偏激活
    ${ret}=    Find Target Image    ${Img_lane_line_notice_left}
    Should Be True    ${ret} 
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Left_Lane_Active}
    Should Be True    ${ret} 
    Log    右侧车道纠偏辅助-功能激活 
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineColorFct    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    右侧车道纠偏激活
    ${ret}=    Find Target Image    ${Img_lane_line_notice_right}
    Should Be True    ${ret} 
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Right_Lane_Active}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.4.1.2 车道纠偏辅助-功能激活-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    左侧车道纠偏辅助-功能激活 
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    左侧车道纠偏激活
    ${ret}=    Find Target Image    ${Img_lane_line_notice_left}
    Should Be True    ${ret} 
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Left_Lane_Active}
    Should Be True    ${ret} 
    Log    信号消失指示灯则立即消失
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    Sleep    0.5
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Left_Lane_Active}
    Should Not Be True    ${ret} 
    ${ret}=    Find Target Image    ${Img_lane_line_notice_left}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.4.4 车道纠偏辅助-脱手报警
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    脱手报警激活
    ${message}=    Generate Can Message By Signal Name    FCM_AudioWarnHandsOff    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    脱手报警激活
    ${ret}=    Find Target Image    ${Img_LKA_Hand_On_Wheel_Warning}
    Should Be True    ${ret} 
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Hand_On_Wheel_Warning}
    Should Be True    ${ret} 
    STOP Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_LKA_Hand_On_Wheel_Warning}
    Should Not Be True    ${ret} 
    ${ret}=    IS ELEMENT EXIST    ${Txt_LKA_Hand_On_Wheel_Warning}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.4.5 车道纠偏辅助-功能持续介入报警
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    功能持续介入报警激活
    ${message}=    Generate Can Message By Signal Name    FCM_LKA_AudioWarning    1
    Send Tsmaster Can Message    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    check audio warning
    [Teardown]    Stop All Signals And Stop Logcat
      
2.5.1 紧急车道保持  
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    #FCM_LeLineColorFct=0x4: ELK function line & FCM_ELKLeftMode=0x3：Oncoming时
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    4    FCM_ELKLeftMode    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    功能激活-左前来车
    ${ret}=    Find Target Image    ${Img_ELK_Front_Left}
    Should Be True    ${ret} 
    #FCM_RiLineColorFct=0x4: ELK function line & FCM_ELKRightMode=0x3：Oncoming时
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineColorFct    4    FCM_ELKRightMode    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    功能激活-右前来车
    ${ret}=    Find Target Image    ${Img_ELK_Front_Right}
    Should Be True    ${ret} 
    #FCM_LeLineColorFct=0x4: ELK function line & FCM_ELKLeftMode=0x2：Overtaking时
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    4    FCM_ELKLeftMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    功能激活-左后来车
    ${ret}=    Find Target Image    ${Img_ELK_Rear_Left}
    Should Be True    ${ret} 
    #FCM_RiLineColorFct=0x4: ELK function line & FCM_ELKRightMode=0x2：Overtaking时
    ${message}=    Generate Can Message By Signal Name    FCM_RiLineColorFct    4    FCM_ELKRightMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    功能激活-右后来车
    ${ret}=    Find Target Image    ${Img_ELK_Rear_Right}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.5.2 紧急车道保持-信号丢失  
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    #FCM_LeLineColorFct=0x4: ELK function line & FCM_ELKLeftMode=0x3：Oncoming时
    ${message}=    Generate Can Message By Signal Name    FCM_LeLineColorFct    4    FCM_ELKLeftMode    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    功能激活-左前来车
    ${ret}=    Find Target Image    ${Img_ELK_Front_Left}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_ELK_Front_Left}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat
      
2.6 盲区监测 
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    plese check manually
    [Teardown]    Stop All Signals And Stop Logcat

2.7.1 开门预警-右侧-D档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    set vehicle speed 3km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    3    ESC_VehicleSpeedV    1
    Log    Set gear position to D
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+右侧门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_2_Red_GearD}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+副驾门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_2_Red_GearD}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+副驾门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_2_Red_GearD}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.7.2 开门预警-左侧-D档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    set vehicle speed 3km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    3    ESC_VehicleSpeedV    1
    Log    Set gear position to D
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧显示为黄色效果2. 左侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Left_Lelvel_1_Yellow}
    Should Be True    ${ret} 

    # ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    0.5
    # Log    1.车膜左侧显示为黄色效果2. 左侧道路黄色箭头指示显示
    # ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_2_Red_GearD}
    # Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.主驾门显示为红色效果+打开状态2.左侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_Left_Lelvel_2_Red_GearD}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.7.3 开门预警-左右两侧-D档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    set vehicle speed 3km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    3    ESC_VehicleSpeedV    1
    Log    Set gear position to D
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果+主驾门、右侧门打开状态2.左侧、右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁 2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁 2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果2.主驾门、副驾门显示为打开状态 3.左侧、右侧路面上红色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果2.主驾门、副驾门、侧门显示为打开状态3.左侧、右侧路面上红色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧黄色效果2.左侧、右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_LR_Lelvel_1_Yellow_D}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示 2.车膜右侧红色效果+右侧门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧黄色效果2.左侧、右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_LR_Lelvel_1_Yellow_D}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示 2.车膜右侧红色效果+副驾门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示2.车膜右侧红色效果+副驾门、右侧门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_DoorClosed}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Left_Lelvel_1_Yellow}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.7.4 开门预警-右侧-P档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    Set gear position to P
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow_GearP}
    Should Be True    ${ret} 
    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow_GearP}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow_GearP}
    Should Be True    ${ret} 

    Log    Set Door opened
    ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1    BCM_DoorAjarSta_FR    1    BCM_DoorAjarSta_RR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+右侧门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_R_Red_DoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+副驾门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_R_Red_DoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    0    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜右侧红色效果+副驾门和右侧门打开状态2.右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_R_Red_DoorOpened}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.7.5 开门预警-左侧-P档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    Set gear position to P
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧显示为黄色效果2. 左侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Left_Lelvel_1_Yellow_GearP}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧显示为黄色效果2. 左侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Left_Lelvel_1_Yellow_GearP}
    Should Be True    ${ret} 

    Log    Set Door opened
    ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1    BCM_DoorAjarSta_FR    1    BCM_DoorAjarSta_RR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.主驾门显示为红色效果+打开状态2.左侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_FL_Lelvel_2_Red_DoorOpening}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.7.6 开门预警-左右两侧-P档
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    Set gear position to P
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧黄色效果2.左侧、右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_LR_Lelvel_1_Yellow_P}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧黄色效果2.左侧、右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_LR_Lelvel_1_Yellow_P}
    Should Be True    ${ret}  

    Log    Set Door opened
    ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1    BCM_DoorAjarSta_FR    1    BCM_DoorAjarSta_RR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果+主驾门、右侧门打开状态2.左侧、右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorOpened_P}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁 2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DriverDoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    1    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁 2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DriverDoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果2.主驾门、副驾门显示为打开状态 3.左侧、右侧路面上红色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorOpened_P}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧、右侧红色效果2.主驾门、副驾门、侧门显示为打开状态3.左侧、右侧路面上红色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Red_DoorOpened_P}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    2    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧红色效果+主驾门打开状态+左侧路面上红色箭头闪烁2.车膜右侧黄色效果+右侧路面上黄色箭头指示
    ${ret}=    Find Target Image    ${Img_DOWW_L_Red_R_Yellow_DriverDoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    0    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示 2.车膜右侧红色效果+右侧门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_RR_DoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示 2.车膜右侧红色效果+副驾门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_RR_DoorOpened}
    Should Be True    ${ret} 

    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFL    1    CRRR_DOWWarnFR    2    CRRR_DOWWarnRR    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    1.车膜左侧黄色效果+左侧路面上黄色箭头指示2.车膜右侧红色效果+副驾门、右侧门打开状态+右侧路面上红色箭头闪烁
    ${ret}=    Find Target Image    ${Img_DOWW_L_Yellow_R_Red_RR_DoorOpened}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

# 2.7.7 开门预警-车速大于5
#     [Setup]    Start Capture Logs And Set System PowerMode On
#     clear ACC System Fault
#     Log    set vehicle speed 3km/h
#     ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    3    ESC_VehicleSpeedV    1
#     Log    Set gear position to D
#     ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
#     send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
#     ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFR    1
#     send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
#     Sleep    0.5
#     Log    车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
#     ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
#     Should Be True    ${ret} 
#     Log    set vehicle speed 6km/h
#     ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    6    ESC_VehicleSpeedV    1
#     send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
#     Sleep    0.5
#     Log    不显示黄色效果
#     ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
#     Should Not Be True    ${ret} 
#     [Teardown]    Stop All Signals And Stop Logcat

2.7.8 开门预警-信号丢失

    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    Log    set vehicle speed 3km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    3    ESC_VehicleSpeedV    1
    Log    Set gear position to D
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_DOWWarnFR    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    车膜右侧显示为黄色效果2. 右侧道路黄色箭头指示显示
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
    Should Be True    ${ret} 
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    Log    信号消失则触发效果立即消失
    ${ret}=    Find Target Image    ${Img_DOWW_Right_Lelvel_1_Yellow}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.8.1 后碰撞预警

    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    CRRR_RCW_Warning    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    仪表场景重构界面车正后方，红色波纹显示直到解除
    ${ret}=    Is Element Exist    ${Txt_RCW_level_2}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.8.2 后碰撞预警-信号丢失

    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    CRRR_RCW_Warning    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    仪表场景重构界面车正后方，红色波纹显示直到解除
    ${ret}=    Is Element Exist    ${Txt_RCW_level_2}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Is Element Exist    ${Txt_RCW_level_2}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.9.1 后部穿行预警-左侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    lOG    Set gear position to R
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Left    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从左向右箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_left}
    Should Be True    ${ret} 
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Left    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从左向右箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_left}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.9.2 后部穿行预警-右侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    lOG    Set gear position to R
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Right    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Be True    ${ret} 
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Right    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.9.3 后部穿行预警-两侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    lOG    Set gear position to R
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Left    2    CRRR_RCTA_Warn_Right    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Be True    ${ret} 
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_left}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.9.4 后部穿行预警-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    lOG    Set gear position to R
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Right    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.9.5 后部穿行预警-非倒挡
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    lOG    Set gear position to R
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_Warn_Right    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Be True    ${ret} 
    lOG    Set gear position to D
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${ret}=    Find Target Image    ${Img_RCTA_car_reverse_warning_right}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.10.1 限速提醒
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    FCM_TSRSpdLim    0    FCM_TSRSpdLimWarn    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${ret}=    Find Target Image    ${Img_TSRSpdLimit_1}
    Sleep    1s
    Should Not Be True    ${ret} 
    FOR    ${i}    IN RANGE    1    31
        ${message}=    Generate Can Message By Signal Name    FCM_TSRSpdLim    ${i}    FCM_TSRSpdLimWarn    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    0.5
        Log    识别到限速牌时，仪表常亮显示
        ${ret}=    Find Target Image    ${Img_TSRSpdLimit_${i}}
        Should Be True    ${ret} 
    END
    ${message}=    Generate Can Message By Signal Name    FCM_TSRSpdLim    31    FCM_TSRSpdLimWarn    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    Log    警告图标+从右向左箭头动态显示+视频对应区域红色效果闪烁（8Hz）
    ${ret}=    Find Target Image    ${Img_TSRSpdLimit_30}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.10.2 限速提醒-信号消失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    FCM_TSRSpdLim    1    FCM_TSRSpdLimWarn    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5
    ${ret}=    Find Target Image    ${Img_TSRSpdLimit_1}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Find Target Image    ${Img_TSRSpdLimit_1}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.11.1.1 节点丢失故障提示
    [Setup]    Start Capture Logs And Set System PowerMode On
    ${ret}=    Is Element Exist    ${Txt_ACC_System_Error}
    Should Be True    ${ret} 
    clear ACC System Fault
    ${ret}=    Is Element Exist    ${Txt_ACC_System_Error}
    Should Not Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    # 0x193 节点消失
    ${message}=    Generate Can Message By Signal Name    FCM_A_Chksum1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_System_Error}
    Should Be True    ${ret} 
    stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    # 0x175 节点消失
    ${message}=    Generate Can Message By Signal Name    CRRR_A_Chksum1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_System_Error}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.11.2.1 摄像头故障
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    # 红色弹窗：前挡风玻璃摄像头功能受限
    ${message}=    Generate Can Message By Signal Name    FCM_FaultTextInfo    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_Camera_restrained}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 

    # 红色弹窗：前挡风玻璃摄像头故障
    ${message}=    Generate Can Message By Signal Name    FCM_FaultTextInfo    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_Camera_error}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 

    # 红色弹窗：前挡风玻璃摄像头被遮挡
    ${message}=    Generate Can Message By Signal Name    FCM_FaultTextInfo    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_Camera_covered}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    
    [Teardown]    Stop All Signals And Stop Logcat

2.11.2.2 摄像头故障-信号丢失
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    # 红色弹窗：前挡风玻璃摄像头功能受限
    ${message}=    Generate Can Message By Signal Name    FCM_FaultTextInfo    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    0.5
    ${ret}=    Is Element Exist    ${Txt_ACC_Camera_restrained}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.11.3.1 雷达故障
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    # 红色弹窗：后左方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerFailure    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    sleep    2
    # 红色弹窗：后右方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerFailure    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    3
    ${ret}=    get_element_text_and_match    ${Txt_ADAS_Fault_Reason_ID}    ${Txt_ACC_Redar_Error_RR}
    # ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RR}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    sleep    2
    # 红色弹窗：后方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerFailure    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_R}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    sleep    2
    # 红色弹窗：后左方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerBlindness    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    sleep    2
    # 红色弹窗：后右方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerBlindness    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    2
    ${ret}=    get_element_text_and_match    ${Txt_ADAS_Fault_Reason_ID}    ${Txt_ACC_Redar_Error_RR}
    # ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RR}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    sleep    2
    # 红色弹窗：后方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerBlindness    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_R}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Camera_restrained}
    Should Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

2.11.3.1 雷达故障-异常处理
    [Setup]    Start Capture Logs And Set System PowerMode On
    clear ACC System Fault
    # 红色弹窗：后左方雷达故障
    ${message}=    Generate Can Message By Signal Name    CRRR_RearCornerFailure    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    sleep    1
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    #5s后弹窗需保持
    sleep    5
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Redar_Error_RL}
    Should Be True    ${ret} 
    sleep    2
    #信号消失则提示框消失
    Stop Tsmaster Cyclic Can Message
    Set System PowerMode On
    
    ${ret}=    Is Element Exist    ${Txt_ACC_Redar_Error_RL}
    Should Not Be True    ${ret} 
    ${ret}=    Is Element Exist    ${Img_ACC_Redar_Error_RL}
    Should Not Be True    ${ret} 
    [Teardown]    Stop All Signals And Stop Logcat

4.4.6 前向碰撞预警及紧急制动-系统状态显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    
    ${message}=    Generate Can Message By Signal Name    FCM_AEB_Status    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    0    FCM_AEBSetFb    1        
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    ${ret}=    Find Target Image    ${Img_ACC_AEB_FCW_Warning_Off}
    Should Be True    ${ret}
    
    ${message}=    Generate Can Message By Signal Name    FCM_AEB_Status    4    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    ${ret}=    Find Target Image    ${Img_ACC_AEB_FCW_Error}
    Should Be True    ${ret}
    
    
    ${message}=    Generate Can Message By Signal Name    FCM_AEB_Status    1   
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    1    FCM_AEBSetFb    1        
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    ${ret}=    Find Target Image    ${Img_ACC_AEB_FCW_Warning_Off}
    Should Be True    ${ret}


    ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    0    FCM_AEBSetFb    0        
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    ${ret}=    Find Target Image    ${Img_ACC_AEB_FCW_Warning_Off}
    Should Be True    ${ret}
    [Teardown]    Stop All Signals And Stop Logcat