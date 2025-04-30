*** Settings ***
Documentation     PP(泊车辅助系统)测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      PP
Resource          ../resources/robot_src/CommonUsed.robot
Resource          ../resources/robot_src/CanCommunication.robot

*** Test Cases ***
3.1.1 进入PP界面-R档
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VhclActlGearPos为0x3(R档)
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Log    R档倒车视频显示时点击dock栏图标不能打开对应页面
    Click Element    ${Btn_AppResId}
    ${res}=    Is Element Exist    ${Txt_SysSettings}
    Should Not Be True    ${res}
    Log    周期发送VCU_VhclActlGearPos为0x1(N档)
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    1    VCU_VhclActlGearPosV    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    Should Not Be True    ${res1}
    Should Not Be True    ${res2}
    [Teardown]    Stop Logcat

3.1.2 进入PP界面-雷达RearActive
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6(RearActive)
    ${message}=    Generate Can Message By Signal Name    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Log    雷达RearActive倒车视频显示时点击dock栏图标可以打开对应页面
    Click Element    ${Btn_AppResId}
    ${res}=    Is Element Exist    ${Txt_SysSettings}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x1(Standby)
    ${message}=    Generate Can Message By Signal Name    PP_Sta    1
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    Should Not Be True    ${res1}
    Should Not Be True    ${res2}
    [Teardown]    Stop Logcat

3.1.3 进入PP界面-R档&雷达Standby
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VhclActlGearPos为0x3(R档)
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1     
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送PP_Sta为0x1(Standby)
    ${message}=    Generate Can Message By Signal Name    PP_Sta    1    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    Should Be True    ${res1}
    Should Be True    ${res2}
    [Teardown]    Stop Logcat

3.1.4 进入PP界面-D档&雷达RearActive
    [Setup]    Start Capture Logs
    Log    周期发送VCU_VhclActlGearPos为0x2(N档)
    ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1     
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    周期发送PP_Sta为0x6(RearActive)
    ${message}=    Generate Can Message By Signal Name    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    Log    <img src=${srcimage} heigth=80% width=80%>    HTML
    ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
    ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
    ${res3}=    Is Element Exist    ${Txt_PPWarning}
    Should Be True    ${res1}
    Should Be True    ${res2}
    Should Be True    ${res3}
    [Teardown]    Stop Logcat

