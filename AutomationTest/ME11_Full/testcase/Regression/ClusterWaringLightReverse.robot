*** Settings ***
Documentation     仪表测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode Off
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      ClusterWaringLightReverse
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

3.4.1 驾驶模式-经济模式指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_VehActDrvMod1为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    1        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ECOMode}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

3.4.2 驾驶模式-AI模式指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_VehActDrvMod1为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    2        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AIMode}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

3.4.3 驾驶模式-自定义模式指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_VehActDrvMod1为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    3        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VehActDrvMod1    0        SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_SelfDefineMode}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.1 位置灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_PosLampSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_PosLampSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Should Not Be True    ${res}
    Log    周期发送BCM_PosLampSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_PosLampSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PosLamp}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.2 近光灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_LowBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Not Be True    ${res}
    Log    周期发送BCM_LowBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_LowBeamSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_LowBeam}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.3 远光灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_HighBeamSta为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Should Not Be True    ${res}
    Log    周期发送BCM_HighBeamSta为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_HighBeamSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_HighBeam}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.4 自动远近光灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送FCM_HMASts为0x3
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamBlue}
    Should Not Be True    ${res}
    Log    周期发送FCM_HMASts为0x2
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamGray}
    Should Not Be True    ${res}
    Log    周期发送FCM_HMASts为0x4
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    4    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Not Be True    ${res}
    Log    周期发送FCM_HMASts为0x0
    ${message}=    Generate Can Message By Signal Name    FCM_HMASts    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AutoHighBeamYellow}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.5 前雾灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_FogLampSta_Front为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Should Not Be True    ${res}
    Log    周期发送BCM_FogLampSta_Front为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Front    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_FrontFog}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.6 后雾灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_FogLampSta_Rear为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Rear    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Should Not Be True    ${res}
    Log    周期发送BCM_FogLampSta_Rear为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_FogLampSta_Rear    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_RearFog}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.1 左转向灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_TurnLampSta_Left为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.2 右转向灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_TurnLampSta_Right为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Right    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Right为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Right    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.7.3 危险报警灯状态指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_TurnLampSta_Left为0x1和BCM_TurnLampSta_Right为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    1    BCM_TurnLampSta_Right    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    Log    周期发送BCM_TurnLampSta_Left为0x0和BCM_TurnLampSta_Right为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_TurnLampSta_Left    0    BCM_TurnLampSta_Right    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_TurnLeft}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_TurnRight}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.8 P档故障灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VhclPGearError为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Should Not Be True    ${res}
    Log    周期发送VhclPGearError为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_VhclPGearError    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PGearError}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.9.1 主驾车门未关提醒指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FL为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FL为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
        Should Not Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FL为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FL    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_DrvDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.2 副驾车门未关提醒指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
        Should Not Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_FR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_FR    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PassDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.3 隔板门未关提示指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_RR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_RR为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
        Should Not Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_DoorAjarSta_RR为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_DoorAjarSta_RR    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_RRDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.9.4 后背门未关提醒指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${GearPos}    IN    0    1
        Log    P档和N档情况下，周期发送BCM_AjarSta_Trunk为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        Log    P档和N档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
    END
    FOR    ${GearPos}    IN    2    3
        Log    D档和R档情况下，周期发送BCM_AjarSta_Trunk为0x1
        ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    ${GearPos}    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
        Sleep    1s
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
        Should Not Be True    ${res}
        Log    D档和R档情况下，周期发送BCM_AjarSta_Trunk为0x0
        ${message}=    Generate Can Message By Signal Name    BCM_AjarSta_Trunk    0    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_DoorOpen}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_TrunkDoorOpen}
        Should Not Be True    ${res}
    END
    Log    还原档位为N档
    ${gearposmsg}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${gearposmsg[0]}    ${gearposmsg[1]}    ${gearposmsg[2]}
    [Teardown]    Stop Logcat

