*** Keywords ***
Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    3s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    0.5s
    END

Connect TSMaster Load DBC
    Set Log Level    INFO
    Connect Tsmaster    1
    Load Dbc    ${DbcFilePath}

Connect TSMaster Load DBC And Set PowerMode On
    Connect TSMaster Load DBC
    Sleep    3
    Set System PowerMode On

Set System PowerMode Off
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s

Reset SystemPowerMode On
    Set System PowerMode Off    
    Set System PowerMode On
    
Start Capture Logs And Set System PowerMode On
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME} 
    Set System PowerMode On

Connect TSMaster Load DBC And Set PowerMode Off
    Connect Tsmaster    1
    Load Dbc    ${DbcFilePath}
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s
    ${res}=    Is Element Exist    ${Btn_OtaCloseResId}
    IF    ${res}==${True}
        Click Element    ${Btn_OtaCloseResId}
        Sleep    0.5s
    END
Stop All Signals And Disconnect TSMaster
    Stop Tsmaster Cyclic Can Message
    disconnect_tsmaster
    Sleep    2s

Stop All Signals And Stop Logcat
    Stop Tsmaster Cyclic Can Message
    stop logcat

Stop All Signals And Stop Logcat And Close Serial
    Stop Tsmaster Cyclic Can Message
    stop logcat
    SOCSerial.stop_continuous_serial_read

    
Stop All Signals And Stop Logcat And Close Serial Webcamera
    Stop Tsmaster Cyclic Can Message
    Stop Logcat
    SOCSerial.Stop Continuous Serial Read
    RelaySerial.Close Relay Connection
    Close Webcamera
Open AC Main View
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    # ${gearposition}    Set Variable    R
    IF     $res == 'R'
        Log    发送N档
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1
    END
    ${res}=    Is Element Exist    ${Btn_CloseResId}
    IF     ${res}
        Log    点击'关闭'
        Click Element    ${Btn_CloseResId}
        Sleep    1s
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
Set Gear Position To N
    Log    发送N档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
Set Gear Position To N And Stop Logcat
    Set Gear Position To N
    Stop LogCat

Close Doors Set Gear Position To N And Stop LogCat
    Log    Set Door Closed
    ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0    BCM_DoorAjarSta_FR    0    BCM_DoorAjarSta_RR    0    
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    Set Gear Position To N And Stop Logcat
Clear ACC System Fault
    Log    Clear ACC System Fault by send frame 0x175 FCM_A_Chksum1 and 0x193 CRRR_A_Chksum1    console=yes
    ${message}=    Generate Can Message By Signal Name    FCM_A_Chksum1    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    CRRR_A_Chksum1    0
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    
Start Capture SOC Serial Logs
    SOCSerial.connect_serial    ${SOCSerialPort}    ${SOCSerialBoundrate}
    ${Serial_File}    Catenate    SEPARATOR=    ${SerialLogsPath}    ${TEST_NAME}_SOC
    SOCSerial.start_continuous_serial_read    ${Serial_File}    timestamp=${True}
    Log    SOC Serial Connected
Start Capture MCU Serial Logs
    MCUSerial.connect_serial    ${MCUSerialPort}    ${MCUSerialBoundrate}
    ${Serial_File}    Catenate    SEPARATOR=    ${SerialLogsPath}    ${TEST_NAME}_MCU
    MCUSerial.start_continuous_serial_read    ${Serial_File}    timestamp=${True}
    Log    MCU Serial Connected

Start Capture Serial Logs
    Start Capture MCU Serial Logs
    Start Capture SOC Serial Logs

Connect Relay
    RelaySerial.Connect Serial    ${RelaySerialPort}
    Log    Relay Serial Connected
Switch KL15 On
    RelaySerial.switch_kl15_on   
Switch KL15 Off
    RelaySerial.switch_kl15_off     
*** Settings ***
Library           ../libraries/TSMasterController.py
Library           ../libraries/DbcParser.py
Library           ../libraries/UiAutomatorLib.py
Library           ../libraries/LogCat.py
Library    ../libraries/CapCompImg.py
Library           ../libraries/SerialMonitor.py    WITH NAME    SOCSerial
Library           ../libraries/SerialMonitor.py    WITH NAME    MCUSerial
Library           ../libraries/SerialMonitor.py    WITH NAME    RelaySerial
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
