*** Keywords ***
Exit CarControl Screen and Stop Capture Logs
    Stop Logcat
    Log    退出车辆控制页面
    ${return1}=    Is Element Exist    ${Txt_WelcomeUnlock}
    ${return2}=    Is Element Exist    ${Btn_SingleResId}
    IF    ${return1}==${True} or ${return2}==${True}
        Swipe Coordinates    962    126    962    526
        Sleep    1s
    END
    ${return}=    Is Element Exist    ${Btn_CarCtrlCloseResId}
    IF    ${return}==${True}
        Click Element    ${Btn_CarCtrlCloseResId}
    END
Exit CarControl Screen and Stop Capture Logs And Set PowerMode On
    Exit CarControl Screen and Stop Capture Logs
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s

Power Off and Then On
    Log    先下电再上电
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    1s
    END
Set Country Id
    [Arguments]    ${country_id}   
    ${ret}=    Is Element Exist    ${country_id}
    ${i}=    Set Variable    1
    WHILE    not ${ret}
        Swipe Coordinates    1049    614    1049    345
        Sleep    1s
        ${ret}=    Is Element Exist    ${country_id}
        ${i} =    Evaluate    ${i}+1 
        IF    ${i} > 10
            BREAK
        END
    END
    Click Element    ${country_id}
Open Intelligence Driving Settings
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Click Element    ${TXT_Veh_Set_intel_driving}
    Sleep    1s
*** Variables ***
${REPEAT_COUNT}    1
${SignalSentCount_1D0}    10
${SignalSentCount_5}    5
    
*** Settings ***
Documentation     车辆控制测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      VehicleControl
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    String

*** Test Cases ***
3.1 灯光控制_智能远光灯开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Txt_LightControl}
    IF    ${res}==${False}
        Swipe Cluster From TopRight To BottemRight
        Sleep    1s
    END
    ${ret}=    IS Element Exist    ${Btn_SmartHighBeamResId}
    Should Be True   ${ret} 
    Log    HU在网络初始化开始，保持发送0x0:no command
    ${msg}=    Get Timely Received Message Data    1EB
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_HMA_EnableSw    0
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    关闭智能远光灯
        ${message}=    Generate Can Message By Signal Name    FCM_HMASetFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查智能远光灯开关状态
        Sleep    2s
        ${res}    Find Target Image    ${Img_SmartHighBeamOff}    0.9
        Should Be True    ${res}
        
        Log    打开开关并检查CDC下发信号0x1EB HU_HMA_EnableSw的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_SmartHighBeamResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_HMA_EnableSw    1    ${SignalSentCount_5}    
        Should Be True    ${res}
        Sleep    1s
        Log    打开智能远光灯
        ${message}=    Generate Can Message By Signal Name    FCM_HMASetFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查智能远光灯开关状态
        Sleep    2s
        ${res}    Find Target Image    ${Img_SmartHighBeamOn}    0.9
        Should Be True    ${res}
        
        Log    尝试关闭智能远光灯,并检查CDC下发信号 EB HU_HMA_EnableSw的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_SmartHighBeamResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_HMA_EnableSw    2    ${SignalSentCount_5}
        Should Be True    ${res}
        Sleep    1s
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.2 雨刮间歇时间设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Btn_Id_Veh_Settings_tv_wiper_1}
    IF    ${res}==${False}
        Swipe Cluster From TopRight To BottemRight
        Sleep    1s
    END

    Log    BCM_WiprIntlTimeSetFb信号丢失，档位置灰不能设置
    ${message}=    Generate Can Message By Signal Name    BCM_WiprIntlTimeSetFb    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
    
        LOG    车机出厂上电发HU_WiprIntlTimeSet0x0：No Command。
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_WiprIntlTimeSet    0   
        Should Be True    ${res}

        FOR    ${val}    IN RANGE   1    6
            ${HU_Send_value}=    Set Variable    ${val} 
            ${fb_value}=    Evaluate    ${val}-1
            ${buttonid}=     Set Variable    ${Btn_Id_Veh_Settings_tv_wiper_${val}}
            ${winpr_target_img}=     Set Variable    ${Img_WiperIntervalLv${val}}
            
            Log   尝试设置雨刮间歇时间为${val}档
            Capture Can Messages And Click Element Parallel    1D0    ${buttonid}
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_WiprIntlTimeSet    ${HU_Send_value}    ${SignalSentCount_1D0}
            Should Be True    ${res}

            Log    对手件返回对应值${val}
            ${message}=    Generate Can Message By Signal Name    BCM_WiprIntlTimeSetFb    ${fb_value}
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Log    检查雨刮间歇时间设置状态
            Sleep    1s
            ${res}    Find Target Image    ${winpr_target_img}    0.90
            Should Be True    ${res}
        END
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.3.1 伴我回家设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Btn_Id_Veh_Settings_tv_accompany_1}
    IF    ${res}==${False}
        Swipe Cluster From TopRight To BottemRight
        Sleep    1s
    END

    Log    BCM_FlwrMeHmCtrlFb信号丢失，档位置灰不能设置
    ${message}=    Generate Can Message By Signal Name    BCM_FlwrMeHmCtrlFb    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        LOG    HU上电默认发HU_FlwrMeHmCtrl 0x0：No Command。
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_FlwrMeHmCtrl    0   
        Should Be True    ${res}

        FOR    ${val}    IN RANGE   1    6
            ${HU_Send_value}=    Set Variable    ${val} 
            ${fb_value}=    Evaluate    ${val}-1
            ${buttonid}=     Set Variable    ${Btn_Id_Veh_Settings_tv_accompany_${val}}
            ${target_img}=     Set Variable    ${Img_FollowMeHm_0x${fb_value}}
            
            Log   尝试设置雨刮间歇时间为${val}档
            Capture Can Messages And Click Element Parallel    1D0    ${buttonid}
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_FlwrMeHmCtrl    ${HU_Send_value}    ${SignalSentCount_1D0}
            Should Be True    ${res}
            Log    对手件返回对应值${val}
            ${message}=    Generate Can Message By Signal Name    BCM_FlwrMeHmCtrlFb    ${fb_value}
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Log    检查雨刮间歇时间设置状态
            Sleep    1s
            ${res}    Find Target Image    ${target_img}    0.90
            Should Be True    ${res}
        END
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.4.1 按键背光亮度设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Btn_Id_Veh_Settings_tv_accompany_1}
    IF    ${res}==${False}
        Swipe Cluster From TopRight To BottemRight
        Sleep    1s
    END

    Log    如果BCM_BackLadjvalFb信号丢失，“按键背光亮度”档位置灰不能设置
    ${message}=    Generate Can Message By Signal Name    BCM_BackLadjvalFb    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        LOG    HU上电默认发CDC_BackLadjval 0x0：No command。
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    CDC_BackLadjval    0    
        Should Be True    ${res}

        FOR    ${val}    IN RANGE   1    6
            ${HU_Send_value}=    Set Variable    ${val} 
            ${fb_value}=    Evaluate    ${val}-1
            ${buttonid}=     Set Variable    ${Btn_Id_Veh_Settings_tv_key_${HU_Send_value}}
            ${target_img}=     Set Variable    ${Img_KeyBkgLightLv${HU_Send_value}}
            
            Log   尝试设置雨刮间歇时间为${val}档
            Capture Can Messages And Click Element Parallel    1D0    ${buttonid}
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    CDC_BackLadjval    ${HU_Send_value}    ${SignalSentCount_1D0}
            Should Be True    ${res}
            Log    对手件返回对应值${val}
            ${message}=    Generate Can Message By Signal Name    BCM_BackLadjvalFb    ${fb_value}
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Log    检查雨刮间歇时间设置状态
            Sleep    1s
            ${res}    Find Target Image    ${target_img}    0.90
            Should Be True    ${res}
        END
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs
    

