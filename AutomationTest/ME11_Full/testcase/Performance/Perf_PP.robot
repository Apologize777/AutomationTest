*** Settings ***
Documentation     PP(泊车辅助系统)测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Perf_PP
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot

*** Test Cases ***

3.5 反复切换R/D档并检查RVC界面
    [Setup]    Start Capture Logs
    FOR    ${i}    IN RANGE    1    101
        Log    周期发送VCU_VhclActlGearPos为0x3(R档)
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    3    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查界面显示
        Sleep    3s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Be True    ${res1}
        Should Be True    ${res2}
        Log    周期发送VCU_VhclActlGearPos为0x2(D档)
        ${message}=    Generate Can Message By Signal Name    VCU_VhclActlGearPos    2    VCU_VhclActlGearPosV    1
        Send Tsmaster Can Message Cyclic    ${message[0]}    ${message[1]}    ${message[2]}
        Log    检查界面显示
        Sleep    1s
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log Image As Base64 With Style    ${srcimage}
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Not Be True    ${res1}
        Should Not Be True    ${res2}
    END
    [Teardown]    Stop Logcat