4.10 请将钥匙靠近点火线圈
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_IndicationKeyCloser为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_IndicationKeyCloser}
    Should Not Be True    ${res}
    Log    周期发送BCM_IndicationKeyCloser为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationKeyCloser    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_IndicationKeyCloser}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.11 提示请挂驻车档
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_IndicationShifttoNeutral为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Not Be True    ${res}
    Sleep    2s
    Log    周期发送BCM_IndicationShifttoNeutral为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_IndicationShifttoNeutral    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_IndicationShifttoNeutral}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.12 钥匙电量低
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_KeyLoBattLvlWarn为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_KeyLoBattLvlWarn}
    Should Not Be True    ${res}
    Log    周期发送BCM_KeyLoBattLvlWarn为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_KeyLoBattLvlWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_KeyLoBattLvlWarn}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.13 防盗认证未通过
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送INV_AntithftAuthRslt为0x1
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_AntithftAuthRslt}
    Should Not Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x0
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Should Not Be True    ${res}
    Log    周期发送INV_AntithftAuthRslt为0x2
    ${message}=    Generate Can Message By Signal Name    INV_AntithftAuthRslt    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_AntithftAuthRslt}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.14 钥匙离开车内警告
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_WarnKeyOutReminder为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnKeyOutReminder}
    Should Not Be True    ${res}
    Log    周期发送BCM_WarnKeyOutReminder为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnKeyOutReminder    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnKeyOutReminder}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.15 钥匙未找到
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_WarnNoKeyFound为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_WarnNoKeyFound}
    Should Be True    ${res}
    Log    周期发送BCM_WarnNoKeyFound为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_WarnNoKeyFound    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_WarnNoKeyFound}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
    
4.16 车内存在有效钥匙警告
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_AvaluebleKeyInCar为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    周期发送BCM_AvaluebleKeyInCar为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_AvaluebleKeyInCar}
    Should Be True    ${res}
    Log    周期发送BCM_AvaluebleKeyInCar为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_AvaluebleKeyInCar    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    3s
    ${res}=    Is Element Exist    ${Txt_AvaluebleKeyInCar}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
    
4.17 车窗初始化
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BCM_Pas_wdw_Init为0x0
    ${message}=    Generate Can Message By Signal Name    BCM_Pas_wdw_Init    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_Pas_wdw_Init}
    Should Not Be True    ${res}
    Sleep    3s
    Log    周期发送BCM_Pas_wdw_Init为0x1
    ${message}=    Generate Can Message By Signal Name    BCM_Pas_wdw_Init    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    ${res}=    Is Element Exist    ${Txt_Pas_wdw_Init}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
    
4.18 VCU信息提示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_InfoDisp为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x1}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x2}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x3
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x3}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x4
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    4    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x4}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x5
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    5    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x5}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x6
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    6    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x6}
    Should Not Be True    ${res}
    # Log    周期发送VCU_InfoDisp为0x7
    # ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    7    SysPwrMode=${False}
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    1s
    # Log    检查仪表显示
    # ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x7}
    # Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x8
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    8    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x8}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0x9
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    9    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0x9}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xA
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    10    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xA}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xB
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    11    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xB}
    Should Not Be True    ${res}
    # Log    周期发送VCU_InfoDisp为0xc
    # ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    12    SysPwrMode=${False}
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Sleep    1s
    # Log    检查仪表显示
    # ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xC}
    # Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xD
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    13    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xD}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xE
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    14    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xE}
    Should Not Be True    ${res}
    Log    周期发送VCU_InfoDisp为0xF
    ${message}=    Generate Can Message By Signal Name    VCU_InfoDisp    15    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log Image As Base64 With Style    ${srcimage}
    ${res}=    Is Element Exist    ${Txt_VCU_InfoDisp0xF}
    Should Not Be True    ${res}    
    [Teardown]    Stop Logcat
    
4.19 蓄电池充电指示灯（低压电池放电）
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_12VBatLowVolSta 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_12VBatLowVolSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_12VBatLowVolSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_12VBatLowVolSta0x1}
    Should Not Be True    ${res}
    Log    周期发送VCU_12VBatLowVolSta为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_12VBatLowVolSta    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_12VBatLowVolSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_12VBatLowVolSta0x2}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.20 车辆动力系统故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_PCUFailSta 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_PCUFailSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_PCUFailSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_PCUFailSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_PCUFailSta 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_PCUFailSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_PCUFailSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_PCUFailSta}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.21 动力系统Ready指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${var}    IN    1    3    0
        Log    周期发送VCU_PTActlOprtMode为0x2
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    2    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Should Not Be True    ${res}
        Log    周期发送VCU_PTActlOprtMode为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_PTActlOprtMode    ${var}    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_ReadyLamp}
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Logcat

