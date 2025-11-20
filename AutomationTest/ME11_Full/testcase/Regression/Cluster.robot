*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC
Suite Teardown    Disconnect TSMaster
Default Tags      Cluster
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    String

*** Test Cases ***

4.1 车速显示与下发
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    显示车速范围为 0~255km/h，显示精度为1km/h，
    Log    车速信号显示不以电源模式作为显示判断条件
    Log    设置车速ESC_VehicleSpeed在0~255km/h之间
    ${value}=    Evaluate    random.randint(0,255)    random
    IF    ${value}<0.1
        ${dispval}=    Set Variable    0
    ELSE IF    ${value}<5
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025))    math
    ELSE IF    ${value}>=5 and ${value}<10
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 0.5))    math
    ELSE IF    ${value}>=10 and ${value}<15
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 1))    math
    ELSE
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 1.25))    math
    END
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_VehSpeedResId}
    Should Be Equal As Strings   ${res}    ${dispval}
    
    Log    获取当前HU发送的速度显示值
    ${msg}=    Get Timely Received Message Data    310
    ${res}=    get_signal_value_from_message    310    ${msg}    CCM_VehicleSpd_Dsp
    Should Be Equal As Strings    ${res}   ${dispval}    

    Log    信号丢失(500ms未收到) 显示 --
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}=    Get Element Text    ${Txt_VehSpeedResId}
    Should Be Equal    ${res}    --
    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.1 动力电池剩余电量
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    设置动力电池剩余电量 BMS_Batterysoc在0~100之间
    ${value}=    Evaluate    random.randint(20,100)    random
    ${message}=    Generate Can Message By Signal Name    BMS_Batterysoc    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    ${res}=    Get Element Text    ${Txt_SOC_Id}
    Should Be Equal As Strings   ${res}    ${value}%
    ${res}=    Find Target Image    ${Img_BatteryLevGreen}
    Should Be True    ${res}    SOC指示颜色异常

    ${value}=    Evaluate    random.randint(11,20)    random
    ${message}=    Generate Can Message By Signal Name    BMS_Batterysoc    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    ${res}=    Get Element Text    ${Txt_SOC_Id}
    Should Be Equal As Strings   ${res}    ${value}%
    ${res}=    Find Target Image    ${Img_BatteryLevYellow}
    Should Be True    ${res}    SOC指示颜色异常

    ${value}=    Evaluate    random.randint(0,10)    random
    ${message}=    Generate Can Message By Signal Name    BMS_Batterysoc    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    ${res}=    Get Element Text    ${Txt_SOC_Id}
    Should Be Equal As Strings   ${res}    ${value}%
    ${res}=    Find Target Image    ${Img_BatteryLevRed}
    Should Be True    ${res}    SOC指示颜色异常

    Log    当“BMS_Batterysoc”信号丢失后，CCM 做 SOC 值保持
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}=    Get Element Text    ${Txt_SOC_Id}
    Should Be Equal As Strings   ${res}    ${value}%
    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.2 剩余充电时间
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    CCM 在整车充电状态 VCU_ChrgSts 为“0x2 或 0x3”即整车为“正在充电中”时，根据“BMS_Remainingchargetime”在仪表上显示“剩余充电时间”
    ${value}=    Evaluate    random.randint(2,3)    random
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${value}=    Evaluate    random.randint(0,65534)    random
    ${hours}=    Evaluate    ${value}//60
    ${mins}=    Evaluate    ${value}%60
    ${message}=    Generate Can Message By Signal Name    BMS_Remainingchargetime    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_RemainChargeHour_Id}
    Should Be Equal As Strings   ${res}    ${hours}

    ${res}=    Get Element Text    ${Txt_RemainChargeMiniute_Id}
    Should Be Equal As Strings   ${res}    ${mins}

    Log    CCM 未接收到剩余充电时间报文显示“——”
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}=    Get Element Text    ${Txt_RemainChargeHour_Id}
    Should Be Equal As Strings   ${res}    --
    ${res}=    Get Element Text    ${Txt_RemainChargeMiniute_Id}
    Should Be Equal As Strings   ${res}    --

    Log    CCM 接收剩余充电时间为最大值（65535）时，显示“——”
    ${message}=    Generate Can Message By Signal Name    BMS_Remainingchargetime    65535
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s

    ${res}=    Get Element Text    ${Txt_RemainChargeHour_Id}
    Should Be Equal As Strings   ${res}    --

    ${res}=    Get Element Text    ${Txt_RemainChargeMiniute_Id}
    Should Be Equal As Strings   ${res}    --

    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.3 瞬时电耗
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    当瞬时电耗有效位 VCU_INSTANT_ENERGY_CONSUM_VD为0x0 有效时，仪表瞬时电耗显示真实数值
    Log    滑动值瞬时电耗界面
    Swipe Cluster View To Third Page
    ${value}=    Evaluate    random.randint(-1023,1024)*0.1    random
    ${displayvalue}=    Evaluate    f"{${value}:.1f}"
    ${message}=    Generate Can Message By Signal Name    VCU_INSTANT_ENERGY_CONSUMPTION    ${value}    VCU_INSTANT_ENERGY_CONSUM_VD    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_InstantConsumption_Id}
    Should Be Equal As Strings   ${res}    ${displayvalue}

    Log    若瞬时电耗信号通讯丢失或信号无效时，中控显示屏显示“——”
    ${message}=    Generate Can Message By Signal Name    VCU_INSTANT_ENERGY_CONSUMPTION    ${value}    VCU_INSTANT_ENERGY_CONSUM_VD    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s

    ${res}=    Get Element Text    ${Txt_InstantConsumption_Id}
    Should Be Equal As Strings   ${res}    --

    Delete Last Cyclic Can Message
    Sleep    3

    ${res}=    Get Element Text    ${Txt_InstantConsumption_Id}
    Should Be Equal As Strings   ${res}    --
    [Teardown]    Stop All Signals And Stop Logcat

4.2.4 平均能耗
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    当平均能耗有效位 VCU_AVERAGE_ENERGY_CONSUM_VD 0x0 有效时，仪表平均能耗显示真实数值
    Log    滑动至平均电耗界面
    Swipe Cluster View To Second To Last Page
    ${value}=    Evaluate    random.randint(0,1023)*0.1    random
    ${displayvalue}=    Evaluate    f"{${value}:.1f}"
    ${message}=    Generate Can Message By Signal Name    VCU_AVERAGE_ENERGY_CONSUMPTION    ${value}    VCU_AVERAGE_ENERGY_CONSUM_VD    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_AvgConsumption_Id}
    Should Be Equal As Strings   ${res}    ${displayvalue}

    Log    若平均能耗信号通讯丢失或信号无效时，中控显示屏显示“——”
    ${message}=    Generate Can Message By Signal Name    VCU_AVERAGE_ENERGY_CONSUMPTION    ${value}    VCU_AVERAGE_ENERGY_CONSUM_VD    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s

    ${res}=    Get Element Text    ${Txt_AvgConsumption_Id}
    Should Be Equal As Strings   ${res}    --

    Delete Last Cyclic Can Message
    Sleep    3

    ${res}=    Get Element Text    ${Txt_AvgConsumption_Id}
    Should Be Equal As Strings   ${res}    --
    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.5.1 动力电池充放电电流电压
    [Setup]    Start Capture Logs
    Log    跟随信号显示，不以电源模式作为显示判断条件，通信丢失时显示——
    Log    滑动至动力电池充放电界面
    Swipe Cluster View To Second Page
    ${value}=    Evaluate    random.randint(-5000,11383)*0.1    random
    ${value2}=    Evaluate    random.randint(0,1023)    random
    ${displayvalue}=    round_traditional    ${value}
    ${message}=    Generate Can Message By Signal Name    BMS_Batterycurrent    ${value}    BMS_Packvoltage    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_DrvBattChargCurrent_Id}
    Should Be Equal As Strings   ${res}    ${displayvalue}    动力电池充放电电流异常

    ${res}=    Get Element Text    ${Txt_DrvBattChargVolt_Id}
    Should Be Equal As Strings   ${res}    ${value2}    动力电池母线电压值异常

    Log    通信丢失时显示——
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}=    Get Element Text    ${Txt_DrvBattChargCurrent_Id}
    Should Be Equal As Strings   ${res}    --    动力电池充放电电流异常

    ${res}=    Get Element Text    ${Txt_DrvBattChargVolt_Id}
    Should Be Equal As Strings   ${res}    --    动力电池母线电压值异常
    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.5.2 单体电池最高/最低温度
    [Setup]    Start Capture Logs
    Log    跟随信号显示，不以电源模式作为显示判断条件，通信丢失时显示——
    Log    滑动至动力电池信息界面
    Swipe Cluster View To Last Page
    ${value1}=    Evaluate    random.randint(-400,875)*0.1    random
    ${value2}=    Evaluate    random.randint(-400,875)*0.1    random
    ${displayvalue1}=    Evaluate    f"{${value1}:.1f}"
    ${displayvalue2}=    Evaluate    f"{${value2}:.1f}"
    ${message}=    Generate Can Message By Signal Name    BMS_Maxtempcell    ${value1}    BMS_Mintempcell    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_DrvBattMaxTemp_Id}
    # Should Be Equal As Strings   ${res}    ${displayvalue1}    电池最高温度异常
    Should Be True   ${res} -${value1}<0.25    电池最高温度异常

    ${res}=    Get Element Text    ${Txt_DrvBattMinTemp_Id}
    # Should Be Equal As Strings   ${res}    ${displayvalue2}    电池最低温度异常
    Should Be True   ${res} -${value2}<0.25    电池最低温度异常

    Log    通信丢失时显示——
    Delete Last Cyclic Can Message
    Sleep    3

    ${res}=    Get Element Text    ${Txt_DrvBattMaxTemp_Id}
    Should Be Equal As Strings   ${res}    --    电池最高温度异常

    ${res}=    Get Element Text    ${Txt_DrvBattMinTemp_Id}
    Should Be Equal As Strings   ${res}    --    电池最低温度异常

    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.5.3 单体电池最高/最低电压
    [Setup]    Start Capture Logs
    Log    跟随信号显示，不以电源模式作为显示判断条件，通信丢失时显示——
    Log    滑动至动力电池信息界面
    Swipe Cluster View To Last Page
    ${value1}=    Evaluate    random.randint(0,63535)*0.001    random
    ${value2}=    Evaluate    random.randint(0,63535)*0.001    random
    ${displayvalue1}=    Evaluate    f"{${value1}:.1f}"
    ${displayvalue2}=    Evaluate    f"{${value2}:.1f}"
    ${message}=    Generate Can Message By Signal Name    BMS_Maxvoltcell    ${value1}    BMS_Minvoltcell    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_DrvBattMaxVolt_Id}
    # Should Be Equal As Strings   ${res}    ${displayvalue1}    电池最高温度异常
    Should Be True   ${res} -${value1}<0.1    电池最高电压异常

    ${res}=    Get Element Text    ${Txt_DrvBattMinVolt_Id}
    # Should Be Equal As Strings   ${res}    ${displayvalue2}    电池最低温度异常
    Should Be True   ${res} -${value2}<0.1    电池最低电压异常

    Log    通信丢失时显示——
    Delete Last Cyclic Can Message
    Sleep    3

    ${res}=    Get Element Text    ${Txt_DrvBattMaxVolt_Id}
    Should Be Equal As Strings   ${res}    --    电池最高电压异常

    ${res}=    Get Element Text    ${Txt_DrvBattMinVolt_Id}
    Should Be Equal As Strings   ${res}    --    电池最低电压异常

    [Teardown]    Stop All Signals And Stop Logcat

    