3.5-3.6 座椅加热-方向盘加热
    Log    见空调测试

3.7 驻车自动解锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_ParkAutoUnlockResId}
    IF    ${res}==${False}
        Swipe Cluster From TopRight To BottemRight
        Sleep    1s
    END
    Log    HU上电和出厂默认发HU_ParkAutoUnlckSet 0x0：No Command。
    ${msg}=    Get Timely Received Message Data    1D0
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ParkAutoUnlckSet    0    
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    enable 开关
        ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查驻车自动解锁开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ParkingUnlockOn}
        Should Be True    ${res}

        Log    点击按钮并验证HU 发出的信号
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_ParkAutoUnlockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ParkAutoUnlckSet    2    ${SignalSentCount_1D0}
        Should Be True    ${res}

        Log    周期发送BCM_ParkAutoUnlockSetFb为0x1
        ${message}=    Generate Can Message By Signal Name    BCM_ParkAutoUnlockSetFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查驻车自动解锁开关状态
        Sleep    3s
        ${res}    Find Target Image    ${Img_ParkingUnlockOff}
        Should Be True    ${res}

        Log    点击按钮并验证HU 发出的信号
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_ParkAutoUnlockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ParkAutoUnlckSet    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.8 迎宾解锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_WelcomeUnlockResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
        Sleep    1s
    END

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送BCM_IllmndUnlockStsFb为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查迎宾解锁开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_WelcomeUnlockOff}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndUnlockSts的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_WelcomeUnlockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndUnlockSts    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
        
        Log    周期发送BCM_IllmndUnlockStsFb为0x1
        ${message}=    Generate Can Message By Signal Name    BCM_IllmndUnlockStsFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查迎宾解锁开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_WelcomeUnlockOn}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndUnlockSts的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_WelcomeUnlockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndUnlockSts    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.9 远离闭锁开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_AwayLockResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
        Sleep    1s
    END
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送BCM_IllmndLockStsFb为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查远离闭锁开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AwayLockOff}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndLockSts的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_AwayLockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndLockSts    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送BCM_IllmndLockStsFb为0x1
        ${message}=    Generate Can Message By Signal Name    BCM_IllmndLockStsFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查远离闭锁开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AwayLockOn}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_IllmndLockSts的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_AwayLockResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_IllmndLockSts    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.10 闭锁喇叭开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_LockHornResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
        Sleep    1s
    END

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送BCM_LockHornOnStFb为0x1
        ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查闭锁喇叭开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_LockHornOn}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_LockHornOnSt的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_LockHornResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LockHornOnSt    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送BCM_LockHornOnStFb为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_LockHornOnStFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查闭锁喇叭开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_LockHornOff}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_LockHornOnSt的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_LockHornResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LockHornOnSt    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.11 低速行人报警开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_LowSpeedWarnResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
        Sleep    1s
    END

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送AVAS_State为0x1
        ${message}=    Generate Can Message By Signal Name    AVAS_State    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查低速行人报警开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_LowSpdWarnOn}
        Should Be True    ${res}
        Log    打开开关并检查CDC下发信号0x2FB HU_AVASSetKey的值
        Capture Can Messages And Click Element Parallel    2FB    ${Swt_LowSpeedWarnResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_AVASSetKey    1    ${SignalSentCount_5}
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送AVAS_State为0x0
        ${message}=    Generate Can Message By Signal Name    AVAS_State    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查低速行人报警开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_LowSpdWarnOff}
        Should Be True    ${res}
        Log    打开开关并检查CDC下发信号0x2FB HU_AVASSetKey的值
        Capture Can Messages And Click Element Parallel    2FB    ${Swt_LowSpeedWarnResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_AVASSetKey    1    5
        Should Be True    ${res}
        Sleep    1s
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

3.12 解锁主动通风开关设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开车辆设置页面
    Click Element    ${Txt_CarSettings}
    ${res}=    Is Element Exist    ${Swt_LowSpeedWarnResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
        Sleep    1s
    END
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送AC_ACUnlockVentSetFB为0x1
        ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查解锁主动通风开关状态
        Sleep    2s
        ${res}    Find Target Image    ${Img_UnlockActVentOff}
        Should Be True    ${res}
        Log    打开开关并检查CDC下发信号0x1D0 HU_ACUnlockVentSet的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_UnlockAutoVentResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACUnlockVentSet    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送AC_ACUnlockVentSetFB为0x2
        ${message}=    Generate Can Message By Signal Name    AC_ACUnlockVentSetFB    2
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查解锁主动通风关状态
        Sleep    2s
        ${res}    Find Target Image    ${Img_UnlockActVentOn}
        Should Be True    ${res}
        Log    打开开关并检查CDC下发信号0x1D0 HU_ACUnlockVentSet的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_UnlockAutoVentResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACUnlockVentSet    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.1 驾驶模式-切换
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    1s
    END
    
    Log    如果信号丢失，“驾驶模式”置灰不能设置，
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查驾驶模式显示
    Sleep    1s
    # ${res}    Find Target Image    ${Img_ECOModeOff}
    ${res}    Find Target Image    ${Img_AIModeOn}    0.9
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
        ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    1
        Capture Can Messages And Click Element Parallel    1D0    ${element}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Log    周期发送VCU_VehActDrvMod1为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查驾驶模式显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ECOModeOn}    0.9
        Should Be True    ${res}

        Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
        ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    2
        Capture Can Messages And Click Element Parallel    1D0    ${element}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Log    周期发送VCU_VehActDrvMod1为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查驾驶模式显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_AIModeOn}    0.9
        Should Be True    ${res}

        Log    点击经济按钮并检查CDC下发信号0x1D0 HU_DrivingModeSelect的值
        ${element}=    Catenate    SEPARATOR=    ${Btn_DriverModeResId}    3
        Capture Can Messages And Click Element Parallel    1D0    ${element}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingModeSelect    3    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Log    周期发送VCU_VehActDrvMod1为0x3
        ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查驾驶模式显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_PersonalizedModeOn}    0.9
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs


4.1.3 驾驶模式-个性化_驾驶驱动强度
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    1s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_DrivingPwrId}
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    slide the drivepwr then check the cdc out can msg
        ${value}=    Evaluate    random.randint(0,100)    random
        Capture Can Messages And Click Element Parallel    1D0    ${Seekbar_DrivingPwrId}    slide    0    100    ${value}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_DrivingPowerSet    ${value}    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Log    周期发送VCU_VehActDrivingPwr为${value}
        ${message}=    Generate Can Message By Signal Name    VCU_VehActDrivingPwr    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_DrivingPwrId}
        Should Be Equal    ${res}    ${value}%
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.4 驾驶模式-个性化_能量回收强度
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    1s
    END
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Is Element Exist    ${Seekbar_DrivingPwrId}
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    slide the drivepwr then check the cdc out can msg
        ${value}=    Evaluate    random.randint(0,100)    random
        Capture Can Messages And Click Element Parallel    1D0    ${Seekbar_RecuperatePwrId}    slide    0    100    ${value}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_RecuperatePowerSet    ${value}    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Log    周期发送VCU_VehActRecuperatePwr为${value}
        ${message}=    Generate Can Message By Signal Name    VCU_VehActRecuperatePwr    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_RecuperatePwrId}
        Should Be Equal    ${res}    ${value}%
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

