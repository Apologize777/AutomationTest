*** Keywords ***
Stop Capture Logs and Back To Home
    Log    停止记录日志并返回桌面
    Stop Logcat
    Back To Home

*** Settings ***
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      SystemSettings
Resource          ../../resources/CanCommunication.robot
Resource          ../../resources/CommonUsed.robot

*** Test Cases ***
1.1.1 显示设置_自动亮度开关调节
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    # Click Element    ${Txt_SysSettings}
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击显示设置
    Click Element    ${Txt_DispSettings}
    Sleep    0.5s
    Log    点击自动亮度调节开关
    FOR    ${i}    IN RANGE    3
        ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
        IF    ${res}==${True}
            Click Element    ${Swt_AutoBrightnessResId}
            ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
            Should Not Be True    ${res}
        ELSE
            Click Element    ${Swt_AutoBrightnessResId}
            ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
            Should Be True    ${res}
        END
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
    END
    [Teardown]    Stop Capture Logs and Back To Home

1.1.2 显示设置_自动亮度开关开时手动调节亮度
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击显示设置
    Click Element    ${Txt_DispSettings}
    Sleep    0.5s
    Log    打开自动亮度调节开关
    ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
    IF    ${res}==${False}
        Click Element    ${Swt_AutoBrightnessResId}
        ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
        Should Be True    ${res}
    END
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Log    在0~4之间随机产生一个数然后滑动滑动条到该数值位置并检查自动亮度调节开关状态
    ${val}=    Evaluate    random.randint(0,4)    random
    Slide Seekbar To Position    ${Slide_AutoBrightnessResId}    0    10    ${val}
    ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
    Should Not Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    Sleep    1s
    Log    再次打开自动亮度调节开关
    Click Element    ${Swt_AutoBrightnessResId}
    ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
    Should Be True    ${res}
    Log    在6~10之间随机产生一个数然后滑动滑动条到该数值位置并检查自动亮度调节开关状态
    ${val}=    Evaluate    random.randint(6,10)    random
    Slide Seekbar To Position    ${Slide_AutoBrightnessResId}    0    10    ${val}
    ${res}=    Is Element Checked    ${Swt_AutoBrightnessResId}
    Should Not Be True    ${res}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    [Teardown]    Stop Capture Logs and Back To Home

1.2.1 显示设置-主题-切换
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击显示设置
    Click Element    ${Txt_DispSettings}
    Sleep    0.5s
    Log    检查主题切换菜单
    ${res1}=    Is Element Exist    ${Btn_Them_Day_Id}
    ${res2}=    Is Element Exist    ${Btn_Them_Night_Id}
    ${res3}=    Is Element Exist    ${Btn_Them_Auto_Id}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}

    Log    检查白天模式
    Click Element    ${Btn_Them_Day_Id}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Day}
    Should Be True    ${res}

    Log    检查黑夜模式
    Click Element    ${Btn_Them_Night_Id}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Night}
    Should Be True    ${res}

    Log    检查自动模式
    Click Element    ${Btn_Them_Auto_Id}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Auto}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

1.2.1 显示设置-主题-自动

    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击显示设置
    Click Element    ${Txt_DispSettings}
    Sleep    0.5s
    Log    检查主题切换菜单
    ${res1}=    Is Element Exist    ${Btn_Them_Day_Id}
    ${res2}=    Is Element Exist    ${Btn_Them_Night_Id}
    ${res3}=    Is Element Exist    ${Btn_Them_Auto_Id}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}

    Log    切换为自动模式
    Click Element    ${Btn_Them_Auto_Id}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Auto}
    Should Be True    ${res}

    Log    BCM_LightIntensity0x0：Default时，保持当前主题模式；
    ${message}=    Generate Can Message By Signal Name    BCM_LightIntensity    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Auto}
    Should Be True    ${res}

    Log    BCM_LightIntensity0x1：Daytime 时，主题为白天模式；
    ${message}=    Generate Can Message By Signal Name    BCM_LightIntensity    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Day}
    Should Be True    ${res}

    Log    BCM_LightIntensity0x2：Night 时，主题为黑夜模式；
    ${message}=    Generate Can Message By Signal Name    BCM_LightIntensity    2    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Night}
    Should Be True    ${res}

    Log    BCM_LightIntensity信号丢失时，保持当前主题模式。
    Stop Tsmaster Cyclic Can Message
    Sleep    0.5s
    Set System PowerMode On
    ${res}=    Find Target Image    ${Img_Sys_Setting_Them_Night}
    Should Be True    ${res}
    
    Log    切换为白天模式
    Click Element    ${Btn_Them_Day_Id}
    [Teardown]    Stop Capture Logs and Back To Home

