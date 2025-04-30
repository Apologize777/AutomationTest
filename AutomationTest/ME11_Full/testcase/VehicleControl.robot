*** Keywords ***
Exit CarControl Screen and Stop Capture Logs
    Stop Logcat
    Log    退出车辆控制页面
    ${return1}=    Is Element Exist    ${Txt_WelcomeUnlock}
    ${return2}=    Is Element Exist    ${Btn_SingleResId}
    IF    ${return1}==${True} or ${return2}==${True}
        Swipe Coordinates    962    126    962    526
        Sleep    0.5s
    END
    ${return}=    Is Element Exist    ${Btn_CarCtrlCloseResId}
    IF    ${return}==${True}
        Click Element    ${Btn_CarCtrlCloseResId}
    END

Power Off and Then On
    Log    先下电再上电
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    0.5s
    END

*** Settings ***
Documentation     车辆控制测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      VehicleControl
Resource          ../resources/robot_src/CommonUsed.robot
Resource          ../resources/robot_src/CanCommunication.robot

*** Test Cases ***
3.1.1 灯光控制_智能远光灯开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    周期发送FCM_HMASetFb为0x1
    ${message}=    Generate Can Message By Signal Name    FCM_HMASetFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查智能远光灯开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_SmartHighBeamOn}
    Should Be True    ${res}
    Log    周期发送FCM_HMASetFb为0x0
    ${message}=    Generate Can Message By Signal Name    FCM_HMASetFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查智能远光灯开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_SmartHighBeamOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.1.2 灯光控制_智能远光灯开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    打开开关并检查CDC下发信号0x1EB HU_HMA_EnableSw的值
    Capture Can Messages And Click Element Parallel    1EB    ${Btn_SmartHighBeamResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_HMA_EnableSw    1
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.2.1 雨刮间歇时间设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}        
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    FOR    ${val}    IN    0    1    2    3    4
        Log    周期发送BCM_WiprIntlTimeSetFb为${val}
        ${message}=    Generate Can Message By Signal Name    BCM_WiprIntlTimeSetFb    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查雨刮间歇时间设置状态
        Sleep    1s
        IF    ${val}==0
            ${res}    Find Target Image    ${Img_WiperIntervalLv1}
        ELSE IF    ${val}==1
            ${res}    Find Target Image    ${Img_WiperIntervalLv2}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_WiperIntervalLv3}
        ELSE IF    ${val}==3
            ${res}    Find Target Image    ${Img_WiperIntervalLv4}
        ELSE
            ${res}    Find Target Image    ${Img_WiperIntervalLv5}
        END
        Should Be True    ${res}
    END
    Log    周期发送BCM_WiprIntlTimeSetFb为0x5
    ${message}=    Generate Can Message By Signal Name    BCM_WiprIntlTimeSetFb    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查雨刮间歇时间设置状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_WiperIntervalNone}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.2.2 雨刮间歇时间设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END

    Log    周期发送BCM_WiprIntlTimeSetFb为0x7(reserved)
    ${message}=    Generate Can Message By Signal Name    BCM_WiprIntlTimeSetFb    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查雨刮间歇时间设置状态
    FOR    ${val}    IN    1    2    3    4    5
        Log    点击${val}档并检查CDC下发信号0x1D0 HU_WiprIntlTimeSet的值
        ${level}=    Catenate    SEPARATOR=    ${Btn_WiprIntlTimeLvResId}    ${val}
        Capture Can Messages And Click Element Parallel    1D0    ${level}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_WiprIntlTimeSet    ${val}
        Should Be True    ${res}
        Sleep    0.5s
    END
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.3.1 伴我回家设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    FOR    ${val}    IN    0    1    2    3    4
        Log    周期发送BCM_FlwrMeHmCtrlFb为${val}
        ${message}=    Generate Can Message By Signal Name    BCM_FlwrMeHmCtrlFb    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查伴我回家设置状态
        Sleep    1s
        IF    ${val}==0
            ${res}    Find Target Image    ${Img_FollowMeHmOff}
        ELSE IF    ${val}==1
            ${res}    Find Target Image    ${Img_FollowMeHm30s}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_FollowMeHm60s}
        ELSE IF    ${val}==3
            ${res}    Find Target Image    ${Img_FollowMeHm90s}
        ELSE
            ${res}    Find Target Image    ${Img_FollowMeHm120s}
        END
        Should Be True    ${res}
    END
    Log    周期发送BCM_FlwrMeHmCtrlFb为0x5
    ${message}=    Generate Can Message By Signal Name    BCM_FlwrMeHmCtrlFb    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查伴我回家设置状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_FollowMeHmNone}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.3.2 伴我回家设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    周期发送BCM_FlwrMeHmCtrlFb为0x7(reserved)
    ${message}=    Generate Can Message By Signal Name    BCM_FlwrMeHmCtrlFb    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${val}    IN    1    2    3    4    5
        Log    点击${val}档并检查CDC下发信号0x1D0 HU_FlwrMeHmCtrl的值
        ${level}=    Catenate    SEPARATOR=    ${Btn_FollowMeHomeLvResId}    ${val}
        Capture Can Messages And Click Element Parallel    1D0    ${level}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_FlwrMeHmCtrl    ${val}
        Should Be True    ${res}
        Sleep    0.5s
    END
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.4.1 按键背光亮度设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    FOR    ${val}    IN    0    1    2    3    4
        Log    周期发送BCM_BackLadjvalFb为${val}
        ${message}=    Generate Can Message By Signal Name    BCM_BackLadjvalFb    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查按键背光亮度设置状态
        Sleep    1s
        IF    ${val}==0
            ${res}    Find Target Image    ${Img_KeyBkgLightLv1}
        ELSE IF    ${val}==1
            ${res}    Find Target Image    ${Img_KeyBkgLightLv2}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_KeyBkgLightLv3}
        ELSE IF    ${val}==3
            ${res}    Find Target Image    ${Img_KeyBkgLightLv4}
        ELSE
            ${res}    Find Target Image    ${Img_KeyBkgLightLv5}
        END
        Should Be True    ${res}
    END
    Log    周期发送BCM_BackLadjvalFb为0x5
    ${message}=    Generate Can Message By Signal Name    BCM_BackLadjvalFb    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查按键背光亮度设置状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyBkgLightNone}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.4.2 按键背光亮度设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    周期发送BCM_BackLadjvalFb为0x7(reserved)
    ${message}=    Generate Can Message By Signal Name    BCM_BackLadjvalFb    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${val}    IN    1    2    3    4    5
        Log    点击${val}档并检查CDC下发信号0x1D0 CDC_BackLadjval的值
        ${level}=    Catenate    SEPARATOR=    ${Btn_KeyBackLadLvResId}    ${val}
        Capture Can Messages And Click Element Parallel    1D0    ${level}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    CDC_BackLadjval    ${val}
        Should Be True    ${res}
        Sleep    0.5s
    END
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.5.1 座椅加热
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_HomeResId}
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    FOR    ${val}    IN    0    1    2    3 
        Log    周期发送BCM_MaiDrvrSeatSts 为${val}
        ${message}=    Generate Can Message By Signal Name    BCM_MaiDrvrSeatSts    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查座椅加热设置状态
        Sleep    1s
        IF    ${val}==0
            ${res}    Find Target Image    ${Img_SeatHeatOff}
        ELSE IF    ${val}==1
            ${res}    Find Target Image    ${Img_SeatHeatLv1}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_SeatHeatLv2}
        ELSE IF    ${val}==3
            ${res}    Find Target Image    ${Img_SeatHeatLv3}
        END
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.5.2 座椅加热_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_HomeResId}
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送BCM_MaiDrvrSeatSts 为0
    ${message}=    Generate Can Message By Signal Name    BCM_MaiDrvrSeatSts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${level}    IN    @{Btn_ACSeatHeatId}
        ${val}=    SetVariable    ${Btn_ACSeatHeatId_Value_map}[${level}]
        Log    点击${level}档并检查CDC下发信号0x1D0 HU_MaiDrvrSeatHeat的值
        Capture Can Messages And Click Element Parallel    1D0    ${level}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_MaiDrvrSeatHeat    ${val}
        Should Be True    ${res}
        Sleep    0.5s
    END
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.6.1 方向盘加热
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_HomeResId}
    Click Element    ${Btn_ACBlowIconResId}
    Log    周期发送BCM_SteerWhlHeatSts0x0
    ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查方向盘加热icon状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_SteerWhlHeatStsOff}
    Should Be True    ${res}
    
    Log    周期发送BCM_SteerWhlHeatSts0x1
    ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查方向盘加热icon状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_SteerWhlHeatStsOn}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.6.2 方向盘加热_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_HomeResId}
    Click Element    ${Btn_ACBlowIconResId}
    Log    周期发送BCM_SteerWhlHeatSts0x0
    ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    点击${Btn_warm_wheelId}档并检查CDC下发信号0x1D0 HU_SteerWhlHeat的值
    Capture Can Messages And Click Element Parallel    1D0    ${Btn_warm_wheelId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_SteerWhlHeat    1
    Should Be True    ${res}

    Log    周期发送BCM_SteerWhlHeatSts0x1
    ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    点击${Btn_warm_wheelId}档并检查CDC下发信号0x1D0 HU_SteerWhlHeat的值
    Capture Can Messages And Click Element Parallel    1D0    ${Btn_warm_wheelId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_SteerWhlHeat    0
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs


3.7.1 驻车自动解锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    周期发送BCM_ParkAutoUnlockSetFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驻车自动解锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ParkingUnlockOff}
    Should Be True    ${res}
    Log    周期发送BCM_BackLadjvalFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驻车自动解锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ParkingUnlockOn}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.7.2 驻车自动解锁开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    周期发送BCM_BackLadjvalFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    打开开关并检查CDC下发信号0x1D0 HU_ParkAutoUnlckSet的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_ParkAutoUnlockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ParkAutoUnlckSet    2
    Should Be True    ${res}

    Log    周期发送BCM_BackLadjvalFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_ParkAutoUnlckSet的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_ParkAutoUnlockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ParkAutoUnlckSet    1
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.8.1 迎宾解锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    周期发送BCM_IllmndUnlockStsFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查迎宾解锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_WelcomeUnlockOn}
    Should Be True    ${res}
    Log    周期发送BCM_IllmndUnlockStsFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查迎宾解锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_WelcomeUnlockOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.8.2 迎宾解锁开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s

    Log    周期发送BCM_IllmndUnlockStsFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndUnlockSts的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_WelcomeUnlockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndUnlockSts    2
    Should Be True    ${res}
    
    Log    周期发送BCM_IllmndUnlockStsFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndUnlockSts的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_WelcomeUnlockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndUnlockSts    1
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.9.1 远离闭锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    周期发送BCM_IllmndLockStsFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查远离闭锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_AwayLockOn}
    Should Be True    ${res}
    Log    周期发送BCM_IllmndLockStsFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查远离闭锁开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_AwayLockOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.9.2 远离闭锁开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s

    Log    周期发送BCM_IllmndLockStsFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndLockSts的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_AwayLockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndLockSts    2
    Should Be True    ${res}
    Sleep    1s
    
    Log    周期发送BCM_IllmndLockStsFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndLockSts的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_AwayLockResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndLockSts    1
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.10.1 闭锁喇叭开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    周期发送BCM_LockHornOnStFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查闭锁喇叭开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_LockHornOn}
    Should Be True    ${res}
    Log    周期发送BCM_LockHornOnStFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查闭锁喇叭开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_LockHornOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.10.2 闭锁喇叭开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s

    Log    周期发送BCM_LockHornOnStFb为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查闭锁喇叭开关状态
    Log    打开开关并检查CDC下发信号0x1D0 HU_LockHornOnSt的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_LockHornResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LockHornOnSt    2
    Should Be True    ${res}
    Sleep    1s
    
    Log    周期发送BCM_LockHornOnStFb为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查闭锁喇叭开关状态
    Log    打开开关并检查CDC下发信号0x1D0 HU_LockHornOnSt的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_LockHornResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LockHornOnSt    1
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.11.1 低速行人报警开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    周期发送AVAS_State为0x1
    ${message}=    Generate Can Message By Signal Name    AVAS_State    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查低速行人报警开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowSpdWarnOn}
    Should Be True    ${res}
    Log    周期发送AVAS_State为0x0
    ${message}=    Generate Can Message By Signal Name    AVAS_State    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查低速行人报警开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowSpdWarnOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.11.2 低速行人报警开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s

    Log    周期发送AVAS_State为0x0
    ${message}=    Generate Can Message By Signal Name    AVAS_State    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x2FB HU_AVASSetKey的值
    Capture Can Messages And Click Element Parallel    2FB    ${Swt_LowSpeedWarnResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_AVASSetKey    1
    Should Be True    ${res}
    Sleep    1s

    Log    周期发送AVAS_State为0x1
    ${message}=    Generate Can Message By Signal Name    AVAS_State    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x2FB HU_AVASSetKey的值
    Capture Can Messages And Click Element Parallel    2FB    ${Swt_LowSpeedWarnResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_AVASSetKey    0
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.12.1 解锁主动通风开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    周期发送AC_ACUnlockVentSetFB为0x2
    ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查解锁主动通风关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_UnlockActVentOn}
    Should Be True    ${res}
    Log    周期发送AC_ACUnlockVentSetFB为0x1
    ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查解锁主动通风开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_UnlockActVentOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.12.2 解锁主动通风开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    0.5s
    Log    打开车辆设置页面
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Click Element    ${Txt_CarSettings}
        Sleep    0.5s
    END
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    1s

    Log    周期发送AC_ACUnlockVentSetFB为0x1
    ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_ACUnlockVentSet的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_UnlockAutoVentResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACUnlockVentSet    2
    Should Be True    ${res}
    Sleep    1s

    Log    周期发送AC_ACUnlockVentSetFB为0x2
    ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_ACUnlockVentSet的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_UnlockAutoVentResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACUnlockVentSet    1
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.1.1 驾驶模式-经济
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOModeOn}
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOModeOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.1.2 驾驶模式-经济_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
    ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    1
    Capture Can Messages And Click Element Parallel    1D0    ${element}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    1
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.2.1 驾驶模式-AI
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIModeOn}
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIModeOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.2.2 驾驶模式-AI_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
    ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    2
    Capture Can Messages And Click Element Parallel    1D0    ${element}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    2
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.1 驾驶模式-个性化
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PersonalizedModeOn}
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PersonalizedModeOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.2 驾驶模式-个性化_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
    ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    3
    Capture Can Messages And Click Element Parallel    1D0    ${element}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    3
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.3 驾驶模式-个性化_驾驶驱动强度
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_DrivingPwrId}
    Should Be True    ${res}
    
    ${value}=    Evaluate    random.randint(0,100)    random
    Log    周期发送VCU_VehActDrivingPwr为${value}
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrivingPwr    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_DrivingPwrId}
    Should Be Equal    ${res}    ${value}%
    
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.4 驾驶模式-个性化_驾驶驱动强度_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_DrivingPwrId}
    Should Be True    ${res}

    Log    slide the drivepwr then check the cdc out can msg
    ${value}=    Evaluate    random.randint(0,100)    random
    Capture Can Messages And Click Element Parallel    1D0    ${Seekbar_DrivingPwrId}    slide    0    100    ${value}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingPowerSet    ${value}
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.5 驾驶模式-个性化_能量回收强度
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_RecuperatePwrId}
    Should Be True    ${res}
    
    ${value}=    Evaluate    random.randint(0,100)    random
    Log    周期发送VCU_VehActRecuperatePwr为${value}
    ${message}=    Generate Can Message By Signal Name    VCU_VehActRecuperatePwr    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_RecuperatePwrId}
    Should Be Equal    ${res}    ${value}%
    
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.3.6 驾驶模式-个性化_驾驶驱动强度_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_RecuperatePwrId}
    Should Be True    ${res}

    Log    slide the recuperatepwr then check the cdc out can msg
    ${value}=    Evaluate    random.randint(0,100)    random
    Capture Can Messages And Click Element Parallel    1D0    ${Seekbar_RecuperatePwrId}    slide    0    100    ${value}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_RecuperatePowerSet    ${value}
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs


