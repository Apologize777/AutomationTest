*** Settings ***
Documentation     巡航控制功能
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      ADAS
Resource          ../resources/robot_src/CommonUsed.robot
Resource          ../resources/robot_src/CanCommunication.robot

*** Test Cases ***

1.1 ADAS信号表
    [Setup]    Start Capture Logs
    Log    send adas FCM_AccModeHMI 0x2 cyclically 
    ${message}=    Generate Can Message By Signal Name    FCM_AccModeHMI    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    [Teardown]    Stop Logcat
