*** Settings ***
Default Tags      BTPhone
Resource          ../resources/CanCommunication.robot
Resource          ../resources/CommonUsed.robot
Resource          ../resources/BT_Common.robot
Library    ../libraries/UiAutomatorLib.py

*** Test Cases ***
2.1.1 蓝牙电话-未连接时界面跳转
    Log    点击[立即连接]按钮，跳转至设置的蓝牙页面；
    [Setup]    Start Capture Logs
    ${res}=    Is Element Exist    ${Img_BTTopBarId}
    IF    ${res}==$True
        Open BT Settings and Close BT Switch
    END
    Open BT Phone
    FOR    ${element}    IN    ${Txt_BTPhoneCallLogId}    ${Txt_BTPhoneContactsId}    ${Txt_BTPhoneDialPadId}
        Log    Check ${element}
        Click Element    ${element}   
        ${res}=    Is Element Exist   ${Txt_BTPhoneNoteConnectedId} 
        Should Be True    ${res}
        Click Element     ${Txt_BTPhoneConnectNowId}
        ${res}=    Is Element Exist    ${Swt_BtResId}
        Should Be True    ${res}
        Click Element     ${Btn_SettingsCloseId}
    END
    [Teardown]    Stop Capture Logs and Back To Home

3.1 通话记录-所有通话未接来电
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneCallLogId}
    
    Log    check call log tab tittle
    ${res}=    Is Element Exist    ${Img_BTPhoneCallLogsId}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Img_BTPhoneCallLogsMissingId}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

3.2 通话记录-最近的通话在最上方
    [Setup]    Start Capture Logs
    Log    precondition: call log synced
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneCallLogId}
    Log    get current top log
    ${pre_calllog}=    GET ELEMENT TEXT BY XPATH    ${Txt_FirstCallRecord}    
    ${new_calllog}=    set variable    ${pre_calllog}
    WHILE   ${pre_calllog}==${new_calllog}
        ${new_calllog}=    Evaluate    str(random.randint(100001, 999999))    random
    END
    Log    make a new call
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    dail_given_number    ${new_calllog}
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    3s
    Click Coordinate New     ${Cord_BTPhoneHangup}
    Sleep    1s
    Log    check call log
    Click Element    ${Txt_BTPhoneCallLogId}
    ${current_calllog}=    GET ELEMENT TEXT BY XPATH    ${Txt_FirstCallRecord}    
    Should Be Equal    ${new_calllog}    ${current_calllog}
    [Teardown]    Stop Capture Logs and Back To Home


3.3 通话记录-直接呼出电话
    [Setup]    Start Capture Logs
    Log    precondition: call log synced
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneCallLogId}
    Log    get current top log
    Click Element By Xpath    ${Txt_FirstCallRecord} 
    Sleep    3s
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    1s
    ${res}=    Is Element Exist   ${Img_BTPhoneCallHangupId} 
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

4.1 联系人列表
    Log    precondition: call contacts synced
    # Open BT Settings and Reopen BT Switch
    # Log    Paired device should be connected automatically
    # Sleep    5s
    # ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    # Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneContactsId}
    Sleep    0.5s
    ${res}=    Is Element Exist   ${TxtEditor_ContactSearchBox} 
    Should Be True    ${res}
    Sleep    0.5s
    Click element   ${TxtEditor_ContactSearchBox} 
    Sleep    0.5s
    ${res}=    Is Element Exist   ${TxtEditor_ContactInputArea} 
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

5 拨号键盘
    [Setup]    Start Capture Logs
    Log    蓝牙连接后，通讯录和通话记录未同步时仍可通过键盘拨号
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{DialPadListId}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    123456789*0#
    [Teardown]    Stop Capture Logs and Back To Home