4.1.5 助力转向模式（EPS）设置
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_DrivingMode}
    IF    ${res}==${False}
        Click Element    ${Txt_DrivingSettings}
        Sleep    1s
    END

    Log    如果信号丢失，“助力转向模式”置灰不能设置，
    ${message}=    Generate Can Message By Signal Name    EPS_ElecSteerModeSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        FOR    ${val}    IN    1    2    3
            IF    ${val}==1
                ${cmpval}    Set Variable    2
                ${target_img}    Set Variable    ${Img_HandinessModeOn}
            ELSE IF    ${val}==2
                ${cmpval}    Set Variable    1
                ${target_img}    Set Variable    ${Img_StandardModeOn}
            ELSE
                ${cmpval}    Set Variable    3
                ${target_img}    Set Variable    ${Img_HeavyLoadModeOn}
            END
            Log    点击${val}档并检查CDC下发信号0x1EB HU_ElecSteerModeSet的值
            ${level}=    Catenate    SEPARATOR=    ${Btn_ElecSteerModeResId}    ${val}
            Capture Can Messages And Click Element Parallel    1EB    ${level}
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ElecSteerModeSet    ${cmpval} 
            Should Be True    ${res}
            Log    发送对手件信号检查HU菜单、开关状态
            ${message}=    Generate Can Message By Signal Name    EPS_ElecSteerModeSta    ${cmpval}
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1s
            ${res}    Find Target Image    ${target_img}    0.9
            Should Be True    ${res}
        END
    END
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
        Sleep    1s
    END
    # close 个性化驾驶模式保证菜单在屏幕中部
    Log    周期发送VCU_VehActDrvMod1为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    设置开关为关
        ${message}=    Generate Can Message By Signal Name    EHB_AVHAppldSt    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查自动驻车开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AutoParkingOff}    
        Should Be True    ${res}
        
        Log    打开开关并检查CDC下发信号0x1EB HU_AVH_Enb的值
        Capture Can Messages And Click Element Parallel    1EB    ${Swt_AutoParkResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AVH_Enb    1    ${SignalSentCount_5}
        Should Be True    ${res}
        Sleep    1s

        ${value}=    Evaluate    random.randint(1,5)    random
        Log    HU 持续收到 EHB_AVHAppldSt 0x1、0x2、0x3、0x4、0x5，HU开关显示为开,
        ${message}=    Generate Can Message By Signal Name    EHB_AVHAppldSt    ${value}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查自动驻车开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_AutoParkingOn}
        Should Be True    ${res}

        Log    尝试关闭开关并检查CDC下发信号0x1EB HU_AVH_Enb的值
        Capture Can Messages And Click Element Parallel    1EB    ${Swt_AutoParkResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AVH_Enb    2    ${SignalSentCount_5}
        Should Be True    ${res}
        Sleep    1s
    END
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
        Sleep    1s
    END
    #in case 个性化驾驶模式占用上方空间
    ${res}=    Is Element Exist    ${Swt_BrakeDiscWipResId}
    IF    ${res}==${False}
        Swipe Cluster From BottemRight To TopRight
    END
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    对手件发送关闭信号
        ${message}=    Generate Can Message By Signal Name    VCU_PrstlsStaFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查蠕行模式开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_WormModeOff}
        Should Be True    ${res}

        Log    打开开关并检查CDC下发信号0x1D0 HU_PeristalsisModeEnb的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_WormModeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_PeristalsisModeEnb    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s

        Log    对手件发送打开信号
        ${message}=    Generate Can Message By Signal Name    VCU_PrstlsStaFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查蠕行模式开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_WormModeOn}
        Should Be True    ${res}
        
        Log    尝试关闭开关并检查CDC下发信号0x1D0 HU_PeristalsisModeEnb的值
        Capture Can Messages And Click Element Parallel    1D0    ${Swt_WormModeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_PeristalsisModeEnb    2    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s
    END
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
        Sleep    1s
    END
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    点击制动盘擦拭开关并检查CDC下发信号0x1EB HU_BrkDisWipSw的值HU持续发送HU_BrkDisWipSw0x1: ON
        Capture Can Messages And Click Element Parallel    1EB    ${Swt_BrakeDiscWipResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BrkDisWipSw    1 
        Should Be True    ${res}
        Log    检查制动盘擦拭开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_BrkDiscWipeOn}
        Should Be True    ${res}
        Log    点击制动盘擦拭开关并检查CDC下发信号0x1EB HU_BrkDisWipSw的值HU持续发送HU_BrkDisWipSw 0x0: OFF
        Capture Can Messages And Click Element Parallel    1EB    ${Swt_BrakeDiscWipResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BrkDisWipSw    0 
        Should Be True    ${res}
        Log    检查制动盘擦拭开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_BrkDiscWipeOff}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.1 续航里程显示切换
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开能量管理页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    1s
    END
    Log    周期发送VCU_DrvRangeDistEst在1~1023之间
    ${cltcval}=    Evaluate    random.randint(1,1023)    random
    ${cltcdisval}=    Evaluate    str(${cltcval})
    ${wltpval}=    Evaluate    random.randint(1,1023)    random
    ${wltpdisval}=    Evaluate    str(${wltpval})
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    ${cltcval}    VCU_DrvRangeDistEstV    1    VCU_WLTPDrvgRngDst    ${wltpval}    VCU_WLTPDrvgRngDstVldty    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    点击CLTC
        Click Element    ${Btn_CHTCResId}
        Log    检查续航里程显示状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_CHTCModeOn}    0.9
        Should Be True    ${res}
        Log    检查状态栏显示
        ${res}=    Get Element Text    ${Txt_StatusMilResId}
        Should Be Equal    ${res}    ${cltcdisval}
        Log    点击WLTP
        Click Element    ${Btn_WLTPResId}
        Log    检查续航里程显示状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_WLTPModeOn}    0.9
        Should Be True    ${res}
        Log    检查状态栏显示
        ${res}=    Get Element Text    ${Txt_StatusMilResId}
        Should Be Equal    ${res}    ${wltpdisval}
        Delete Last Cyclic Can Message
        Sleep    2
        Log    信号丢失≥10倍周期500ms显示“--”显示最后值
        ${res}=    Get Element Text    ${Txt_StatusMilResId}
        Should Be Equal    ${res}    --
    END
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
        Sleep    1s
    END
    log    如果信号丢失，“充电电流”置灰不能设置。
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMaxCurr    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送VCU_ACChrgMaxCurr在1~32之间
        ${val}=    Evaluate    random.randint(1,32)    random
        ${disval}=    Evaluate    str(${val})
        Log    在1~32之间随机产生一个数然后滑动滑动条到该数值位置并检查下发信号0x1D0 HU_VehMaxCurrent的值
        Capture Can Messages And Click Element Parallel    1D0    ${Slide_ChgCurLmtResId}    slide    1    32    ${val}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_VehMaxCurrent    ${val}    ${SignalSentCount_1D0}
        Should Be True    ${res}
        Sleep    1s
        LOG    对手件返回设置值
        ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMaxCurr    ${val}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查充电电流限制状态
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_ChrgCurLmtValResId}
        Should Contain    ${res}    ${disval}
    END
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
        Sleep    1s
    END
    LOG    如果信号丢失，“充电目标电量”置灰不能设置。
    ${message}=    Generate Can Message By Signal Name    BMS_ChrgTargetSOC    50
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    在50~100之间随机产生一个数然后滑动滑动条到该数值位置并检查下发信号0x2FB HU_VehTarSoc的值
        ${val}=    Evaluate    random.randint(51,100)    random
        ${disval}=    Set Variable    ${val}%
        Capture Can Messages And Click Element Parallel    2FB    ${Slide_ChgTgtBattResId}    slide    50    100    ${val}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_VehTarSoc    ${val}    ${SignalSentCount_5}
        Should Be True    ${res}
        
        ${message}=    Generate Can Message By Signal Name    BMS_ChrgTargetSOC    ${val}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查充电目标电量状态
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        ${res}=    Get Element Text    ${Txt_TarBattVolValResId}
        Should Be Equal    ${res}    ${disval}
        Sleep    1s
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