4.2.5.4 低压蓄电池电压
    [Setup]    Start Capture Logs
    Log    低压蓄电池电压、总里程显示按照 CCM 计算的真实值显示，通讯丢失或信号无效时，中控显示屏显示“——”不以电源模式作为显示判断条件
    Log    滑动至动力电池信息界面
    Swipe Cluster View To Last Page
    Take Screenshot And Log To Report

    ${res}=    Get Element Text    ${Txt_PowerVolt_Id}
    Should Be True   8< ${res}<18    蓄电池电压显示异常

    [Teardown]    Stop All Signals And Stop Logcat

4.3 总里程（ODO）
    [Setup]    Start Capture Logs And Set System PowerMode On
    Swipe Cluster View To First Page
    Sleep    1s
    
    ${oldodoval_disp}=    Get Element Text    ${Txt_OdoMileResId}
    ${newodoval_disp}=    Evaluate    str(int(${oldodoval_disp}) + 1)
    Log    获取当前HU发送的总里程ODO
    ${msg}=    Get Timely Received Message Data    353
    ${res}=    get_signal_value_from_message    353    ${msg}    TotalOdometer
    ${oldodosendval}=     Evaluate    '{:.1f}'.format(${res})
    ${newodosendval}=     Evaluate    ${oldodosendval}+10

    Log    显示值为4舍五入
    ${oldodosendval_display}=     round_traditional    ${res}
    Should Be Equal As Strings    ${oldodosendval_display}    ${oldodoval_disp}

    Log    发送车速信号180km/h     
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    180
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    等待200s后，预期增长10km
    Sleep    200s
    Log    设置车速ESC_VehicleSpeed为0km/h
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    获取当前HU发送的总里程ODO
    ${msg}=    Get Timely Received Message Data    353
    ${res}=    get_signal_value_from_message    353    ${msg}    TotalOdometer
    ${sendval}=     Evaluate    '{:.1f}'.format(${res})

    Log    等待200s后，预期增长10km
    Should Be Equal As Strings    ${sendval}    ${newodosendval}
    ${sendval_display}=     round_traditional    ${res}
    Take Screenshot And Log To Report

    Log    显示值为4舍五入
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal As Strings    ${res}    ${sendval_display}

    Log    等待20s后，检查仪表显示
    Sleep    20s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal As Strings    ${res}    ${sendval_display}

    Log    系统电源重新上电后ODO值不变
    Reset SystemPowerMode On
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal As Strings    ${res}    ${sendval_display}
    [Teardown]    Stop All Signals And Stop Logcat

4.4 剩余里程
    [Setup]    Start Capture Logs And Set System PowerMode On
    Sleep    1s
    Log    设置为动态续航模式
    Click Element    ${Btn_CarCtlResId}
    Sleep    1s
    Click Coordinate    	496    163     # 点击驾驶模式设置
    Click Element    ${Btn_DrvModDynamic}

    Log    当选择设置为动态续驶里程时，仪表判断动态续 驶 里 程 有 效 位 VCU_ActualRemaRangeVd 为 0x0 有 效 时 ， 读 取 动 态 续 驶 里 程 信 号VCU_ActualRemaRange 进行处理并显示在仪表上
    Log    当选择设置为 CLTC 续驶里程时，仪表判 断 CLTC 工况续驶里程有效位 VCU_CLTCRemaRangeVd 为0x0 有效时，读取 CLTC 工况续驶里程信号 VCU_CLTCRemaRange 进行处理并显示在仪表上
    ${value}=    Evaluate    random.randint(0,819)    random
    ${value2}=    Evaluate    random.randint(0,819)    random
    ${message}=    Generate Can Message By Signal Name    VCU_ActualRemaRange    ${value}    VCU_ActualRemaRangeVd    0    VCU_CLTCRemaRangeVd    0    VCU_CLTCRemaRange    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_RemainingMileageId}
    Should Be Equal As Strings    ${res}    ${value}
    Log    CCM 需要将仪表区显示的续驶里程信号 CCM_RemaRangeDisp 发送至 CAN 总线
    
    Log    获取当前HU发送的续驶里程
    ${msg}=    Get Timely Received Message Data    354
    ${res}=    get_signal_value_from_message    354    ${msg}    CCM_RemaRangeDisp
    Should Be Equal As Strings    ${res}    ${value}

    Log    切换至CLTC续航模式
    Click Element    ${Btn_DrvModCLTC}    
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_RemainingMileageId}
    Should Be Equal As Strings    ${res}    ${value2} 
    
    Log    获取当前HU发送的续驶里程
    ${msg}=    Get Timely Received Message Data    354
    ${res}=    get_signal_value_from_message    354    ${msg}    CCM_RemaRangeDisp
    Should Be Equal As Strings    ${res}    ${value2}

    Log    CCM 通讯丢失或续驶里程有效位为“无效”时显示“—”
    ${message}=    Generate Can Message By Signal Name    VCU_ActualRemaRange    ${value}    VCU_ActualRemaRangeVd    0    VCU_CLTCRemaRangeVd    1    VCU_CLTCRemaRange    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_RemainingMileageId}
    Should Be Equal As Strings    ${res}    --

    Log    CCM 通讯丢失或续驶里程有效位为“无效”时显示“—”
    ${message}=    Generate Can Message By Signal Name    VCU_ActualRemaRange    ${value}    VCU_ActualRemaRangeVd    0    VCU_CLTCRemaRangeVd    0    VCU_CLTCRemaRange    ${value2}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    Delete Last Cyclic Can Message
    Sleep    3s
    ${res}=    Get Element Text    ${Txt_RemainingMileageId}
    Should Be Equal As Strings    ${res}    --

    [Teardown]    Stop All Signals And Stop Logcat

4.5 档位显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ActualGear为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    N
    Log    周期发送VCU_ActualGear为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    D
    Log    周期发送VCU_ActualGear为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    R
    Log    周期发送VCU_ActualGear为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    N
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    N
    [Teardown]    Stop All Signals And Stop Logcat

4.6 动力输出模式

    [Setup]    Start Capture Logs And Set System PowerMode On
    ${Empty}=    Evaluate    " "*6
    Log    周期发送VCU_DriveMode为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_DriveMode    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_DrvMode}
    Should Be Equal As Strings   ${res}    ${Empty}          
    Log    周期发送VCU_DriveMode为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_DriveMode    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_DrvMode}
    Should Be Equal    ${res}    SPORT
    Log    周期发送VCU_DriveMode为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_DriveMode    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_DrvMode}
    Should Be Equal    ${res}    NORMAL
    Log    周期发送VCU_DriveMode为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_DriveMode    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_DrvMode}
    Should Be Equal    ${res}    ECO
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Get Element Text    ${Txt_DrvMode}
    Should Be Equal As Strings   ${res}    ${Empty}          
    [Teardown]    Stop All Signals And Stop Logcat

5.1.1 左转向工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_TurnIndcrLe为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLe    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLe    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Be True    ${res}

    Log    周期发送BCM_TurnLampSta_Left为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLe    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}

    Log    周期发送BCM_TurnLampSta_Left为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLe    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.1.2 右转向工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_TurnIndcrRi为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRi    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnIndcrRi为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRi    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Be True    ${res}

    Log    周期发送BCM_TurnIndcrRi为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRi    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}

    Log    周期发送BCM_TurnIndcrRi为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRi    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.1.3 远光灯工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_HighBeameStatus为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamStatus    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Should Not Be True    ${res}
    Log    周期发送BCM_HighBeameStatus为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamStatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
    

5.1.4 近光灯工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_LowBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamStatus    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Not Be True    ${res}
    Log    周期发送BCM_LowBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamStatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.1.5 后雾灯工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_RearFogLightStatus为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_RearFogLightStatus    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Should Not Be True    ${res}
    Log    周期发送BCM_RearFogLightStatus为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_RearFogLightStatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.1.6 位置灯工作指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_PosLampSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightStatus    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Should Not Be True    ${res}
    Log    周期发送BCM_PosLampSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightStatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.2.1 小灯未关文本提示

    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_PosLampSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightWarning    1    BCM_PowerSts    2   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Is Element Exist    小灯未关
    Should Not Be True    ${res}
    Log    周期发送BCM_PosLampSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightWarning    1    BCM_PowerSts    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Is Element Exist    小灯未关
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.1 Ready 指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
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
    [Teardown]    Stop All Signals And Stop Logcat

5.4.2 系统故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    VCU_FAULTLEVEL信号周期发送为0，
    ${message}=    Generate Can Message By Signal Name    VCU_FAULTLEVEL    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_FAULTLEVEL_0x1}   
    Should Not Be True    ${res}
    Log    VCU_FAULTLEVEL信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_FAULTLEVEL    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_FAULTLEVEL_0x1}   
    Should Be True    ${res}
    Log    VCU_FAULTLEVEL信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_FAULTLEVEL    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_FAULTLEVEL_0x2}   
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_SystemFaultId}    请进站维修
    Should Be True    ${res}
    
    Log    VCU_FAULTLEVEL信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_FAULTLEVEL    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_FAULTLEVEL_0x2}   
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_SystemFaultId}    请靠边停车
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.3 充电线连接指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    VCU_ChrgCnctrSts信号周期发送为0，
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_ChrgCnctrSts_Connected}   
    Should Not Be True    ${res}
    Log    VCU_ChrgCnctrSts信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_ChrgCnctrSts_Connected}   
    Should Be True    ${res}
    Log    VCU_ChrgCnctrSts信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_ChrgCnctrSts_Connected}   
    Should Be True    ${res}
    Log    VCU_ChrgCnctrSts信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_ChrgCnctrSts_Connected}   
    Should Be True    ${res}
    Log    VCU_ChrgCnctrSts信号周期发送为1，
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    4    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}=    Find Target Image   ${Img_VCU_ChrgCnctrSts_Connected}   
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.4 充电状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    充电中
    Should Be True    ${res}
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    充电中
    Should Be True    ${res}
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    充电完成
    Should Be True    ${res}
    Log    周期发送VCU_ChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgSts    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    充电错误
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.5 放电状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_DisChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_DisChrgSts    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    Log    周期发送VCU_DisChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_DisChrgSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Be True    ${res}
    Log    周期发送VCU_DisChrgSts为0
    ${message}=    Generate Can Message By Signal Name    VCU_DisChrgSts    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.6 跛行指示灯/限功率指示灯
   
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_LimpHomeSta 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_DrivePwrLim    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_LimpHomeSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_LimpHomeSta 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_DrivePwrLim    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_LimpHomeSta}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.7 电机系统故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_MCUErr为0
    ${message}=    Generate Can Message By Signal Name    VCU_MCUErr    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_DrvMotorSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_MCUErr为1
    ${message}=    Generate Can Message By Signal Name    VCU_MCUErr    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_DrvMotorSta}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    电机电控系统故障
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.8 动力电池系统故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_HVBattErr    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    VCU_HVBattErr    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池系统故障
    Should Be True    ${res}

    [Teardown]    Stop All Signals And Stop Logcat

