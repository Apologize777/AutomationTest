*** Keywords ***
Exit AC Screen and Stop Capture Logs
    Log    关闭空调
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    退出空调页面
    ${return}=    Is Element Exist    ${Btn_ACCloseResId}
    IF    ${return}==${True}
        Click Element    ${Btn_ACCloseResId}
    END
    Stop Logcat

*** Settings ***
Documentation     空调测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Perf_AirConditioner
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
*** Variables ***
${REPEAT_COUNT}    10
*** Test Cases ***
2.1 空调行为-电源状态
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面A
    Open AC Main View
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s    
    Log    若空调开启状态车辆电源电源模式OFF时，空调自动关闭，界面置灰显示，此时点击空调界面各个按键后提示“请启动车辆后，再操作空调”
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s    
    
    Log    检查空调开关状态
    ${res}    Find Target Image    ${Img_ACSwitchOff}    0.92
    Run Keyword And Continue On Failure   Should Be True    ${res}

    Log    systempower ON
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s    
    
    Log    检查空调开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACSwitchOn}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.1.2 打开关闭空调
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    Log    检查空调开关状态
    ${res}    Find Target Image    ${Img_ACSwitchOff}
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    点击按键，若空调系统为关闭状态，则CDC发送HU_ACPowerCtl 0x2：ON，持续发送10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_AC_PowerId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACPowerCtl    2    10
        Should Be True    ${res}
        Sleep    1s
        
        Log    持续发送10帧后，回到默认状态
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACPowerCtl    0
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送AC_ACPowerFb为0x1打开空调
        ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查空调开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACSwitchOn}
        Should Be True    ${res}
        Sleep    1s

        Log    若空调系统为开启状态，则CDC发送HU_ACPowerCtl 0x1：OFF，持续发送10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_AC_PowerId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACPowerCtl    1    10
        Should Be True    ${res}
        Sleep    1s
        
        Log    持续发送10帧后，回到默认状态
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACPowerCtl    0
        Should Be True    ${res}
        Sleep    1s

        Log    周期发送BCM_PosLampSta为0x0关闭空调
        ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查空调开关状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACSwitchOff}
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.2 温度调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    Log    默认状态下，CDC持续发送：HU_LeftTempSet0x0：No Command
    ${msg}=    Get Timely Received Message Data    1D0
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LeftTempSet    0
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log   设置空调为开空调温度为LOW
        ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1    AC_leftTempValue    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        Take Screenshot And Log To Report
        ${res}=    get_airconditionar_temp    1
        Should Be Equal As Strings    ${res}    Low 
        Log    遍历所有温度设置值
        FOR     ${fb_value}    IN RANGE    1    33
            ${HU_Send_value}=    Evaluate    ${fb_value}+1
            IF    ${fb_value} == 32
                ${dispval}=    Set Variable    High
            ELSE IF    ${fb_value} == 0
                ${dispval}=    Set Variable     Low
                ${res}=    get_airconditionar_temp    1
                Should Be Equal As Strings    ${res}    ${dispval} 
                Continue For Loop
            ELSE
                ${temp}=    Evaluate    round(16.5 + (0.5 * (${fb_value} - 1)),1)
                ${dispval}=    Evaluate    str(${temp}).split('.')[0] if str(${temp}).endswith('.0') else str(${temp})
            END
            Log    左滑动增加一档温度
            Capture Can Messages And Swipe Coordinates Parallel    1D0    998    161    857    158
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_LeftTempSet    ${HU_Send_value}    10
            Should Be True    ${res}

            ${message}=    Generate Can Message By Signal Name    AC_leftTempValue    ${fb_value}    AC_ACPowerFb    1
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1s
            ${srcimage}    Take Screenshot    ${ScreenshotPath}
            Log Image As Base64 With Style    ${srcimage}
            ${res}=    get_airconditionar_temp    2
            Should Be Equal As Strings    ${res}    ${dispval} 
        END
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.3 风量调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    设置风量为1
        ${message}=    Generate Can Message By Signal Name    AC_FrontFanSpdValue    0    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查风量显示
        Sleep    1s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        ${res}=    get_airconditionar_windspeed    1
        Should Be Equal    ${res}    0

        Log    遍历所有风量值
        FOR     ${fb_value}    IN RANGE    1    9
            ${HU_Send_value}=    Evaluate    ${fb_value}+1
            IF    8< ${fb_value} < 15
                Continue For Loop
            ELSE IF    ${fb_value} == 15
                ${dispval}=    Set Variable     Auto
            ELSE
                ${dispval}=    Evaluate    ${fb_value}+1
            END
            
            Log    左滑动增加一档风量 CDC发送HU_FrontFanSpdSet 风量值，连续发送10帧
            Capture Can Messages And Swipe Coordinates Parallel    1D0    744    150    640    150
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_FrontFanSpdSet    ${HU_Send_value}    10
            Should Be True    ${res}

            ${message}=    Generate Can Message By Signal Name    AC_FrontFanSpdValue    ${fb_value}    AC_ACPowerFb    1
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1s
            ${srcimage}    Take Screenshot    ${ScreenshotPath}
            Log Image As Base64 With Style    ${srcimage}
            ${res}=    get_airconditionar_windspeed    2
            Should Be Equal As Strings    ${res}    ${fb_value}
        END
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.4 自动空调
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    默认状态下，CDC持续发送：HU_ACAutoCtl 0x0：No Command
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACAutoCtl    0
        Should Be True    ${res}

        Log    当AC_ACStatuts_BAC 0x0 OFF时，按键置灰
        ${message}=    Generate Can Message By Signal Name    AC_ACAutoFb    0    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查Auto模式
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACAutoOff}
        Should Be True    ${res}

        Log    点击此按键，则CDC发送HU_ACAutoCtl 0x2：ON，持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACAutoId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACAutoCtl    2    10
        Should Be True    ${res}
        Sleep    1s

        Log    AC_ACStatuts_BAC 0x1 ON时，按键高亮
        ${message}=    Generate Can Message By Signal Name    AC_ACAutoFb    1    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查Auto模式
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACAutoOn}
        Should Be True    ${res}

        Log    点击此按键，则CDC发送HHU_ACAutoCtl 0x1：OFF，持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACAutoId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACAutoCtl    1    10
        Should Be True    ${res}
        Sleep    1s
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.5 前除霜开关
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    默认状态下，CDC持续发送：HU_ManualDefrostCtl 0x0：No Command
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ManualDefrostCtl    0
        Should Be True    ${res}

        Log    当AC_ManualDefrostFb 0x0 OFF时，按键置灰
        ${message}=    Generate Can Message By Signal Name    AC_ManualDefrostFb    0    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查前除霜
        Sleep    1s
        ${res}    Find Target Image    ${Img_DefrostOff}
        Should Be True    ${res}

        Log    点击此按键，则CDC发送HU_ManualDefrostCtl 0x2：ON，持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACDefrostId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ManualDefrostCtl    2    10
        Should Be True    ${res}
        Sleep    1s

        Log    AC_ManualDefrostFb 0x1 ON时，按键高亮
        ${message}=    Generate Can Message By Signal Name    AC_ManualDefrostFb    1    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查前除霜
        Sleep    1s
        ${res}    Find Target Image    ${Img_DefrostOn}
        Should Be True    ${res}

        Log    点击此按键，则CDC发送HHU_ManualDefrostCtl 0x1：OFF，持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACDefrostId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ManualDefrostCtl    1    10
        Should Be True    ${res}
        Sleep    1s
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.6 吹风模式调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    Log    打开空调电源
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    默认状态下，CDC持续发送：HU_BlowerModeSet 0x0：No Command
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    0
        Should Be True    ${res}
        FOR    ${fb_value}    IN    1    2    3    4    5
            ${HU_Send_value}=    Evaluate    ${fb_value}
            Log    检查吹风模式状态
            Sleep    1s
            IF    ${fb_value}==1
                Log    点击吹风模式按钮
                Log    点击此按键，则CDC发送HU_BlowerModeSet 0x1：除霜（吹窗），，持续10帧
                Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_windowId}
                ${msg}=    Get Filtered Message Datas
                ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    ${HU_Send_value}    10
                Should Be True    ${res}
                Log    周期发送AC_BlowerModeSta为${fb_value}
                ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${fb_value}    AC_ACPowerFb    1
                Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
                Sleep    0.5s
                ${res}    Find Target Image    ${Img_BlowWindOn}
                ${bkgres1}    Is Element Exist    ${Bkg_BlowWindLResId}
                ${bkgres2}    Is Element Exist    ${Bkg_BlowWindRResId}
            ELSE IF    ${fb_value}==2
                Log    点击吹风模式按钮
                Log    点击此按键，则CDC发送HU_BlowerModeSet 0x2：吹脚，持续10帧
                Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_feetId}
                ${msg}=    Get Filtered Message Datas
                ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    ${HU_Send_value}    10
                Should Be True    ${res}
                Log    周期发送AC_BlowerModeSta为${fb_value}
                ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${fb_value}    AC_ACPowerFb    1
                Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
                Sleep    0.5s
                ${res}    Find Target Image    ${Img_BlowFeetOn}
                ${bkgres1}    Is Element Exist    ${Bkg_BlowFeetLResId}
                ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetRResId}
            ELSE IF    ${fb_value}==3
                Log    点击吹风模式按钮
                Log    点击此按键，则CDC发送HU_BlowerModeSet 0x3：吹脚除霜，持续10帧
                Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_feet_windowId}
                ${msg}=    Get Filtered Message Datas
                ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    ${HU_Send_value}    10
                Should Be True    ${res}
                Log    周期发送AC_BlowerModeSta为${fb_value}
                ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${fb_value}    AC_ACPowerFb    1
                Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
                Sleep    0.5s
                ${res}    Find Target Image    ${Img_BlowFeetWinOn}
                ${bkgres1}    Is Element Exist    ${Bkg_BlowWindLResId}
                ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetRResId}
            ELSE IF    ${fb_value}==4
                Log    点击吹风模式按钮
                Log    点击此按键，则CDC发送HU_BlowerModeSet 0x4：吹面吹脚，持续10帧
                Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_face_feetId}
                ${msg}=    Get Filtered Message Datas
                ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    ${HU_Send_value}    10
                Should Be True    ${res}
                Log    周期发送AC_BlowerModeSta为${fb_value}
                ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${fb_value}    AC_ACPowerFb    1
                Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
                Sleep    0.5s
                ${res}    Find Target Image    ${Img_BlowFaceFeetOn}
                ${bkgres1}    Is Element Exist    ${Bkg_BlowFaceLResId}
                ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetLResId}
            ELSE
                Log    点击吹风模式按钮
                Log    点击此按键，则CDC发送HU_BlowerModeSet 0x5：吹面，持续10帧
                Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_faceId}
                ${msg}=    Get Filtered Message Datas
                ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    ${HU_Send_value}    10
                Should Be True    ${res}
                Log    周期发送AC_BlowerModeSta为${fb_value}
                ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${fb_value}    AC_ACPowerFb    1
                Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
                Sleep    0.5s
                ${res}    Find Target Image    ${Img_BlowFaceOn}
                ${bkgres1}    Is Element Exist    ${Bkg_BlowFaceLResId}
                ${bkgres2}    Is Element Exist    ${Bkg_BlowFaceRResId}
            END
            Should Be True    ${res}
            Should Be True    ${bkgres1}
            Should Be True    ${bkgres2}
            IF    ${fb_value}==4 or ${fb_value}==5
                ${bkgres}    Is Element Exist    ${Bkg_BlowFaceFeetBgResId}
                Should Be True    ${bkgres}
            END
        END
        Log    周期发送AC_BlowerModeSta为0x0
        ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    0    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查吹风模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACBlowModeOff}
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.7 内外循环调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    ${res}    Find Target Image    ${Img_FreshAirModeOff}
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        
        Log    默认状态下，CDC持续发送：HU_AirInletModeSet 0x0：No Command
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_BlowerModeSet    0
        Should Be True    ${res}

        Log    设置为内循环并检查状态
        ${message}=    Generate Can Message By Signal Name    AC_AirInletModeSta    1    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}    Find Target Image    ${Img_RecirculModeOn}
        Should Be True    ${res}

        Log    点击此按键后，CDC发送AC_ACStatuts_BAC 0x2：Fresh Air持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_innerId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_AirInletModeSet    2    10
        Should Be True    ${res}
            
        Log    设置为外循环并检查状态
        ${message}=    Generate Can Message By Signal Name    AC_AirInletModeSta    2    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}    Find Target Image    ${Img_FreshAirModeOn}
        Should Be True    ${res}
        
        Log    点击此按键后，CDC发送AC_ACStatuts_BAC 0x1：Recirculation Air持续10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACrb_innerId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_AirInletModeSet    1    10
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.8 空调工作模式调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}
        Log    默认状态下，CDC持续发送：HU_HybridEcoModeSet0x0：No Command
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_HybridEcoModeSet    0
        Should Be True    ${res}
        
        Log    周期发送AC_HybridEcoModeSta为0x1
        ${message}=    Generate Can Message By Signal Name    AC_HybridEcoModeSta    1    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查空调工作模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACComfortModeOn}
        Should Be True    ${res}
        
        Log    点击此按键后，CDC发送HU_HybridEcoModeSet 0x2 Economy 
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACtv_saveId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_HybridEcoModeSet    2    10
        Should Be True    ${res}

        Log    周期发送AC_HybridEcoModeSta为0x2
        ${message}=    Generate Can Message By Signal Name    AC_HybridEcoModeSta    2    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查空调工作模式状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_ACSaveModeOn}
        Should Be True    ${res}

        Log    点击此按键后，CDC发送HU_HybridEcoModeSet 0x1：舒适模式
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_ACtv_comfortId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_HybridEcoModeSet    1    10
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.5.1 座椅加热_车设车控
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View
    Sleep    1s
    LOG    车机默认发HU_MaiDrvrSeatHeat：0x0：no command。
    ${msg}=    Get Timely Received Message Data    1D0
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_MaiDrvrSeatHeat    0
    Should Be True    ${res}
    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    如果BCM_MaiDrvrSeatSts信号丢失，各个档位置灰不能设置。
        ${message}=    Generate Can Message By Signal Name    BCM_MaiDrvrSeatSts    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    0.5s
        ${res}    Find Target Image    ${Img_SeatHeatLv1}
        Should Be True    ${res}

        FOR    ${val}    IN RANGE   1    5
            ${HU_Send_value}=    Set Variable    ${val} 
            ${fb_value}=    Evaluate    ${val}-1
            ${buttonid}=     Set Variable    ${Btn_ACSeatHeatId_${HU_Send_value}}
            ${target_img}=     Set Variable    ${Img_SeatHeatLv${fb_value}}
            
            Log   尝试设置座椅加热为 ${val} 档
            Capture Can Messages And Click Element Parallel    1D0    ${buttonid}
            ${msg}=    Get Filtered Message Datas
            ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_MaiDrvrSeatHeat    ${HU_Send_value}    10
            Should Be True    ${res}
            Log    对手件返回对应值${val}
            ${message}=    Generate Can Message By Signal Name    BCM_MaiDrvrSeatSts    ${fb_value}
            Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Log    检查雨刮间歇时间设置状态
            Sleep    1s
            ${res}    Find Target Image    ${target_img}    
            Should Be True    ${res}
        END
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.6.1 方向盘加热_车设车控
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Open AC Main View

    LOG    车机默认发HU_SteerWhlHeat：0x0：no command。
    ${msg}=    Get Timely Received Message Data    1D0
    ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_SteerWhlHeat    0
    Should Be True    ${res}

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        Log    对手件返回对应值0
        ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    0
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查雨刮间歇时间设置状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_SteerWhlHeatStsOff}    
        Should Be True    ${res}
            
        Log   尝试打开方向盘加热
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_warm_wheelId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_SteerWhlHeat    2    10
        Should Be True    ${res}
        Log    对手件返回对应值1
        ${message}=    Generate Can Message By Signal Name    BCM_SteerWhlHeatSts    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查雨刮间歇时间设置状态
        Sleep    1s
        ${res}    Find Target Image    ${Img_SteerWhlHeatStsOn}    
        Should Be True    ${res}
        
        Log   尝试关闭方向盘加热
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_warm_wheelId}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_SteerWhlHeat    1    10
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.9 AC开关
    [Setup]    Start Capture Logs
    Open AC Main View
    Sleep    1s

    FOR    ${i}    IN RANGE   ${REPEAT_COUNT}

        LOG    空调系统未开启时，此按键置灰，点击此按键。
        ${res}=    Get Target Image And Compare    ${Btn_AC_AC_Id}    ${Img_Btn_AC_AC_Gray}
        Should Be True    ${res}
        
        Log    2默认状态下，CDC持续发送：HU_ACState0x0：No Command 
        ${msg}=    Get Timely Received Message Data    1D0
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACState    0    
        Should Be True    ${res}
        Sleep    1s
        
        Log   点击按键，若AC系统为关闭状态，则CDC发送HU_ACState 0x2：ON持续发送10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_AC_AC_Id}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACState    2    10
        Should Be True    ${res}
        Sleep    1s

        Log    开启空调，AC开启后，按键填充为蓝色
        ${message}=    Generate Can Message By Signal Name    AC_ACStaFb    1    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}=    Get Target Image And Compare    ${Btn_AC_AC_Id}    ${Img_Btn_AC_AC_ON}
        Should Be True    ${res}
            
        Log   若AC系统为开启状态，则CDC发送HU_ACState 0x1: OFF，持续发送10帧
        Capture Can Messages And Click Element Parallel    1D0    ${Btn_AC_AC_Id}
        ${msg}=    Get Filtered Message Datas
        ${res}=    Verify Signal Value From Received Message    1D0    ${msg}    HU_ACState    1    10
        Should Be True    ${res}

        Log    对手件返回对应值0
        ${message}=    Generate Can Message By Signal Name    AC_ACStaFb    0    AC_ACPowerFb    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        ${res}=    Get Target Image And Compare    ${Btn_AC_AC_Id}    ${Img_Btn_AC_AC_Gray}
        Should Be True    ${res}
    END
    [Teardown]    Exit AC Screen and Stop Capture Logs