6.1 去电-通过拨号键盘输入完整电话号码
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    # Open BT Settings and Reopen BT Switch
    # Log    Paired device should be connected automatically
    # Sleep    5s
    # ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    # Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s
    ${res1}=    Is Element Exist   ${Txt_BTPhoneCallingNumberId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneCallingMuteId} 
    ${res3}=    Is Element Exist   ${Img_BTPhoneCallingSwitchId} 
    ${res4}=    Is Element Exist   ${Img_BTPhoneCallingBacktoDailId} 
    ${res5}=    Is Element Exist   ${Img_BTPhoneCallingNewcallId} 
    ${res6}=    Is Element Exist   ${Img_BTPhoneCallingHanUpId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    Should Be True    ${res4}
    Should Be True    ${res5}
    Should Be True    ${res6}

    Log    check calling number
    ${res1}=    Get Element Text   ${Txt_BTPhoneCallingNumberId} 
    Should Be Equal    ${res1}    10086

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s

    Log    Check Mute button
    Click Element    ${Img_BTPhoneCallingMuteId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingMuted}
    Should Be True    ${res}
    
    Log    Check Mute button again
    Click Element    ${Img_BTPhoneCallingMuteId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingUnMuted}
    Should Be True    ${res}
    
    Log    Check switch button
    Click Element    ${Img_BTPhoneCallingSwitchId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingSwitchtoCar}
    Should Be True    ${res}
    
    Log    Check switch button again
    Click Element    ${Img_BTPhoneCallingSwitchId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingSwitchtoPhone}
    Should Be True    ${res}
    
    Log    Check back to dail button
    Click Element    ${Img_BTPhoneCallingBacktoDailId}   
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Txt_BTPhoneDialPadStarId}
    Should Be True    ${res}
    
    Log    back to calling full screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    0.5s

    Log    Check add third call button
    Click Element    ${Img_BTPhoneCallingNewcallId}   
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Img_BTPhoneCallLogsId}
    Should Be True    ${res}
    
    # Log    back to calling full screen
    # Click Coordinate New     ${Cord_BTPhoneFullScreen}

    Log    try to end call
    Click Coordinate New     ${Cord_BTPhoneHangup}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCallEnded_10086}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home


6.3 通话中-切换视图

    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    Log    confirm call
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    1s

    ${res1}=    Is Element Exist   ${Txt_BTPhoneCallingNumberId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneCallingMuteId} 
    ${res3}=    Is Element Exist   ${Img_BTPhoneCallingSwitchId} 
    ${res4}=    Is Element Exist   ${Img_BTPhoneCallingBacktoDailId} 
    ${res5}=    Is Element Exist   ${Img_BTPhoneCallingNewcallId} 
    ${res6}=    Is Element Exist   ${Img_BTPhoneCallingHanUpId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    Should Be True    ${res4}
    Should Be True    ${res5}
    Should Be True    ${res6}

    Log    back to dai pad
    Click Element   ${Img_BTPhoneCallingMinimizeId} 
    Sleep    0.5s
    
    Log    Dial pad should appear
    ${res}=    Is Element Exist    ${Txt_BTPhoneDialPadStarId}
    Should Be True    ${res}

    Log    try to end call
    Click Coordinate New     ${Cord_BTPhoneHangup}
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCallEnded_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home

6.4.1 三方通话-小窗
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s
    ${res1}=    Is Element Exist   ${Txt_BTPhoneCallingNumberId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneCallingMuteId} 
    ${res3}=    Is Element Exist   ${Img_BTPhoneCallingSwitchId} 
    ${res4}=    Is Element Exist   ${Img_BTPhoneCallingBacktoDailId} 
    ${res5}=    Is Element Exist   ${Img_BTPhoneCallingNewcallId} 
    ${res6}=    Is Element Exist   ${Img_BTPhoneCallingHanUpId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    Should Be True    ${res4}
    Should Be True    ${res5}
    Should Be True    ${res6}

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s

    Log    Check add third call button
    Click Element    ${Img_BTPhoneCallingNewcallId}   
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Img_BTPhoneCallLogsId}
    Should Be True    ${res}

    Log    Initialize Third call
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List114}
        Log    Press number: ${element}
        Click Element    ${element}   
    END
    Click Element    ${Img_BTPhoneDialConfirmId}   

    Log    wait for 7 seconds to ensure call answered
    Sleep    7s
    
    Log    check Third call
    ${res}=    Find Target Image    ${Img_BTCallOngoing114}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    try to end third call
    Click Coordinate New     ${Cord_BTPhoneHangup}
    Sleep    1s

    Log    origional call should keep ongoing
    ${res}=    Find Target Image    ${Img_BTCallOngoing10086}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    try to end  origional call
    Click Coordinate New     ${Cord_BTPhoneHangup}

    ${res}=    Find Target Image    ${Img_BTCallEnded_10086}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    [Teardown]    Stop Capture Logs and Back To Home