2.1音量调节_调节范围
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击显示设置
    Click Element    ${Txt_VolumeSettings}
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${SeekBar_Horizontal_multimedia}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${SeekBar_Horizontal_phone}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${SeekBar_Horizontal_alarm}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${SeekBar_Horizontal_nav}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${SeekBar_Horizontal_key}
    Should Be True    ${res}

    Log    Adjust volume to each maxium then check
    SWIPE SEEK BAR    ${SeekBar_Horizontal_multimedia}    ${seek_right}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_phone}    ${seek_right}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_alarm}    ${seek_right}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_nav}    ${seek_right}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_key}    ${seek_right}    ${10}
    ${media_volume_max}=    GET ELEMENT TEXT    ${Txt_media_volumeId}
    ${phone_volume_max}=    GET ELEMENT TEXT    ${Txt_call_volumeId}
    ${alarm_volume_max}=    GET ELEMENT TEXT    ${Txt_alarm_volumeId}
    ${nav_volume_max}=    GET ELEMENT TEXT    ${Txt_navigation_volumeId}
    ${key_volume_max}=    GET ELEMENT TEXT    ${Txt_key_volumeId}
    Should Be Equal   ${media_volume_max}    15
    Should Be Equal   ${phone_volume_max}    15
    Should Be Equal   ${alarm_volume_max}    15
    Should Be Equal   ${nav_volume_max}    15
    Should Be Equal   ${key_volume_max}    5

    Log    Adjust volume to each minium then check
    SWIPE SEEK BAR    ${SeekBar_Horizontal_multimedia}    ${seek_left}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_phone}    ${seek_left}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_alarm}    ${seek_left}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_nav}    ${seek_left}    ${10}
    SWIPE SEEK BAR    ${SeekBar_Horizontal_key}    ${seek_left}    ${10}
    ${media_volume_min}=    GET ELEMENT TEXT    ${Txt_media_volumeId}
    ${phone_volume_min}=    GET ELEMENT TEXT    ${Txt_call_volumeId}
    ${alarm_volume_min}=    GET ELEMENT TEXT    ${Txt_alarm_volumeId}
    ${nav_volume_min}=    GET ELEMENT TEXT    ${Txt_navigation_volumeId}
    ${key_volume_min}=    GET ELEMENT TEXT    ${Txt_key_volumeId}
    Should Be Equal   ${media_volume_min}    0
    Should Be Equal   ${phone_volume_min}    0
    Should Be Equal   ${alarm_volume_min}    5
    Should Be Equal   ${nav_volume_min}    2
    Should Be Equal   ${key_volume_min}    0

    Log    set volume as each default value
    Slide Seekbar To Position    ${SeekBar_Horizontal_multimedia}    0    15    7
    Slide Seekbar To Position    ${SeekBar_Horizontal_phone}    0    15    7
    Slide Seekbar To Position    ${SeekBar_Horizontal_alarm}    0    15    7
    Slide Seekbar To Position    ${SeekBar_Horizontal_nav}    0    15    7
    Slide Seekbar To Position    ${SeekBar_Horizontal_key}    0    5    3
    [Teardown]    Stop Capture Logs and Back To Home
3.1 网络连接_重启车机检查运营商
    [Setup]    Start Capture Logs
    Log    重启车机后等待60s
    # Reboot Device
    Sleep    60s
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击网络连接
    Click Element    ${Txt_NetConnection}
    Sleep    0.5s
    ${res}=    Get Element Text    ${Txt_OperatorResId}
    Should Be Equal    ${res}    ${Txt_ChinaUnicom}
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    [Teardown]    Stop Capture Logs and Back To Home

