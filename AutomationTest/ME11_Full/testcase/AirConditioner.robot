*** Keywords ***
Exit AC Screen and Stop Capture Logs
    Log    关闭空调
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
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
Default Tags      AirConditioner
Resource          ../resources/robot_src/CommonUsed.robot
Resource          ../resources/robot_src/CanCommunication.robot

*** Test Cases ***
2.1 空调行为-电源状态
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s    
    Log    若空调开启状态车辆电源电源模式OFF时，空调自动关闭，界面置灰显示，此时点击空调界面各个按键后提示“请启动车辆后，再操作空调”
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s    
    
    Log    检查空调开关状态
    ${res}    Find Target Image    ${Img_ACSwitchOff}    0.92
    Run Keyword And Continue On Failure   Should Be True    ${res}

    Log    systempower ON
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s    
    
    Log    检查空调开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACSwitchOn}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.1 打开关闭空调
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    检查空调开关状态
    ${res}    Find Target Image    ${Img_ACSwitchOff}
    Should Be True    ${res}
    Log    周期发送AC_ACPowerFb为0x1打开空调
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查空调开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACSwitchOn}
    Should Be True    ${res}
    Log    周期发送BCM_PosLampSta为0x0关闭空调
    ${message}=    Generate Can Message By Signal Name    AC_ACPowerFb    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查空调开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACSwitchOff}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.2 温度调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送AC_leftTempValue为0x0
    ${message}=    Generate Can Message By Signal Name    AC_leftTempValue    0    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查温度显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    Low
    Should Be True    ${res}
    Log    周期发送AC_leftTempValue为0x20(32度)
    ${message}=    Generate Can Message By Signal Name    AC_leftTempValue    32    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查温度显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    High
    Should Be True    ${res}
    Log    周期发送AC_leftTempValue在1~31之间
    ${value}=    Evaluate    random.randint(1,31)    random
    ${dispval}=    Evaluate    str(16.5 + 0.5 * (${value} - 1))
    ${message}=    Generate Can Message By Signal Name    AC_leftTempValue    ${value}    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查温度显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    ${dispval}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.3 风量调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送AC_FrontFanSpdValue在1~8之间
    ${value}=    Evaluate    random.randint(1,8)    random
    ${dispval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    AC_FrontFanSpdValue    ${value}    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查风量显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    ${dispval}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs


3.4 自动空调
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送AC_ACAutoFb 0x0 off
    ${message}=    Generate Can Message By Signal Name    AC_ACAutoFb    0    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查Auto模式
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACAutoOff}
    Should Be True    ${res}
    Log    周期发送AC_ACAutoFb 0x1 on
    ${message}=    Generate Can Message By Signal Name    AC_ACAutoFb    1    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查Auto模式
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACAutoOn}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.5 前除霜开关
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送AC_ManualDefrostFb为0x1
    ${message}=    Generate Can Message By Signal Name    AC_ManualDefrostFb    1    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查前除霜开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_DefrostOn}
    Should Be True    ${res}
    Log    周期发送AC_ManualDefrostFb为0x0
    ${message}=    Generate Can Message By Signal Name    AC_ManualDefrostFb    0    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查前除霜开关状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_DefrostOff}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.6 吹风模式调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    FOR    ${val}    IN    1    2    3    4    5
        Log    周期发送AC_BlowerModeSta为${val}
        ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    ${val}    AC_ACPowerFb    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查吹风模式状态
        Sleep    1s
        IF    ${val}==1
            ${res}    Find Target Image    ${Img_BlowWindOn}
            ${bkgres1}    Is Element Exist    ${Bkg_BlowWindLResId}
            ${bkgres2}    Is Element Exist    ${Bkg_BlowWindRResId}
        ELSE IF    ${val}==2
            ${res}    Find Target Image    ${Img_BlowFeetOn}
            ${bkgres1}    Is Element Exist    ${Bkg_BlowFeetLResId}
            ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetRResId}
        ELSE IF    ${val}==3
            ${res}    Find Target Image    ${Img_BlowFeetWinOn}
            ${bkgres1}    Is Element Exist    ${Bkg_BlowWindLResId}
            ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetRResId}
        ELSE IF    ${val}==4
            ${res}    Find Target Image    ${Img_BlowFaceFeetOn}
            ${bkgres1}    Is Element Exist    ${Bkg_BlowFaceLResId}
            ${bkgres2}    Is Element Exist    ${Bkg_BlowFeetLResId}
        ELSE
            ${res}    Find Target Image    ${Img_BlowFaceOn}
            ${bkgres1}    Is Element Exist    ${Bkg_BlowFaceLResId}
            ${bkgres2}    Is Element Exist    ${Bkg_BlowFaceRResId}
        END
        Should Be True    ${res}
        Should Be True    ${bkgres1}
        Should Be True    ${bkgres2}
        IF    ${val}==4 or ${val}==5
            ${bkgres}    Is Element Exist    ${Bkg_BlowFaceFeetBgResId}
            Should Be True    ${bkgres}
        END
    END
    Log    周期发送AC_BlowerModeSta为0x0
    ${message}=    Generate Can Message By Signal Name    AC_BlowerModeSta    0    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查吹风模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACBlowModeOff}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.7 内外循环调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_FreshAirModeOff}
    Should Be True    ${res}
    Log    周期发送AC_AirInletModeSta为0x1
    ${message}=    Generate Can Message By Signal Name    AC_AirInletModeSta    1    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查内外循环状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_RecirculModeOn}
    Should Be True    ${res}
    Log    周期发送AC_AirInletModeSta为0x2
    ${message}=    Generate Can Message By Signal Name    AC_AirInletModeSta    2    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查内外循环状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_FreshAirModeOn}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs

3.8 空调工作模式调节
    [Setup]    Start Capture Logs
    Log    从主页面打开空调页面
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
    Log    周期发送AC_HybridEcoModeSta为0x1
    ${message}=    Generate Can Message By Signal Name    AC_HybridEcoModeSta    1    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查空调工作模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACComfortModeOn}
    Should Be True    ${res}
    Log    周期发送AC_HybridEcoModeSta为0x2
    ${message}=    Generate Can Message By Signal Name    AC_HybridEcoModeSta    2    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查空调工作模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACSaveModeOn}
    Should Be True    ${res}
    Log    周期发送AC_HybridEcoModeSta为0x3
    ${message}=    Generate Can Message By Signal Name    AC_HybridEcoModeSta    3    AC_ACPowerFb    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查空调工作模式状态
    Sleep    1s
    ${res}    Find Target Image    ${Img_ACVentModeOn}
    Should Be True    ${res}
    [Teardown]    Exit AC Screen and Stop Capture Logs