6.4.2 三方通话-全屏切换通话
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    # Open BT Settings and Reopen BT Switch
    # Log    Paired device should be connected automatically
    # Sleep    5s
    # ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    # Should Be True    ${res}
    
    Log    Open BT Phone
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s
    ${res1}=    Is Element Exist   ${Txt_BTPhoneCallingNumberId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneCallingMuteId} 
    ${res3}=    Is Element Exist   ${Img_BTPhoneCallingSwitchId} 
    ${res4}=    Is Element Exist   ${Img_BTPhoneCallingBacktoDailId} 
    ${res5}=    Is Element Exist   ${Img_BTPhoneCallingNewcallId} 
    ${res6}=    Is Element Exist   ${Img_BTPhoneCallingHanUpId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    Should Be True    ${res4}
    Should Be True    ${res5}
    Should Be True    ${res6}

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s

    Log    Check add third call button
    Click Element    ${Img_BTPhoneCallingNewcallId}   
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Img_BTPhoneCallLogsId}
    Should Be True    ${res}

    Log    Initialize Third call
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List114}
        Log    Press number: ${element}
        Click Element    ${element}   
    END
    Click Element    ${Img_BTPhoneDialConfirmId}   

    Log    wait for 7 seconds to ensure call answered
    Sleep    7s
    
    Log    enter calling full screen and check
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    
    ${res1}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterTwoId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    
    ${res1}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterOneId} 
    ${res2}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterTwoId} 
    Should Be True    ${res1}
    Should Not Be True    ${res2}

    Log    try to switch to call one
    Click Element     ${Img_BTPhoneThirdCallAvaterOneId} 
    Sleep    2s
    
    ${res1}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterOneId} 
    ${res2}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterTwoId} 
    Should Not Be True    ${res1}
    Should Be True    ${res2}

    Log    try to switch to call two
    Click Element     ${Img_BTPhoneThirdCallAvaterTwoId} 
    Sleep    2s
    
    ${res1}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterOneId} 
    ${res2}=    Is Element Clickable   ${Img_BTPhoneThirdCallAvaterTwoId} 
    Should Be True    ${res1}
    Should Not Be True    ${res2}

    Log    try to hang up call two
    Click Element     ${Img_BTPhoneThirdCallHangupId} 
    Sleep    2s
    ${res}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterTwoId} 
    Should Not Be True    ${res}
    
    Log    try to hang up call one
    Click Element     ${Img_BTPhoneCallHangupId} 
    Sleep    2s
    ${res}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Not Be True    ${res}

    [Teardown]    Stop Capture Logs and Back To Home


6.5.1 蓝牙电话-静音
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s
    ${res1}=    Is Element Exist   ${Img_BTPhoneCallingMuteId} 
    Should Be True    ${res1}

    Log    check calling number
    ${res1}=    Get Element Text   ${Txt_BTPhoneCallingNumberId} 
    Should Be Equal    ${res1}    10086

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s

    Log    Check Mute button
    Click Element    ${Img_BTPhoneCallingMuteId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingMuted}
    Should Be True    ${res}
    
    Log    Check Mute button again
    Click Element    ${Img_BTPhoneCallingMuteId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingUnMuted}
    Should Be True    ${res}
    
    Log    try to end call
    Click Element     ${Img_BTPhoneCallHangupId} 
    Sleep    2s
    ${res}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Not Be True    ${res}

    [Teardown]    Stop Capture Logs and Back To Home