4.22 电机故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${var}    IN    1    2    3    4
        Log    周期发送VCU_DrvMotorSta为0xFE
        ${message}=    Generate Can Message By Signal Name    VCU_DrvMotorSta    254    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_VCU_DrvMotorSta}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_VCU_DrvMotorSta}
        Should Not Be True    ${res}
        Log    周期发送VCU_PTActlOprtMode为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_DrvMotorSta    ${var}    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_VCU_DrvMotorSta}
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Logcat

4.23 定速巡航指示灯（低配）
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    FOR    ${var}    IN    4    5
        Log    周期发送VCU_CruiseCtrlSta为${var}
        ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    ${var}    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen}
        Should Not Be True    ${res}
    END
    Log    周期发送VCU_CruiseCtrlSta为0X3
    ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGray}
    Should Not Be True    ${res}
    Log    周期发送VCU_CruiseCtrlSta为0X0
    ${message}=    Generate Can Message By Signal Name    VCU_CruiseCtrlSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}    
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_VCU_CruiseCtrlStaGreen}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.25 跛行指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_LimpHomeSta 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_LimpHomeSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_LimpHomeSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_LimpHomeSta}
    Should Not Be True    ${res}
    Log    周期发送VCU_LimpHomeSta 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_LimpHomeSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_LimpHomeSta}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_LimpHomeSta}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.27 电机过热
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_MotorHighTempWrning 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_MotorHighTempWrning    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    Log    周期发送VCU_MotorHighTempWrning 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_MotorHighTempWrning    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    Log    周期发送VCU_MCUHighTempWrning 为0x0
    ${message}=    Generate Can Message By Signal Name    VCU_MCUHighTempWrning    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_MotorHighTempWrning}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_VCU_MCUHighTempWrning}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.28 陡坡缓降(HDC)工作及报警指示
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送VCU_HDCStatus 为0x2
    ${message}=    Generate Can Message By Signal Name    VCU_HDCStatus    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_HDCStatus}
    Should Not Be True    ${res}
    Log    周期发送VCU_HDCStatus 为0x1
    ${message}=    Generate Can Message By Signal Name    VCU_HDCStatus    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_VCU_HDCStatus}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.29 间接式胎压报警灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送TMPS_AbnmPrsrWarn 为0x0
    ${message}=    Generate Can Message By Signal Name    TMPS_AbnmPrsrWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarn2}
    Should Not Be True    ${res}
    Log    周期发送TMPS_AbnmPrsrWarn 为0x1
    ${message}=    Generate Can Message By Signal Name    TMPS_AbnmPrsrWarn    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_TMPS_AbnmPrsrWarn}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_TMPS_AbnmPrsrWarn2}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.30.1 主驾安全带未系报警指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    1    SRS_DrvSeatbeltBuckleValid    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1.5s
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_DrvSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_DrvSeatbeltBucklestatus    0    SRS_DrvSeatbeltBuckleValid    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1.5s
    ${res}    Find Target Image    ${Img_DrvSeatBelt}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.30.2 副驾安全带未系报警指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    设置表显车速小于5
    ${i}=    Evaluate    random.randint(0,69)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    Log    设置表显车速大于等于5
    ${i}=    Evaluate    random.randint(70,3537)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    0    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_PassSeatbeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_PassSeatbeltBucklestatus    1    SRS_PassSeatbeltBuckleValid    1    SRS_PassSeatOccupantSensorSts    2    SRS_MidSeatOccupantSensorSts    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PassSeatBelt}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.30.3 中间座位安全带未系报警指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    设置表显车速小于5
    ${i}=    Evaluate    random.randint(0,69)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    1    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    设置表显车速大于等于5
    ${i}=    Evaluate    random.randint(70,3537)    random
    ${speedvalue}=    Evaluate    0.05625*${i}   
    ${vspeedmsg}=    Generate Can Message By Signal Name    ESC_VehicleSpeed    ${speedvalue}    ESC_VehicleSpeedV    1
    Send Tsmaster Can Message Cyclic    ${vspeedmsg[0]}    ${vspeedmsg[1]}    ${vspeedmsg[2]}
    Sleep    1s
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    1    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    0    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x1
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1   SRS_MidSeatOccupantSensorSts    1    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    Log    周期发送SRS_MidSeatBeltBucklestatus为0x0
    ${message}=    Generate Can Message By Signal Name    SRS_MidSeatBeltBucklestatus    0    SRS_MidSeatBeltBuckleValid    1    SRS_MidSeatOccupantSensorSts    2    SRS_PassSeatOccupantSensorSts    1
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_MidSeatBelt}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
4.31 安全气囊报警灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送SRS_AirbagWarningLampSts,SRS_PassengerAirbagSta_Rsvr为0x1,0x0
    ${message}=    Generate Can Message By Signal Name    SRS_AirbagWarningLampSts    1    SRS_PassengerAirbagSta_Rsvr    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_SRS_AirbagWarningLampSts}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_SRS_PassengerAirbagSta_Rsvr}
    Should Not Be True    ${res}
    Log    周期发送SRS_AirbagWarningLampSts,SRS_PassengerAirbagSta_Rsvr为0x0,0x1
    ${message}=    Generate Can Message By Signal Name    SRS_AirbagWarningLampSts    0    SRS_PassengerAirbagSta_Rsvr    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_SRS_AirbagWarningLampSts}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_SRS_PassengerAirbagSta_Rsvr}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat
   