5.4.2 充电模式-切换充电模式
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开驾驶设置页面
    ${res}=    Is Element Exist    ${Txt_EnduMileDisp}
    IF    ${res}==${False}
        Click Element    ${Txt_EnergyMgmt}
        Sleep    1s
    END
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
    
        log     对手件返回“立即充电”。
        ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1
        Log    检查立即充电按钮状态
        ${res}    Find Target Image    ${Img_ImmediateChargeOn}
        Should Be True    ${res}
        
        Log    点击预约充电按钮并检查CDC下发信号0x1D0 HU_Chargingmode的值
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ReserveChargeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_Chargingmode    2    ${SignalSentCount_1D0}
        Should Be True    ${res}

        ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        Log    检查预约充电按钮状态
        ${res}    Find Target Image    ${Img_ReserveChargeOn}
        Should Be True    ${res}

        Log    点击立即充电按钮并检查CDC下发信号0x1D0 HU_Chargingmode的值
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ImmediateChargeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_Chargingmode    1    ${SignalSentCount_1D0}
        Should Be True    ${res}

    END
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
        Sleep    1s
    END

    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    1s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮并检查状态
    Click Element    ${Btn_SingleResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_SingleOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    ${day}=    Evaluate    random.randint(1,7)    random
    FOR    ${day}    IN   1    2    3    4    5    6    7
        IF    ${day}==1
            Click Element    ${Txt_MondayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_MondayOn}    0.9
        ELSE IF    ${day}==2
            Click Element    ${Txt_TuesdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_TuesdayOn}    0.9
        ELSE IF    ${day}==3
            Click Element    ${Txt_WednesdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_WednesdayOn}    0.9
        ELSE IF    ${day}==4
            Click Element    ${Txt_ThursdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_ThursdayOn}    0.9
        ELSE IF    ${day}==5
            Click Element    ${Txt_FridayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_FridayOn}    0.9
        ELSE IF    ${day}==6
            Click Element    ${Txt_SaturdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_SaturdayOn}    0.9
        ELSE
            Click Element    ${Txt_SundayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_SundayOn}    0.9
        END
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
        Sleep    1s
    END
    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}

    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Be True    ${res}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    1s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮清楚之前循环记录的日期
    Click Element    ${Btn_SingleResId}
    Sleep    1s
    Log    点击循环按钮并检查状态
    Click Element    ${Btn_LoopResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LoopOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    # ${daynum}=    Evaluate    random.randint(1,7)    random
    # @{dayslist}=    Evaluate    [1,2,3,4,5,6,7]
    # @{selectedday}=    Evaluate    random.sample(@{dayslist},${daynum})    random
    FOR    ${day}    IN   1    2    3    4    5    6    7
        IF    ${day}==1
            Click Element    ${Txt_MondayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_MondayOn}    0.9
        ELSE IF    ${day}==2
            Click Element    ${Txt_TuesdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_TuesdayOn}    0.9
        ELSE IF    ${day}==3
            Click Element    ${Txt_WednesdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_WednesdayOn}    0.9
        ELSE IF    ${day}==4
            Click Element    ${Txt_ThursdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_ThursdayOn}    0.9
        ELSE IF    ${day}==5
            Click Element    ${Txt_FridayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_FridayOn}    0.9
        ELSE IF    ${day}==6
            Click Element    ${Txt_SaturdayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_SaturdayOn}    0.9
        ELSE
            Click Element    ${Txt_SundayResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_SundayOn}    0.9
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
        Sleep    1s
    END
    Log    设为预约充电
    ${message}=    Generate Can Message By Signal Name    VCU_ACChrgMode    2
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Click Element    ${Btn_ReserveChargeResId}
    ${res}=    Is Element Exist    ${Txt_ReserveInfo}
    Should Be True    ${res}
    Log    向上滑动页面
    Swipe Coordinates    962    526    961    126
    Sleep    1s
    Log    点击编辑按钮
    Click Element    ${Txt_Edit}
    Log    点击单次按钮并检查状态
    Click Element    ${Btn_SingleResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_SingleOn}
    Should Be True    ${res}
    Log    随机选择充电开始日期并检查状态
    ${day}=    Evaluate    random.randint(1,7)    random
    IF    ${day}==1
        Click Element    ${Txt_MondayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_MondayOn}    0.9
    ELSE IF    ${day}==2
        Click Element    ${Txt_TuesdayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_TuesdayOn}    0.9
    ELSE IF    ${day}==3
        Click Element    ${Txt_WednesdayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_WednesdayOn}    0.9
    ELSE IF    ${day}==4
        Click Element    ${Txt_ThursdayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_ThursdayOn}    0.9
    ELSE IF    ${day}==5
        Click Element    ${Txt_FridayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_FridayOn}    0.9
    ELSE IF    ${day}==6
        Click Element    ${Txt_SaturdayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_SaturdayOn}    0.9
    ELSE
        Click Element    ${Txt_SundayResId}
        Sleep    1s
        ${res}    Find Target Image    ${Img_SundayOn}    0.9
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
            Sleep    1s
        END
    ELSE
        Log    向下滑动小时NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${hdownsteps}
            Swipe Coordinates    710    358    710    400
            Sleep    1s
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
            Sleep    1s
        END
    ELSE
        Log    向下滑动分钟NumberPicker控件到指定的时间
        FOR    ${i}    IN RANGE    ${mdownsteps}
            Swipe Coordinates    932    358    932    400
            Sleep    1s
        END
    END
    Log    点击确认按钮
    Click Element    ${Btn_ChrgStartConfirmResId}
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${newhour}=    Get Element Text    ${Txt_StartHourResId}
    ${newmin}=    Get Element Text    ${Txt_StartMinsResId}
    Should Be Equal As Integers    ${newhour}    ${hour}
    Should Be Equal As Integers    ${newmin}    ${min}
    Log    点击保存按钮
    Click Element    ${Txt_Save}
    Sleep    1s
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
        Sleep    1s
    END
    Log    设置电源状态为本地,档位处于P档或N档：VCU_VhclActlGearPos 0x0: P
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1    BCM_SysPowerSts    1 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    车辆静止，收到车速且车速< 3kmh 且有效
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    1    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    满足以上条件，开关高亮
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
        Sleep    2s
        Log    检查车辆下电状态
        ${res}=    Is Element Exist    ${Btn_Id_Veh_Settings_PwrOFF_Fail_See}
        IF    ${res}
            Log    车辆下电失败
            Click Element    locator=${Btn_Id_Veh_Settings_PwrOFF_Fail_See}
        ELSE
            Log    车辆下电成功
        END
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

6.3.1 电子驻车模式（EPB）设置1
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    1s
    END
    Log    周期发送EHB_EPB_SystemState为0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_NormalModeOn}    0.9
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x6
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    6
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_TractionModeOn}    0.9
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x7
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    7
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_RepairModeOn}    0.9
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x1~0x5中的一个
    ${value}=    Evaluate    random.randint(1,5)    random
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_NormalModeOn}    0.9
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x8
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    8
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_RepairModeOn}    0.9
    Should Be True    ${res}
    Log    周期发送EHB_EPB_SystemState为0x9
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    9
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查电子驻车模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_NormalModeOn}    0.9
    Should Be True    ${res}
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