5.4.9 动力电池高温报警指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Overtemp    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryOverTemp}
    Should Not Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    BMS_Overtemp    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryOverTemp}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池温度过高
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.10 12V蓄电池系统故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_12VChargingFailWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_12VChargingFailWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_12VBatLowVolSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_12VChargingFailWarn为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_12VChargingFailWarn    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_12VBatLowVolSta}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    请检查12V蓄电池系统
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.4.11 电池包失效指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Not Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    6
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Be True    ${res}
    Log    周期发送VCU_HVBattErr为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_Batteryfaultstatus    8
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryFault}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.3 电池加热状态文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_Heatrelaystatus 0
    ${message}=    Generate Can Message By Signal Name    BMS_Heatrelaystatus    0    BMS_ChgModBatHeatFlg    1        
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池充电加热中
    Should Be True    ${res}
    Log    周期发送BMS_Heatrelaystatus 0
    ${message}=    Generate Can Message By Signal Name    BMS_Heatrelaystatus    2    BMS_ChgModBatHeatFlg    2        
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池边充电边加热中
    Should Be True    ${res}
    Log    周期发送BMS_Heatrelaystatus 0
    ${message}=    Generate Can Message By Signal Name    BMS_Heatrelaystatus    3    BMS_ChgModBatHeatFlg    3        
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池充电加热异常
    Should Be True    ${res}
    Log    周期发送BMS_Heatrelaystatus 0
    ${message}=    Generate Can Message By Signal Name    BMS_Heatrelaystatus    1    BMS_ChgModBatHeatFlg    3        
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池加热中
    Should Be True    ${res}
    Log    周期发送BMS_Heatrelaystatus 0
    ${message}=    Generate Can Message By Signal Name    BMS_Heatrelaystatus    1    BMS_ChgModBatHeatFlg    1        
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力电池加热中
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.7 挡位切换异常文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_SwitchGearWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_SwitchGearWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    当前车速不允许换挡
    Should Be True    ${res}
    Log    周期发送VCU_SwitchGearWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_SwitchGearWarn    2       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    请踩刹车换挡
    Should Be True    ${res}
    Log    周期发送VCU_SwitchGearWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_SwitchGearWarn    3       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    车辆未处于Ready状态，不允许换挡
    Should Be True    ${res}
    Log    周期发送VCU_SwitchGearWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_SwitchGearWarn    4       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    充电枪连接，不允许换挡
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.8 分级限速文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_LockVehWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_LockVehWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    车已锁，请联系客服
    Should Be True    ${res}
    Log    周期发送VCU_LockVehWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_LockVehWarn    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    车已锁，请联系客服
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.9 动力阻断文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_LockVehWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_StopPwrStaFd    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    动力系统已切断，请安全停车
    Should Be True    ${res}
    Log    周期发送VCU_LockVehWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_StopPwrStaFd    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    动力系统已切断，请安全停车
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.10 车辆热失控文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_Thermalrunawayalarm 1
    ${message}=    Generate Can Message By Signal Name    BMS_Thermalrunawayalarm    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    车辆热失控，请尽快离开车辆
    Should Be True    ${res}
    Log    周期发送BMS_Thermalrunawayalarm 1
    ${message}=    Generate Can Message By Signal Name    BMS_Thermalrunawayalarm    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    车辆热失控，请尽快离开车辆
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.12 AC充电异常文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ACChargingFailWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_ACChargingFailWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    慢充系统故障
    Should Be True    ${res}
    Log    周期发送VCU_ACChargingFailWarn 0
    ${message}=    Generate Can Message By Signal Name    VCU_ACChargingFailWarn    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    慢充系统故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.13 DC 充电异常文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ACChargingFailWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_DCChargingFailWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    快充系统故障
    Should Be True    ${res}
    Log    周期发送VCU_ACChargingFailWarn 0
    ${message}=    Generate Can Message By Signal Name    VCU_DCChargingFailWarn    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    快充系统故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.14 DC放电系统故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ACChargingFailWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_DCDischargingFailWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    放电系统故障
    Should Be True    ${res}
    Log    周期发送VCU_ACChargingFailWarn 0
    ${message}=    Generate Can Message By Signal Name    VCU_DCDischargingFailWarn    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    放电系统故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.15 冷却系统故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ACChargingFailWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_CoolingFailWarn    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    冷却系统故障
    Should Be True    ${res}
    Log    周期发送VCU_ACChargingFailWarn 0
    ${message}=    Generate Can Message By Signal Name    VCU_CoolingFailWarn    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    冷却系统故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.16 智能补电状态文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_ACChargingFailWarn 1
    ${message}=    Generate Can Message By Signal Name    VCU_SmartDCReq    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Find Target Image   ${Img_SmartDCReq} 
    Should Be True    ${res}
    Log    周期发送VCU_ACChargingFailWarn 0
    ${message}=    Generate Can Message By Signal Name    VCU_SmartDCReq    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    Find Target Image   ${Img_SmartDCReq} 
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.17 三合一系统故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_IPUErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    三合一系统故障
    Should Be True    ${res}
    Log    周期发送信号值 0
    ${message}=    Generate Can Message By Signal Name    VCU_IPUErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    三合一系统故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.18 空调系统故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_AC_HVSysERR    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${value}=    Evaluate    random.randint(0,1)    random
    Log    周期发送信号值 ${value}
    ${message}=    Generate Can Message By Signal Name    AC_FaultStatus    ${value}       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    空调系统故障
    Should Be True    ${res}
    Log    周期发送信号值 0
    ${message}=    Generate Can Message By Signal Name    VCU_AC_HVSysERR    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送信号值 0
    ${message}=    Generate Can Message By Signal Name    AC_FaultStatus    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    空调系统故障
    Should Not Be True    ${res}

    Log    周期发送信号值 0
    ${message}=    Generate Can Message By Signal Name    AC_FaultStatus    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    空调系统故障
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.19 电子电器系统故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    1   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Be True    ${res}

    
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Not Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    1   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Be True    ${res}

    
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Not Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    1    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Be True    ${res}

    
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Not Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    1    BCM_LossComWithACU    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LossComWithVCU    0    BCM_LossComWithCCM    0    BCM_LossComWithACU    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    ACU_GsensorFault    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        
    ${message}=    Generate Can Message By Signal Name    VCU_LVElecSysErr    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查仪表显示
    Sleep    3s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    电子电器系统故障
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.20 整车绝缘故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BMS_Lowinsres    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    整车绝缘故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BMS_Lowinsres    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    整车绝缘故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.5.21 后雾灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_RearFogLightErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    后雾灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_RearFogLightErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    后雾灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.22 倒车灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_ReversinglightErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    倒车灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_ReversinglightErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    倒车灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.23 制动灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_BrakelightErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    制动灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_BrakelightErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    制动灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.24 日行灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_DaytimeRunningLightErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    日行灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_DaytimeRunningLightErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    日行灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.25 位置灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    位置灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_PositionLightErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    位置灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.26 左转向灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLeErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    左转向灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrLeErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    左转向灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.27 右转向灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRiErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    右转向灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnIndcrRiErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    右转向灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.28 远光灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamRlyErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    远光灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamRlyErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    远光灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.29 近光灯故障文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamRlyErr    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    近光灯故障
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamRlyErr    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    近光灯故障
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.5.30 未踩驻车制动插枪文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    充电请先踩下驻车制动
    Should Not Be True    ${res}
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    充电请先踩下驻车制动
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    充电请先踩下驻车制动
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat



5.5.31 预约充电开启中文本提示
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1    VCU_ChragingModeSp    2   VCU_ChrgSts    0            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    0    VCU_ChragingModeSp    2   VCU_ChrgSts    0            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Not Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    2    VCU_ChragingModeSp    2   VCU_ChrgSts    0            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    2    VCU_ChragingModeSp    0   VCU_ChrgSts    0            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Not Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1    VCU_ChragingModeSp    2   VCU_ChrgSts    1            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Be True    ${res}

    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    VCU_ChrgCnctrSts    1    VCU_ChragingModeSp    2   VCU_ChrgSts    2            
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Get Element Text And Match   ${Txt_ClusterWaringID}    预约充电开启中
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.8.1 ABS故障指示灯
    
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送信号值 1
    ${message}=    Generate Can Message By Signal Name    ABS_ABSFailStatus    1       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Find Target Image   ${Img_ESC_ABSFailed}    
    Should Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    ABS_ABSFailStatus    0       
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    TAKE SCREENSHOT AND LOG TO REPORT
    ${res}=    Find Target Image   ${Img_ESC_ABSFailed}    
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.8.2 制动系统故障指示灯

    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    VCU_BrakSysWarn    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    VCU_BrakSysWarn    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Delete Last Cyclic Can Message
    ${message}=    Generate Can Message By Signal Name    iEHB_BrakeWarninglampReq    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    iEHB_BrakeWarninglampReq    4    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.8.4 电子转向助力系统故障指示灯

    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    EPS_RunState    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    EPS_RunState    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    EPS_RunState    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.8.5 驻车状态指示灯

    [Setup]    Start Capture Logs And Set System PowerMode On

    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    VCU_ParkState    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    3    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.8.6 ESC指示灯

    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送ESC_TCSActiveSta,ESC_ESPActiveSta,ESC_ESCorTCSFailed为0x0
    ${message}=    Generate Can Message By Signal Name    iEHB_ESCFail    0    iEHB_TCSFail    1    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    
    Should Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    iEHB_ESCFail    0    iEHB_TCSFail    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    
    Should Not Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    iEHB_ESCFail    1    iEHB_TCSFail    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


5.8.7 ESC 关闭指示灯















