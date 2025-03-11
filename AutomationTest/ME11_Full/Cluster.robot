*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Cluster
Resource          resources/CommonUsed.robot
Resource          resources/CanCommunication.robot

*** Test Cases ***
4.1 位置灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_PosLampSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_PosLampSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_PosLampSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_PosLampSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.2 近光灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_LowBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_LowBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.3 远光灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_HighBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_HighBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.4 自动远近光灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送FCM_HMASts为0x3
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamBlue}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送FCM_HMASts为0x2
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamGray}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送FCM_HMASts为0x4
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    4
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送FCM_HMASts为0x0
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.5 前雾灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_FogLampSta_Front为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_FogLampSta_Front为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.6 后雾灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_FogLampSta_Rear为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Rear    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_FogLampSta_Rear为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Rear    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.1 左转向灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_TurnLampSta_Left为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.2 右转向灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_TurnLampSta_Right为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Right    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Right为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Right    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.3 危险报警灯状态指示
    [Setup]    Start Capture Logs
    Log    周期发送BCM_TurnLampSta_Left为0x1和BCM_TurnLampSta_Right为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    1    BCM_TurnLampSta_Right    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x0和BCM_TurnLampSta_Right为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    0    BCM_TurnLampSta_Right    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.8 P档故障灯
    [Setup]    Start Capture Logs
    Log    周期发送VhclPGearError为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送VhclPGearError为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.9.1 主驾车门未关提醒指示灯
    [Setup]    Start Capture Logs
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FL为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FL为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
        Should Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.2 副驾车门未关提醒指示灯
    [Setup]    Start Capture Logs
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
        Should Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.3 隔板门未关提示指示灯
    [Setup]    Start Capture Logs
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_RR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_RR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
        Should Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.4 后背门未关提醒指示灯
    [Setup]    Start Capture Logs
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_AjarSta_Trunk为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_AjarSta_Trunk为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
        Should Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.10 请将钥匙靠近点火线圈
    [Setup]    Start Capture Logs
    Log    周期发送BCM_IndicationKeyCloser为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_IndicationKeyCloser}
    Should Be True    ${res}
    Log    周期发送BCM_IndicationKeyCloser为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.11 提示请挂驻车档
    [Setup]    Start Capture Logs
    Log    周期发送BCM_IndicationShifttoNeutral为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Be True    ${res}
    Sleep    2s
    Log    周期发送BCM_IndicationShifttoNeutral为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.12 钥匙电量低
    [Setup]    Start Capture Logs
    Log    周期发送BCM_KeyLoBattLvlWarn为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_KeyLoBattLvlWarn}
    Should Be True    ${res}
    Log    周期发送BCM_KeyLoBattLvlWarn为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.13 防盗认证未通过
    [Setup]    Start Capture Logs
    Log    周期发送INV_AntithftAuthRslt为0x1
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_AntithftAuthRslt}
    Should Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x0
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x2
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.14 钥匙离开车内警告
    [Setup]    Start Capture Logs
    Log    周期发送BCM_WarnKeyOutReminder为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnKeyOutReminder}
    Should Be True    ${res}
    Log    周期发送BCM_WarnKeyOutReminder为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.15 钥匙未找到
    [Setup]    Start Capture Logs
    Log    周期发送BCM_WarnNoKeyFound为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnNoKeyFound}
    Should Be True    ${res}
    Log    周期发送BCM_WarnNoKeyFound为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.30.1 主驾安全带未系报警指示灯
    [Setup]    Start Capture Logs
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    1    SRS_DrvSeatbeltBuckleValid    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1.5s
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    0    SRS_DrvSeatbeltBuckleValid    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1.5s
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    [Teardown]    Stop Logcat

4.30.2 副驾安全带未系报警指示灯
    [Setup]    Start Capture Logs
    Log    设置车速ESC_VehicleSpeed小于5
    ${speedvalue}=    Evaluate    random.randint(0,5)    random
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    设置车速ESC_VehicleSpeed大于等于5
    ${speedvalue}=    Evaluate    random.randint(5,199)    random
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.37.1 交流充电枪连接指示灯
    [Setup]    Start Capture Logs
    Log    周期发送IPU_OBC_InletConnctSta为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送IPU_OBC_InletConnctSta为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.37.2 直流充电枪连接指示灯
    [Setup]    Start Capture Logs
    Log    周期发送BMS_DCS_InletConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送BMS_DCS_InletConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.50.1 交流充电状态指示灯
    [Setup]    Start Capture Logs
    Log    周期发送IPU_OBC_ActlOprtMode为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.50.2 直流充电状态指示灯
    [Setup]    Start Capture Logs
    Log    周期发送BMS_DCS_ActOprtMode为0x5
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Be True    ${res}
    Log    周期发送BMS_DCS_ActOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_Charging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.50.3 V2L放电状态提示灯
    [Setup]    Start Capture Logs
    Log    周期发送IPU_OBC_ActlOprtMode为0x8
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    8
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