4.1 网络连接_WIFI开关调节
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击网络连接
    Click Element    ${Txt_NetConnection}
    Sleep    0.5s
    Log    点击WiFi开关
    FOR    ${i}    IN RANGE    3
        ${res}=    Is Element Checked    ${Swt_WiFiResId}
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        IF    ${res}==${True}
            Click Element    ${Swt_WiFiResId}
            ${res}=    Is Element Checked    ${Swt_WiFiResId}
            Should Not Be True    ${res}
        ELSE
            Click Element    ${Swt_WiFiResId}
            ${res}=    Is Element Checked    ${Swt_WiFiResId}
            Should Be True    ${res}
        END
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
    END
    [Teardown]    Stop Capture Logs and Back To Home

4.2 网络连接_WIFI列表检查
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击网络连接
    Click Element    ${Txt_NetConnection}
    Sleep    0.5s
    Log    根据WiFi开关状态检查全部网络列表
    ${res}=    Is Element Checked    ${Swt_WiFiResId}
    ${res1}=    Is Element Exist    ${List_VisibleWiFiResId}
    ${res2}=    Is Element Exist    ${Txt_JH24G}
    IF    ${res}==${True}
        Log    WiFi开关打开，全部网络中WiFi名称可见
        Should Be True    ${res1}
        Should Be True    ${res2}
    ELSE
        Log    WiFi开关关闭，全部网络中WiFi名称不可见
        Should Not Be True    ${res1}
        Should Not Be True    ${res2}
    END
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    FOR    ${i}    IN RANGE    2
        Log    点击WiFi开关，并根据WiFi开关状态检查全部网络列表
        Click Element    ${Swt_WiFiResId}
        Sleep    2s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        ${res}=    Is Element Checked    ${Swt_WiFiResId}
        ${res1}=    Is Element Exist    ${List_VisibleWiFiResId}
        ${res2}=    Is Element Exist    ${Txt_JH24G}
        IF    ${res}==${True}
            Log    WiFi开关打开，全部网络中WiFi名称可见
            Should Be True    ${res1}
            Should Be True    ${res2}
        ELSE
            Log    WiFi开关关闭，全部网络中WiFi名称不可见
            Should Not Be True    ${res1}
            Should Not Be True    ${res2}
        END
        Sleep    1s
    END
    [Teardown]    Stop Capture Logs and Back To Home

4.3 网络连接_WIFI连接断开和忽略
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击网络连接
    Click Element    ${Txt_NetConnection}
    Sleep    0.5s
    Log    打开WiFi开关
    ${res}=    Is Element Checked    ${Swt_WiFiResId}
    IF    ${res}==${False}
        Click Element    ${Swt_WiFiResId}
        Sleep    2s
    END
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res1}=    Is Element Exist    ${List_VisibleWiFiResId}
    ${res2}=    Is Element Exist    ${Txt_JH24G}
    Should Be True    ${res1}
    Should Be True    ${res2}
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

6.1 蓝牙_蓝牙开关调节
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击蓝牙
    Click Element    ${Txt_Bluetooth}
    Sleep    0.5s
    Log    通过蓝牙开关状态判断图标
    FOR    ${i}    IN RANGE    3
        ${res}    Find Target Image    ${Img_BTOn}
        IF    ${res}==${True}
            ${res1}=    Is Element Exist    ${Img_BTCloseResId}
            ${res2}=    Is Element Exist    ${Img_BTOnResId}
            Should Not Be True    ${res1}
            Should Be True    ${res2}
            Log    点击蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    2s
        ELSE
            ${res1}=    Is Element Exist    ${Img_BTCloseResId}
            ${res2}=    Is Element Exist    ${Img_BTOnResId}
            Should Be True    ${res1}
            Should Not Be True    ${res2}
            Click Element    ${Swt_BtResId}
            Sleep    5s
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home

