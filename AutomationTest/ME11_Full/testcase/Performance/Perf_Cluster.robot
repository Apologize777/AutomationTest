*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC
Suite Teardown    Disconnect TSMaster
Default Tags      Perf_Cluster
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

3.2 档位显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    FOR    ${i}    IN RANGE    200
        Log    周期发送VCU_VhclActlGearPos为0x0
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    P
        Log    周期发送VCU_VhclActlGearPos为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    N
        Log    周期发送VCU_VhclActlGearPos为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    D
        Log    周期发送VCU_VhclActlGearPos为0x3
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Find Target Image    ${Img_PP_Background}
        Should Be True    ${res}    
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    R
        Log    周期发送VCU_VhclActlGearPos为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s  
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    N
        ${res}=    Find Target Image    ${Img_PP_Background}
        Should Not Be True    ${res}  
    END
    [Teardown]    Stop All Signals And Stop Logcat


3.3 总里程（ODO）
    [Setup]    Start Capture Logs And Set System PowerMode On
    Clear ACC System Fault
    Log    仪表切换到总里程页，设置车速ESC_VehicleSpeed为120km/h
    Swipe Cluster View To First Page
    Sleep    1s
    ${oldodoval_disp}=    Get Element Text    ${Txt_OdoMileResId}
    ${newodoval_disp}=    Evaluate    str(int(${oldodoval_disp}) + 1)
    Log    获取当前HU发送的总里程ODO
    ${msg}=    Get Timely Received Message Data    26E
    ${res}=    get_signal_value_from_message    26E    ${msg}    ICU_ICUTotalOdometer
    ${oldodosendval}=     Evaluate    '{:.1f}'.format(${res})
    ${newodosendval}=     Evaluate    ${oldodosendval}+1800

    Log    显示值为4舍五入
    ${oldodosendval_display}=     round_traditional    ${res}
    Should Be Equal As Strings    ${oldodosendval_display}    ${oldodoval_disp}

    Log    发送车速信号     
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    180    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10h后，检查仪表显示，实际增长1800 km，表显为增加1800km
    Sleep    10h
    Log    设置车速ESC_VehicleSpeed为0km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    获取当前HU发送的总里程ODO
    ${msg}=    Get Timely Received Message Data    26E
    ${res}=    get_signal_value_from_message    26E    ${msg}    ICU_ICUTotalOdometer
    ${sendval}=     Evaluate    '{:.1f}'.format(${res})

    Log   HU发送值为原始值加1
    Should Be Equal As Strings    ${sendval}    ${newodosendval}
    ${sendval_display}=     round_traditional    ${res}
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_OdoMileResId}

    Log    显示值为4舍五入
    Should Be Equal As Strings    ${res}    ${sendval_display}
    Log    等待20s后，检查仪表显示
    Sleep    20s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal As Strings    ${res}    ${sendval_display}
    Reset SystemPowerMode On
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal As Strings    ${res}    ${sendval_display}
    [Teardown]    Stop All Signals And Stop Logcat

    


5.4.1 整车可行驶状态(ready)
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${I}    IN RANGE    5000    
        Log    ${I}
        Log    VCU_PtRdy信号周期发送为0，进入非ready状态
        ${message}=    Generate Can Message By Signal Name    VCU_PtRdy    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Sleep    1s
        ${res}=    Is Element Exist   com.android.systemui:id/iv_ready
        Should Not Be True    ${res}
        Log    VCU_PtRdy信号周期发送为1，进入ready状态
        ${message}=    Generate Can Message By Signal Name    VCU_PtRdy    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Sleep    1s
        ${res}=    Find Target Image   ${Img_Cluster_Ready}   
        Should Be True    ${res}
        Sleep    3
    END
    [Teardown]    Stop All Signals And Stop Logcat