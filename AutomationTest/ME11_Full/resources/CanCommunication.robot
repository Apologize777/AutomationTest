*** Keywords ***
Connect TSMaster Load DBC And Set PowerMode On
    Set Log Level    DEBUG
    Connect Tsmaster    1
    Load Dbc    ${DbcFilePath}
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    0.5s
    END
Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

Start Capture Logs And Set System PowerMode On
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME} 
    Set System PowerMode On

Connect TSMaster Load DBC And Set PowerMode Off
    Set Log Level    DEBUG
    Connect Tsmaster    1
    Load Dbc    ${DbcFilePath}
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    0.5s
    END
Stop All Signals And Disconnect TSMaster
    Stop Tsmaster Cyclic Can Message
    Sleep    2s

Stop All Signals And Stop Logcat
    Stop Tsmaster Cyclic Can Message
    stop logcat
    Sleep    2s
    
*** Settings ***
Library           ../libraries/TSMasterController.py
Library           ../libraries/DbcParser.py
Library           ../libraries/UiAutomatorLib.py
Library           ../libraries/LogCat.py
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
