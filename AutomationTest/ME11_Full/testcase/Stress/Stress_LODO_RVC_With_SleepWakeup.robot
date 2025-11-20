*** Settings ***
Documentation     长期记忆-倒车影像-睡眠唤醒压力测试
Suite Setup       Connect TSMaster Load DBC 
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      RVC ODO SleepWakeup
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    Dialogs
Library    DateTime
Library    ../../libraries/UiAutomatorLib.py



*** Test Cases ***
睡眠-唤醒-长期记忆总里程-倒车压力测试

    [Setup]    Start Capture Logs
    Start Capture Serial Logs
    Connect Relay
    Open Webcamera    0
    Sleep    3s
    ${35seconds_SleepCount}=    Set Variable    0
    
    Log    Connect KL15 usb
    RelaySerial.Switch Relay On    1
    Sleep    1s
    RelaySerial.Switch Relay On    2
    Sleep    5s
    Log    Connect Device via U2
    u2_connect_device
    Sleep    3s
    ${old_res_odo}=    Get LongTermMemory ODO
    Log    压力测试前，长期记忆ODO为：${old_res_odo}km

    Log    压力测试前，置KL15断开
    RelaySerial.Switch Relay Off    1
    Sleep    1s
    # Log    睡眠前断开USB
    # RelaySerial.switch_relay_oFF    2
    # Sleep    3s

    FOR    ${I}    IN RANGE    1200
        Log    >>>>>>>>>>>>>>执行第${I}次唤醒<<<<<<<<<<<<
        #send 0x330 BCM_FLDoorAjarStatus 0 can2 1：Open 0:close
        ${message}=    Generate Can Message By Signal Name    BCM_FLDoorAjarStatus    0   BCM_PowerSts    0 
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    1s
        #发送661 can1 1：有工作请求 2：无工作请求
        ${message}=    Generate Can Message By Signal Name    VCU_Work_Req    1    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   
        Sleep    1s
        #发送669 can2 1：有工作请求 2：无工作请求
        ${message}=    Generate Can Message By Signal Name    BCM_Work_Req    1    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    1s

        #send 0x330 BCM_FLDoorAjarStatus 1 can2 1：Open 0:close
        ${message}=    Generate Can Message By Signal Name    BCM_FLDoorAjarStatus    1    BCM_PowerSts    2
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    3

        Log    >>>>>>>>>>>>>>第${I}次长期记忆-ODO检测<<<<<<<<<<<<
        Log    唤醒后尝试连接USB 
        RelaySerial.switch_relay_on    2
        Sleep    5s
        ${res}    check_u2_connection 
        IF    not ${res}
            Log    唤醒后尝试连接USB失败，重新连接一次
            RelaySerial.switch_relay_off    2
            Sleep    2s
            RelaySerial.switch_relay_on    2
            Sleep    5s
            ${res}    check_u2_connection 
            IF    not ${res}
                Fail    唤醒后尝试连接USB失败
            END
        END   
        Log    唤醒后尝试连接USB成功
        Log    检查长期记忆-ODO
        # u2_connect_device
        ${res_odo}=    Get LongTermMemory ODO
        Log    当前长期记忆ODO为：${res_odo}km
        IF   ${res_odo} != ${old_res_odo}
            Take Screencap And Log To Report
            # Pause Execution    长期记忆ODO异常，按OK继续
            Run Keyword And Continue On Failure    Fail    长期记忆ODO异常
        END

        Log    >>>>>>>>>>>>>>第${I}次倒车影像检测<<<<<<<<<<<<
        Log    周期发送VCU_VhclActlGearPos为0x3(R挡)
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    3s
        
        Log    第1次检测倒车影像
        ${res2}       Find Target Image Via Camera    ${Img_EV48_RVC}
        IF    not ${res2}
            ${camera_recording_file}    start_camera_record    15
            Run Keyword And Continue On Failure    Fail    倒车影像在1次检测后失败
            Log    15s后尝试重新挂R挡
            ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    1s
            ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
            Sleep    3s
            ${current_datetime}=    Get Current Date
            Log    第2次检测倒车影像
            ${res2}       Find Target Image Via Camera    ${Img_EV48_RVC}
            IF    not ${res2}
                ${camera_recording_file}    start_camera_record    30
                Send Email    The ${I} time EV48 RVC Exception    R GEAR SEND TIMESTAMP:${current_datetime};\n Field Camera Recording:${camera_recording_file}
                # Pause Execution    倒车影像在2次检测后失败，请检查倒车影像当前状态，按OK继续
                Run Keyword And Continue On Failure    Fail    倒车影像在2次检测后失败
                # Fail    倒车影像在2次检测后失败
            END
        END
    
        Log    周期发送VCU_VhclActlGearPos为D
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s

        # Log    周期发送spd
        # ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    180
        # send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        # Sleep    1s
        
        Log    检查D挡仪表显示
        ${res1}       Find Target Image Via Camera    ${Img_EV48_GearD}
        IF    not ${res1}
            start_camera_record    15
            # Pause Execution    请检查D挡状态，按OK继续
            Run Keyword And Continue On Failure    Fail    D Gear position Failer
        END
        #send 0x350 VCU_ActualGear 1  can1
        Log    周期发送VCU_VhclActlGearPos为0x1 -N挡
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    1    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    
        Sleep    1s
        # Log    检查仪表显示
        # ${res}       Find Target Image Via Camera    ${Img_EV48_GearN}
        # IF    ${res} != $True
        #     Run Keyword And Continue On Failure    Fail    N Gear position Failer
        # END
        Log    停止发送所有信号
        Stop Tsmaster Cyclic Can Message
        Sleep    1s

        Log    睡眠前断开USB
        RelaySerial.switch_relay_oFF    2

        #send 0x350 VCU_ActualGear 1  can1
        Log    周期发送VCU_VhclActlGearPos为0x1-N挡
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    1    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    
        Sleep    1s
        #先关门，，再断电
        ${message}=    Generate Can Message By Signal Name    BCM_FLDoorAjarStatus    0   BCM_PowerSts    2 
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    1s
        #先关门，，再断电
        ${message}=    Generate Can Message By Signal Name    BCM_FLDoorAjarStatus    0   BCM_PowerSts    0 
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    1s
        
        #发送661 can1 1：有工作请求 2：无工作请求
        ${message}=    Generate Can Message By Signal Name    VCU_Work_Req    2    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   
        Sleep    1s
        
        #发送669 can2 1：有工作请求 2：无工作请求
        ${message}=    Generate Can Message By Signal Name    BCM_Work_Req    2    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}   1
        Sleep    1s
        #停止发送全部信号
        Stop Tsmaster Cyclic Can Message
        Log    已发送无工作请求信号，并停止所有信号发送，车机应在25s内sleep
        ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    35
        IF    not ${res}
            # Start Screen Recording
            Log    检查can总线是否存在can消息:
            ${res}    check_received_messages    0    ${False}
            IF    $res == $True
                Log    25s后车机仍持续发出CAN消息    WARN
            ELSE
                Log    25s后车机未发出CAN消息    INFO
            END
            Run Keyword And Continue On Failure    Fail    车机未在35秒内睡眠
            ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    115
            IF    not ${res}
                # Stop Screen Recording
                # Pause Execution    请检查车机睡眠状态，按OK继续
                Run Keyword And Continue On Failure    Fail    150秒内车机未睡眠
                # Fail    150秒内车机未睡眠
            ELSE
            # Log    25秒未睡眠后开始录制5s视频，检测CAN总线是否存在信号
            # Sleep    5s
            # Stop Screen Recording
                ${35seconds_SleepCount}=    Evaluate    ${35seconds_SleepCount} + 1
                Run Keyword And Continue On Failure    Fail    车机第${35seconds_SleepCount}/${I}次35秒后睡眠
            END
        END
        Sleep    2s   #wait for MCU response
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
