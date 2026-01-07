
*** Keywords ***
Back To Home
    Log    检查系统是否回到主界面
    Click Element    ${Btn_HomeResId}

Open BT Settings
    Wait For Element    ${Btn_AppResId}    timeout=3
    Log    打开应用列表并进入蓝牙设置
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    755    357
    Sleep    1s
    Wait For Element    ${Txt_Bluetooth}    timeout=3
    Click Element    ${Txt_Bluetooth}
    Sleep    0.5s
    Log     swipe down to ensure BT switch button appear
    #Swipe Coordinates    1251    199    1251    500
Stop Capture Logs and Back To Home
    Log    停止记录日志并返回桌面
    Stop Logcat
    Back To Home
Open Music
    Wait For Element    ${Btn_AppResId}    timeout=10
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Wait For Element    ${Txt_AppListMusic}    timeout=3
    Click Coordinate    509    198
    Sleep    0.5s
 
Mute Music
    SWIPE SEEK BAR    ${SeekBar_Vertical_Media}    ${seek_down}    ${5}
     
Mute Phone
    SWIPE SEEK BAR   ${SeekBar_Vertical_Phone}    ${seek_down}    ${5}    

Open WIFI Settings
    Wait For Element    ${Btn_AppResId}    timeout=10
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    Click Coordinate    950    357
    Sleep    1s
    Wait For Element    ${Txt_NetConnection}    timeout=3
    Click Element    ${Txt_NetConnection}
    Sleep    0.5s
Soft Reboot
    Wait For Element    ${Btn_AppResId}    timeout=10
    Log    打开应用列表并进入系统设置-系统
    Click Element    ${Btn_AppResId}
    Sleep    1s
    #点击系统设置
    Click Element    ${Txt_SysSettings}
    Sleep    1s
    #点击系统
    Click Element    ${Txt_SysSettingsSys}
    Sleep    1s
    #滑动到最低部
    swipe_coordinates    1248    560    1248    350
    #点击系统重启
    Click Element    ${Img_btn_reboot}
    Sleep    1s
    Click Element    ${Img_AffirmId}
    
Close SIM Card Tip
    Set Log Level    DEBUG
    ${return}=    Is Element Exist    ${Tip_SimCardResId}
    IF    ${return}==${True}
        Click Element    ${Tip_SimCardResId}
        Click Element    ${Btn_NotIdentifyResId}
    END

Log Image As Base64
    [Arguments]  ${image_path}
    # 读取图片二进制并转换为 Base64
    ${image_bytes}=  Get Binary File  ${image_path}
    ${base64}=  Evaluate  "data:image/png;base64," + __import__("base64").b64encode($image_bytes).decode("utf-8")
    # 输出 HTML 格式的日志
    # Log  <img src="${base64}" style="height:80%; width:80%;">    HTML
    Log  <img src="${base64}" style="width: auto; height: auto; max-width: none;">    HTML

Log Image As Base64 With Style
    [Arguments]  ${image_path}
    # 读取图片二进制并转换为 Base64
    # ${image_bytes}=  Get Binary File  ${image_path}
    # ${base64}=  Evaluate  "data:image/png;base64," + __import__("base64").b64encode($image_bytes).decode("utf-8")
    # 输出 HTML 格式的日志
    Log  <img src="${image_path}" style="height:70%; width:70%;">    HTML    console=False

Log Image As Base64 As Origine Size
    [Arguments]  ${image_path}
    # 读取图片二进制并转换为 Base64
    ${image_bytes}=  Get Binary File  ${image_path}
    ${base64}=  Evaluate  "data:image/png;base64," + __import__("base64").b64encode($image_bytes).decode("utf-8")
    # 输出 HTML 格式的日志
    Log  <img src="${base64}" style="width: auto; height: auto; max-width: none;">    HTML    console=False

Take Screenshot And Log To Report
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}

Take Screencap And Log To Report
    ${srcimage}    capture_image    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}

Find Target Image
    [Arguments]    ${imgname}    ${tolerance}=0.94    # 目标图片名称和查找容忍度
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    ${tarimage}    Catenate    SEPARATOR=    ${TarImagePath}    ${imgname}
    # Log Image As Base64 With Style    ${srcimage}
    # Log Image As Base64 As Origine Size    ${tarimage}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Run Keyword And Return    Match Image    ${srcimage}    ${tarimage}    ${tolerance}

