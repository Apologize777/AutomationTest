*** Settings ***
Documentation     蓄电池上下电MCU重启压力测试
Default Tags      BatteryOnOff MCUReset
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    Dialogs
Library    DateTime


*** Test Cases ***
蓄电池上下电MCU重启压力测试

    [Setup]    Start Capture Logs
    Start Capture Serial Logs
    Connect Relay    
    Open Webcamera    0
    Sleep    3s
    MCUSerial.Stop Continuous Serial Read
    FOR    ${I}    IN RANGE    1    
        Log    执行第${I+1}次唤醒(接通继电器)
        RelaySerial.Switch KL15 On
        Sleep    3s

        Log    VCU_VhclActlGearPos 0 systempwr ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s 

        Log    VCU_VhclActlGearPos 3 systempwr ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    2    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        ${current_datetime}=    Get Current Date
        Sleep    4s 

        Log    检查擋位
        # ${res}       Find Target Image Via Camera    ${Img_ME11_Gear_R}
        ${srcimage}    Capture Image    ${ScreenshotPath}
        ${tarimage1}    Catenate    SEPARATOR=    ${TarImagePath}    ${Img_ME11_Gear_R}
        ${tarimage2}    Catenate    SEPARATOR=    ${TarImagePath}    ${Img_ME11_RVC}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage1}>    HTML
        Log    <img src=${tarimage2}>    HTML
        ${res1}    Is image_contained     ${srcimage}    ${tarimage1}    0.88
        ${res2}    Is image_contained     ${srcimage}    ${tarimage2}    0.88
        IF    not ${res2}

            # Log  倒车影像异常，开始DumpCamera日志
            # SOCSerial.Send Command    su
            # SOCSerial.Send Command    echo 1 > /sys/devices/platform/fe5b0000.i2c/i2c-2/2-0045/techpoint-dev/dump_register

            Log  倒车影像异常，开始录制屏幕，30s
            ${res}=    start_camera_record    30
            Log  <video controls src=${res} width="1280" height="720"></video>  HTML
            # SOCSerial.Stop Continuous Serial Read
            # MCUSerial.Stop Continuous Serial Read
            # RelaySerial.Close Relay Connection

            Send Email     第${I}次唤醒后ME11倒车影像压力测试异常    倒车信号发送时间戳：${current_datetime};\n倒车影像现场视频已保存：${res}
            Run Keyword And Continue On Failure    Fail    倒車影像異常
            # Pause Execution    请检查倒车影像当前状态，按OK继续
            # Fail    倒車影像異常
        END
        IF    not ${res1}
            Log  仪表显示倒挡异常,开始录制屏幕，15s
            ${res}=    start_camera_record    15
            Log  <video controls src=${res} width="1280" height="720"></video>  HTML
            Run Keyword And Continue On Failure    Fail    仪表倒挡显示异常
        END
        Log    置挡位为P挡,电源ON
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1    BCM_SysPwrMode    1    BCM_SysPwrModeV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s 

        Log    置挡位为P挡,电源OFF
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1   BCM_SysPwrMode    0    BCM_SysPwrModeV    1 
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    

        Log    等待0.5s，断开KL15 电
        Sleep    0.5s
        RelaySerial.Switch KL15 Off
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
        ${message}=    Generate Can Message By Signal Name    CCU_NodeAddress_BAC    1    CCU_ActiveWakeup    1     
        ${res} =     MCUSerial.read_serial_and_find_target    "PowerStatus":"5"    10 
        IF    ${res}
            Log    Send 0x421 CAN message just after MCU-5-powerstatus for the 1st time
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            ${res} =     MCUSerial.read_serial_and_find_target    "PowerStatus":"3"    10 
            Should Be True    ${res}
            Sleep    0.5s 
            Stop Tsmaster Cyclic Can Message
            ${res} =     MCUSerial.read_serial_and_find_target    "PowerStatus":"5"    10 
            Should Be True    ${res}
            Sleep    0.5s 

            Log    Send 0x421 CAN message just after MCU-5-powerstatus for the 2st time
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            ${res} =     MCUSerial.read_serial_and_find_target    "PowerStatus":"3"    10 
            Should Be True    ${res}
            Sleep    0.5s 
            Stop Tsmaster Cyclic Can Message
            ${res} =     MCUSerial.read_serial_and_find_target    "PowerStatus":"5"    10 
            Should Be True    ${res}
            Sleep    0.5s 
        ELSE
            Run Keyword And Continue On Failure    Fail    MCU did Not enter 5 powerstatus in 10 seconds
        END

        Log    车机应在35s内sleep
        ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    35 
        IF    not ${res}
            # Start Screen Recording
            Run Keyword And Continue On Failure    Fail    车机未在35秒内睡眠
            ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    115
            IF    not ${res}
                # Stop Screen Recording
                # Pause Execution    请检查车机睡眠状态，按OK继续
                # Run Keyword And Continue On Failure    Fail    150秒内车机未休眠
                Fail    150秒内车机未休眠
            ELSE
                # Log    35秒未睡眠后开始录制5s视频，检测CAN总线是否存在信号
                # Sleep    5s
                # Stop Screen Recording
                ${35seconds_SleepCount}=    Evaluate    ${35seconds_SleepCount} + 1
                ${kl15_cut_counts}=    Evaluate    ${I} + 1
                Run Keyword And Continue On Failure    Fail    车机第${35seconds_SleepCount}/${kl15_cut_counts}次35秒后休眠
            END
        END
        # Run Keyword And Continue On Failure    Should Be True   ${res}    35 秒内车机未休眠
        Sleep    2s   #wait for MCU response
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
