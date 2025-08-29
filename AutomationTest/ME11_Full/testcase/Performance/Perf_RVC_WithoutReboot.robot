*** Settings ***
Documentation     倒车影像压力测试-无重启
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Perf_RVC_WithoutReboot
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library    DateTime

*** Test Cases ***

1.反复切换R-N档并检查RVC界面
    [Setup]    Start Capture Logs
    Start Capture Serial Logs
    Open Webcamera    0
    FOR    ${i}    IN RANGE    3600
        # 5S /次 ，3600次约耗时5h
        Log    周期发送VCU_VhclActlGearPos为N
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s
        
        Log    检查仪表显示挡位
        ${res}       Get Element Text    ${Txt_GearPosResId}
        Should Be Equal As Strings    ${res}    N

        
        Log    周期发送VCU_VhclActlGearPos为R
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        ${current_datetime}=    Get Current Date
        Sleep    3s
        
        ${res}       Find Target Image Via Camera    ${Img_EV48_RVC}
        IF    not ${res}
            ${res}=    start_camera_record    30
            Log  <video controls src=${res} width="1280" height="720"></video>  HTML
            Send Email     ev48第${i}次唤醒后倒车影像异常    倒车信号发送时间戳：${current_datetime};\n倒车影像现场视频已保存：${res}
            # Run Keyword And Continue On Failure    Fail    倒車影像異常
            # Pause Execution    倒车影像在3次检测后失败，请检查倒车影像当前状态，按OK继续
            Fail    倒車影像異常
        END
    END
    [Teardown]   Stop All Signals And Stop Logcat And Close Serial Webcamera