4.1.4.1 助力转向模式（EPS）设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    FOR    ${val}    IN    1    2    3
        Log    周期发送EPS_ElecSteerModeSta为${val}
        ${message}=    Generate Can Message By Signal Name    EPS_ElecSteerModeSta    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查助力转向模式状态
        Sleep    1s
        IF    ${val}==1
            ${res}    Find Target Image    ${Img_StandardModeOn}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_HandinessModeOn}
        ELSE
            ${res}    Find Target Image    ${Img_HeavyLoadModeOn}
        END
        Should Be True    ${res}
        Log    周期发送EPS_ElecSteerModeSta为0x0
        ${message}=    Generate Can Message By Signal Name    EPS_ElecSteerModeSta    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查助力转向模式状态
        Sleep    1s
        IF    ${val}==1
            ${res}    Find Target Image    ${Img_StandardModeOff}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_HandinessModeOff}
        ELSE
            ${res}    Find Target Image    ${Img_HeavyLoadModeOff}
        END
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.4.2 助力转向模式（EPS）设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END

    Log    周期发送EPS_ElecSteerModeSta为0x0
    ${message}=    Generate Can Message By Signal Name    EPS_ElecSteerModeSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${val}    IN    1    2    3
        Log    点击${val}档并检查CDC下发信号0x1EB HU_ElecSteerModeSet的值
        ${level}=    Catenate    SEPARATOR=    ${Btn_ElecSteerModeResId}    ${val}
        Capture Can Messages And Click Element Parallel    1EB    ${level}
        ${msg}=    Get Filtered Message Datas
        IF    ${val}==1
            ${cmpval}    Set Variable    2
        ELSE IF    ${val}==2
            ${cmpval}    Set Variable    1
        ELSE
            ${cmpval}    Set Variable    3
        END
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ElecSteerModeSet    ${cmpval}
        RUN Keyword AND CONTINUE On failure   Should Be True    ${res}
        Sleep    0.5s
    END
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.3.1 自动驻车系统（AVH）开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    FOR    ${val}    IN    1    2    3    4    5
        Log    周期发送EHB_AVHAppldSt为${val}
        ${message}=    Generate Can Message By Signal Name    EHB_AVHAppldSt    ${val}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查自动驻车开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AutoParkingOn}
        Should Be True    ${res}
        Log    周期发送EHB_AVHAppldSt为0x0
        ${message}=    Generate Can Message By Signal Name    EHB_AVHAppldSt    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查自动驻车开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AutoParkingOff}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.3.2 自动驻车系统（AVH）开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送EHB_AVHAppldSt为0x0
    ${message}=    Generate Can Message By Signal Name    EHB_AVHAppldSt    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1EB HU_AVH_Enb的值
    Capture Can Messages And Click Element Parallel    1EB    ${Swt_AutoParkResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AVH_Enb    1
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.4.1 蠕行模式开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_PrstlsStaFb为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_PrstlsStaFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查蠕行模式开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_WormModeOff}
    Should Be True    ${res}
    Log    周期发送VCU_PrstlsStaFb为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_PrstlsStaFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查蠕行模式开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_WormModeOn}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.4.2 蠕行模式开关设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    周期发送VCU_PrstlsStaFb为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_PrstlsStaFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    打开开关并检查CDC下发信号0x1D0 HU_PeristalsisModeEnb的值
    Capture Can Messages And Click Element Parallel    1D0    ${Swt_WormModeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_PeristalsisModeEnb    2
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.7.1 制动盘擦拭开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    0.5s
    END
    Log    点击制动盘擦拭开关并检查CDC下发信号0x1EB HU_BrkDisWipSw的值
    Capture Can Messages And Click Element Parallel    1EB    ${Swt_BrakeDiscWipResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BrkDisWipSw    1
    Should Be True    ${res}
    Log    检查制动盘擦拭开关状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_BrkDiscWipeOn}
    Should Be True    ${res}
    Log    点击制动盘擦拭开关并检查CDC下发信号0x1EB HU_BrkDisWipSw的值
    Capture Can Messages And Click Element Parallel    1EB    ${Swt_BrakeDiscWipResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BrkDisWipSw    0
    Should Be True    ${res}
    Log    检查制动盘擦拭开关状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_BrkDiscWipeOff}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.1 续航里程显示切换
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    Log    周期发送VCU_DrvRangeDistEst在1~1023之间
    ${cltcval}=    Evaluate    random.randint(1,1023)    random
    ${cltcdisval}=    Evaluate    str(${cltcval})
    ${wltpval}=    Evaluate    random.randint(1,1023)    random
    ${wltpdisval}=    Evaluate    str(${wltpval})
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    ${cltcval}    VCU_DrvRangeDistEstV    1    VCU_WLTPDrvgRngDst    ${wltpval}    VCU_WLTPDrvgRngDstVldty    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    点击CLTC
    Click Element    ${Btn_CHTCResId}
    Log    检查续航里程显示状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_CHTCModeOn}
    Should Be True    ${res}
    Log    检查状态栏显示
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    ${cltcdisval}
    Log    点击WLTP
    Click Element    ${Btn_WLTPResId}
    Log    检查续航里程显示状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_WLTPModeOn}
    Should Be True    ${res}
    Log    检查状态栏显示
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    ${wltpdisval}
    Log    点击CLTC
    Click Element    ${Btn_CHTCResId}
    Log    检查续航里程显示状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_CHTCModeOn}
    Should Be True    ${res}
    Log    检查状态栏显示
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    ${cltcdisval}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.2 充电电流限制
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    Log    周期发送VCU_ACChrgMaxCurr在1~32之间
    ${val}=    Evaluate    random.randint(1,32)    random
    ${disval}=    Evaluate    str(${val})
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMaxCurr    ${val}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查充电电流限制状态
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_ChrgCurLmtValResId}
    Should Contain    ${res}    ${disval}
    Log    在1~32之间随机产生一个数然后滑动滑动条到该数值位置并检查下发信号0x1D0 HU_VehMaxCurrent的值
    Capture Can Messages And Click Element Parallel    1D0    ${Slide_ChgCurLmtResId}    slide    1    32    ${val}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_VehMaxCurrent    ${val}
    Should Be True    ${res}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.3 充电目标电量
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    Log    在50~100之间随机产生一个数然后滑动滑动条到该数值位置并检查下发信号0x2FB HU_VehTarSoc的值
    ${val}=    Evaluate    random.randint(50,100)    random
    ${disval}=    Set Variable    ${val}%
    
    ${message}=    Generate Can Message By Signal Name    BMS_ChrgTargetSOC    ${val}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    Capture Can Messages And Click Element Parallel    2FB    ${Slide_ChgTgtBattResId}    slide    50    100    ${val}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_VehTarSoc    ${val}
    Should Be True    ${res}

    Log    检查充电目标电量状态
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_TarBattVolValResId}
    Should Be Equal    ${res}    ${disval}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.2 充电模式-预约充电
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    点击预约充电按钮并检查CDC下发信号0x1D0 HU_Chargingmode的值
    Capture Can Messages And Click Element Parallel    1D0    ${Btn_ReserveChargeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_Chargingmode    2
    Should Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    检查预约充电按钮状态
    ${res}    Find Target Image    ${Img_ReserveChargeOn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Be True    ${res}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.1 充电模式-立即充电
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    
    Log    点击立即充电按钮并检查CDC下发信号0x1D0 HU_Chargingmode的值
    Capture Can Messages And Click Element Parallel    1D0    ${Btn_ImmediateChargeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_Chargingmode    1
    Should Be True    ${res}

    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    检查立即充电按钮状态
    ${res}    Find Target Image    ${Img_ImmediateChargeOn}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Not Be True    ${res}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.3 预约充电模式-单次
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END

    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮并检查状态
    Click Element    ${Btn_SingleResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_SingleOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    ${day}=    Evaluate    random.randint(1,7)    random
    IF    ${day}==1
        Click Element    ${Txt_MondayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_MondayOn}
    ELSE IF    ${day}==2
        Click Element    ${Txt_TuesdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_TuesdayOn}
    ELSE IF    ${day}==3
        Click Element    ${Txt_WednesdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_WednesdayOn}
    ELSE IF    ${day}==4
        Click Element    ${Txt_ThursdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_ThursdayOn}
    ELSE IF    ${day}==5
        Click Element    ${Txt_FridayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_FridayOn}
    ELSE IF    ${day}==6
        Click Element    ${Txt_SaturdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_SaturdayOn}
    ELSE
        Click Element    ${Txt_SundayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_SundayOn}
    END
    Should Be True    ${res}
    Log    点击保存按钮
    Click Element    ${Txt_Save}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.4 预约充电模式-循环
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}

    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Be True    ${res}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮清楚之前循环记录的日期
    Click Element    ${Btn_SingleResId}
    Sleep    0.5s
    Log    点击循环按钮并检查状态
    Click Element    ${Btn_LoopResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_LoopOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    ${daynum}=    Evaluate    random.randint(1,7)    random
    @{dayslist}=    Evaluate    [1,2,3,4,5,6,7]
    @{selectedday}=    Evaluate    random.sample(@{dayslist},${daynum})    random
    FOR    ${day}    IN    @{selectedday}
        IF    ${day}==1
            Click Element    ${Txt_MondayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_MondayOn}
        ELSE IF    ${day}==2
            Click Element    ${Txt_TuesdayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_TuesdayOn}
        ELSE IF    ${day}==3
            Click Element    ${Txt_WednesdayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_WednesdayOn}
        ELSE IF    ${day}==4
            Click Element    ${Txt_ThursdayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_ThursdayOn}
        ELSE IF    ${day}==5
            Click Element    ${Txt_FridayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_FridayOn}
        ELSE IF    ${day}==6
            Click Element    ${Txt_SaturdayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_SaturdayOn}
        ELSE
            Click Element    ${Txt_SundayResId}
            Sleep    0.5s
            ${res}    Find Target Image    ${Img_SundayOn}
        END
        Should Be True    ${res}
    END
    Log    点击保存按钮
    Click Element    ${Txt_Save}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.5 预约充电模式-开始时间
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    0.5s
    END
    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}
    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Be True    ${res}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    0.5s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮并检查状态
    Click Element    ${Btn_SingleResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_SingleOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    ${day}=    Evaluate    random.randint(1,7)    random
    IF    ${day}==1
        Click Element    ${Txt_MondayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_MondayOn}
    ELSE IF    ${day}==2
        Click Element    ${Txt_TuesdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_TuesdayOn}
    ELSE IF    ${day}==3
        Click Element    ${Txt_WednesdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_WednesdayOn}
    ELSE IF    ${day}==4
        Click Element    ${Txt_ThursdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_ThursdayOn}
    ELSE IF    ${day}==5
        Click Element    ${Txt_FridayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_FridayOn}
    ELSE IF    ${day}==6
        Click Element    ${Txt_SaturdayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_SaturdayOn}
    ELSE
        Click Element    ${Txt_SundayResId}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_SundayOn}
    END
    Should Be True    ${res}
    ${oldhour}=    Get Element Text    ${Txt_StartHourResId}
    ${oldhour}=    Evaluate    int("${oldhour}")
    ${oldmin}=    Get Element Text    ${Txt_StartMinsResId}
    ${oldmin}=    Evaluate    int("${oldmin}")
    Log    点击开始时间打开设置弹窗
    Click Element    ${Txt_StartHourResId}
    ${res}=    Is Element Exist    ${Tip_ChargeStartTimeResId}
    Should Be True    ${res}
    Log    随机产生0~23之间的数作为时，0~59之间的数作为分
    ${hour}=    Evaluate    random.randint(0,23)    random
    IF    ${hour}==${oldhour}
        ${hour}=    Evaluate    random.randint(0,23)    random
    END
    ${min}=    Evaluate    random.randint(0,59)    random
    IF    ${min}==${oldmin}
        ${min}=    Evaluate    random.randint(0,23)    random
    END
    IF    ${hour}<${oldhour}
        ${hupsteps}=    Evaluate    24 - (${oldhour} - ${hour})
        ${hdownsteps}=    Evaluate    ${oldhour} - ${hour}
    ELSE
        ${hupsteps}=    Evaluate    ${hour} - ${oldhour}
        ${hdownsteps}=    Evaluate    24 - (${hour} - ${oldhour})
    END
    IF    ${hupsteps}<=${hdownsteps}
        Log    向上滑动小时NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${hupsteps}
            Swipe Coordinates    710    358    710    316
            Sleep    0.5s
        END
    ELSE
        Log    向下滑动小时NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${hdownsteps}
            Swipe Coordinates    710    358    710    400
            Sleep    0.5s
        END
    END
    IF    ${min}<${oldmin}
        ${mupsteps}=    Evaluate    60 - (${oldmin} - ${min})
        ${mdownsteps}=    Evaluate    ${oldmin} - ${min}
    ELSE
        ${mupsteps}=    Evaluate    ${min} - ${oldmin}
        ${mdownsteps}=    Evaluate    60 - (${min} - ${oldmin})
    END
    IF    ${mupsteps}<=${mdownsteps}
        Log    向上滑动分钟NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${mupsteps}
            Swipe Coordinates    932    358    932    316
            Sleep    0.5s
        END
    ELSE
        Log    向下滑动分钟NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${mdownsteps}
            Swipe Coordinates    932    358    932    400
            Sleep    0.5s
        END
    END
    Log    点击确认按钮
    Click Element    ${Btn_ChrgStartConfirmResId}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${newhour}=    Get Element Text    ${Txt_StartHourResId}
    ${newmin}=    Get Element Text    ${Txt_StartMinsResId}
    Should Be Equal As Integers    ${newhour}    ${hour}
    Should Be Equal As Integers    ${newmin}    ${min}
    Log    点击保存按钮
    Click Element    ${Txt_Save}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

6.1 车辆下电
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    0.5s
    END
    Log    默认开关高亮
    ${res}=    Find Target Image    ${Img_SysPwrModeOn}
    Should Be True    ${res}
    Click Element     ${Txt_VehiclePowerOff}

    ${res}=    Is Element Exist    ${Btn_ClearResId}
    Should Be True    ${res}
    
    Log    Click Vehicle Power off button and check HU CAN MSG
    Capture Can Messages And Click Element Parallel    1D0    ${Btn_ClearResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_PwrOFFReq    1
    Should Be True    ${res}
    
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

6.3.1 电子驻车模式（EPB）设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    0.5s
    END
    Log    周期发送EHB_EPB_SystemState为0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_NormalModeOn}
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x6
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_TractionModeOn}
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x7
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    7
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_RepairModeOn}
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x1~0x5中的一个
    ${value}=    Evaluate    random.randint(1,5)    random
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_NormalModeOn}
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x8
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    8
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_RepairModeOn}
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x9
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    9
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_NormalModeOn}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