3.11.1 电流信息-仪表侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    仪表切换到动力电池页，周期发送BMS_ActlExchgCurnt为30A
    Swipe Cluster View To Last Page
    ${value}=    Evaluate    random.randint(-1000,1000)    random
    ${dispval}=    Evaluate    str(abs(${value}))
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattCurResId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送BMS_ActlExchgCurnt为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattCurResId}
    Should Be Equal    ${res}    0A
    Log    信号丢失(500ms未收到) 显示 --- 
    Delete Last Cyclic Can Message
    Sleep    2
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattCurResId}
    Should Be Equal    ${res}    --A
    [Teardown]    Stop All Signals And Stop Logcat

3.11.2 整车电压-仪表侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    仪表切换到动力电池页，周期发送BMS_HVBatActlVoltage为220V
    Swipe Cluster View To Last Page
    ${value}=    Evaluate    random.uniform(0,1000)    random
    ${dispval}=    Evaluate    str(int(${value}))
    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    ${value}    BMS_HVBatActlVoltageV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattVolResId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送BMS_HVBatActlVoltage为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    0    BMS_HVBatActlVoltageV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattVolResId}
    Should Be Equal    ${res}    0V

    Log    信号丢失(500ms未收到) 显示 --- 
    Delete Last Cyclic Can Message
    Sleep    2
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_BattVolResId}
    Should Be Equal    ${res}    --V
    [Teardown]    Stop All Signals And Stop Logcat

3.11.3 蓄电池电压-仪表侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    Swipe Cluster View To Last Page
    ${res}=    Is Element Exist    ${Txt_KL30VoltageId}
    Should Be True    ${res}

    Log    1、显示为蓄电池电压，显示形式：保留一位小数
    ${value}=    Evaluate    random.randint(0,255)*0.1    random
    ${value}=    Evaluate    '{:.1f}'.format(${value})
    ${dispval}=    Set Variable    ${value}
    ${message}=    Generate Can Message By Signal Name    VCU_SIBS_KL30Voltage    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_KL30VoltageId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送BMS_HVBatActlVoltage为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_SIBS_KL30Voltage    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_KL30VoltageId}
    Should Be Equal    ${res}    0.0V

    Log    信号丢失(500ms未收到) 显示 --- 
    Delete Last Cyclic Can Message
    Sleep    2
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_KL30VoltageId}
    Should Be Equal    ${res}    --V
    [Teardown]    Stop All Signals And Stop Logcat


3.4.1 驾驶模式-经济模式指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Should Be True    ${res}
    Log    电源模式同一帧ID,节点丢失由 ClusterWaringLightReverse验证
    # Delete Last Cyclic Can Message
    # Sleep    2
    # ${res}    Find Target Image    ${Img_ECOMode}
    # Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

3.4.2 驾驶模式-AI模式指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Should Be True    ${res}
    Log    电源模式同一帧ID,节点丢失由 ClusterWaringLightReverse验证
    # Delete Last Cyclic Can Message
    # Sleep    2
    # ${res}    Find Target Image    ${Img_AIMode}
    # Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

3.4.3 驾驶模式-自定义模式指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Should Not Be True    ${res}
    Log    电源模式同一帧ID,节点丢失由 ClusterWaringLightReverse验证
    [Teardown]    Stop All Signals And Stop Logcat

3.7 状态栏_剩余电量
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_BatSOC_Rpt大于50
    ${value}=    Evaluate    random.randint(51,100)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查状态栏显示
    Sleep    3s
    ${res}    Find Target Image    ${Img_BatteryLevGreen}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt大于20小于等于50
    ${value}=    Evaluate    random.randint(21,50)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查状态栏显示
    Sleep    3s
    ${res}    Find Target Image    ${Img_BatteryLevYellow}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt小于等于20
    ${value}=    Evaluate    random.randint(0,20)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查状态栏显示
    Sleep    3s
    ${res}    Find Target Image    ${Img_BatteryLevRed}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    电池图标显示空白，电量显示最后值
    ${res}    Find Target Image    ${Img_BatteryLevRed}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    [Teardown]    Stop All Signals And Stop Logcat

3.8 状态栏_续航里程
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log     见VehicleControl-5.1 续航里程显示切换
    [Teardown]    Stop All Signals And Stop Logcat

3.9 驱动能力和回收能力（功率表）显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_MotorActualPowerType为0x0并设置实际和后备驱动功率的值
    ${index}=    Evaluate    random.randint(0,int(204.6/0.2))    random
    ${actvalue}=    Evaluate    ${index}*0.2
    ${index}=    Evaluate    random.randint(0,int(409.2/0.2))    random
    ${resvalue}=    Evaluate    ${index}*0.2
    IF    ${actvalue} > ${resvalue}
        ${per}=    Set Variable    100
    ELSE
        ${per}=    Evaluate    str(int(${actvalue} / ${resvalue} * 100))
    END
    ${message}=    Generate Can Message By Signal Name    VCU_MotorActualPowerType    0    VCU_MotorActualPower    ${actvalue}    VCU_ReservePower    ${resvalue}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_ActualPowerResId}
    Should Be Equal    ${res}    ${per}
    Log    周期发送VCU_MotorActualPowerType为0x1并设置实际和后备回收功率的值
    ${index}=    Evaluate    random.randint(0,int(204.6/0.2))    random
    ${actvalue}=    Evaluate    ${index}*0.2
    ${index}=    Evaluate    random.randint(0,int(409.2/0.2))    random
    ${resvalue}=    Evaluate    ${index}*0.2
    IF    ${actvalue} > ${resvalue}
        ${per}=    Set Variable    100
    ELSE
        ${per}=    Evaluate    str(int(${actvalue} / ${resvalue} * 100))
    END
    ${message}=    Generate Can Message By Signal Name    VCU_MotorActualPowerType    1    VCU_MotorActualPower    ${actvalue}    VCU_ReservePower    ${resvalue}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_ReservePowerResId}
    Should Be Equal    ${res}    ${per}

    Log    信号丢失≥10倍周期500ms不显示
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Get Element Text    ${Txt_ReservePowerResId}
    Should Not Be Equal    ${res}    ${per}
    [Teardown]    Stop All Signals And Stop Logcat

3.10.1 平均能耗
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    仪表切换到平均能耗页，周期发送VCU_VhclPwrCnsmpAvrg为0.1~51.1中的一个值
    Swipe Cluster View To First Page
    Sleep    0.5s
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_AvgPowerConsResId}
    Should Be Equal    ${res}    0.0
    ${value}=    Evaluate    random.randint(0,511)*0.1    random
    ${dispval}=    Evaluate    '{:.1f}'.format(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_AvgPowerConsResId}
    Should Be Equal    ${res}    ${dispval}

    Log    信号丢失≥10倍周期500ms不显示
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Get Element Text    ${Txt_AvgPowerConsResId}
    Should Not Be Equal    ${res}    ${dispval}
    [Teardown]    Stop All Signals And Stop Logcat

# 3.10.2 瞬时能耗
#     [Setup]    Start Capture Logs And Set System PowerMode On
        #Clear ACC System Fault
#     Log    仪表切换到瞬时能耗页，周期发送VCU_VhclActlCnsmPwr为-51.1~51.1中的一个值
#     ${res}=    Is Element Exist    ${Txt_ActPowerConsume}
#     IF    ${res}==${False}
#         Swipe Cluster View To First Page
#         Swipe Coordinates    294    563    0    563
#         Sleep    0.5s
#     END
#     ${value}=    Evaluate    random.uniform(-51.1,51.1)    random
#     ${dispval}=    Evaluate    '{:.1f}'.format(${value})
#     ${message}=    Generate Can Message By Signal Name    VCU_VhclActlCnsmPwr    ${value}
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Log    检查仪表显示
#     Sleep    1s
#     ${srcimage}    Take Screenshot    ${ScreenshotPath}
#     Log Image As Base64 With Style    ${srcimage}
#     ${res}=    Get Element Text    ${Txt_ActPowerConsResId}
#     Should Be Equal    ${res}    ${dispval}
#     Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
#     ${message}=    Generate Can Message By Signal Name    VCU_VhclActlCnsmPwr    0
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Log    检查仪表显示
#     Sleep    1s
#     ${srcimage}    Take Screenshot    ${ScreenshotPath}
#     Log Image As Base64 With Style    ${srcimage}
#     ${res}=    Get Element Text    ${Txt_ActPowerConsResId}
#     Should Be Equal    ${res}    0.0
#     [Teardown]    Stop All Signals And Stop Logcat


4.2 近光灯状态指示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_LowBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Not Be True    ${res}
    Log    周期发送BCM_LowBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms不显示
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
4.4 自动远近光灯状态指示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送FCM_HMASts为0x0
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Not Be True    ${res}
    Log    周期发送FCM_HMASts为0x1
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Not Be True    ${res}
    Log    周期发送FCM_HMASts为0x3
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamBlue}
    Should Be True    ${res}
    Log    周期发送FCM_HMASts为0x2
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamGray}
    Should Be True    ${res}
    Log    周期发送FCM_HMASts为0x4
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Be True    ${res}

    Log    FCM节点丢失(10个周期)指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.5 前雾灯状态指示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_FogLampSta_Front为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Should Not Be True    ${res}
    Log    周期发送BCM_FogLampSta_Front为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Should Be True    ${res}

    Log    FCM节点丢失(10个周期)指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_FrontFog}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.6.1 制动灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_BrakeLampSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_BrakeLampSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Log    置D挡
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    ${res}    Get Target Image And Compare    ${Img_Cluster_car_model_Id}    ${Img_BrakeLampOn}
    Should Not Be True    ${res}
    Log    周期发送BCM_BrakeLampSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_BrakeLampSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Get Target Image And Compare    ${Img_Cluster_car_model_Id}    ${Img_BrakeLampOn}
    Should Be True    ${res}

    Log    FCM节点丢失(10个周期)指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_BrakeLampOn}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat


4.7.3 危险报警灯状态指示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_TurnLampSta_Left为0x0和BCM_TurnLampSta_Right为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    0    BCM_TurnLampSta_Right    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x1和BCM_TurnLampSta_Right为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    1    BCM_TurnLampSta_Right    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Be True    ${res}

    Log    BCM节点丢失（500ms）指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.8 P档故障灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VhclPGearError为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Should Not Be True    ${res}
    Log    周期发送VhclPGearError为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}    Find Target Image    ${Img_PGearError}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_PGearError}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.9.1 主驾车门未关提醒指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    P/R挡，1、灯亮2、车模显示对应车门未关
    FOR    ${GearPos}    IN    0    3
        Log    P档和R档情况下，周期发送BCM_DoorAjarSta_FL为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}    Find Target Image    ${Img_DrvDoorOpen}
        Should Not Be True    ${res}
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        ${res}    Find Target Image    ${Img_DrvDoorOpen}
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
        Should Not Be True    ${res}    P/R挡情况下，出现主驾车门未关弹窗
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    1    2
        Log    D/N档
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    D/N档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
            Should Not Be True    ${res}
        END
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
            Should Be True    ${res}
        END
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop All Signals And Stop Logcat

