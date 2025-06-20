*** Keywords ***
Stop Capture Logs and Back To Home
    Log    Check_MCU_Version_Reboot
    Stop Logcat
    Back To Home

*** Settings ***
Default Tags      Perf_CheckMCUVersion
Resource          ../../resources/CommonUsed.robot

*** Test Cases ***
Check_MCU_Version_Reboot
    [Setup]    Start Capture Logs
    ${ver}=     Set Variable    SW:03.04.02
    FOR    ${i}    IN RANGE    1    1000
        Reboot Device
        Start Capture Logs AND APPEND
        Sleep    30s
        ${ret}=    Get Device Mcu Version
        Should Be Equal As Strings    ${ret}    ${ver}
    END
    [Teardown]    Stop Logcat