4.32 低速行人警示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送AVAS_State 为0x1
    ${message}=    Generate Can Message By Signal Name    AVAS_State    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_AVAS_State}
    Should Not Be True    ${res}
    Log    周期发送AVAS_State 为0x0
    ${message}=    Generate Can Message By Signal Name    AVAS_State    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_AVAS_State}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.33 绝缘故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    该功能在KL15 OFF/ON条件下工作。
    Log    周期发送BMS_InsulationWrningDistgsh 为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Not Be True    ${res}
    Log    周期发送BMS_InsulationWrningDistgsh 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X1}
    Should Be True    ${res}
    Log    周期发送BMS_InsulationWrningDistgsh 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_InsulationWrningDistgsh    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X2}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失亮灯无文本提示
    ${res}    Find Target Image    ${Img_BMS_InsulationWrningDistgsh}
    Should Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_BMS_InsulationWrningDistgsh0X2}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.34 动力电池切断指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BMS_PwrTrainConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}
    Should Not Be True    ${res}
    Log    周期发送BMS_PwrTrainConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_PwrTrainDisconnect}    0.92
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_PowerBattDisconn}
    Should Not Be True    ${res}
    ${message}=    Generate Can Message By Signal Name    BMS_PwrTrainConnectSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    [Teardown]    Stop Logcat

4.35 动力电池故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BMS_SysFailSta为0x2或者0x3
    FOR    ${var}    IN    2    3
        ${message}=    Generate Can Message By Signal Name    BMS_SysFailSta    ${var}    BMS_PwrTrainConnectSta    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_BatteryFault}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PowerBattFault}
        Should Not Be True    ${res}
        Log    周期发送BMS_SysFailSta为0x0
        ${message}=    Generate Can Message By Signal Name    BMS_SysFailSta    0    BMS_PwrTrainConnectSta    1    SysPwrMode=${False}
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查仪表显示
        Sleep    1s
        ${res}    Find Target Image    ${Img_BatteryFault}
        Should Not Be True    ${res}
        ${res}=    Is Element Exist    ${Txt_PowerBattFault}
        Should Not Be True    ${res}
    END
    [Teardown]    Stop Logcat