3.3.1后雷达左后故障
    [Setup]    Start Capture Logs
    Log    周期发送PP_SensorFaultStsRL为0x1
    ${message}=    Generate Can Message By Signal Name    PP_SensorFaultStsRL    1    PP_Sta    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SensorFaultStsRL}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.3.2后雷达左中故障
    [Setup]    Start Capture Logs
    Log    周期发送PP_SensorFaultStsRLM为0x1
    ${message}=    Generate Can Message By Signal Name    PP_SensorFaultStsRLM    1    PP_Sta    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SensorFaultStsRLM}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.3.3后雷达右中故障
    [Setup]    Start Capture Logs
    Log    周期发送PP_SensorFaultStsRRM为0x1
    ${message}=    Generate Can Message By Signal Name    PP_SensorFaultStsRRM    1    PP_Sta    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SensorFaultStsRRM}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.3.4后雷达右后故障
    [Setup]    Start Capture Logs
    Log    周期发送PP_SensorFaultStsRR为0x1
    ${message}=    Generate Can Message By Signal Name    PP_SensorFaultStsRR    1    PP_Sta    6
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SensorFaultStsRR}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.4 系统失效
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x9(SystemFailure)
    ${message}=    Generate Can Message By Signal Name    PP_Sta    9    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPSystemFailure}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5.1 图像警告信息-无告警
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6:RR,RL>80,RLM,RRM>150
    ${value1}=    Evaluate    random.randint(81, 500)    random
    ${value2}=    Evaluate    random.randint(151, 500)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value2}    PP_SDWRSRMidDist    ${value2}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPNOWaring}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5.2 图像警告信息-绿色线
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6:RLM,RRM,Distance>80,&&≤90
    ${value1}=    Evaluate    random.randint(81, 90)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPOneGreenLine}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6:RLM,RRM,Distance>90,&&≤100
    ${value1}=    Evaluate    random.randint(91, 100)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPTwoGreenLine}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6:RLM,RRM,Distance>100,&&≤120
    ${value1}=    Evaluate    random.randint(101, 120)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPThreeGreenLine}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6:RLM,RRM,Distance>120,&&≤150
    ${value1}=    Evaluate    random.randint(121, 150)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPFourGreenLine}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5.3 图像警告信息-橙黄色线
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6,RR,RL,RLM,RRM,Distance>40&&≤60
    ${value1}=    Evaluate    random.randint(41, 60)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPOneOrangeLine}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6,RR,RL,RLM,RRM,Distance>60&&≤80
    ${value1}=    Evaluate    random.randint(61, 80)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPTwoOrangeLine}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5.4 图像警告信息-红色线
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6,RR,RL,RLM,RRM,Distance≤40
    ${value1}=    Evaluate    random.randint(0, 40)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_PPRedLine}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5.5 降级警告显示
    [Setup]    Start Capture Logs
    Log    周期发送PP_Sta为0x6,RLDistance为0x1FF,RR,RLM,RRM,Distance≤40
    ${value1}=    Evaluate    random.randint(0, 40)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    511    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SDWRSLDistInvalid}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6,RRDistance为0x1FF,RL,RLM,RRM,Distance≤40
    ${value1}=    Evaluate    random.randint(0, 40)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    511
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SDWRSRDistInvalid}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6,RLMDistance为0x1FF,RL,RR,RRM,Distance≤40
    ${value1}=    Evaluate    random.randint(0, 40)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    511    PP_SDWRSRMidDist    ${value1}    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SDWRSLMidDistInvalid}
    Should Be True    ${res}
    Log    周期发送PP_Sta为0x6,RRMDistance为0x1FF,RL,RR,RRM,Distance≤40
    ${value1}=    Evaluate    random.randint(0, 40)    random
    ${message}=    Generate Can Message By Signal Name    PP_SDWRSLDist    ${value1}    PP_SDWRSRDist    ${value1}
    ...    PP_SDWRSLMidDist    ${value1}    PP_SDWRSRMidDist    511    PP_Sta    6    
    send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
    Log    检查界面显示
    Sleep    1s
    ${res}=    Find Target Image    ${Img_SDWRSRMidDistInvalid}
    Should Be True    ${res}
    [Teardown]    Stop Logcat

3.5 反复切换R/D档并检查RVC界面
    [Setup]    Start Capture Logs
    FOR    ${i}    IN RANGE    1    101
        Log    周期发送VCU_VhclActlGearPos为0x3(R档)
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查界面显示
        Sleep    3s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Be True    ${res1}
        Should Be True    ${res2}
        Log    周期发送VCU_VhclActlGearPos为0x2(D档)
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查界面显示
        Sleep    1s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Not Be True    ${res1}
        Should Not Be True    ${res2}
    END
    [Teardown]    Stop Logcat

    
DST 反复切换R/D档并检查RVC界面
    [Setup]    Start Capture Logs
    FOR    ${i}    IN RANGE    1    2
        Log    周期发送BCM_PowerSts为0x2(ON)
        ${message}=    Generate Can Message By Signal Name    BCM_PowerSts    2    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    1   
        Log    周期发送VCU_ActualGear为0x3(R)
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    0 
        Log    周期发送VCU_PtRdy为0x1(ready)
        ${message}=    Generate Can Message By Signal Name    VCU_PtRdy    1    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    0            
             
        Log    检查界面显示
        Sleep    3s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Be True    ${res1}
        Should Be True    ${res2}  
        Log    周期发送VCU_ActualGear为0x2(D)
        ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2    
        send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    0 
        Log    检查界面显示
        Sleep    1s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Not Be True    ${res1}
        Should Not Be True    ${res2}
    END
    [Teardown]    Stop Logcat