6.5.2 蓝牙电话-手机/车机切换按钮
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s

    Log    check calling number
    ${res1}=    Get Element Text   ${Txt_BTPhoneCallingNumberId} 
    Should Be Equal    ${res1}    10086

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s
    
    ${res1}=    Is Element Exist   ${Img_BTPhoneCallingSwitchId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    
    Log    Check switch button
    Click Element    ${Img_BTPhoneCallingSwitchId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingSwitchtoCar}
    Should Be True    ${res}
    
    Log    Check switch button again
    Click Element    ${Img_BTPhoneCallingSwitchId}   
    Sleep    0.5s
    ${res}=    Find Target Image    ${Img_BTPhoneCallingSwitchtoPhone}
    Should Be True    ${res}

    Log    try to end call
    Click Element     ${Img_BTPhoneCallHangupId} 
    Sleep    2s
    ${res}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Not Be True    ${res}

    [Teardown]    Stop Capture Logs and Back To Home


6.5.3 拨号键盘
    [Setup]    Start Capture Logs
    Log    蓝牙连接后，通讯录和通话记录未同步时仍可通过键盘拨号
    Open BT Settings and Reopen BT Switch
    Log    Paired device should be connected automatically
    Sleep    5s
    ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{DialPadListId}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    123456789*0#
    Click Element   ${Img_BTPhoneDialDelId} 
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    123456789*0
    LONG Click Element   ${Img_BTPhoneDialDelId} 
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    ${None}
    [Teardown]    Stop Capture Logs and Back To Home

6.5.4 蓝牙电话-全屏键盘
    [Setup]    Start Capture Logs
    Log    通过拨号键盘输入完整电话号码
    # Open BT Settings and Reopen BT Switch
    # Log    Paired device should be connected automatically
    # Sleep    5s
    # ${res}=    Is Element Exist   ${Img_BTConnectedResId}
    # Should Be True    ${res}
    Open BT Phone
    Click Element    ${Txt_BTPhoneDialPadId}   
    ${res}=    Is Element Exist   ${Img_BTPhoneDialConfirmId} 
    Should Be True    ${res}
    FOR    ${element}    IN    @{List10086}
        Log    ${element}
        Click Element    ${element}   
    END
    ${res}=    Get Element Text   ${Img_BTPhoneDialDisplayId} 
    Should Be Equal    ${res}    10086
    Click Element    ${Img_BTPhoneDialConfirmId}   
    Sleep    1s
    ${res}=    Find Target Image    ${Img_BTCalling_10086}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}

    Log    enter calling full screen and check screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    2s

    Log    check calling number
    ${res1}=    Get Element Text   ${Txt_BTPhoneCallingNumberId} 
    Should Be Equal    ${res1}    10086

    Log    Wait for 3 seconds to ensure call answered
    Sleep    3s
    
    ${res1}=    Is Element Exist   ${Img_BTPhoneCallingBacktoDailId} 
    ${res2}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Be True    ${res1}
    Should Be True    ${res2}
    
    Log    Check back to dail button
    Click Element    ${Img_BTPhoneCallingBacktoDailId}   
    Sleep    0.5s
    ${res}=    Is Element Exist    ${Txt_BTPhoneDialPadStarId}
    Should Be True    ${res}
    
    Log    back to calling full screen
    Click Coordinate New     ${Cord_BTPhoneFullScreen}
    Sleep    0.5s

    Log    try to end call
    Click Element     ${Img_BTPhoneCallHangupId} 
    Sleep    2s
    ${res}=    Is Element Exist   ${Img_BTPhoneThirdCallAvaterOneId} 
    Should Not Be True    ${res}
    [Teardown]    Stop Capture Logs and Back To Home
