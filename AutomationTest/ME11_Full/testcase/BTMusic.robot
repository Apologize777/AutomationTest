*** Settings ***
Default Tags      BTMusic
Resource          ../resources/robot_src/CanCommunication.robot
Resource          ../resources/robot_src/CommonUsed.robot
Resource          ../resources/robot_src/BT_Common.robot

*** Test Cases ***
1.2.1 蓝牙音乐-蓝牙未开启
    [Setup]    Start Capture Logs
    ${res}=    Is Element Exist    ${Img_BTTopBarId}
    IF    ${res}==$True
        Open BT Settings and Close BT Switch
    END
    Log    蓝牙未开启时，进入蓝牙音乐界面，提示“蓝牙未打开”，点击“蓝牙设置”后跳转到蓝牙设置界面；
    Open BT Music
    ${res}=    Is Element Exist    ${Txt_MusicBTSwitchOFF}
    Should Be True    ${res}
    Click Element    ${Txt_MusicBTSetId}
    Sleep    1s
    ${res}=    Is BT Switch Exists 
    Should Be True    ${res}   
    [Teardown]    Stop Capture Logs and Back To Home


1.2.2 蓝牙音乐-已连接过蓝牙设备
    [Setup]    Start Capture Logs
    Log    已连接过蓝牙设备，再进入蓝牙音乐，提示“蓝牙未连接”，点击已连接过的设备后进入正在连接状态
    ${res}=    Is Element Exist    ${Img_BTTopBarId}
    IF    ${res}==$False
        Open BT Settings and Open BT Switch
    ELSE
        Open BT Settings
    END
    
    ${res}=    Is Element Exist    ${Txt_DevcieMgmt}
    IF    ${res}==${False}
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    关闭蓝牙
        Log     swipe down to ensure BT switch button appear
        Swipe Coordinates    1251    199    1251    500
        Click Element    ${Swt_BtResId}
        Fail    没有连接过的蓝牙设备
    ELSE
        ${res}    Find Target Image    ${Img_StatusBarBTConnected}
        IF    ${res}==${True}
            Log    断开已连接开BT设备
            Click Element    ${Img_BTMenuResId}
            Sleep    0.5s
            Click Element    ${Btn_DisconnectBTResId}
            Sleep    1s
            ${res}    Find Target Image    ${Img_StatusBarBTOn}
            Should Be True    ${res}
        END
    END
    Open BT Music
    Sleep    0.5s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    ${Txt_MusicBTNotConnected}
    Should Be True    ${res}
    Click Element    ${Txt_MusicBTConnectNewDevId}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_DevcieMgmt}
    Should Be True    ${res}   
    [Teardown]    Stop Capture Logs and Back To Home

1.2.3 蓝牙音乐-未连接过蓝牙设备
    Log    未连接过蓝牙设备，进入蓝牙音乐界面，提示“您的系统还未连接过设备，点击连接设备”，点击“连接设备”按钮后跳转到蓝牙设置界面
    [Setup]    Start Capture Logs
    Open BT Settings and Forget All
    Open BT Music
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Is Element Exist    ${Txt_MusicBTNOPairedDev}
    Should Be True    ${res}
    Click Element    ${Txt_MusicBTPairNewDevId}
    Sleep    1s
    ${res}=    Is BT Switch Exists 
    Should Be True    ${res}   
    [Teardown]    Stop Capture Logs and Back To Home