5.1 充电剩余时间（BMS）
    [Setup]    Start Capture Logs
    Log    周期发送BMS_DC_AC_RemChrgTime为1~4095分钟中间的一个数
    ${value}=    Evaluate    random.randint(1,4095)    random
    ${hours}=    Evaluate    str(${value} // 60)
    ${mins}=    Evaluate    str(${value} % 60)
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    ${value}    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Get Element Text    ${Txt_RemChrgHourResId}
    ${res2}=    Get Element Text    ${Txt_RemChrgMinResId}
    Should Be Equal    ${res1}    ${hours}
    Should Be Equal    ${res2}    ${mins}
    Log    周期发送BMS_DC_AC_RemChrgTime为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0    BMS_DCS_InletConnectSta    1    BMS_DCS_ActOprtMode    5
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Get Element Text    ${Txt_RemChrgHourResId}
    ${res2}=    Get Element Text    ${Txt_RemChrgMinResId}
    Should Be Equal    ${res1}    0
    Should Be Equal    ${res2}    0
    ${message}=    Generate Can Message By Signal Name    BMS_DC_AC_RemChrgTime    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    [Teardown]    Stop Logcat

3.11.1 充电电流（BMS）
    [Setup]    Start Capture Logs
    Log    仪表切换到动力电池页，周期发送BMS_ActlExchgCurnt为30A
    Swipe Cluster View To Last Page
    ${value}=    Evaluate    random.uniform(-1000.0,1000.0)    random
    ${dispval}=    Evaluate    str(round(${value}))
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_BattCurResId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送BMS_ActlExchgCurnt为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_ActlExchgCurnt    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_BattCurResId}
    Should Be Equal    ${res}    0A
    [Teardown]    Stop Logcat

3.11.2 充电电压（BMS）
    [Setup]    Start Capture Logs
    Log    仪表切换到动力电池页，周期发送BMS_HVBatActlVoltage为220V
    Swipe Cluster View To Last Page
    ${value}=    Evaluate    random.uniform(0.1,1000.0)    random
    ${dispval}=    Evaluate    str(int(${value}))
    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    ${value}    BMS_HVBatActlVoltageV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_BattVolResId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送BMS_HVBatActlVoltage为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_HVBatActlVoltage    0    BMS_HVBatActlVoltageV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_BattVolResId}
    Should Be Equal    ${res}    0V
    [Teardown]    Stop Logcat

4.38 动力蓄电池低荷电状态警告
    [Setup]    Start Capture Logs
    Log    周期发送BMS_BatSOC_Rpt大于10%
    ${value}=    Evaluate    random.uniform(10.1,100.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送BMS_BatSOC_Rpt小于等于10%
    ${value}=    Evaluate    random.uniform(0.1,10.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    10
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    [Teardown]    Stop Logcat

4.34 动力电池切断指示灯
    [Setup]    Start Capture Logs
    Log    周期发送BMS_PwrTrainConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送BMS_PwrTrainConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}    0.92
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_PowerBattDisconn}
    Should Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    [Teardown]    Stop Logcat

4.35 动力电池故障指示灯
    [Setup]    Start Capture Logs
    Log    周期发送BMS_SysFailSta为0x2或者0x3
    FOR    ${var}    IN    2    3
        ${message}=    Generate Can Message By Signal Name    BMS_SysFailSta    ${var}    BMS_PwrTrainConnectSta    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_BatteryFault}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PowerBattFault}
        Should Be True    ${res}
        Log    周期发送BMS_SysFailSta为0x0
        ${message}=    Generate Can Message By Signal Name    BMS_SysFailSta    0    BMS_PwrTrainConnectSta    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_BatteryFault}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PowerBattFault}
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Logcat

