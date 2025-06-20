*** Keywords ***
Stop Capture Logs and Back To Home
    Log    退出车辆控制页面
    Stop Logcat
    Back To Home
*** Settings ***
Documentation     Launcher & SystemUI
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Launcher & SystemUI
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

1.1车辆模型
    [Setup]    Start Capture Logs
    Back To Home
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Img_CarIconId}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

1.2桌面组件
    [Setup]    Start Capture Logs
    Back To Home
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    FOR    ${element}    IN    @{LauncherIconList}
        ${res}=    Is Element Exist    ${element}
        Should Be True    ${res}
    END
    [Teardown]    Stop Logcat

2.1.1 状态栏_剩余电量
    [Setup]    Start Capture Logs

    Log    周期发送BMS_BatSOC_Rpt大于50
    ${value}=    Evaluate    random.randint(51,100)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    2s
    ${res}    Find Target Image    ${Img_BatteryLevGreen}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt大于20小于等于50
    ${value}=    Evaluate    random.randint(21,50)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    2s
    ${res}    Find Target Image    ${Img_BatteryLevYellow}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt小于等于20
    ${value}=    Evaluate    random.randint(0,20)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    2s
    ${res}    Find Target Image    ${Img_BatteryLevRed}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}

    Log    BMS_BatSOC_Rpt信号丢失
    Delete Last Cyclic Can Message
    Sleep    3s
    ${res}    Find Target Image    ${Img_BatteryLevRed}
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    [Teardown]    Stop Logcat

2.1.2 状态栏_充电中
    [Setup]    Start Capture Logs
    Log    周期发送BMS_RunState><0x5
    ${message}=    Generate Can Message By Signal Name    BMS_RunState    1 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送BMS_BatSOC_Rpt等于51
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    51
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送IPU_OBC_ActlOprtMode为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2    IPU_OBC_InletConnctSta    2 
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryCharging51}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2s
    ${res}    Find Target Image    ${Img_BatteryCharging51}
    Should Not Be True    ${res}    信号消失不显示充电图标
    [Teardown]    Stop Logcat

2.1.3 状态栏_续航里程
    [Setup]    Start Capture Logs

    Log    周期发送VCU_DrvRangeDistEst在1~1023之间
    ${value}=    Evaluate    random.randint(1,1023)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    ${value}    VCU_DrvRangeDistEstV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    ${disval}

    Log    周期发送VCU_DrvRangeDistEstVw为0
    ${value}=    Evaluate    random.randint(1,1023)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    500    VCU_DrvRangeDistEstV    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_RemainingMileageId}
    Should Be Equal    ${res}    --

    Log    周期发送VCU_DrvRangeDistEst为0
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    0    VCU_DrvRangeDistEstV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    0
    [Teardown]    Stop Logcat
    
2.1.4 车外温度
    [Setup]    Start Capture Logs
    Log    不发送AC_EnvirTemp信号
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_OutDoorTempId}
    Should Be Equal    ${res}    --℃
    Log    发送AC_EnvirTemp信号值在-40~87.5
    ${value}=    Evaluate    random.uniform(-40,87.5)    random
    ${dispval}=    evaluate temperature    ${value}
    ${message}=    Generate Can Message By Signal Name    AC_EnvirTemp    ${value}    AC_EnvirTempV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Get Element Text    ${Txt_OutDoorTempId}
    Should Be Equal    ${res}    ${dispval}
    [Teardown]    Stop Logcat

2.1.5 OTA更新提示
    Pass Execution    message

2.1.6 蓝牙图标
    [Setup]    Start Capture Logs
    Open BT Settings
    Log    通过蓝牙开关状态判断图标
    ${res}    Find Target Image    ${Img_BTOn}
    IF    ${res}==${True}
        ${res}=    Is Element Exist    ${Img_BTTopBarId}
        Should Be True    ${res}
        Click Element    ${Swt_BtResId}
        Sleep    2s
        ${res}=    Is Element Exist    ${Img_BTTopBarId}
        Should Not Be True    ${res}
    ELSE
        ${res}=    Is Element Exist    ${Img_BTTopBarId}
        Should Not Be True    ${res}
        Click Element    ${Swt_BtResId}
        Sleep    5s
        ${res}=    Is Element Exist    ${Img_BTTopBarId}
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Capture Logs and Back To Home
2.1.7 WIFI图标
    [Setup]    Start Capture Logs
    Log    该case需要首先链接
    Open WIFI Settings
    Log    打开WiFi开关
    ${res}=    Is Element Checked    ${Swt_WiFiResId}
    IF    ${res}==${False}
        ${res}=    Is Element Exist    ${Img_WiFiConnectedResId}
        Should Not Be True    ${res}
        Click Element    ${Swt_WiFiResId}
        Sleep    2s
    END
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res1}=    Is Element Exist    ${List_VisibleWiFiResId}
    Should Be True    ${res1}
    ${res}=    Wait For Element    ${Txt_JH24G}
    IF    not $res
        Swipe Cluster From BottemRight To TopRight
    END
    ${res2}=    Is Element Exist    ${Txt_JH24G}
    IF    not ${res2}
        FAIL    JH24G WiFi名称不存在
    END
    Log    点击WiFi名称JH2.4，输入密码后连接
    Click Element    ${Txt_JH24G}
    Sleep    0.5s
    Input Text    ${Edt_WiFiPwdResId}    ${Txt_WiFiPwd}
    Sleep    0.5s
    Click Element    ${Btn_WiFiAddResId}
    Sleep    2s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Img_ConnectedResId}
    ${res1}=    Get Element Text    ${Txt_WiFiConnectStsResId}
    ${res2}=    Is Element Exist    ${Img_WiFiConnectedResId}
    Should Be True    ${res}
    Should Be Equal    ${res1}    ${Txt_AlreadyConnected}
    Should Be True    ${res2}
    Log    断开已连接开WiFi
    Click Element    ${Txt_JH24G}
    Sleep    0.5s
    Click Element    ${Btn_ForgetWiFiResId}
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Img_ConnectedResId}
    ${res1}=    Get Element Text    ${Txt_WiFiConnectStsResId}
    ${res2}=    Is Element Exist    ${Img_WiFiConnectedResId}
    Should Not Be True    ${res}
    Should Be Equal    ${res1}    ${Txt_AlreadySaved}
    Should Not Be True    ${res2}
    Log    清除已连接WiFi
    Click Element    ${Txt_JH24G}
    Sleep    1s
    ${res}=    Is Element Exist    ${Btn_ForgetWiFiResId}
    IF    ${res}==${False}
        Click Element    ${Txt_JH24G}
        Sleep    1s
    END
    Click Element    ${Btn_ForgetWiFiResId}
    Sleep    1s
    Click Element    ${Btn_ForgetWiFiConfirmResId}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res1}=    Is Element Exist    ${Txt_WiFiConnectStsResId}
    ${res2}=    Is Element Exist    ${Img_WiFiConnectedResId}
    Should Not Be True    ${res1}
    Should Not Be True    ${res2}
    Log    关闭WiFi
    Click Element    ${Swt_WiFiResId}
    Sleep    0.5s
    [Teardown]    Stop Capture Logs and Back To Home

