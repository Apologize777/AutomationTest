*** Settings ***
Documentation     倒车影像压力测试
Suite Setup       Connect TSMaster Load DBC 
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      RVC
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    Dialogs



*** Test Cases ***
睡眠-唤醒-倒车压力测试

    [Setup]    Start Capture Logs
    Start Capture Serial Logs
    Connect Relay    
    Open Webcamera    0
    Sleep    3s
    FOR    ${I}    IN RANGE    1800
        Log    执行第${I+1}次唤醒(接通继电器)
        Switch KL15 On
        Sleep    3s
        #仿真发送 ：CCU_ActiveWakeup 1 (Active wakeup） CCU_KeepAwakeSta 1 (Keep Awake Reasons Occurred） 等待1s
        # ${message}=    Generate Can Message By Signal Name    CCU_ActiveWakeup    1    CCU_KeepAwakeSta    1   
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]} 
        # Sleep    1s
        # #仿真发送 ：BCM_SysPwrMode = 2，  BCM_SysPwrModeV = 1, 等待1s
        # ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    2    BCM_SysPwrModeV    1     VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   
        # Sleep    3s

        # Log    周期发送VCU_VhclActlGearPos为D
        # ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        # Sleep    1s

        # Log    周期发送spd
        # ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    180
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        # Sleep    1s
        
        # Log    检查仪表显示
        # ${res}       Find Target Image Via Camera    ${Img_EV48_GearD}
        # IF    ${res} != $True
        #     Run Keyword And Continue On Failure    Fail    D Gear position Failer
        # END
        Log    VCU_VhclActlGearPos 0 systempwr ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    3s 
        Log    VCU_VhclActlGearPos 3 systempwr ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    3s 
        ${res}       Find Target Image Via Camera    ${Img_ME11_RVC}
        IF    not ${res}
            # Connect ADB By WIFI
            # Run Keyword And Continue On Failure    Fail    倒車影像異常
            Pause Execution    请检查倒车影像当前状态，按OK继续
            Fail    倒車影像異常
        END
        Log    VCU_VhclActlGearPos 3 systempwr ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    1    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s 
        #send 0x350 VCU_ActualGear 1  can1
        Log    发送VCU_VhclActlGearPos 1 VCU_VhclActlGearPosV 1（N挡）,等待1s
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1   BCM_SysPwrMode    0    BCM_SysPwrModeV    1 
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    
        # Log    检查仪表显示
        Sleep    0.5s
        Log    断开KL15 电
        Switch KL15 Off
        # ${res}       Find Target Image Via Camera    ${Img_ME11_GearN}
        # IF    ${res} != $True
        #     Run Keyword And Continue On Failure    Fail    N Gear position Failer
        # END
        # Stop Tsmaster Cyclic Can Message
        # Sleep    1s
        # Log    仿真发送 ：BCM_SysPwrMode  0 BCM_SysPwrModeV  1
        # ${message}=    Generate Can Message By Signal Name    BCM_SysPwrMode    0    BCM_SysPwrModeV     1 
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        # Sleep    1s

        # Log    仿真发送 ：CCU_ActiveWakeup 0 (Passvie wakeup）CCU_KeepAwakeSta 0 (No Keep Awake Reasons） 等待1s
        # ${message}=    Generate Can Message By Signal Name    CCU_ActiveWakeup    0   CCU_KeepAwakeSta    0   
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        # Sleep    1s
        
        Log    停止发送全部信号
        Stop Tsmaster Cyclic Can Message
        Log    车机应在25s内sleep
        ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO 
        Run Keyword And Continue On Failure    Should Be True   ${res}    25 秒内车机未休眠
        Sleep    2s   #wait for MCU response
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