6.2 蓝牙_蓝牙自动连接和断开
    [Setup]    Start Capture Logs
    Log    需要提前连接过一个蓝牙设备
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击蓝牙
    Click Element    ${Txt_Bluetooth}
    Sleep    0.5s
    Log     swipe down to ensure BT switch button appear
    Swipe Coordinates    1251    199    1251    500
    Log    reopen BT switch
    ${res}=    Find Target Image    ${Img_BTOn}
    IF    ${res}==${False}
        Click Element    ${Swt_BtResId}
        Sleep    4s
        ${res}=    Find Target Image    ${Img_BTOn}
        Should Be True    ${res}
    ELSE
        Log    reopen BT switch to ensure autoconnected
        Click Element    ${Swt_BtResId}
        Sleep    3s
        Click Element    ${Swt_BtResId}
        Sleep    5s
        ${res}=    Find Target Image    ${Img_BTOn}
        Should Be True    ${res}
    END
    Sleep    3s
    Log    蓝牙开机3秒内需要100%重连成功
    ${res}=    Is Element Exist    ${Txt_DevcieMgmt}
    IF    ${res}==${False}
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        Log    关闭蓝牙
        Click Element    ${Swt_BtResId}
        Fail    没有连接过的蓝牙设备
    END
    ${res}    Find Target Image    ${Img_StatusBarBTConnected}
    Should Be True    ${res}
    ${res1}=    Is Element Exist    ${Img_BTConnectedResId}
    ${res2}=    Is Element Exist    ${Txt_BTConnectStsResId}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Log    断开已连接开BT设备
    Click Element    ${Img_BTMenuResId}
    Sleep    0.5s
    Click Element    ${Btn_DisconnectBTResId}
    Sleep    1s
    ${res}    Find Target Image    ${Img_StatusBarBTOn}
    Should Be True    ${res}
    ${res1}=    Is Element Exist    ${Img_BTConnectedResId}
    ${res2}=    Get Element Text    ${Txt_BTConnectStsResId}
    Should Not Be True    ${res1}
    Should Not Be True    ${res2}
    Log    关闭蓝牙
    Click Element    ${Swt_BtResId}
    Sleep    0.5s
    [Teardown]    Stop Capture Logs and Back To Home

7 互联设备_设备名称
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击互联设备
    Click Element    ${Txt_SystemSettingsHiCar}
    Sleep    0.5s
    ${res}=    Get Element Text    ${Txt_SystemSettingsHiCarLable}
    Should Be Equal    ${res}    GECKO-AUTO
    [Teardown]    Stop Capture Logs and Back To Home
   
8.1 系统_版本号
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    0.5s
    ${res1}=    Get Element Text    ${Txt_SystemSettingsMCUVersion}
    ${res2}=    Get Element Text    ${Txt_SystemSettingsMCUVersion}
    Should Contain    ${res1}    SW
    Should Contain    ${res2}    SW
    [Teardown]    Stop Capture Logs and Back To Home

8.2 系统_车架编号
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    0.5s
    ${res}=    Get Element Text    ${Txt_SystemSettingsVIN}
    Should Match Regexp    ${res}    ^[A-Z]|[0-9]
    [Teardown]    Stop Capture Logs and Back To Home

8.3 系统_SIM卡ICCID号
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    0.5s
    ${res}=    Get Element Text    ${Txt_SystemSettingsICCID}
    Should Match Regexp    ${res}    ^[0-9]+
    [Teardown]    Stop Capture Logs and Back To Home

8.4 系统_系统重启
    [Setup]    Start Capture Logs
    Connect TSMaster Load DBC And Set PowerMode On
    Log    周期发送VCU_VhclActlGearPos为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    0.5s
    Log     swipe up to ensure reboot button appear
    Swipe Coordinates    1251    500    1251    199
    Click Element    ${Img_btn_reboot}
    Sleep    0.5s
    ${res}=    Is Element Exist   ${Txt_SystemSettingsSysReboot}
    Should Not Be True    ${res}
    Log    周期发送VCU_VhclActlGearPos为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    P
    Click Element    ${Img_btn_reboot}
    Sleep    0.5s
    ${res}=    Is Element Exist   ${Txt_SystemSettingsSysReboot}
    Should Be True    ${res}
    Click Element    ${Txt_SystemSettingsCancel}
    Stop All Signals And Disconnect TSMaster
    [Teardown]    Stop Capture Logs and Back To Home

8.5 系统_时间
    [Setup]    Start Capture Logs
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    0.5s
    Log    点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    0.5s
    Log     swipe up to ensure Time format switcher appear
    Swipe Coordinates    1251    500    1251    199
    Click Element    ${Txt_SystemSettingsTimeFormat12}
    Sleep    1s
    ${res}=    Get Element Text   ${Txt_ClockId}
    Should Match Regexp    ${res}    ^.*(AM|PM)$
    Click Element    ${Txt_SystemSettingsTimeFormat24}
    Sleep    0.5s
    ${res}=    Get Element Text   ${Txt_ClockId}
    Should Not Match Regexp    ${res}    ^.*(AM|PM)$
    [Teardown]    Stop Capture Logs and Back To Home