4.9.2 副驾车门未关提醒指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    P/R挡，1、灯亮2、车模显示对应车门未关
    FOR    ${GearPos}    IN    0    3
        Log    P档和R档情况下，周期发送BCM_DoorAjarSta_FR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}    Find Target Image    ${Img_PassDoorOpen}
        Should Not Be True    ${res}
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        ${res}    Find Target Image    ${Img_PassDoorOpen}
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
        Should Not Be True    ${res}    P/R挡情况下，出现副驾车门未关弹窗
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    1    2
        Log    D/N档
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    D/N档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
            Should Not Be True    ${res}
        END
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
            Should Be True    ${res}
        END
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop All Signals And Stop Logcat

4.9.3 侧滑门未关提示指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    P/R挡，1、灯亮2、车模显示对应车门未关
    FOR    ${GearPos}    IN    0    3
        Log    P档和R档情况下，周期发送BCM_DoorAjarSta_RR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}    Find Target Image    ${Img_SideDoorOpen}
        Should Not Be True    ${res}
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        ${res}    Find Target Image    ${Img_SideDoorOpen}
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
        Should Not Be True    ${res}    P/R挡情况下，出现车门未关弹窗
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    1    2
        Log    D/N档
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    D/N档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
            Should Not Be True    ${res}
        END
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
            Should Be True    ${res}
        END
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop All Signals And Stop Logcat

4.9.4 后背门未关提醒指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    P/R挡，1、灯亮2、车模显示对应车门未关
    FOR    ${GearPos}    IN    0    3
        Log    P档和R档情况下，周期发送BCM_AjarSta_Trunk为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    P档和N档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}    Find Target Image    ${Img_TrunkDoorOpen}
        Should Not Be True    ${res}
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        ${res}    Find Target Image    ${Img_TrunkDoorOpen}
        # Should Be True    ${res}
        # ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
        # Should Not Be True    ${res}    P/R挡情况下，出现车门未关弹窗
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    1    2
        Log    D/N档
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        Log    D/N档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
            Should Not Be True    ${res}
        END
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Be True    ${res}
        Log    D挡需要检查弹窗文本
        IF    ${GearPos}==2
            ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
            Should Be True    ${res}
        END
        Log    节点丢失指示灯熄灭
        Delete Last Cyclic Can Message
        Sleep    2
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop All Signals And Stop Logcat

4.10 请将钥匙靠近点火线圈
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_IndicationKeyCloser为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Should Not Be True    ${res}

    Log    周期发送BCM_IndicationKeyCloser为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}    0.92
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_IndicationKeyCloser}
    Should Be True    ${res}
        
    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_IndicationKeyCloser}
    Should Not Be True    ${res}

    [Teardown]    Stop All Signals And Stop Logcat

4.11 提示请挂驻车档
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_IndicationShifttoNeutral为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Not Be True    ${res}
    Sleep    2s
        
    Log    周期发送BCM_IndicationShifttoNeutral为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Be True    ${res}
    Sleep    3
    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.12 钥匙电量低
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_KeyLoBattLvlWarn为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}    0.95
    Should Not Be True    ${res}
    Log    周期发送BCM_KeyLoBattLvlWarn为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}    0.95
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_KeyLoBattLvlWarn}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}    0.95
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_KeyLoBattLvlWarn}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.13 防盗认证未通过
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送INV_AntithftAuthRslt为0x0
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}    0.95
    Should Not Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x2
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}    0.95
    Should Not Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x1
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}    0.95
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_AntithftAuthRslt}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}    0.95
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_AntithftAuthRslt}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.14 钥匙离开车内警告
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_WarnKeyOutReminder为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Should Not Be True    ${res}
    Log    周期发送BCM_WarnKeyOutReminder为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}    0.92
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnKeyOutReminder}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnKeyOutReminder}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.15 钥匙未找到
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_WarnNoKeyFound为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Should Not Be True    ${res}
    Log    周期发送BCM_WarnNoKeyFound为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnNoKeyFound}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnNoKeyFound}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
    
4.16 车内存在有效钥匙警告
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BCM_AvaluebleKeyInCar为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    Is Element Exist    ${Txt_AvaluebleKeyInCar}
    Should Not Be True    ${res}
    Log    周期发送BCM_AvaluebleKeyInCar为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    周期发送BCM_AvaluebleKeyInCar为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_AvaluebleKeyInCar}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}=    Is Element Exist    ${Txt_AvaluebleKeyInCar}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
    
# 4.17 车窗初始化(预留)
#     [Setup]    Start Capture Logs And Set System PowerMode On
#     Clear ACC System Fault
#     Log    周期发送BCM_Pas_wdw_Init为0x1
#     ${message}=    Generate Can Message By Signal Name    BCM_Pas_wdw_Init    1
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Log    检查仪表显示
#     ${res}=    Is Element Exist    ${Txt_Pas_wdw_Init}
#     Should Not Be True    ${res}
#     Sleep    3s
#     Log    周期发送BCM_Pas_wdw_Init为0x0
#     ${message}=    Generate Can Message By Signal Name    BCM_Pas_wdw_Init    0
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Sleep    1s
#     Log    检查仪表显示
#     Take Screenshot And Log To Report
#     ${res}=    Is Element Exist    ${Txt_Pas_wdw_Init}
#     Should Be True    ${res}

#     Log    节点丢失指示灯熄灭
#     Delete Last Cyclic Can Message
#     Sleep    2
#     ${res}=    Is Element Exist    ${Txt_Pas_wdw_Init}
#     Should Not Be True    ${res}
#     [Teardown]    Stop All Signals And Stop Logcat
    
4.18 VCU信息提示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_InfoDisp为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x1}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x2}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}   ${Txt_VCU_InfoDisp0x3}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x4
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x4}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x5
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x5}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x6
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    6
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x6}
    Should Be True    ${res}
    # Log    周期发送VCU_InfoDisp为0x7
    # ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    7
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Sleep    1s
    # Log    检查仪表显示
    # ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x7}
    # Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x8
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    8
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x8}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x9
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    9
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0x9}
    Should Be True    ${res}
    # Log    周期发送VCU_InfoDisp为0xA
    # ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    10
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Sleep    1s
    # Log    检查仪表显示
    # Take Screenshot And Log To Report
    # ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xA}
    # Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xB
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    11
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xB}
    Should Be True    ${res}
    # Log    周期发送VCU_InfoDisp为0xc
    # ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    12
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Sleep    1s
    # Log    检查仪表显示
    # ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xC}
    # Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xD
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    13
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xD}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xE
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    14
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xE}
    Should Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xF
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    15
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_VCU_InfoDisp0xF}
    Should Be True    ${res}    
    [Teardown]    Stop All Signals And Stop Logcat
    
   
