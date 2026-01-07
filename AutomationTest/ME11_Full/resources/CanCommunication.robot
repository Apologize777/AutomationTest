*** Keywords ***
Set System PowerMode On
    ${message}=    Generate Can Message By Signal Name    BCM_PowerSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
#    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
#    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    3s

Connect TSMaster Load DBC
    Set Log Level    DEBUG
    Connect Tsmaster    ${False}    4
    Load Dbc    ${DbcFilePath}    ${DbcFilePath2}    ${DbcFilePath3}

Connect TSMaster Load DBC And Set PowerMode On
    Connect TSMaster Load DBC
    Sleep    3
    Set System PowerMode On

Set System PowerMode Off
    ${message}=    Generate Can Message By Signal Name    BCM_PowerSts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    ${message[3]}
    Sleep    1s

Reset SystemPowerMode On
    Set System PowerMode Off    
    Set System PowerMode On
    
Start Capture Logs And Set System PowerMode On
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME} 
    Set System PowerMode On

Connect TSMaster Load DBC And Set PowerMode Off
    Connect Tsmaster    1
    Load Dbc    ${DbcFilePath}    ${DbcFilePath2}    ${DbcFilePath3}
    ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    2s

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
    MCUSerial.Stop Continuous Serial Read
    # RelaySerial.Close Relay Connection
    Close Webcamera
Set Gear Position To N
    Log    发送N档
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
Set Gear Position To N And Stop Logcat
    Set Gear Position To N
    Stop LogCat

Close Doors Set Gear Position To N And Stop LogCat
    Log    Set Door Closed
    ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0    BCM_DoorAjarSta_FR    0    BCM_DoorAjarSta_RR    0    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1
    Set Gear Position To N And Stop Logcat
Clear ACC System Fault
    Log    Clear ACC System Fault by send frame 0x250 VCU_Checksum and 0x325 VCU_Checksum    console=yes
    ${message}=    Generate Can Message By Signal Name    VCU_Checksum_0x250    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    ${message}=    Generate Can Message By Signal Name    VCU_Checksum_0x325    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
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
    RelaySerial.Connect Serial    ${RelaySerialPort}    ${RelaySerialBoundrate}
    Log    Relay Serial Connected
# Switch KL15 On
#     RelaySerial.switch_kl15_on   
# Switch KL15 Off
#     RelaySerial.switch_kl15_off     
*** Settings ***
Library           ../libraries/TSMasterController.py
Library           ../libraries/DbcParser.py
Library           ../libraries/LogCat.py
Library    ../libraries/CapCompImg.py
Library           ../libraries/SerialMonitor.py    WITH NAME    SOCSerial
Library           ../libraries/SerialMonitor.py    WITH NAME    MCUSerial
Library           ../libraries/SerialMonitor.py    WITH NAME    RelaySerial
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