6.3.2 电子驻车模式（EPB）设置2
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_ElecParkMode}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    1s
    END
    Log    Set BrakePedal state as pressed
    ${message}=    Generate Can Message By Signal Name    EHB_BrakePedalApplied    1    EHB_BrakePedalApplied_Q    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    周期发送EHB_EPB_SystemState为0x1
        ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查电子驻车模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_NormalModeOn}    0.9
        Should Be True    ${res}

        Log    点击维修模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_MaintainModeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    2    5
        Should Be True    ${res}
        Sleep    1s
        Log    对手件返回EHB_EPB_SystemState为0x7（维修模式)
        ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    7
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查电子驻车模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_RepairModeOn}    0.9
        Should Be True    ${res}
        Log    点击拖车模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_TrailerModeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    1    5
        Should Be True    ${res}
        Sleep    1s
        
        Log    周期发送EHB_EPB_SystemState为0x6
        ${message}=    Generate Can Message By Signal Name    EHB_EPB_SystemState    6
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查电子驻车模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_TractionModeOn}    0.9
        Should Be True    ${res}

        Log    点击正常模式并检查CDC下发信号0x1EB HU_EPB_Modal的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_NormalModeResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_EPB_Modal    0    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs
    
6.4.1 胎压复位开关
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开安全&维护页面
    ${res}=    Is Element Exist    ${Txt_TPMSResetId}
    IF    ${res}==${False}
        Click Element    ${Txt_SafeMantain}
        Sleep    1s
    END

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Click Element    ${Txt_TPMSResetId}
        ${res}=    Is Element Exist    ${Btn_ClearResId}
        Should Be True    ${res}
        
        Log    Click TPMS LEARN button and check HU CAN MSG
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ClearResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_TPMSResetReq    1    ${SignalSentCount_1D0}
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs
    
# 6.4.2 胎压学习开关
#     [Setup]    Start Capture Logs
#     Log    从主页面打开车辆控制页面
#     Click Element    ${Btn_CarCtrlResId}
#     Sleep    1s
#     Log    打开安全&维护页面
#     ${res}=    Is Element Exist    ${Txt_ElecParkMode}
#     IF    ${res}==${False}
#         Click Element    ${Txt_SafeMantain}
#         Sleep    1s
#     END
#     Click Element    ${Txt_TPMSLearningId}
#     FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
#         Log    周期发送TPMS_receiverstate为0x0
#         ${message}=    Generate Can Message By Signal Name    TPMS_receiverstate    0
#         Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        
#         Log    Click TPMS LEARN button and check HU CAN MSG
#         Capture Can Messages And Click Element Parallel    2FB    ${Txt_TPMSLearningId}
#         ${msg}=    Get Filtered Message Datas
#         ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_TPMSLearningReq    1
#         Should Be True    ${res}

#         Log    周期发送TPMS_receiverstate为0x2
#         ${message}=    Generate Can Message By Signal Name    TPMS_receiverstate    2
#         Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
#         ${res}=    Get Element Text     ${Txt_TPMSLearningId}
#         Should Be Equal    ${res}    学习中
        
#         Log    HU won't send learning msg while TPMS in Learning mode
#         Capture Can Messages And Click Element Parallel    2FB    ${Txt_TPMSLearningId}
#         ${msg}=    Get Filtered Message Datas
#         ${res}=    Verify Signal Value From Received Message    2FB    ${msg}    HU_TPMSLearningReq    1
#         Should Not Be True    ${res}
#     END
#     [Teardown]    Exit CarControl Screen and Stop Capture Logs
   