6.3.2 电子驻车模式（EPB）设置_信号下发
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    0.5s
    END
    Log    Set BrakePedal state as pressed
    ${message}=    Generate Can Message By Signal Name    EHB_BrakePedalApplied    1    EHB_BrakePedalApplied_Q    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送EHB_EPB_SystemState为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    Log    点击维修模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
    Capture Can Messages And Click Element Parallel    1EB    ${Btn_MaintainModeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    2
    Should Be True    ${res}
    Sleep    0.5s
    Log    点击拖车模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
    Capture Can Messages And Click Element Parallel    1EB    ${Btn_TrailerModeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    1
    Should Be True    ${res}
    Sleep    0.5s
    
    Log    周期发送EHB_EPB_SystemState为0x6
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    Log    点击正常模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
    Capture Can Messages And Click Element Parallel    1EB    ${Btn_NormalModeResId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    0
    Should Be True    ${res}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs
    
6.4.2 胎压学习开关
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    0.5s
    END
    Log    周期发送TPMS_receiverstate为0x0
    ${message}=    Generate Can Message By Signal Name    TPMS_receiverstate    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    Log    Click TPMS LEARN button and check HU CAN MSG
    Capture Can Messages And Click Element Parallel    2FB    ${Txt_TPMSLearningId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_TPMSLearningReq    1
    Should Be True    ${res}

    Log    周期发送TPMS_receiverstate为0x2
    ${message}=    Generate Can Message By Signal Name    TPMS_receiverstate    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${res}=    Get Element Text     ${Txt_TPMSLearningId}
    Should Be Equal    ${res}    学习中
    
    Log    HU won't send learning msg while TPMS in Learning mode
    Capture Can Messages And Click Element Parallel    2FB    ${Txt_TPMSLearningId}
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_TPMSLearningReq    1
    Should Not Be True    ${res}

    [Teardown]    Exit CarControl Screen and Stop Capture Logs
   
7.1 保养提示开/关
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开维修保养
    ${res}=    Is Element Exist    ${Txt_FixMaintainenceAlarm}
    IF    ${res}==${False}
        Click Element    ${Txt_FixMaintainence}
        Sleep    0.5s
    END    
    Log    默认开关高亮
    ${res}=    Find Target Image    ${Img_MaintainenceAlarmId}
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.1.1 短期记忆-行驶里程
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    ${oldval}=    Get Element Text    ${Txt_MileShortResId}
    Should Be Equal    ${oldval}    --
    Log    设置车速ESC_VehicleSpeed在30~199km/h之间
    ${value}=    Evaluate    random.randint(30,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10s后检查行驶里程显示
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_MileShortResId}
    Should Not Be Equal    ${res}    ${oldval}
    Log    设置电源模式为Off后再次检查行驶里程显示
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_MileShortResId}
    Should Be Equal    ${res}    --
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.1.2 短期记忆-行驶时间
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    Should Be Equal    ${day}    0
    Should Be Equal    ${hour}    0
    Should Be Equal    ${min}    0
    Log    等待60s以后检查行驶时间显示
    Sleep    60s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    Should Be Equal    ${day}    0
    Should Be Equal    ${hour}    0
    Should Be Equal    ${min}    1
    Log    设置电源模式为后Off后再次检查行驶时间显示
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    Should Be Equal    ${day}    --
    Should Be Equal    ${hour}    --
    Should Be Equal    ${min}    --
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.1.3 短期记忆-平均车速
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    Log    设置车速ESC_VehicleSpeed在30~199km/h之间
    ${value}=    Evaluate    random.randint(30,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${speedval1}=    Get Element Text    ${Txt_SpeedShortResId}
    Log    等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${speedval2}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval1}    ${speedval2}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${speedval3}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval2}    ${speedval3}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${speedval4}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval3}    ${speedval4}
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.1.4 短期记忆-平均电耗
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0.1~51.1中的一个值
    ${value}=    Evaluate    random.uniform(0.1,51.1)    random
    ${dispval}=    Evaluate    '{:.1f}'.format(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查平均电耗显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_PowerShortResId}
    Should Be Equal    ${res}    ${dispval}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查平均电耗显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_PowerShortResId}
    Should Be Equal    ${res}    0.0
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.1 长期记忆-行驶里程
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${oldval}=    Get Element Text    ${Txt_MileLongResId}
    Should Not Be Equal    ${oldval}    --
    Log    设置车速ESC_VehicleSpeed在30~199km/h之间
    ${value}=    Evaluate    random.randint(30,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10s后检查行驶里程显示
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${newval}=    Get Element Text    ${Txt_MileLongResId}
    Should Not Be Equal    ${newval}    ${oldval}
    Log    设置电源模式为Off后再次检查行驶里程显示
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_MileLongResId}
    Should Be Equal    ${res}    --
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.2 长期记忆-行驶时间
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${oldday}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${oldhour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${oldmin}=    Get Element Text    ${Txt_TimeMinLongResId}
    ${newmin}=    Evaluate    str(int(${oldmin})+1)
    Log    等待60s以后检查行驶时间显示
    Sleep    60s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${day}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${min}=    Get Element Text    ${Txt_TimeMinLongResId}
    Should Be Equal    ${day}    ${oldday}
    Should Be Equal    ${hour}    ${oldhour}
    Should Be Equal    ${min}    ${newmin}
    Log    设置电源模式为后Off后再次检查行驶时间显示
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${day}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${min}=    Get Element Text    ${Txt_TimeMinLongResId}
    Should Be Equal    ${day}    --
    Should Be Equal    ${hour}    --
    Should Be Equal    ${min}    --
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.3 长期记忆-平均车速
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    Log    数据重置并等待9s后再操作
    Click Element    ${Btn_DataResetResId}
    Sleep    0.5s
    Click Element    ${Btn_ClearResId}
    Sleep    9s
    Log    设置车速ESC_VehicleSpeed在120~199km/h之间
    ${value}=    Evaluate    random.randint(120,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${speedval1}=    Get Element Text    ${Txt_SpeedLongResId}
    Log    等待4s后检查平均车速显示
    Sleep    4s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${speedval2}=    Get Element Text    ${Txt_SpeedLongResId}
    Should Not Be Equal    ${speedval1}    ${speedval2}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${speedval3}=    Get Element Text    ${Txt_SpeedLongResId}
    Should Not Be Equal    ${speedval2}    ${speedval3}
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.5 长期记忆-数据重置
    [Setup]    Start Capture Logs
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    0.5s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    0.5s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    确保车速为0
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    0.5s
    Log    点击数据重置按钮后检查数据
    Click Element    ${Btn_DataResetResId}
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Txt_ResetDataTip}
    Should Be True    ${res}
    Click Element    ${Btn_ClearResId}
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Txt_ResetDataTip}
    Should Not Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${newmile}=    Get Element Text    ${Txt_MileLongResId}
    ${newday}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${newhour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${newmin}=    Get Element Text    ${Txt_TimeMinLongResId}
    ${newspeed}=    Get Element Text    ${Txt_SpeedLongResId}
    ${newpower}=    Get Element Text    ${Txt_PowerLongResId}
    Should Be Equal    ${newmile}    0.0
    Should Be Equal    ${newday}    0
    Should Be Equal    ${newhour}    0
    Should Be Equal    ${newmin}    0
    Should Be Equal    ${newspeed}    0.0
    Should Be Equal    ${newpower}    0.0
    [Teardown]    Exit CarControl Screen and Stop Capture Logs
