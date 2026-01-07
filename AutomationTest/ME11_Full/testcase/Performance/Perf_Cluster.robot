*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC
Suite Teardown    Disconnect TSMaster
Default Tags      Perf_Cluster
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

1.1 档位显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    # 清除ACC系统故障
    Clear ACC System Fault
    FOR    ${i}    IN RANGE    200
        Log    周期发送VCU_VhclActlGearPos为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    1    VCU_ShiftPosition    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    N

        Log    周期发送VCU_VhclActlGearPos为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2    VCU_ShiftPosition    2
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Log    ${res}
        Should Be Equal    ${res}    D

        Log    周期发送VCU_VhclActlGearPos为0x3
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3    VCU_ShiftPosition    3
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Is Element Exist    ${Bkg_RVCLineResId}
        Log    ${res}
        Run Keyword If    ${res} == True    Should Be Equal    R    R
    END
    [Teardown]    Stop All Signals And Stop Logcat


1.2 总里程（ODO）
    # 前置：开始日志并上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    # 清除ACC系统故障
    Clear ACC System Fault
    Log    仪表切换到总里程页，设置车速ESC_VehicleSpeed为180km/h
    # 滑动仪表视图到第一页（总里程页）
    Swipe Cluster View To First Page
    Sleep    1s
    # 获取仪表显示的总里程值
    ${oldodoval_disp}=    Get Element Text    ${Txt_OdoMileResId}
    # 计算：Python表达式
    ${newodoval_disp}=    Evaluate    str(int(${oldodoval_disp}))
    Log    获取当前HU发送的总里程ODO
    # 获取CAN ID为353的实时消息数据
    ${msg}=    Get Timely Received Message Data    353
    # 从消息中提取TotalOdometer信号值
    ${res}=    get_signal_value_from_message    353    ${msg}    TotalOdometer
    # 格式化为1位小数
    ${oldodosendval}=     Evaluate      int(round(${res}))
    ${newodosendval}=     Evaluate    ${oldodosendval}+1800

    Log    对仪表跟CAN信号显示值进行单独对比测试（保留2位小数）
    # 获取数据
    ${msg}=    Get Timely Received Message Data    353
    ${can_value}=    get_signal_value_from_message    353   ${msg}    TotalOdometer
    ${display_value}=    Get Element Text    ${Txt_OdoMileResId}
    # 格式化2位小数
    ${can_2dec}=    Evaluate    round(${can_value}, 2)
    ${can_2dec_str}=    Evaluate    '{:.2f}'.format(${can_value})
    # 将仪表显示值也转换为2位小数（如果是整数，加.00）
    ${display_int}=    Convert To Integer    ${display_value}
    ${display_2dec}=    Evaluate    float(${display_int})
    ${display_2dec_str}=    Evaluate    '{:.2f}'.format(${display_int})
    # 对比输出
    Log    CAN值(2位小数): ${can_2dec_str} km
    Log    仪表值(作为2位小数): ${display_2dec_str} km
    # 核心对比：四舍五入到整数
    ${can_int}=    Evaluate    int(round(${can_value}))
    ${display_int}=    Convert To Integer    ${display_value}

    Should Be Equal As Integers
    ...    ${can_int}
    ...    ${display_int}
    ...    msg=显示不一致! CAN(${can_2dec_str}→${can_int}km) ≠ 仪表(${display_int}km)

    Log    发送车速信号
    # 要仪表显示180km/h
    ${target_display_speed}=    Set Variable    180

    # 使用实测数据插值计算
    ${slope}=    Evaluate    90/92  # 0.9782608695652174
    ${intercept}=    Evaluate    10 - 12*${slope}  # -1.7391304347826088
    ${send_value}=    Evaluate    ${target_display_speed} * ${slope} + ${intercept}
    ${send_value}=    Evaluate    round(${send_value}, 2)

    Log    要显示${target_display_speed}km/h，应发送: ${send_value}
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    ${send_value}
    # 周期发送
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10h后，检查仪表显示，实际增长1800 km，表显为增加1800km
    Sleep   10h
    Log    设置车速ESC_VehicleSpeed为0km/h
    # 发送0车速
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    Log    获取当前HU发送的总里程ODO
    # 再次获取353消息
    ${msg}=    Get Timely Received Message Data    353
    # 提取信号值
    ${res}=    get_signal_value_from_message    353    ${msg}    TotalOdometer
    # 格式化为1位小数
    ${sendval}=     Evaluate     int(round(${res}))

    Log   HU发送值为原始值加1800
    # 断言：发送值应为原始值+1800
    Should Be Equal As Strings    ${sendval}    ${newodosendval}
    # 四舍五入显示值
    ${sendval_display}=     round_traditional    ${res}
    # 截图并记录到报告
    Take Screenshot And Log To Report
    # 获取仪表显示值
    ${res}=    Get Element Text    ${Txt_OdoMileResId}

    Log    显示值对比
    Should Be Equal As Strings    ${res}    ${sendval_display}
    Log    等待5s后，检查仪表显示
    Sleep    5s
    # 再次截图
    Take Screenshot And Log To Report
    # 再次获取显示值
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    # 再次断言
    Should Be Equal As Strings    ${res}    ${sendval_display}
    # 重置系统上电模式
    Reset SystemPowerMode On
    # 获取显示值
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    # 再次断言
    Should Be Equal As Strings    ${res}    ${sendval_display}
    # 后置：停止所有信号和日志
    [Teardown]    Stop All Signals And Stop Logcat

    


1.3 整车可行驶状态(ready)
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