7.1 保养提示开/关
    [Setup]    Start Capture Logs
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开维修保养
    ${res}=    Is Element Exist    ${Txt_FixMaintainenceAlarm}
    IF    ${res}==${False}
        Click Element    ${Txt_FixMaintainence}
        Sleep    1s
    END    
    Log    默认开关高亮
    ${res}=    Get Target Image And Compare    ${Btn_MaintainenceAlarmId}    ${Img_Veh_Settings_SW_ON}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Btn_MaintainMileageID}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Btn_MaintainTimeID}
    Should Be True    ${res}

    Log    点击保养剩余里程
    Click Element   ${Btn_MaintainMileageID}
    Sleep    1s
    ${res}=    Get Target Image And Compare    ${Btn_MaintainMileageID}    ${Img_MaintainMileage}    0.9
    Should Be True    ${res}  

    Log    点击保养剩余时间
    Click Element   ${Btn_MaintainTimeID}
    Sleep    1s
    ${res}=    Get Target Image And Compare    ${Btn_MaintainTimeID}    ${Img_MaintainTime}    0.9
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
        Sleep    1s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    ${oldval}=    Get Element Text    ${Txt_MileShortResId}
    # Should Be Equal    ${oldval}    --
    Log    设置车速ESC_VehicleSpeed在30~199km/h之间
    ${value}=    Evaluate    random.randint(30,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10s后检查行驶里程显示
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_MileShortResId}
    Should Not Be Equal    ${res}    ${oldval}

    Delete Last Cyclic Can Message
    Sleep    2
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_MileShortResId}
    Should Be Equal    ${res}    --
    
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
        Sleep    1s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    Should Be Equal    ${day}    0
    Should Be Equal    ${hour}    0
    Should Be Equal    ${min}    0
    Log    等待60s以后检查行驶时间显示
    Sleep    60s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    Should Be Equal    ${day}    0
    Should Be Equal    ${hour}    0
    Should Be Equal    ${min}    1
    # Log    设置电源模式为后Off后再次检查行驶时间显示
    # ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    1s
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${day}=    Get Element Text    ${Txt_TimeDayShortResId}
    # ${hour}=    Get Element Text    ${Txt_TimeHourShortResId}
    # ${min}=    Get Element Text    ${Txt_TimeMinShortResId}
    # Should Be Equal    ${day}    --
    # Should Be Equal    ${hour}    --
    # Should Be Equal    ${min}    --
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
        Sleep    1s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    ${speed}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Be Equal    ${speed}    0.0
    Log    设置车速ESC_VehicleSpeed 100~199km/h
    ${value}=    Evaluate    random.randint(100,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${speedval1}=    Get Element Text    ${Txt_SpeedShortResId}
    Log    等待3s后检查平均车速显示
    Sleep    3s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval2}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval1}    ${speedval2}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval3}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval2}    ${speedval3}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval4}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    ${speedval3}    ${speedval4}
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Delete Last Cyclic Can Message
    Sleep    2
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval4}=    Get Element Text    ${Txt_SpeedShortResId}
    Should Not Be Equal    --    ${speedval4}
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
        Sleep    1s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_ShortMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_ShortMemOn}
    Should Be True    ${res}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0.1~51.1中的一个值
    ${value}=    Evaluate    random.uniform(0.1,51.1)    random
    ${dispval}=    Evaluate    '{:.1f}'.format(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查平均电耗显示
    Sleep    3s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_PowerShortResId}
    Should Be Equal    ${res}    ${dispval}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查平均电耗显示
    Sleep    3s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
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
        Sleep    1s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${oldval}=    Get Element Text    ${Txt_MileLongResId}
    Log    设置车速ESC_VehicleSpeed180km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    180    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10s后检查行驶里程显示(行驶0.5km)
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${newval}=    Get Element Text    ${Txt_MileLongResId}
    Should Not Be Equal    ${newval}    ${oldval}

    Log    当BCM_SysPwrMode由0x2切换为0x0后停止累计计算
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_MileLongResId}
    Should Be Equal    ${res}    --

    Log    当BCM_SysPwrMode为0x1或0x2或0x3时，仪表需要显示自上次用户手动复位后累计的行驶里程
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    1    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_MileLongResId}
    ${delta}=    Evaluate    float(${res}) - float(${newval})
    Should Be True    ${delta} < 0.2
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    3    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    10s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res2}=    Get Element Text    ${Txt_MileLongResId}
    Should Be Equal    ${res2}    ${res}
    
    Log    设置车速ESC_VehicleSpeed为0km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

    Log    车速信号丢失超过1s总里程显示--
    Delete Last Cyclic Can Message
    Sleep    3
    ${res}=    Get Element Text    ${Txt_MileLongResId}
    Should Be Equal    ${res}    --
    [Teardown]    Exit CarControl Screen and Stop Capture Logs And Set PowerMode On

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
        Sleep    1s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${oldday}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${oldhour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${oldmin}=    Get Element Text    ${Txt_TimeMinLongResId}
    ${newmin}=    Evaluate    str(int(${oldmin})+1)
    Log    等待60s以后检查行驶时间显示
    Sleep    60s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${day}=    Get Element Text    ${Txt_TimeDayLongResId}
    ${hour}=    Get Element Text    ${Txt_TimeHourLongResId}
    ${min}=    Get Element Text    ${Txt_TimeMinLongResId}
    Should Be Equal    ${day}    ${oldday}
    Should Be Equal    ${hour}    ${oldhour}
    Should Be Equal    ${min}    ${newmin}
    # Log    设置电源模式为后Off后再次检查行驶时间显示
    # ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    1s
    # ${srcimage}    Take Screenshot    ${ScreenshotPath}
    # Log Image As Base64 With Style    ${srcimage}
    # ${day}=    Get Element Text    ${Txt_TimeDayLongResId}
    # ${hour}=    Get Element Text    ${Txt_TimeHourLongResId}
    # ${min}=    Get Element Text    ${Txt_TimeMinLongResId}
    # Should Be Equal    ${day}    --
    # Should Be Equal    ${hour}    --
    # Should Be Equal    ${min}    --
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
        Sleep    1s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    Log    数据重置并等待9s后再操作
    Click Element    ${Btn_DataResetResId}
    Sleep    1s
    Click Element    ${Btn_ClearResId}
    Sleep    9s
    Log    设置车速ESC_VehicleSpeed在120~199km/h之间
    ${value}=    Evaluate    random.randint(120,199)    random
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${speedval1}=    Get Element Text    ${Txt_SpeedLongResId}
    Log    等待4s后检查平均车速显示
    Sleep    4s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval2}=    Get Element Text    ${Txt_SpeedLongResId}
    Should Not Be Equal    ${speedval1}    ${speedval2}
    Log    再等待2s后检查平均车速显示
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${speedval3}=    Get Element Text    ${Txt_SpeedLongResId}
    Should Not Be Equal    ${speedval2}    ${speedval3}
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.4 长期记忆-平均电耗
    [Setup]    Start Capture Logs
    Power Off and Then On
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    1s
    END
    Log    点击长期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    
    Log    点击数据重置按钮
    Click Element    ${Btn_DataResetResId}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_ResetDataTip}
    Should Be True    ${res}
    Click Element    ${Btn_ClearResId}
    Sleep    3s

    Log    设置VCU_VhclActlCnsmPwr 10
    ${message}=    Generate Can Message By Signal Name        VCU_VhclActlCnsmPwr    10
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    设置车速ESC_VehicleSpeed180km
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    180    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待10s,检查平均电耗显示
    Sleep    10s
    ${avg_comsum_long}=    Get Element Text    ${Txt_PowerLongResId}
    Should Be Equal    ${avg_comsum_long}    10.0

    Log    设置VCU_VhclActlCnsmPwr 10
    ${message}=    Generate Can Message By Signal Name        VCU_VhclActlCnsmPwr    20
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}

    Log    等待10s,检查平均电耗显示
    Sleep    10s
    ${avg_comsum_long}=    Get Element Text    ${Txt_PowerLongResId}
    Should Be Equal    ${avg_comsum_long}    15.0
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

8.2.5 长期记忆-数据重置
    [Setup]    Start Capture Logs
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    从主页面打开车辆控制页面
    Click Element    ${Btn_CarCtrlResId}
    Sleep    1s
    Log    打开行程信息页面
    ${res}=    Is Element Exist    ${Btn_ShortMemoryResId}
    IF    ${res}==${False}
        Click Element    ${Txt_TripInfos}
        Sleep    1s
    END
    Log    点击短期记忆按钮
    Click Element    ${Btn_LongMemoryResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_LongMemOn}
    Should Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Log    确保车速为0
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    点击数据重置按钮后检查数据
    Click Element    ${Btn_DataResetResId}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_ResetDataTip}
    Should Be True    ${res}
    Click Element    ${Btn_ClearResId}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_ResetDataTip}
    Should Not Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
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