2.1.8 4g网络信号图标
    [Setup]    Start Capture Logs
    Log    检查4G网络信号图标
    ${res}    Is Element Exist    ${Img_CellularSignalId}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home
    
2.1.9 时间图标
    [Setup]    Start Capture Logs
    Log    检查时间图标
    ${res}    Is Element Exist    ${Txt_ClockId}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

2.2.1桌面组件
    [Setup]    Start Capture Logs
    Back To Home
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    FOR    ${element}    IN    @{LauncherIconList}
        ${res}=    Is Element Exist    ${element}
        Should Be True    ${res}
    END
    [Teardown]    Stop Logcat

2.2.2桌面组件_HOME
    [Setup]    Start Capture Logs
    Log    在任意界面点击此按键，界面回到Home页
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Open BT Settings
    Click Element    ${Btn_HomeResId}
    ${res}=    Is Element Exist    ${Img_CarIconId}
    Should Be True    ${res}
    Log    主界面时，点击Home不响应
    Click Element    ${Btn_HomeResId}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Img_CarIconId}
    Should Be True    ${res}
    [Teardown]    Stop Logcat    
    
2.2.3桌面组件_AppList
    [Setup]    Start Capture Logs
    Log    在任意界面点击此按键，界面跳转到应用页，点击左上角 ，关闭此页面
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Open BT Settings
    Click Element    ${Btn_AppResId}
    ${res}=    Is Element Exist    ${Txt_SysSettings}
    Should Be True    ${res}
    Log    若已在应用列表界面，点击此按键无响应
    Click Element    ${Btn_AppResId}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    FOR    ${element}    IN    @{Txt_AppList}
        ${res}=    Is Element Exist    ${element}
        Should Be True    ${res}
    END
    ${res}=    Is Element Exist    ${Btn_CloseResId}
    Should Be True    ${res}
    Click Element    ${Btn_CloseResId}
    ${res}=    Is Element Exist    ${Img_CarIconId}
    Should Be True    ${res}
    [Teardown]    Stop Logcat    
       
# 2.2.4桌面组件_Volume
#     [Setup]    Start Capture Logs
#     Log    在任意界面（出视频播放界面）点击此按键，弹出音量调节悬浮小窗
#     ${srcimage}    Take Screenshot    ${ScreenshotPath}
#     Log Image As Base64 With Style    ${srcimage}
#     # Open Music
#     Click Element    ${Btn_VolumeId}
#     ${res1}=    Is Element Exist    ${SeekBar_Horizontal_multimedia}
#     ${res2}=    Is Element Exist    ${SeekBar_Horizontal_phone}
#     Should Be True    ${res1}
#     Should Be True    ${res2}
#     # Mute Music
#     # Mute Phone
#     # ${res1}=    Find Target Image    ${Img_MediaMuted}
#     # Should Be True    ${res1}
#     # ${res1}=    Find Target Image    ${Img_PhoneMuted}
#     # Should Be True    ${res1}
#     Sleep    3s
#     ${res1}=    Is Element Exist    ${SeekBar_Vertical_Media}
#     ${res2}=    Is Element Exist    ${SeekBar_Vertical_Phone}
#     Should Not Be True    ${res1}
#     Should Not Be True    ${res2}

#     [Teardown]    Stop Capture Logs and Back To Home
           
2.2.5桌面组件_车辆设置
    [Setup]    Start Capture Logs
    Log    在任意界面点击此按键，跳转到车辆设置界面，点击左上角 ，关闭此界面
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Open Music
    Click Element    ${Btn_CarCtrlResId}
    ${res1}=    Is Element Exist    车辆设置
    ${res2}=    Is Element Exist    驾驶设置
    ${res3}=    Is Element Exist    ${Btn_CarCtrlCloseResId}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    Click Element    ${Btn_CarCtrlCloseResId}
    ${res1}=    Is Element Exist    USB音乐
    Should Be True    ${res1}
    [Teardown]    Stop Capture Logs and Back To Home