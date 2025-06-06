*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Cluster
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

3.2 档位显示
    [Setup]    Start Capture Logs
    FOR    ${i}    IN RANGE    200
        Log    周期发送VCU_VhclActlGearPos为0x0
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    P
        Log    周期发送VCU_VhclActlGearPos为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    N
        Log    周期发送VCU_VhclActlGearPos为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    D
        Log    周期发送VCU_VhclActlGearPos为0x3
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}=    Find Target Image    ${Img_PP_Background}
        Should Be True    ${res}    
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    R
        Log    周期发送VCU_VhclActlGearPos为0x1
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Sleep    1s  
        ${res}=    Get Element Text    ${Txt_GearPosResId}
        Should Be Equal    ${res}    N
        ${res}=    Find Target Image    ${Img_PP_Background}
        Should Not Be True    ${res}  
    END
    [Teardown]    Stop Logcat