9.1.1 LCC居中辅助
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_driving_lcc}
    IF    ${res}==${False}
        Log    向下滑动页面
        Swipe Coordinates    1256    77    1256    654
        Sleep    1s
    END
    
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_driving_lcc}
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        
        ${message}=    Generate Can Message By Signal Name    FCM_ICASetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Find Target Image   ${Img_ACC_switcher_off}
        Should Be True    ${ret}
    
        CLICK ELEMENT    ${Img_Veh_Set_intel_driving_lcc}
        ${res}=    Is Element Exist    ${Btn_ClearResId}
        Should Be True    ${res}

        Log    点击LCC车道居中辅助开关，并检查CDC下发信号0x1EB HU_ICAEnaSwt的值
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_ClearResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ICAEnaSwt    2    ${SignalSentCount_5}
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_ICASetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Find Target Image   ${Img_ACC_switcher_on}
        Should Be True    ${ret}
        Log    点击LCC车道居中辅助开关，并检查CDC下发信号0x1EB HU_ICAEnaSwt的值
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_lcc}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ICAEnaSwt    1    5
        Should Be True    ${res}    
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.1.2 LCC居中辅助-避让大车
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_driving_lcc_avoid_big_car}
    IF    ${res}==${False}
        Log    向下滑动页面
        Swipe Coordinates    1256    77    1256    654
        Sleep    1s
    END
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    设置LCC开，避让大车关
        ${message}=    Generate Can Message By Signal Name    FCM_ICATruckSetFb    0    FCM_ICASetFb    1 
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Find Target Image   ${Img_ACC_switcher_off}
        Should Be True    ${ret}
        Log    点击避让大车开关，并检查CDC下发信号0x1EB HU_ICAAvdTruckSet的值
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_lcc_avoid_big_car}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ICAAvdTruckSet    2    5
        Should Be True    ${res}
        Sleep    1s
        
        Log    设置LCC开，避让大车开
        ${message}=    Generate Can Message By Signal Name    FCM_ICATruckSetFb    1        FCM_ICASetFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Find Target Image   ${Img_ACC_switcher_on}
        Should Be True    ${ret}
        Log    点击避让大车开关，并检查CDC下发信号0x1EB HU_ICAAvdTruckSet的值
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_lcc_avoid_big_car}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ICAAvdTruckSet    1    5
        Should Be True    ${res}    
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs


9.2.1 车道偏离预警
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_driving_LDW_warning}
    IF    ${res}==${False}
        Log    向下滑动页面
        Swipe Coordinates    1256    77    1256    654
        Sleep    1s
    END

    Log    车道偏离预警开启/关闭通过信号HU_LDW_Enable_Sw设置，HU在网络初始化开始，保持发送0x0:no command；
    filter_received_message_by_id    1EB
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    0
    Should Be True    ${res}
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    0
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        
        Log    HU_LDW_Enable_Sw发送0x2:ON。HU连续发送设置值5帧之后，若用户无操作，HU始终保持发送0x0: no command，FCM反馈持续发FCM_LDW_SetFb为0x1:LDW On
        Log    设置车道偏离预警关闭
        ${message}=    Generate Can Message By Signal Name    FCM_LDWSetFb    1    FCM_LDWAlertMethodSetFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Img_Veh_Set_intel_driving_LDW_lane_close}     ${Img_LDW_lane_close}
        Should Be True    ${ret}
        
        Log    尝试设置车道偏离预警为只预警
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_warning_only}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    2    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    2    FCM_LDWSetFb    1        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_warning_only}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_vibration}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    1    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    1    FCM_LDWSetFb    1        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_vibration}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_warning_and_vibration}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    3    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    3    FCM_LDWSetFb    1        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_warning_and_vibration}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_lane_close}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    1    5
        Should Be True    ${res}
        Sleep    1s

        Log    HU_LDW_Enable_Sw发送0x2:ON。HU连续发送设置值5帧之后，若用户无操作，HU始终保持发送0x0: no command，FCM反馈持续发FCM_LDW_SetFb为0x1:LDW On
        ${message}=    Generate Can Message By Signal Name    FCM_LDWSetFb    0    FCM_LDWAlertMethodSetFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Img_Veh_Set_intel_driving_LDW_lane_close}     ${Img_LDW_lane_close}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_warning_only}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    2    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    2    FCM_LDWSetFb    0        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_warning_only}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_vibration}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    1    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    1    FCM_LDWSetFb    0        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_vibration}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LDW_warning_and_vibration}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_AlertMethodSw    3    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LDW_Enable_Sw    2    5
        Should Be True    ${res}
        Sleep    1s
        
        ${message}=    Generate Can Message By Signal Name    FCM_LDWAlertMethodSetFb    3    FCM_LDWSetFb    0        
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Find Target Image   ${Img_LDW_warning_and_vibration}
        Should Be True    ${ret}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs


