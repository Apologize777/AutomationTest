*** Keywords ***
Stop Capture Logs and Back To Home
    Log    EV48 BT SWTICH PRESSURE
    Stop Logcat
    Back To Home

*** Settings ***
Default Tags      Perf_BTSwitch
Resource          ../../resources/CommonUsed.robot

*** Test Cases ***
BTSwitchPressure With Soft Reboot
    [Setup]    Start Capture Logs
    Open BT Settings
    ${LastMode}=    Is Element Checked    ${Swt_BtResId}
    FOR    ${i}    IN RANGE    1    600
        # RUN ADB COMMAND    reboot
        Log    "try to SOFT reboot CDC"
        Soft Reboot
        sleep    40s
        Start Capture Logs AND APPEND
        Open BT Settings
        ${res}=    Is Element Checked    ${Swt_BtResId}
        Run Keyword And Continue On Failure    Should Be Equal    ${LastMode}    ${res}
        IF    ${res}==${True}
            FOR    ${i}    IN RANGE    1    4
                Log    关闭蓝牙开关
                Click Element    ${Swt_BtResId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Swt_BtResId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
                Log    打开蓝牙开关
                Click Element    ${Swt_BtResId}
                Sleep    6s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Swt_BtResId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
            END
        ELSE
            FOR    ${i}    IN RANGE    1    4
                Log    打开蓝牙开关
                Click Element    ${Swt_BtResId}
                Sleep    6s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Swt_BtResId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
                Log    关闭蓝牙开关
                Click Element    ${Swt_BtResId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Swt_BtResId}
                ${status} ${result}= Run Keyword And Ignore Error Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
            END
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home

BTSwitchPressure_Random
    [Setup]    adb_start_server
    Start Capture Logs AND APPEND
    Log    "Start 200 times BT SWITCH ON/OFF"
    Open BT Settings
    FOR    ${i}    IN RANGE    500
        # Log    "RANDOM CLICK SCREEN FOR 30 TIMES"
        # FOR    ${i}    IN RANGE    1 
        #     random click
        # END
        # Back To Home
        ${res}=    Is Element Checked    ${Swt_BtResId}
        IF    ${res}==${True}
            # FOR    ${i}    IN RANGE    5
            Log    关闭蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3
            ${res}=    Is Element Checked    ${Swt_BtResId}
            Run Keyword And Continue On Failure    Should Not Be True    ${res}    点击后蓝牙开关未关闭
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            Run Keyword And Continue On Failure    Should Not Be True    ${res}    关闭蓝牙后、状态栏显示蓝牙图标
            Log    打开蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    5s
            # ${srcimage}    Take Screenshot    ${ScreenshotPath}
            ${res}=    Is Element Checked    ${Swt_BtResId}
            Run Keyword And Continue On Failure    Should Be True    ${res}    点击后蓝牙开关未打开
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            Run Keyword And Continue On Failure    Should Be True    ${res}    打开蓝牙开关后、态栏无蓝牙图标
            # ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
            # Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
            # END
        ELSE
            # FOR    ${i}    IN RANGE    5
            Log    打开蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    5s
            # ${srcimage}    Take Screenshot    ${ScreenshotPath}
            ${res}=    Is Element Checked    ${Swt_BtResId}
            Run Keyword And Continue On Failure    Should Be True    ${res}    点击后蓝牙开关未打开
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            Run Keyword And Continue On Failure    Should Be True    ${res}    打开蓝牙开关后、态栏无蓝牙图标
            
            # ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
            # Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
            Log    关闭蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3
            ${res}=    Is Element Checked    ${Swt_BtResId}
            Run Keyword And Continue On Failure    Should Not Be True    ${res}    点击后蓝牙开关未关闭
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            Run Keyword And Continue On Failure    Should Not Be True    ${res}    关闭蓝牙后、状态栏显示蓝牙图标
            # END
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home