4.19 12V蓄电池故障报警灯
    [Setup]    Start Capture Logs
    Log    周期发送VCU_12VBatLowVolSta为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_12VBatLowVolSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    FOR    ${var}    IN    1    2
        ${message}=    Generate Can Message By Signal Name    VCU_12VBatLowVolSta    ${var}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_12VBattLow}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        IF    ${var}==2
            ${res}=    Is Element Exist    ${Txt_12VBattSOHWarn}
            Should Be True    ${res}
        END
        Log    周期发送BMS_SysFailSta为0x0
        ${message}=    Generate Can Message By Signal Name    VCU_12VBatLowVolSta    0
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_BatteryFault}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
        IF    ${var}==2
            ${res}=    Is Element Exist    ${Txt_12VBattSOHWarn}
            Should Not Be True    ${res}
        END
    END
    [Teardown]    Stop Logcat

4.21 动力系统Ready指示灯
    [Setup]    Start Capture Logs
    FOR    ${var}    IN    1    3    0
        Log    周期发送VCU_PTActlOprtMode为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    2
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Be True    ${res}
        Log    周期发送VCU_PTActlOprtMode为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    ${var}
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    <img src=${tarimage}>    HTML
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Logcat

3.10.1 平均能耗
    [Setup]    Start Capture Logs
    Log    仪表切换到平均能耗页，周期发送VCU_VhclPwrCnsmpAvrg为0.1~51.1中的一个值
    Swipe Cluster View To First Page
    Sleep    0.5s
    ${value}=    Evaluate    random.uniform(0.1,51.1)    random
    ${dispval}=    Evaluate    '{:.1f}'.format(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_AvgPowerConsResId}
    Should Be Equal    ${res}    ${dispval}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPwrCnsmpAvrg    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_AvgPowerConsResId}
    Should Be Equal    ${res}    0.0
    [Teardown]    Stop Logcat

3.10.2 瞬时能耗
    [Setup]    Start Capture Logs
    Log    仪表切换到瞬时能耗页，周期发送VCU_VhclActlCnsmPwr为-51.1~51.1中的一个值
    ${res}=    Is Element Exist    ${Txt_ActPowerConsume}
    IF    ${res}==${False}
        Swipe Cluster View To First Page
        Swipe Coordinates    294    563    0    563
        Sleep    0.5s
    END
    ${value}=    Evaluate    random.uniform(-51.1,51.1)    random
    ${dispval}=    Evaluate    '{:.1f}'.format(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlCnsmPwr    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_ActPowerConsResId}
    Should Be Equal    ${res}    ${dispval}
    Log    周期发送VCU_VhclPwrCnsmpAvrg为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlCnsmPwr    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_ActPowerConsResId}
    Should Be Equal    ${res}    0.0
    [Teardown]    Stop Logcat

3.4.1 驾驶模式-经济模式指示灯
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VehActDrvMod1为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

3.4.2 驾驶模式-AI模式指示灯
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VehActDrvMod1为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

3.4.3 驾驶模式-自定义模式指示灯
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.44 ESC工作指示灯
    [Setup]    Start Capture Logs
    Log    周期发送ESC_TCSActiveSta为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    0.94
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送ESC_TCSActiveSta为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送ESC_ESPActiveSta为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_ESPActiveSta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    0.94
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送ESC_ESPActiveSta为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ESPActiveSta    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    Log    周期发送ESC_ESCorTCSFailed为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_ESCorTCSFailed    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送ESC_ESCorTCSFailed为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ESCorTCSFailed    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.45 ESC关闭指示灯
    [Setup]    Start Capture Logs
    Log    周期发送ESC_ESCDisable为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    0
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

3.1 车速显示
    [Setup]    Start Capture Logs
    Log    设置车速ESC_VehicleSpeed在0~199km/h之间
    ${value}=    Evaluate    random.randint(0,199)    random
    IF    ${value}<5
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025))    math
    ELSE IF    ${value}>=5 and ${value}<10
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 0.5))    math
    ELSE IF    ${value}>=10 and ${value}<15
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 1))    math
    ELSE
        ${dispval}=    Evaluate    str(math.ceil(${value} * 1.025 + 1.25))    math
    END
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${value}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_VehSpeedResId}
    Should Be Equal    ${res}    ${dispval}
    Log    设置车速ESC_VehicleSpeed为200
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    200    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_VehSpeedResId}
    Should Be Equal    ${res}    199
    [Teardown]    Stop Logcat