Find Target Image Via Camera
    # 定义常用精度常量
    ${High}=    Set Variable    0.95
    ${Centre}=    Set Variable    0.88
    ${Low}=    Set Variable    0.75
    [Arguments]    ${imgname}    ${Centre}=0.88
    # 捕获当前屏幕
    ${srcimage}    Capture Image    ${ScreenshotPath}
    # 构建存储路径，SEPARATOR=：不使用分隔符（直接拼接）
    ${tarimage}    Catenate    SEPARATOR=    ${TarImagePath}    ${imgname}
    # HTML格式日志记录
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    # 执行图像匹配并返回结果
    Run Keyword And Return    Is image_contained     ${srcimage}    ${tarimage}    ${Centre}
Get Target Image And Compare
    [Arguments]    ${locator}    ${imgname}    ${tolerance}=0.97    # 目标图片名称和查找容忍度
    ${srcimage}    Get Image By Id    ${locator}    ${ScreenshotPath}
    ${tarimage}    Catenate    SEPARATOR=    ${TarImagePath}    ${imgname}
    Log Image As Base64 As Origine Size    ${srcimage}
    Log Image As Base64 As Origine Size    ${tarimage}
    Run Keyword And Return    Match Image    ${srcimage}    ${tarimage}    ${tolerance}
    
WAIT FOR ELEMENT APPER
    [Arguments]    ${locator}  
    ${res}=    wait for element    ${locator}
    IF    $res==$None
        RETURN    ${True}
    ELSE
        RETURN    ${False}
    END
Connect ADB By WIFI
    Log    尝试通过wifi连接ADB
    Connect ADB     ${IpAddressPort}

Start Capture Logs
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME}     timestamp=${False}

    
Start Capture Logs AND APPEND
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME}       a

    
Swipe Cluster View To Last Page
    FOR    ${val}    IN RANGE    5
        ${res}=    Is Element Exist    	蓄电池电压
        IF    ${res}==${True}
            BREAK
        ELSE
            Swipe Coordinates    220    600    60    600    
        END
    END

Swipe Cluster View To First Page
    FOR    ${val}    IN RANGE    5
        ${res}=    Is Element Exist    	总里程
        IF    ${res}==${True}
            BREAK
        ELSE
            Swipe Coordinates    60    600    220    600
            Sleep    1
        END
    END

Swipe Cluster View To Second Page
    Swipe Cluster View To First Page
    Swipe Coordinates    220    600    60    600    
    Sleep    1

Swipe Cluster View To Third Page
    Swipe Cluster View To First Page
    Swipe Coordinates    220    600    60    600    
    Sleep    1
    Swipe Coordinates    220    600    60    600    
    Sleep    1

Swipe Cluster View To Second To Last Page
    Swipe Cluster View To Last Page
    Swipe Coordinates    60    600    220    600
    Sleep    1
    
Swipe Cluster From TopRight To BottemRight
    Log    向下滑动界面
    Swipe Coordinates    1267    61    1267    707

Swipe Cluster From BottemRight To TopRight
    Log    向上滑动界面
    Swipe Coordinates    1267    707    1267    61
    
Click Coordinate New
    [Arguments]    ${corlist}
    ${x}=    Set Variable    ${corlist}[0]
    ${y}=    Set Variable    ${corlist}[1]
    Click Coordinate     ${x}    ${y}

Open AC Main View
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    # ${gearposition}    Set Variable    R
    IF     $res == 'R'
        Log    发送N档
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1
    END
    ${res}=    Is Element Exist    ${Btn_ACBlowIconResId}
    IF     not ${res}
        Log    点击'HOME'以保证按钮存在
        Click Element    ${Btn_HomeResId}
        Sleep    1s
    END
    ${res}=    Is Element Exist    ${Btn_ACBlowIconResId}
    IF     not ${res}
        Log    ERROR
        Fail    主界面不存在空调按钮，请确认
    END
    Click Element    ${Btn_ACBlowIconResId}
    Sleep    1s
Get LongTermMemory ODO
    Click Element    ${Btn_CarCtlResId}
    sleep    1s
    Click Coordinate    481    522    #点击旅行信息
    Sleep    1s
    Click Element    ${Btn_LongMemoryResId}    #点击长期记忆
    ${res_odo}=    Get Element Text    ${Txt_MileLongResId}    #获取长期记忆ODO值
    Log    当前长期记忆ODO为：${res_odo}km
    Return From Keyword    ${res_odo}
*** Settings ***
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
Variables         ../variables/target_images.py
Library           ../libraries/AdbLib.py
Library           ../libraries/ImageCompare.py
Library           ../libraries/LogCat.py
Library           ../libraries/UiAutomatorLib.py
Library           ../libraries/Common.py
Library           ../libraries/CapCompImg.py
Library           ../libraries/utils/EmailSmtp.py    With Name    EmailSmtp
Library          OperatingSystem