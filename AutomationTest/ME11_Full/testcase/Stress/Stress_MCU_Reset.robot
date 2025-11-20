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
    RelaySerial.Switch Relay On
    Sleep    3
    FOR    ${I}    IN RANGE    50  
        ${sleep_time}=    Evaluate    random.randint(5,15)

        Log    执行第${I+1}次蓄电池断电
        RelaySerial.Switch Relay Off
        Sleep    ${sleep_time}  
        Log    读取MCU 电压 PowerState 1 x.xxx V
        ${res} =     MCUSerial.read_serial_and_get_MCU_PowerState    1    10
        IF    ${res}<5.0
            RelaySerial.Switch Relay On
            Sleep    300s
            Log    执行第${I+1}次蓄电池断电
            RelaySerial.Switch Relay Off
            Sleep    ${sleep_time}  
            Log    读取MCU 电压 PowerState 1 x.xxx V
            ${res} =     MCUSerial.read_serial_and_get_MCU_PowerState    1    10
            IF    ${res}<5.0
                Fail    蓄电池充电300s后，小电池电压仍低于5v，无法继续测试
            END
        END

        Log    执行第${I+1}次蓄电池上电
        RelaySerial.Switch Relay On

        Log    检查MCU串口以确认是否重启
        ${res} =     MCUSerial.read_serial_and_find_target    FreeRTOS CLI.    25
        IF    not ${res}
            Fail    蓄电池连接后，车机未成功重启
        END
        Sleep    20s
        Log    检查屏幕
        ${res}       Find Target Image Via Camera    ${Img_EV48_StartUp_Animation}
        IF    not ${res}
            Fail    未能捕获到重启动画
            # Pause Execution    请检查倒车影像当前状态，按OK继续
            # Fail    倒車影像異常
        END
        Sleep    40s
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