4.20 车辆动力系统故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_PCUFailSta 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_PCUFailSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_PCUFailSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_PCUFailSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_PCUFailSta 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_PCUFailSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_PCUFailSta}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_PCUFailSta}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭（和系统电源模式在同一节点，不做验证）
    # Delete Last Cyclic Can Message
    # Sleep    2
    # ${res}    Find Target Image    ${Img_VCU_PCUFailSta}
    # Should Not Be True    ${res}
    # ${res}=    Is Element Exist    ${Txt_VCU_PCUFailSta}
    # Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.21 动力系统Ready指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${var}    IN    1    3    0
        Log    周期发送VCU_PTActlOprtMode为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    ${var}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Should Not Be True    ${res}

        Log    周期发送VCU_PTActlOprtMode为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    2
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Should Be True    ${res}

        Log    节点丢失指示灯熄灭（和系统电源模式在同一节点，不做验证）
        # Delete Last Cyclic Can Message
        # Sleep    2
        # ${res}    Find Target Image    ${Img_ReadyLamp}
        # Should Not Be True    ${res}
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.23 定速巡航指示灯（低配）
    [Setup]    Start Capture Logs And Set System PowerMode On
    [Tags]    Stage2    ADAS
    Log    周期发送VCU_CruiseCtrlSta为0X0
    ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}    
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen}
    Should Not Be True    ${res}
    FOR    ${var}    IN    4    5
        Log    周期发送VCU_CruiseCtrlSta为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    ${var}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen}
        Should Be True    ${res}
    END
    Log    周期发送VCU_CruiseCtrlSta为0X3
    ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}    
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGray}
    Should Be True    ${res}
    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGray}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.24 定速巡航目标车速指示灯（低配）
    [Setup]    Start Capture Logs And Set System PowerMode On
    [Tags]    Stage2    ADAS
    Log    设置目标车速VCU_CruiseCtrTgtSpd在15,130km/h之间
    ${value}=    Set Variable    100
    # ${value}=    Evaluate    random.randint(15,130)    random
    ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 1.25))    math
    ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrTgtSpd    ${value}    VCU_CruiseCtrlSta    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    # ${res}=    Get Element Text    ${Txt_VCU_CruiseCtrTgtSpdId}
    ${res}=    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen_104}
    # Should Be Equal    104    ${dispval}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen_104}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.27 电机过热
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_MotorHighTempWrning 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_MotorHighTempWrning    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示:跟随信号，最少3s
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Be True    ${res}
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    ${Txt_VCU_MotorHighTempWrning}
    Should Be True    ${res}
    Log    周期发送VCU_MotorHighTempWrning 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_MotorHighTempWrning    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    3s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    ${Txt_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    Log    周期发送VCU_MCUHighTempWrning 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_MCUHighTempWrning    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Be True    ${res}
    ${res}=    Get Element Text And Match    ${Txt_ClusterWaringID}    ${Txt_VCU_MCUHighTempWrning}
    Should Be True    ${res}
    Sleep    1s
    Log    信号丢失≥10倍周期500ms亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_ClusterWaringID}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.28 陡坡缓降(HDC)工作及报警指示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_HDCStatus 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_HDCStatus    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_HDCStatus}
    Should Not Be True    ${res}
    Log    周期发送VCU_HDCStatus 为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_HDCStatus    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_HDCStatus}
    Should Be True    ${res}

    Log    节点丢失指示灯熄灭(和系统电源模式在同一节点，不做验证)
    # Delete Last Cyclic Can Message
    # Sleep    2
    # ${res}    Find Target Image    ${Img_VCU_HDCStatus}
    # Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.29.1 间接式胎压报警灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TMPS_AbnmPrsrWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Text Matchs    ${Txt_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TMPS_AbnmPrsrWarn    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Text Matchs    ${Txt_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    Sleep    1s
    Log    信号丢失≥10倍周期500ms灯亮，文本消失
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Text Matchs    ${Txt_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.29.2 间接式胎压报警灯-FL
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_FL    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFL}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_FL    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFL}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms灯亮，文本消失
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFL}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.29.3 间接式胎压报警灯-FR
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_FR    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFR}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_FR    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFR}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms灯亮，文本消失
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnFR}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.29.4 间接式胎压报警灯-RL
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_RL    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRL}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_RL    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRL}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms灯亮，文本消失
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRL}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.29.5 间接式胎压报警灯-RR
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_RR    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRR}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TPMS_PressureSta_RR    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRR}
    Should Be True    ${res}

    Log    信号丢失≥10倍周期500ms灯亮，文本消失
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarnRR}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.30.1 主驾安全带未系报警指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    1    SRS_DrvSeatbeltBuckleValid    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s  
    ${res}    Is Element Exist    ${Img_Other_Seat_Belt_Id}   
    Should Not Be True    ${res}

    Log    连续检查5次，验证主驾安全带未系报警指示灯闪烁问题
    ${i}=   Set Variable    1  
    WHILE    ${i} < 6
        ${res}    Is Element Exist    ${Img_Driv_Seat_Belt_Id}   
        IF    ${res} == True
            BREAK
        END
        Sleep    1s
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} < 6
        FAIL    主驾安全带未系报警指示灯亮
    END

    Log    周期发送SRS_DrvSeatbeltBuckleValid为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    0    SRS_DrvSeatbeltBuckleValid    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1.5s
    Log    连续检查3次，验证主驾安全带未系报警指示灯闪烁问题
    ${i}=   Set Variable    1  
    WHILE    ${i} < 6
        ${res}    Find Target Image    ${Img_DrvSeatBelt}    0.7
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} < 6
        FAIL    主驾安全带未系报警指示灯亮
    END
    Log    周期发送SRS_DrvSeatbeltBuckleValid为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    1    SRS_DrvSeatbeltBuckleValid    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1.5s
    Log    连续检查3次，验证主驾安全带未系报警指示灯闪烁问题
    ${i}=   Set Variable    1  
    WHILE    ${i} < 6
        ${res}    Find Target Image    ${Img_DrvSeatBelt}    0.7
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} < 6
        FAIL    主驾安全带未系报警指示灯亮
    END
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    0    SRS_DrvSeatbeltBuckleValid    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1.5s
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Should Be True    ${res}

    Log    信号丢失≥500ms灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.30.2 副驾安全带未系报警指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    设置表显车速小于5
    ${i}=    Evaluate    random.randint(0,69)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    Log    设置表显车速大于等于5
    ${i}=    Evaluate    random.randint(70,3537)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}

    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    0    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}

    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    1    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}

    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Be True    ${res}

    Log    信号丢失≥500ms灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${i}=   Set Variable    1  
    WHILE    ${i} < 4
        ${res}    Find Target Image    ${Img_PassSeatBelt}
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} == 4
        FAIL    副驾安全带未系报警指示灯未亮
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.30.3 中间座位安全带未系报警指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    设置表显车速小于5
    ${i}=    Evaluate    random.randint(0,69)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    1    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    设置表显车速大于等于5
    ${i}=    Evaluate    random.randint(70,3537)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    1    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}

    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    0    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}

    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1   SRS_MidSeatOccupantSensorSts    1    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Be True    ${res}

    Log    信号丢失≥500ms灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${i}=   Set Variable    1  
    WHILE    ${i} < 4
        ${res}    Find Target Image    ${Img_MidSeatBelt}
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} == 4
        FAIL    中间座位安全带未系报警指示灯未亮
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.30.4 副驾-中间座位安全带未系报警指示灯轮流显示
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    设置表显车速大于等于5
    ${i}=    Evaluate    random.randint(70,3537)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${i}=   Set Variable    1  
    WHILE    ${i} < 4
        ${res}    Find Target Image    ${Img_MidSeatBelt}
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} == 4
        FAIL    中间座位安全带未系报警指示灯未亮
    END

    ${i}=   Set Variable    1  
    WHILE    ${i} < 4
        ${res}    Find Target Image    ${Img_PassSeatBelt}
        IF    ${res} == True
            BREAK
        END
        ${i}=   Evaluate    ${i}+1
    END
    IF    ${i} == 4
        FAIL    副驾安全带未系报警指示灯未亮
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.31 安全气囊报警灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送SRS_AirbagWarningLampSts,SRS_PassengerAirbagSta_Rsvr为0x1,0x0
    ${message}=    Generate Can Message By Signal Name    SRS_AirbagWarningLampSts    1    SRS_PassengerAirbagSta_Rsvr    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_SRS_AirbagWarningLampSts}
    Should Be True    ${res}
    Log    副驾安全气囊禁用不可测 byjun112025
    # ${res}    Find Target Image    ${Img_SRS_PassengerAirbagSta_Rsvr}
    # Should Be True    ${res}
    Log    周期发送SRS_AirbagWarningLampSts,SRS_PassengerAirbagSta_Rsvr为0x0,0x1
    ${message}=    Generate Can Message By Signal Name    SRS_AirbagWarningLampSts    0    SRS_PassengerAirbagSta_Rsvr    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_SRS_AirbagWarningLampSts}
    Should Not Be True    ${res}
    # ${res}    Find Target Image    ${Img_SRS_PassengerAirbagSta_Rsvr}
    # Should Not Be True    ${res}

    Log    SRS信号丢失≥10倍周期500ms亮安全气囊报警灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_SRS_AirbagWarningLampSts}
    Should Be True    ${res}
    # ${res}    Find Target Image    ${Img_SRS_PassengerAirbagSta_Rsvr}
    # Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat
   
4.32 低速行人警示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    该功能在KL15 OFF/ON条件下工作。
    Log    周期发送AVAS_State 为0x1
    ${message}=    Generate Can Message By Signal Name    AVAS_State    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_AVAS_State}
    Should Not Be True    ${res}
    Log    周期发送AVAS_State 为0x0
    ${message}=    Generate Can Message By Signal Name    AVAS_State    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_AVAS_State}
    Should Be True    ${res}

    Log    AVAS信号丢失≥10倍周期亮灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_AVAS_State}
    Should Be True    ${res}    AVAS信号丢失≥10倍周期未亮灯
    [Teardown]    Stop All Signals And Stop Logcat

4.33 绝缘故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_InsulationWrningDistgsh 为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Not Be True    ${res}
    Log    周期发送BMS_InsulationWrningDistgsh 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X1}
    Should Be True    ${res}
    Log    周期发送BMS_InsulationWrningDistgsh 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X2}
    Should Be True    ${res}

    Log    	BMS节点丢失(500ms)亮灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}    	BMS节点丢失(500ms)未亮灯
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X2}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.34 动力电池切断指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_PwrTrainConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}
    Should Not Be True    ${res}
    Log    周期发送BMS_PwrTrainConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect} 
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_PowerBattDisconn}
    Should Be True    ${res}

    Log    	BMS节点丢失(500ms)亮灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}
    Should Be True    ${res}    	BMS节点丢失(500ms)未亮灯
    ${res}=    Is Element Exist    ${Txt_PowerBattDisconn}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.36 热失控故障指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    该功能在KL15 OFF/ON条件下工作。
    Log    周期发送BMS_ThermalrunawayWrn 为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Not Be True    ${res}
    Log    周期发送BMS_ThermalrunawayWrn 为0x2
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Not Be True    ${res}
    Log    周期发送BMS_ThermalrunawayWrn 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_BMS_ThermalrunawayWrn}
    Should Be True    ${res}

    Log    	BMS节点丢失(500ms)亮灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Be True    ${res}    	BMS节点丢失(500ms)未亮灯
    ${res}=    Is Element Exist   ${Txt_ClusterWaringID}  
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.37.1 交流充电枪连接指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    该功能在KL15 OFF/ON条件下工作。
    Log    周期发送IPU_OBC_InletConnctSta为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_InletConnctSta为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    Log    周期发送IPU_OBC_InletConnctSta为0x1
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Be True    ${res}

    Log    		IPU与CCU节点丢失(1000ms)灭灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}    	IPU与CCU节点丢失(1000ms)未灭灯
    [Teardown]    Stop All Signals And Stop Logcat

4.37.2 直流充电枪连接指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_DCS_InletConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    Log    周期发送BMS_DCS_InletConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Be True    ${res}

    Log    		IPU与CCU节点丢失(1000ms)灭灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}    	IPU与CCU节点丢失(1000ms)未灭灯
    [Teardown]    Stop All Signals And Stop Logcat

4.38 动力蓄电池低荷电状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_BatSOC_Rpt大于10%
    ${value}=    Evaluate    random.uniform(10.1,100.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    2s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Should Not Be True    ${res}
    Log    周期发送BMS_BatSOC_Rpt小于等于10%
    ${value}=    Evaluate    random.uniform(0.1,10.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    10
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Should Be True    ${res}

    Log    BMS节点丢失(500ms)黄灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_BatteryLow}
    Should Be True    ${res}    	BMS节点丢失(500ms)未亮黄灯
    [Teardown]    Stop All Signals And Stop Logcat

4.39.2 制动系统故障指示灯—ESC_EBDFailed
    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送ESC_EBDFailed 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送ESC_EBDFailed 为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}
    ${res}    Is Element Exist    ${Txt_ESC_HMI_WarningOn0x1}
    Should Be True    ${res}

    Log    节点丢失(500ms)亮红灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}    	节点丢失(500ms)未亮红灯
    ${res}    Is Element Exist    ${Txt_ESC_HMI_WarningOn0x1}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.39.3 制动系统故障指示灯-EHB_EPB_WarnLampSta
    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x3
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    3    EHB_BrakeLiquidLevelWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    1    EHB_BrakeLiquidLevelWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Be True    ${res}

    Log    节点丢失(500ms)亮红灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}    	节点丢失(500ms)未亮红灯
    [Teardown]    Stop All Signals And Stop Logcat

4.39.4 制动系统故障指示灯-EHB_BrakeLiquidLevelWarn
    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送EHB_BrakeLiquidLevelWarn 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EHB_BrakeLiquidLevelWarn}
    Should Be True    ${res}

    Log    节点丢失(500ms)亮红灯
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Be True    ${res}    	节点丢失(500ms)未亮红灯
    ${res}    Is Element Exist   ${Txt_EHB_BrakeLiquidLevelWarn}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.40 AutoHold指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送EHB_AVHLampReq 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReq}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReq}
    Should Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x2
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReqGreen}
    Should Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReqGreen}
    Should Not Be True    ${res}

    Log    节点丢失(500ms)黄灯常亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_EHB_AVHLampReq}
    Should Be True    ${res}    	节点丢失(500ms)未黄灯常亮
    [Teardown]    Stop All Signals And Stop Logcat