4.36 热失控故障指示灯
    [Setup]    Start Capture Logs
    Log    该功能在KL15 OFF/ON条件下工作
    Clear ACC System Fault
    Log    周期发送BMS_ThermalrunawayWrn 为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Not Be True    ${res}
    Log    周期发送BMS_ThermalrunawayWrn 为0x2
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Not Be True    ${res}
    Log    周期发送BMS_ThermalrunawayWrn 为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_ThermalrunawayWrn    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Be True    ${res}
    ${res}=    Text Matchs    ${Txt_BMS_ThermalrunawayWrn}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失亮灯无文本
    ${res}    Find Target Image    ${Img_BMS_ThermalrunawayWrn}
    Should Be True    ${res}
    ${res}=    Text Matchs    ${Txt_BMS_ThermalrunawayWrn}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.37.1 交流充电枪连接指示灯
    [Setup]    Start Capture Logs
    Log    该功能在KL15 OFF/ON条件下工作。
    Clear ACC System Fault
    Log    周期发送IPU_OBC_InletConnctSta为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    Log    周期发送IPU_OBC_InletConnctSta为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_InletConnctSta    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失不显示
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.37.2 直流充电枪连接指示灯
    [Setup]    Start Capture Logs
    Log    该功能在KL15 OFF/ON条件下工作。
    Clear ACC System Fault
    Log    周期发送BMS_DCS_InletConnectSta为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    Log    周期发送BMS_DCS_InletConnectSta为0x1
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_InletConnectSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失不显示
    ${res}    Find Target Image    ${Img_ChargeCable}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.38 动力蓄电池低荷电状态指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送BMS_BatSOC_Rpt大于10%
    ${value}=    Evaluate    random.uniform(10.1,100.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    ${value}    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Should Not Be True    ${res}
    Log    周期发送BMS_BatSOC_Rpt小于等于10%
    ${value}=    Evaluate    random.uniform(0.1,10.0)    random
    ${message}=    Generate Can Message By Signal Name    BMS_BatSOC_Rpt    10    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_BatteryLow}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.39.1 制动系统故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送ESC_HMI_WarningOn 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送ESC_HMI_WarningOn 为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    1    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Not Be True    ${res}
    ${res}    Is Element Exist    ${Txt_ESC_HMI_WarningOn0x1}
    Should Not Be True    ${res}
    Log    周期发送ESC_HMI_WarningOn 为0x2
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    2    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    ${res}    Is Element Exist    ${Txt_ESC_HMI_WarningOn0x2}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.39.2 制动系统故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送ESC_EBDFailed 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送ESC_EBDFailed 为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    ${res}    Is Element Exist    ${Txt_ESC_HMI_WarningOn0x1}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.39.3 制动系统故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    1    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x3
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    3    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnYellow}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.39.4 制动系统故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送EHB_BrakeLiquidLevelWarn 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_WarnLampSta 为 0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_WarnLampSta    0    EHB_BrakeLiquidLevelWarn    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_HMI_WarningOnRed}
    Should Not Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EHB_BrakeLiquidLevelWarn}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.40 AutoHold指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送EHB_AVHLampReq 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReq}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReq}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x2
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReqGreen}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHLampReq 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_AVHLampReq    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHLampReqGreen}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.41 自动驻车故障指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送EHB_AVHDispMSG 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x2
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Text Matchs   ${Txt_EHB_AVHDispMSG0X2}
    Should Not Be True    ${res}
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Not Be True    ${res}
    Log    周期发送EHB_AVHDispMSG 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_AVHDispMSG    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_AVHDispMSG}
    Should Not Be True    ${res}
    ${res}    Text Matchs   ${Txt_EHB_AVHDispMSG0X3}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.42 驻车指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送EHB_EPB_ParkLampSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_ParkLampSta 为0x1
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    Log    周期发送EHB_EPB_ParkLampSta 为0x3
    ${message}=    Generate Can Message By Signal Name    EHB_EPB_ParkLampSta    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EHB_EPB_ParkLampSta}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.43 ABS故障灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送ESC_ABSFailed 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ABSFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_ABSFailed}
    Should Not Be True    ${res}
    Log    周期发送ESC_ABSFailed 为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ABSFailed    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_ABSFailed}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat


