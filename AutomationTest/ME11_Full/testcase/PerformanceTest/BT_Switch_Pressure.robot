*** Keywords ***
Stop Capture Logs and Back To Home
    Log    EV48 BT SWTICH PRESSURE
    Stop Logcat
    Back To Home

*** Settings ***
Default Tags      SystemSettings
Resource          ../../resources/robot_src/CommonUsed.robot

*** Test Cases ***
BTSwitchPressure
    [Setup]    Start Capture Logs
    Open BT Settings
    ${LastMode}=    Is Element Checked    ${Img_BuletoothId}
    FOR    ${i}    IN RANGE    1    600
        # RUN ADB COMMAND    reboot
        Log    "try to SOFT reboot CDC"
        Soft Reboot
        sleep    40s
        Start Capture Logs AND APPEND
        Open BT Settings
        ${res}=    Is Element Checked    ${Img_BuletoothId}
        Run Keyword And Continue On Failure    Should Be Equal    ${LastMode}    ${res}
        IF    ${res}==${True}
            FOR    ${i}    IN RANGE    1    4
                Log    关闭蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
                Log    打开蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    6s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
            END
        ELSE
            FOR    ${i}    IN RANGE    1    4
                Log    打开蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    6s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
                Log    关闭蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status} ${result}= Run Keyword And Ignore Error Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
            END
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home

BTSwitchPressure_Random
    [Setup]    Start Capture Logs
    Log    "Start 3000 times BT SWITCH ON/OFF"
    FOR    ${i}    IN RANGE    600
        Log    "RANDOM CLICK SCREEN FOR 30 TIMES"
        FOR    ${i}    IN RANGE    1 
            random click
        END
        Back To Home
        Open BT Settings
        ${res}=    Is Element Checked    ${Img_BuletoothId}
        IF    ${res}==${True}
            FOR    ${i}    IN RANGE    5
                Log    关闭蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
                Log    打开蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
            END
        ELSE
            FOR    ${i}    IN RANGE    5
                Log    打开蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
                Log    关闭蓝牙开关
                Click Element    ${Img_BuletoothId}
                Sleep    0.5s
                ${srcimage}    Take Screenshot    ${ScreenshotPath}
                ${res}=    Is Element Checked    ${Img_BuletoothId}
                ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}
                Run Keyword If    '${status}' == 'FAIL'    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
            END
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home