4.41.1 自动驻车故障指示灯1
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送EHB_AVHDispMSG 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}
    ${res}    get_element_text_and_match   ${Txt_ClusterWaringID}   ${Txt_EHB_AVHDispMSG0X1}
    Should Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x2
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}
    ${res}    get_element_text_and_match   ${Txt_ClusterWaringID}   ${Txt_EHB_AVHDispMSG0X2}
    Should Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}
    ${res}    get_element_text_and_match   ${Txt_ClusterWaringID}   ${Txt_EHB_AVHDispMSG0X3}
    Should Be True    ${res}

    Log    节点丢失(500ms)灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}    	节点丢失(500ms)灯未常
    ${res}    Is Element Exist   ${Txt_ClusterWaringID}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

    
4.41.2 自动驻车故障指示灯2
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${var}    IN    1    3    4    5    6
        Log    周期发送EHB_EPB_DisplayMsgID 为 ${var}
        ${message}=    Generate Can Message By Signal Name    EHB_EPB_DisplayMsgID    ${var}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Sleep    1s
        Log    检查仪表显示
        ${res}=    Find Target Image    ${Img_EHB_AVHDispMSG}
        Should Not Be True    ${res}
    END
    Log    周期发送EHB_EPB_DisplayMsgID 为 0x2
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_DisplayMsgID    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}=    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}
    ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}   ${Txt_EHB_EPB_DisplayMsg0X2}
    Should Be True    ${res}

    Log    节点丢失(500ms)灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Be True    ${res}    	节点丢失(500ms)灯未常
    ${res}    Is Element Exist   ${Txt_ClusterWaringID}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

4.42 驻车指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送EHB_EPB_ParkLampSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_ParkLampSta 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_ParkLampSta 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Be True    ${res}

    Log    节点丢失(500ms)灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Be True    ${res}    	节点丢失(500ms)灯未常
    [Teardown]    Stop All Signals And Stop Logcat


4.45 ESC关闭指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送ESC_ESCDisable为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Should Not Be True    ${res}

    Log    节点丢失(500ms)灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ESCOff}
    Should Be True    ${res}    	节点丢失(500ms)灯未常
    [Teardown]    Stop All Signals And Stop Logcat

4.46 电子助力转向系统（EPS）故障报警灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送EPS_FaultLvl 为 0x0
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x1
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EPS_Fault}
    Should Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x2
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EPS_Fault}
    Should Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x3
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}

    Log    节点丢失(500ms)灯亮
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Be True    ${res}    	节点丢失(500ms)灯未常
    [Teardown]    Stop All Signals And Stop Logcat

4.47 防侧翻（RMI）状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送ESC_RMIActiveSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_RMIActiveSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_RMIActiveSta}
    Should Not Be True    ${res}
    Log    周期发送ESC_RMIActiveSta 为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_RMIActiveSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_RMIActiveSta}
    Should Be True    ${res}

    Log    	信号丢失(500ms)灯灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_ESC_RMIActiveSta}
    Should Not Be True    ${res}    	节点丢失(500ms)灯未灭
    [Teardown]    Stop All Signals And Stop Logcat


4.50.1 交流充电状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${value}    IN RANGE    0    13
        Log    周期发送IPU_OBC_ActlOprtMode为${value} 
        ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_Charging}
        IF    ${value} == 2
            Should Be True    ${res}
            Log    	信号丢失(500ms)灯灭
            Delete Last Cyclic Can Message
            Sleep    2
            ${res}    Find Target Image    ${Img_Charging}
            Should Not Be True    ${res}    	节点丢失(500ms)灯未灭
        ELSE
           Should Not Be True    ${res}
        END
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.50.2 直流充电状态指示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${value}    IN RANGE    0    8
        Log    周期发送BMS_DCS_ActOprtMode为${value}
        ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_Charging}
        IF    ${value} == 5
            Should Be True    ${res}
            Log    	信号丢失(500ms)灯灭
            Delete Last Cyclic Can Message
            Sleep    2
            ${res}    Find Target Image    ${Img_Charging}
            Should Not Be True    ${res}    	节点丢失(500ms)灯未灭
        ELSE
           Should Not Be True    ${res}
        END
    END
    [Teardown]    Stop All Signals And Stop Logcat

4.50.3 V2L放电状态提示灯
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x8
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    8    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Be True    ${res}
    Log    	信号丢失(500ms)灯灭
    Delete Last Cyclic Can Message
    Sleep    2
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}    	节点丢失(500ms)灯未灭
    [Teardown]    Stop All Signals And Stop Logcat

4.51 维修模式/拖车模式
    [Setup]    Start Capture Logs And Set System PowerMode On
    FOR    ${value}    IN RANGE    0    13
        Log    周期发送EHB_EPB_SystemState${value}
        ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
        Sleep    1s
        Log    检查仪表显示
        IF    ${value} == 6
            ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_EHB_EPB_SystemState0x6}
            Should Be True    ${res}
            Log    	信号丢失(500ms)不弹框
            Delete Last Cyclic Can Message
            Sleep    2
            ${res}=    Is Element Exist   ${Txt_ClusterWaringID}    
            Should Not Be True    ${res}
        ELSE IF    ${value} == 8
            ${res}=    get_element_text_and_match   ${Txt_ClusterWaringID}    ${Txt_EHB_EPB_SystemState0x8}
            Should Be True    ${res}
            Log    	信号丢失(500ms)不弹框
            Delete Last Cyclic Can Message
            Sleep    2
            ${res}=    Is Element Exist   ${Txt_ClusterWaringID}    
            Should Not Be True    ${res}
        ELSE
            ${res}=    Is Element Exist   ${Txt_ClusterWaringID}    
            Should Not Be True    ${res}
        END
    END
    [Teardown]    Stop All Signals And Stop Logcat

5.1.1 充电剩余时间
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_DC_AC_RemChrgTime为1~4095分钟中间的一个数
    ${value}=    Evaluate    random.randint(1,4095)    random
    ${hours}=    Evaluate    str(${value} // 60)
    ${mins}=    Evaluate    str(${value} % 60)
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    ${value}    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    IS ELEMENT EXIST       ${Txt_ChrgStateDetailId}
    Should Be True    ${res}

    Log     获取充电剩余时间
    ${res}=    get_charg_remaing_time     
    Should Be Equal    ${res[0]}    ${hours}
    Should Be Equal    ${res[1]}    ${mins}

    Log    周期发送BMS_DC_AC_RemChrgTime为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    Take Screenshot And Log To Report

    Log     获取充电剩余时间
    ${res}=    get_charg_remaing_time     
    Should Be Equal    ${res[0]}    0
    Should Be Equal    ${res[1]}    0
    
    [Teardown]    Stop All Signals And Stop Logcat

5.1.2 充电电压信息-车机侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    显示形式:整数显示（只显示整数部分
    ${value}=    Evaluate    random.randint(0,1000)    random
    ${dispval}=    Evaluate    str(int(${value}))
    
    Log    置BMS_RunState为3(非5，预热)
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    对手件发送充电电压值
    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    ${value}    BMS_HVBatActlVoltageV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    显示正在充电界面
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    
    Log    检查正在充电界面
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}

    Log    检查充电电压
    ${res}=    Get Element Text    ${Txt_ChrgVoltHUId}
    Should Be Equal    ${res}    ${dispval} V
    [Teardown]    Stop All Signals And Stop Logcat

5.1.3 充电电流信息-车机侧
    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    充电电流信息-车机侧显示形式：保留一位小数
    ${value}=    Evaluate    random.randint(-10000,10000)*0.1    random
    ${value}=    Evaluate    '{:.1f}'.format(${value})
    ${dispval}=    Evaluate    abs(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    ${value}    BMS_RunState    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    显示正在充电界面
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}

    Log    充电电流应为：${value}
    ${res}=    Get Element Text    ${Txt_ChrgCurHUId}
    Should Be Equal As Strings    ${res}    ${dispval} A
    [Teardown]    Stop All Signals And Stop Logcat

5.1.3 充电功率信息-车机侧
    [Setup]    Start Capture Logs And Set System PowerMode On

    Log    充电电流信息-车机侧显示形式：保留一位小数
    ${value}=    Evaluate    random.randint(-10000,10000)*0.1    random
    ${value}=    Evaluate    '{:.1f}'.format(${value})
    ${dispval}=    Evaluate    ${value}
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    ${value}    BMS_RunState    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    显示正在充电界面
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    对手件发送充电电压值
    ${value2}=    Evaluate    random.randint(0,1000)    random
    ${dispval}=    Evaluate    str(int(${value2}))

    Log    计算功率值
    ${value_power}=    Evaluate    '{:.1f}'.format(abs(${value}*${value2}/1000))

    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    ${value2}    BMS_HVBatActlVoltageV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}

    Log    充电功率应为：${value_power}
    ${res}=    Get Element Text    ${Txt_ChrgPowerHUId}
    Should Be Equal As Strings    ${res}    ${value_power} KW
    [Teardown]    Stop All Signals And Stop Logcat

5.1.4 充电模式-快充-车机侧
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_RunState><0x5
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    3 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    
    Log    周期发送BMS_DCS_InletConnectSta为1(连接) BMS_DCS_ActOprtMode为5(充电中)
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s

    Log    周期发送BMS_DCS_InletConnectSta为1(连接) BMS_DCS_ActOprtMode为5(充电完成)
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    6
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    ${res1}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Be True    ${res1}

    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    ${res1}=    Is Element Exist    ${Txt_ChrgStateDetailId}
    Should Be True    ${res1}
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    ${res1}=    Is Element Exist    ${Txt_ChrgStateDetailId}
    Should Not Be True    ${res1}
    [Teardown]    Stop All Signals And Stop Logcat

5.1.5 充电模式-慢充-充电完成
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    充电完成
    ${message}=    Generate Can Message By Signal Name       VCU_OBCOprtCmdToICU    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    充电中
    ${message}=    Generate Can Message By Signal Name       IPU_OBC_ActlOprtMode    2    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s

    Log    充电完成
    ${message}=    Generate Can Message By Signal Name       IPU_OBC_ActlOprtMode    11    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res1}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Be True    ${res1}

    Log    慢充完成，不显示“剩余时间”
    ${res1}=    Get Element Text    ${Txt_ChrgStateDetailId}
    Should Contain    ${res1}    充电已完成

    [Teardown]    Stop All Signals And Stop Logcat

5.1.6 充电模式-慢充-充电中
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    充电完成
    ${message}=    Generate Can Message By Signal Name       VCU_OBCOprtCmdToICU    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    ${message}=    Generate Can Message By Signal Name       IPU_OBC_ActlOprtMode    2    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res1}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res1}

    Log    正在充电，显示“剩余时间”
    ${res1}=    Get Element Text    ${Txt_ChrgStateDetailId}
    Should Contain    ${res1}    剩余时间
    [Teardown]    Stop All Signals And Stop Logcat