9.2.2 车道纠偏辅助
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_driving_LKA_switcher}
    IF    ${res}==${False}
        Log    向下滑动页面
        Swipe Coordinates    1256    77    1256    654
        Sleep    1s
    END
    Log    HU在网络初始化开始，保持发送0x0: no command；
    filter_received_message_by_id    1EB
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LKA_EnableSw    0
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        
        Log    周期发送FCM_LKASetFb 0 
        ${message}=    Generate Can Message By Signal Name    FCM_LKASetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare   ${Img_Veh_Set_intel_driving_LKA_switcher}    ${Img_Veh_Settings_LKA_OFF}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LKA_switcher}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LKA_EnableSw    2    5
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送FCM_LKASetFb 1
        ${message}=    Generate Can Message By Signal Name    FCM_LKASetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare   ${Img_Veh_Set_intel_driving_LKA_switcher}    ${Img_Veh_Settings_LKA_ON}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_driving_LKA_switcher}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_LKA_EnableSw    1    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.3 紧急车道保持
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Img_Veh_Set_intel_ELK_switcher}
    IF    ${res}==${False}
        Log    向下滑动页面
        Swipe Coordinates    1256    77    1256    654
        Sleep    1s
    END
    Log    HU在网络初始化开始，保持发送0x0: no command；
    filter_received_message_by_id    1EB
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ELKEnbSw    0
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        
        Log    周期发送FCM_ELKSetFb 0 
        ${message}=    Generate Can Message By Signal Name    FCM_ELKSetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Img_Veh_Set_intel_ELK_switcher}    ${Img_Veh_Set_ACC_Switcher_Off}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_ELK_switcher}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ELKEnbSw    4    5
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送FCM_ELKSetFb 3
        ${message}=    Generate Can Message By Signal Name    FCM_ELKSetFb    3    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Img_Veh_Set_intel_ELK_switcher}    ${Img_Veh_Set_ACC_Switcher_On}
        Should Be True    ${ret}
        
        Capture Can Messages And Click Element Parallel    1EB    ${Img_Veh_Set_intel_ELK_switcher}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_ELKEnbSw    1    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.4 前向碰撞预警及紧急制动
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_FCW_AEB_off}
    ${res2}=    Is Element Exist    ${Img_Veh_Set_intel_ELK_switcher}
    IF    ${res}==${False} 
        IF     ${res2}==${False} 
            Log    向下滑动页面200pix
            Swipe Coordinates    1256    504    1256    664
            Sleep    1s
        ELSE
            Log    向上滑动页面200pix
            Swipe Coordinates    1256    664    1256    504  
            Sleep    1s
        END
    END
    Log    HU在网络初始化开始，保持发送0x0: no command；
    filter_received_message_by_id    1EB
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_FCW_EnableSw    0
    Should Be True    ${res}
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AEB_EnableSw    0
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    设置为仅预警
        ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    2    FCM_AEBSetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_FCW_AEB_collision_warning}    ${Img_Veh_Set_intel_FCW_AEB_collision_warning}
        Should Be True    ${ret}

        Log    设置为关闭
        Click Element    ${Imgid_Veh_Set_intel_FCW_AEB_off}
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_ClearResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_FCW_EnableSw    1    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AEB_EnableSw    1    5
        Should Be True    ${res}
        Sleep    1s

        Log    更新状态为关闭
        ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    1    FCM_AEBSetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_FCW_AEB_off}    ${Img_Veh_Set_intel_FCW_AEB_off}
        Should Be True    ${ret}

        Log   尝试设置为仅预警
        Click Element    ${Imgid_Veh_Set_intel_FCW_AEB_collision_warning}
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_ClearResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_FCW_EnableSw    2    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AEB_EnableSw    1    5
        Should Be True    ${res}
        Sleep    1s

        Log    更新状态为仅预警
        ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    2    FCM_AEBSetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_FCW_AEB_collision_warning}    ${Img_Veh_Set_intel_FCW_AEB_collision_warning}
        Should Be True    ${ret}

        Log   尝试设置为仅制动
        Click Element    ${Imgid_Veh_Set_intel_FCW_AEB_braking}
        Capture Can Messages And Click Element Parallel    1EB    ${Btn_ClearResId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_FCW_EnableSw    1    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AEB_EnableSw    2    5
        Should Be True    ${res}
        Sleep    1s

        Log    更新状态为仅制动
        ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    1    FCM_AEBSetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_FCW_AEB_braking}    ${Img_Veh_Set_intel_FCW_AEB_braking}
        Should Be True    ${ret}

        Log   尝试设置为预警及制动
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_FCW_AEB_collision_warning_braking}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_FCW_EnableSw    2    5
        Should Be True    ${res}
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_AEB_EnableSw    2    5
        Should Be True    ${res}
        Sleep    1s

        Log    更新状态为预警及制动
        ${message}=    Generate Can Message By Signal Name    FCM_FCWSetFb    2    FCM_AEBSetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_FCW_AEB_collision_warning_braking}    ${Img_Veh_Set_intel_FCW_AEB_collision_warning_braking}
        Should Be True    ${ret}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.5.1 侧向盲区辅助-盲区监测
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_DOW}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    打开盲区监测
        ${message}=    Generate Can Message By Signal Name    CRRR_BSD_SetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_BSD}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log   尝试关闭盲区监测
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_BSD}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BSD_EnableSw    1    5
        Should Be True    ${res}

        Log    关闭盲区监测
        ${message}=    Generate Can Message By Signal Name    CRRR_BSD_SetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_BSD}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log    尝试打开盲区监测
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_BSD}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_BSD_EnableSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.5.2 侧向盲区辅助-开门预警
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_DOW}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    打开开门预警
        ${message}=    Generate Can Message By Signal Name    CRRR_DOWSetFB    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_DOW}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log   尝试关闭开门预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_DOW}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_DOWEnaSw    1    5
        Should Be True    ${res}

        Log    关闭开门预警
        ${message}=    Generate Can Message By Signal Name    CRRR_DOWSetFB    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_DOW}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log    尝试打开开门预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_DOW}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_DOWEnaSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.6.1 后向盲区辅助-后向碰撞预警
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_RCTA}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    打开后向碰撞预警
        ${message}=    Generate Can Message By Signal Name    CRRR_RCW_SetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_RCW}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log   尝试关闭后向碰撞预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_RCW}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_RCW_EnableSw    1    5
        Should Be True    ${res}

        Log    关闭后向碰撞预警
        ${message}=    Generate Can Message By Signal Name    CRRR_RCW_SetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_RCW}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log   尝试打开后向碰撞预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_RCW}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_RCW_EnableSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.6.2 后向盲区辅助-后方横向穿行预警
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_RCTA}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    打开后方横向穿行预警
        ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_SetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_RCTA}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log    尝试关闭后方横向穿行预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_RCTA}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_RCTA_EnableSw    1    5
        Should Be True    ${res}

        Log    关闭后方横向穿行预警
        ${message}=    Generate Can Message By Signal Name    CRRR_RCTA_SetFb    0    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_RCTA}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log   尝试打开后方横向穿行预警
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_RCTA}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_RCTA_EnableSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.7.1 智能限速辅助-限速标识识别
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_SLWF}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    filter_received_message_by_id    1EB
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLIF_EnableSw    0
    Should Be True    ${res}
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    打开限速标识识别
        ${message}=    Generate Can Message By Signal Name    FCM_SLIFSetFb     2    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_SLIF}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log    尝试关闭限速标识识别
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_SLIF}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLIF_EnableSw    1    5
        Should Be True    ${res}

        Log    关闭限速标识识别
        ${message}=    Generate Can Message By Signal Name    FCM_SLIFSetFb    1    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_SLIF}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log   尝试打开限速标识识别
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_SLIF}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLIF_EnableSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.7.3 智能限速辅助-超速报警提示
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_SLWF}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END

    Log    默认发送0
    filter_received_message_by_id    1EB    
    ${msg}=    Get Filtered Message Datas
    ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLWF_EnableSw    0
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    打开超速报警提示，同时置限速标识为开
        ${message}=    Generate Can Message By Signal Name    FCM_SLWFSetFb     2    FCM_SLIFSetFb     2 
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_SLWF}    ${Img_ACC_switcher_on}
        Should Be True    ${ret}

        Log    尝试关闭超速报警提示
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_SLWF}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLWF_EnableSw    1    5
        Should Be True    ${res}

        Log    关闭超速报警提示，同时置限速标识为开
        ${message}=    Generate Can Message By Signal Name    FCM_SLWFSetFb    1    FCM_SLIFSetFb     2    
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    2s
        ${ret}=    Get Target Image And Compare    ${Imgid_Veh_Set_intel_SLWF}    ${Img_ACC_switcher_off}
        Should Be True    ${ret}

        Log   尝试打开超速报警提示
        Capture Can Messages And Click Element Parallel    1EB    ${Imgid_Veh_Set_intel_SLWF}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_SLWF_EnableSw    2    5
        Should Be True    ${res}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs

9.7.5 智能限速辅助-国家代码
    [Setup]    Start Capture Logs
    Open Intelligence Driving Settings
    ${res}=    Is Element Exist    ${Imgid_Veh_Set_intel_SLWF}
    IF    ${res}==${False}
        Log    向上滑动页面
        Swipe Coordinates    1256    654    1256    77
        Sleep    1s
    END
    
    Log    打开限速标识识别
    ${message}=    Generate Can Message By Signal Name    FCM_SLIFSetFb     2    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    @{lst}=     Evaluate    list(f"0x{value:X}" for value in range(0,32))
    # Set List Value    ${lst}    -1    0x3F
    ${lst}=    Evaluate    $lst[:-1] + ['0x3F']
    FOR    ${id}    IN    @{lst}
        ${ret}=    Is Element Exist    ${Imgid_Veh_Set_intel_SLIF_Country}
        Should Be True    ${ret}
        Click Element    ${Imgid_Veh_Set_intel_SLIF_Country}
        Sleep    1s
        ${ret}=    Is Element Exist    ${Txt_Veh_Set_intel_SLIF_Country_Context_Tittle}
        Should Be True    ${ret}
        ${ret}=    Is Element Exist    ${Txt_Veh_Set_intel_SLIF_Country_Name}
        Should Be True    ${ret}
        Set Country Id    ${country_id_${id}}    
        ${ret}=    Get Element Text     ${Imgid_Veh_Set_intel_SLIF_Country}
        Should Be Equal    ${ret}    ${country_id_${id}} 
        filter_received_message_by_id    1EB    
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1EB    ${msg}    HU_Nav_CountryID    ${id}
        Should Be True    ${res}
    END
    ${ret}=    Is Element Exist    ${Imgid_CarControl_close}
    IF    ${ret}
        CLICK ELEMENT    ${Imgid_CarControl_close}
    END
    [Teardown]    Exit CarControl Screen and Stop Capture Logs