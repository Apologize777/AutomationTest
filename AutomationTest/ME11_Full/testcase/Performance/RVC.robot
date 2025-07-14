*** Settings ***
Documentation     RVC(倒车影像)测试
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      RVC
Library  Collections
Resource          resources/CommonUsed.robot
Resource          resources/CanCommunication.robot
Library    ./libraries/keyword_listener.py    WITH NAME    KeywordListener

*** Test Cases ***
DST RVC PRESSURE
    [Setup]    Start Capture Logs
    @{errors}=    Create List
    FOR    ${i}    IN RANGE   400
        adb_reboot    
        Sleep    25s
        Start Capture Logs
        ${res}    Find Target Image    ${Img_DSTODOPart}
        Run Keyword And Continue On Failure    Should Be True    ${res}
        Comment    DST反复切换R/D档并检查RVC界面 yunos adb 不支持中文路径
        FOR    ${j}    IN RANGE    10 
            Log    周期发送VCU_ActualGear为0x3(R)
            ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    3
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    0
            Sleep    3s
            ${res}    Find Target Image    ${Img_DSTRearCameraPart}
            ${status}    Run Keyword And Return Status    Should Be True    ${res}
            IF    not ${status}
                Append To List    ${errors}     ${i}-${j} RVC VIDEO Did NOT Show up after set R gear position in 2 seconds    
                Sleep    5s
                ${res}    Find Target Image    ${Img_DSTRearCameraPart}
                ${status}    Run Keyword And Return Status    Should Be True    ${res}
                IF    not ${status}
                    Append To List    ${errors}     ${i}-${j} RVC VIDEO did Not resume in 8 seconds    
                ELSE
                    Log    RVC VIDEO resumed in 8 seconds
                END
            END
            Log    周期发送VCU_ActualGear为0x2(D)
            ${message}=    Generate Can Message By Signal Name    VCU_ActualGear    2
            send_tsmaster_can_message_cyclic    ${message[0]}    ${message[1]}    ${message[2]}    0
            Log    检查界面显示
            Sleep    1s
            ${res}    Find Target Image    ${Img_DSTRearCameraPart}
            Run Keyword And Continue On Failure    Should Not Be True    ${res}
        END
        Stop Logcat
    END
    Run Keyword If    ${errors}    Log List    ${errors}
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
        Log Image As Base64 With Style    ${srcimage}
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
        Log Image As Base64 With Style    ${srcimage}
        ${res1}=    Is Element Exist    ${Bkg_RVCLineResId}
        ${res2}=    Is Element Exist    ${Img_PDCLogoResId}
        Should Not Be True    ${res1}
        Should Not Be True    ${res2}
    END
    [Teardown]    Stop Logcat