5.1.7 充电模式-慢充-放电中
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    慢充放电中
    ${message}=    Generate Can Message By Signal Name       VCU_OBCOprtCmdToICU    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    ${message}=    Generate Can Message By Signal Name       IPU_OBC_ActlOprtMode    7    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    
    Log    仪表侧放电指示灯点亮
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}

    Log    检查车机侧显示
    ${res1}=    Is Element Exist    ${Txt_DisCharging}
    Should Not Be True    ${res1}

    Log    车机侧显示"放电枪已连接，正在放电中"
    ${res1}=    Is Element Exist    ${Txt_ChrgStateDetailId}
    Should Not Be True    ${res1}    V2V Ddischarging时，车机侧显示"放电枪已连接，正在放电中"

    ${message}=    Generate Can Message By Signal Name       IPU_OBC_ActlOprtMode    8    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    
    Log    仪表侧放电指示灯点亮
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Be True    ${res}

    Log    检查车机侧显示
    ${res1}=    Is Element Exist    ${Txt_DisCharging}
    Should Be True    ${res1}

    Log    车机侧显示"放电枪已连接，正在放电中"
    ${res1}=    Get Element Text    ${Txt_ChrgStateDetailId}
    Should Contain    ${res1}    放电枪已连接，正在放电中
    [Teardown]    Stop All Signals And Stop Logcat


5.1.8 电量显示-车机侧
    [Setup]    Start Capture Logs And Set System PowerMode On

    ${bat_soc} =     Evaluate    '{:.1f}'.format(random.randint(0,1000)*0.1)    random
    ${display_soc}=     Evaluate    int(${bat_soc})
    Log    随机发送电量为${bat_soc}
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${bat_soc}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    0    BMS_RunState    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    显示正在充电界面
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查电量显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Txt_ChrgSOCHUId}
    Should Be Equal As Strings    ${res}    ${display_soc}% 
    [Teardown]    Stop All Signals And Stop Logcat

5.2.1 充放电页面-预约中-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送IPU_OBC_InletConnctSta为0x2
    ${message}=    Generate Can Message By Signal Name       IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    周期发送VCU_ACChrgMode为0x2: 预约充电开启
    ${message}=    Generate Can Message By Signal Name       VCU_ACChrgMode    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_ChargingReserved}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_ChargingReserved}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.2.2 充放电页面-充电中-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送VCU_VhclActlGearPos为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送BMS_RunState><0x5
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    3 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送IPU_OBC_ActlOprtMode为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    仪表侧应有充电中黄色图标
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    Log    车机侧显示"充电中"
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Btn_ChargCloseRes_Id}
    Should Be True    ${res}
    Log    点击关闭，显示小窗口
    Click Element    ${Btn_ChargCloseRes_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Not Be True    ${res}    小窗口不显示电池模型
    ${res}    Is Element Exist    ${Img_Charg_State_thumbnail_view_Id}
    Should Be True    ${res}    小窗口显示充放电状态
    
    Log    点击小窗口，回到充放电主页
    Click Element    ${Img_Charg_State_thumbnail_view_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Be True    ${res}    充放电主页显示电池模型
    
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}    信号消失仪表侧不显示充电灯
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Not Be True    ${res}    信号消失车机侧不显示充电状态
    [Teardown]    Stop All Signals And Stop Logcat

5.2.3.1 充放电页面-电池加热中-车辆上电(慢充)
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_RunState><0x5
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    5 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    周期发送IPU_OBC_ActlOprtMode为0x2
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2    IPU_OBC_InletConnctSta    2    
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    仪表侧应有充电中黄色图标
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    Log    车机侧显示"充电中"
    ${res}=    Is Element Exist    ${Txt_Heating_new}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Btn_ChargCloseRes_Id}
    Should Be True    ${res}
    Log    点击关闭，显示小窗口
    Click Element    ${Btn_ChargCloseRes_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Not Be True    ${res}    小窗口不显示电池模型
    ${res}    Is Element Exist    ${Img_Charg_State_thumbnail_view_Id}
    Should Be True    ${res}    小窗口显示充放电状态
    
    Log    点击小窗口，回到充放电主页
    Click Element    ${Img_Charg_State_thumbnail_view_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Be True    ${res}    充放电主页显示电池模型
    
    Delete Last Cyclic Can Message
    Sleep    2s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}    信号消失仪表侧不显示充电灯
    ${res}=    Is Element Exist    ${Txt_Heating_new}
    Should Not Be True    ${res}    信号消失车机侧不显示充电状态
    [Teardown]    Stop All Signals And Stop Logcat

5.2.3.2 充放电页面-电池加热中-车辆上电(快充)
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_RunState><0x5
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    5 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}

    Log    检查BMS_DCS_ActOprtMode为5 ，逻辑同上
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    5    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    仪表侧应有充电中黄色图标
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    Log    车机侧显示"充电中"
    ${res}=    Is Element Exist    ${Txt_Heating_new}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Btn_ChargCloseRes_Id}
    Should Be True    ${res}
    Log    点击关闭，显示小窗口
    Click Element    ${Btn_ChargCloseRes_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Not Be True    ${res}    小窗口不显示电池模型
    ${res}    Is Element Exist    ${Img_Charg_State_thumbnail_view_Id}
    Should Be True    ${res}    小窗口显示充放电状态
    
    Log    点击小窗口，回到充放电主页
    Click Element    ${Img_Charg_State_thumbnail_view_Id}
    ${res}=    Is Element Exist    ${Img_Charg_view_battery_mode_Id}
    Should Be True    ${res}    充放电主页显示电池模型
    
    Delete Last Cyclic Can Message
    Sleep    2s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}    信号消失仪表侧不显示充电灯
    ${res}=    Is Element Exist    ${Txt_Heating_new}
    Should Not Be True    ${res}    信号消失车机侧不显示充电状态
    [Teardown]    Stop All Signals And Stop Logcat

5.2.4 充电完成界面-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    
    Log    周期发送BMS_DCS_InletConnectSta为1(连接) BMS_DCS_ActOprtMode为5(充电中)
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    5
    Sleep    1s

    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查车机侧显示
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name     BMS_DCS_ActOprtMode    6
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res1}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Be True    ${res1}
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res1}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Not Be True    ${res1}

    Log    IPU_OBC_ActlOprtMode从0x2：Charging跳转到0x3Charge_stopping
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s

    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    3   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Be True    ${res}

    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Not Be True    ${res}

    Log    周期发送VCU_OBCOprtCmdToICU为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_OBCOprtCmdToICU    3   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Be True    ${res}

    Log    周期发送VCU_OBCOprtCmdToICU为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_OBCOprtCmdToICU    0   
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    ${res}=    Is Element Exist    ${Txt_DCS_ActOprtMode_0x6}
    Should Not Be True    ${res}
    
    [Teardown]    Stop All Signals And Stop Logcat

5.2.5 充电错误界面-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送BMS_DCS_ActOprtMode为0x4
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    4
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_ChargingError}
    Should Be True    ${res}
    Log    周期发送BMS_DCS_ActOprtMode为0x7
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_ChargingError}
    Should Be True    ${res}
    # Log    周期发送IPU_OBC_SysFailSta为0x1
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_SysFailSta    1
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Log    检查仪表显示
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${res}=    Is Element Exist    ${Txt_ChargingError}
    # Should Be True    ${res}
    # Log    周期发送IPU_OBC_SysFailSta为0x2
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_SysFailSta    2
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Log    检查仪表显示
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${res}=    Is Element Exist    ${Txt_ChargingError}
    # Should Be True    ${res}
    Log    周期发送IPU_OBC_SysFailSta为0x3
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_SysFailSta    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s
    Log    检查仪表显示
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_ChargingError}
    Should Be True    ${res}
    # Log    周期发送IPU_OBC_SysFailSta为0x4
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_SysFailSta    4
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Log    检查仪表显示
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${res}=    Is Element Exist    ${Txt_ChargingError}
    # Should Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.2.6.1 放电中界面-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送IPU_OBC_ActlOprtMode为0x8
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    8    IPU_OBC_InletConnctSta    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

5.2.6.2 放电中界面-车内放电中-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送IPU_OBC_ActlOprtMode为0x8
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    8    IPU_OBC_InletConnctSta    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Be True    ${res}    仪表上只有文本提示“车内放电中”,A级
    ${res}=    Is Element Exist    ${Txt_InCarDischarging}
    Should Be True    ${res}    仪表上只有文本提示“车内放电中”,A级
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    Is Element Exist    ${Txt_InCarDischarging}
    Should Not Be True    ${res}    仪表上只有文本提示“车内放电中”,A级
    [Teardown]    Stop All Signals And Stop Logcat

5.2.7 放电停止界面-车辆上电
    [Setup]    Start Capture Logs And Set System PowerMode On
    Log    周期发送IPU_OBC_ActlOprtMode为0xB
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode        10
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_ChargingStopped}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    Is Element Exist    ${Txt_ChargingStopped}
    Should Not Be True    ${res}
    [Teardown]    Stop All Signals And Stop Logcat

# 5.3.1 预约中界面-休眠
#     [Setup]    Start Capture Logs And Set System PowerMode On
    # Clear ACC System Fault
#     Log    周期发送IPU_OBC_ActlOprtMode为0xB 
#     ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    11    IPU_OBC_InletConnctSta    2
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Log    检查仪表显示
#     Sleep    1s
#     ${res}    Find Target Image    ${Img_ChargeCable}
#     Should Be True    ${res}
#     ${res}=    Is Element Exist    ${Txt_ChargingReserved}
#     Should Be True    ${res}
#     Log    周期发送IPU_OBC_ActlOprtMode为0xC 
#     ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    12    IPU_OBC_InletConnctSta    2
#     Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#     Log    检查仪表显示
#     Sleep    1s
#     ${res}    Find Target Image    ${Img_ChargeCable}
#     Should Be True    ${res}
#     ${res}=    Is Element Exist    ${Txt_ChargingReserved}
#     Should Be True    ${res}
#     [Teardown]    Stop All Signals And Stop Logcat

# 5.3.2 插枪未充电-车辆下电
    # [Setup]    Start Capture Logs And Set System PowerMode On
    # Set System PowerMode Off
    # Clear ACC System Fault
    # Log    周期发送IPU_OBC_ActlOprtMode为0xB
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode        0    IPU_OBC_InletConnctSta    1
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Log    检查仪表显示
    # Sleep    1s
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${res}=    Is Element Exist    ${Txt_ChargingWaitting}
    # Should Be True    ${res}
    # Log    周期发送IPU_OBC_ActlOprtMode为0x0
    # ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    # Log    检查仪表显示
    # Sleep    1s
    # ${res}=    Is Element Exist    ${Txt_ChargingWaitting}
    # Should Not Be True    ${res}
    # [Teardown]    Stop All Signals And Stop Logcat