3.9 驱动能力和回收能力（功率表）显示
    [Setup]    Start Capture Logs
    Log    周期发送VCU_MotorActualPowerType为0x0并设置实际和后备驱动功率的值
    ${actvalue}=    Evaluate    random.uniform(0.1,204.6)    random
    ${resvalue}=    Evaluate    random.uniform(0.1,409.2)    random
    ${per}=    Evaluate    str(int(${actvalue} / (${actvalue} + ${resvalue}) * 100))
    ${message}=    Generate Can Message By Signal Name    VCU_MotorActualPowerType    0    VCU_MotorActualPower    ${actvalue}    VCU_ReservePower    ${resvalue}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_ActualPowerResId}
    Should Be Equal    ${res}    ${per}
    Log    周期发送VCU_MotorActualPowerType为0x1并设置实际和后备回收功率的值
    ${actvalue}=    Evaluate    random.uniform(0.1,204.6)    random
    ${resvalue}=    Evaluate    random.uniform(0.1,409.2)    random
    ${per}=    Evaluate    str(int(${actvalue} / (${actvalue} + ${resvalue}) * 100))
    ${message}=    Generate Can Message By Signal Name    VCU_MotorActualPowerType    1    VCU_MotorActualPower    ${actvalue}    VCU_ReservePower    ${resvalue}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_ReservePowerResId}
    Should Be Equal    ${res}    ${per}
    [Teardown]    Stop Logcat

3.2 档位显示
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VhclActlGearPos为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    0    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    P
    Log    周期发送VCU_VhclActlGearPos为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    N
    Log    周期发送VCU_VhclActlGearPos为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    D
    Log    周期发送VCU_VhclActlGearPos为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_GearPosResId}
    Should Be Equal    ${res}    R
    Log    周期发送VCU_VhclActlGearPos为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    [Teardown]    Stop Logcat

3.3 总里程（ODO）
    [Setup]    Start Capture Logs
    Log    仪表切换到总里程页，设置车速ESC_VehicleSpeed为120km/h
    Swipe Cluster View To First Page
    Sleep    1s
    ${oldodoval}=    Get Element Text    ${Txt_OdoMileResId}
    ${speed}=    Evaluate    str(math.ceil(120 * 1.025 + 1.25))    math
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speed}    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待30s后，检查仪表显示
    Sleep    30s
    ${newodoval}=    Evaluate    str(int(${oldodoval}) + 1)
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal    ${res}    ${newodoval}
    Log    设置车速ESC_VehicleSpeed为0km/h
    ${message}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    0    ESC_VehicleSpeedV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    等待30s后，检查仪表显示
    Sleep    30s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_OdoMileResId}
    Should Be Equal    ${res}    ${newodoval}
    [Teardown]    Stop Logcat

2.1.2.4 SystemUI_状态栏_车外温度
    [Setup]    Start Capture Logs
    ${res}=    Get Element Text    ${Txt_OutDoorTempResId}
    Should Contain    ${res}    --
    Log    周期发送AC_EnvirTemp在-40~87.5之间
    ${value}=    Evaluate    random.uniform(-40.0,87.5)    random
    ${dispval}=    Evaluate    str(round(${value} * 2) / 2)
    ${message}=    Generate Can Message By Signal Name    AC_EnvirTemp    ${value}    AC_EnvirTempV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_OutDoorTempResId}
    Should Contain    ${res}    ${dispval}
    Log    周期发送AC_EnvirTemp为0
    ${message}=    Generate Can Message By Signal Name    AC_EnvirTemp    0    AC_EnvirTempV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_OutDoorTempResId}
    Should Contain    ${res}    0.0
    [Teardown]    Stop Logcat

3.7 状态栏_剩余电量
    [Setup]    Start Capture Logs
    Log    周期发送BMS_BatSOC_Rpt大于50
    ${value}=    Evaluate    random.randint(51,100)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLevGreen}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt大于20小于等于50
    ${value}=    Evaluate    random.randint(21,50)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLevYellow}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送BMS_BatSOC_Rpt小于等于20
    ${value}=    Evaluate    random.randint(0,20)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLevRed}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    Log    <img src=${tarimage}>    HTML
    Should Be True    ${res}
    ${res}=    Get Element Text    ${Txt_StatusBatResId}
    Should Be Equal    ${res}    ${disval}
    [Teardown]    Stop Logcat

3.8 状态栏_续航里程
    [Setup]    Start Capture Logs
    Log    周期发送VCU_DrvRangeDistEst在1~1023之间
    ${value}=    Evaluate    random.randint(1,1023)    random
    ${disval}=    Evaluate    str(${value})
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    ${value}    VCU_DrvRangeDistEstV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    ${disval}
    Log    周期发送VCU_DrvRangeDistEst为0
    ${message}=    Generate Can Message By Signal Name    VCU_DrvRangeDistEst    0    VCU_DrvRangeDistEstV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查状态栏显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res}=    Get Element Text    ${Txt_StatusMilResId}
    Should Be Equal    ${res}    0
    [Teardown]    Stop Logcat
