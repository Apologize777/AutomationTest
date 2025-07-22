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
    Open Webcamera    1
    ${35seconds_SleepCount}=    Set Variable    0
    FOR    ${I}    IN RANGE    2000
        Log    执行第${I}次唤醒,大约90次/小时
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
        Sleep    1
        # Log    唤醒后尝试连接WIFI Adb
        # Connect ADB By WIFI

        Log    周期发送VCU_VhclActlGearPos为D
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s

        Log    周期发送spd
        ${message}=    Generate Can Message By Signal Name    VCU_VehicleSpd    180
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        
        Log    检查仪表显示
        ${res}       Find Target Image Via Camera    ${Img_EV48_GearD}
        IF    ${res} != $True
            Run Keyword And Continue On Failure    Fail    D Gear position Failer
        END
        Log    周期发送VCU_VhclActlGearPos为0x3
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    3s
        ${res}       Find Target Image Via Camera    ${Img_EV48_RVD}
        IF    not ${res}
            # Connect ADB By WIFI
            Pause Execution    请检查倒车影像当前状态，按OK继续
            # Run Keyword And Continue On Failure    Fail    倒車影像異常
            Fail    倒車影像異常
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
        Log    车机应在35s内sleep
        # Sleep    30s
        ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    35
        IF    not ${res}
            ${res} =     SOCSerial.read_serial_and_find_target     abcdeghINFO    115
            Start Screen Recording
            IF    not ${res}
                Stop Screen Recording
                Pause Execution    请检查车机睡眠状态，按OK继续
                Fail    150秒内车机未休眠
            ELSE
                ${35seconds_SleepCount}=    Set Variable    ${35seconds_SleepCount} + 1
                Log    车机第${35seconds_SleepCount}/${I}次35秒后休眠
                Stop Screen Recording
            END
        END
        # Run Keyword And Continue On Failure    Should Be True   ${res}    35 秒内车机未休眠
        Sleep    5s   #wait for MCU response
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