4.44 ESC工作指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送ESC_TCSActiveSta,ESC_ESPActiveSta,ESC_ESCorTCSFailed为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    0    ESC_ESPActiveSta    0    ESC_ESCorTCSFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}    0.94
    Should Not Be True    ${res}
    #暂无法获取闪烁元素
    # Log    周期发送ESC_TCSActiveSta,0x1,ESC_ESPActiveSta,ESC_ESCorTCSFailed为0x0
    # ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    1    ESC_ESPActiveSta    0    ESC_ESCorTCSFailed    0    SysPwrMode=${False}
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Log    检查仪表显示
    # Sleep    1s
    # ${res}    WAIT FOR ELEMENT APPER    ${BLK_ESCFault}
    # Should Not Be True    ${res}
    # Log    周期发送ESC_TCSActiveSta,ESC_ESPActiveSta,0x1,ESC_ESCorTCSFailed为0x0
    # ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    0    ESC_ESPActiveSta    1    ESC_ESCorTCSFailed    0    SysPwrMode=${False}
    # Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    # Log    检查仪表显示
    # Sleep    1s
    # ${res}    WAIT FOR ELEMENT APPER    ${BLK_ESCFault}
    # Should Not Be True    ${res}
    Log    周期发送ESC_TCSActiveSta,ESC_ESPActiveSta,0x0,ESC_ESCorTCSFailed,0x1
    ${message}=    Generate Can Message By Signal Name    ESC_TCSActiveSta    0    ESC_ESPActiveSta    0    ESC_ESCorTCSFailed    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCFault}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.45 ESC关闭指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送ESC_ESCDisable为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Should Not Be True    ${res}
    Log    周期发送VCU_VehActDrvMod1为0x0
    ${message}=    Generate Can Message By Signal Name    ESC_ESCDisable    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_ESCOff}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.46 电子助力转向系统（EPS）故障报警灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    ${message}=    Generate Can Message By Signal Name    ESC_HMI_WarningOn    0    ESC_EBDFailed    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送EPS_FaultLvl 为 0x0
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x1
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EPS_Fault}
    Should Not Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x2
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    ${res}    Is Element Exist   ${Txt_EPS_Fault}
    Should Not Be True    ${res}
    Log    周期发送EPS_FaultLvl 为0x3
    ${message}=    Generate Can Message By Signal Name    EPS_FaultLvl    3    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_EPS_Fault}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.47 防侧翻（RMI）状态指示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送ESC_RMIActiveSta 为 0x0
    ${message}=    Generate Can Message By Signal Name    ESC_RMIActiveSta    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_RMIActiveSta}
    Should Not Be True    ${res}
    Log    周期发送ESC_RMIActiveSta 为0x1
    ${message}=    Generate Can Message By Signal Name    ESC_RMIActiveSta    1    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Sleep    1s
    Log    检查仪表显示
    ${res}    Find Target Image    ${Img_ESC_RMIActiveSta}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat


4.50.1 交流充电状态指示灯
    [Setup]    Start Capture Logs
    Log    该功能在电源状态 OFF/ON条件下工作。
    Clear ACC System Fault
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Not Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x2
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    2    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失不显示
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.50.2 直流充电状态指示灯
    [Setup]    Start Capture Logs
    Log    该功能在电源状态 OFF/ON条件下工作。
    Clear ACC System Fault
    Log    周期发送BMS_DCS_ActOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Not Be True    ${res}
    Log    周期发送BMS_DCS_ActOprtMode为0x5
    ${message}=    Generate Can Message By Signal Name    BMS_DCS_ActOprtMode    5    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_Charging}
    Should Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Be True    ${res}
    Delete Last Cyclic Can Message
    Sleep    2
    Log    信号消失不显示
    ${res}    Find Target Image    ${Img_Charging}
    Should Not Be True    ${res}
    ${res}=    Get Element Text And Match   ${Img_Charg_State_Main_view_Id}    ${Txt_Charging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

4.50.3 V2L放电状态提示灯
    [Setup]    Start Capture Logs
    Clear ACC System Fault
    Log    周期发送IPU_OBC_ActlOprtMode为0x8
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    8    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Not Be True    ${res}
    Log    周期发送IPU_OBC_ActlOprtMode为0x0
    ${message}=    Generate Can Message By Signal Name    IPU_OBC_ActlOprtMode    0    SysPwrMode=${False}
    Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查仪表显示
    Sleep    1s
    ${res}    Find Target Image    ${Img_V2LDischarging}
    Should Not Be True    ${res}
    ${res}=    Is Element Exist    ${Txt_V2LDischarging}
    Should Not Be True    ${res}
    [Teardown]    Stop Logcat

