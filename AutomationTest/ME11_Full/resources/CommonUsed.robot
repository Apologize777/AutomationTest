*** Keywords ***
Back To Home
    Log    检查系统是否回到主界面
    FOR    ${var}    IN RANGE    2
        ${return1}=    Is Element Exist    ${Btn_ExitResId}
        ${return2}=    Is Element Exist    ${Btn_CloseResId}
        IF    ${return1}==${True}
            Click Element    ${Btn_ExitResId}
        END
        IF    ${return2}==${True}
            Click Element    ${Btn_CloseResId}
        END
    END

Close SIM Card Tip
    Set Log Level    DEBUG
    ${return}=    Is Element Exist    ${Tip_SimCardResId}
    IF    ${return}==${True}
        Click Element    ${Tip_SimCardResId}
        Click Element    ${Btn_NotIdentifyResId}
    END

Find Target Image
    [Arguments]    ${imgname}    ${tolerance}=0.98    # 目标图片名称和查找容忍度
    ${srcimage}    Take Screenshot    ${ScreenshotPath}
    ${tarimage}    Catenate    SEPARATOR=    ${TarImagePath}    ${imgname}
    Set Global Variable    ${srcimage}
    Set Global Variable    ${tarimage}
    Run Keyword And Return    Match Image    ${srcimage}    ${tarimage}    ${tolerance}

Start Capture Logs
    Start Logcat    ${CaseLogsPath}    ${TEST_NAME}

Swipe Cluster View To Last Page
    FOR    ${val}    IN RANGE    5
        ${res}=    Is Element Exist    ${Txt_PowerBattery}
        IF    ${res}==${True}
            BREAK
        ELSE
            Swipe Coordinates    294    563    0    563
        END
    END

Swipe Cluster View To First Page
    FOR    ${val}    IN RANGE    5
        ${res}=    Is Element Exist    ${Txt_AvgPowerConsume}
        IF    ${res}==${True}
            BREAK
        ELSE
            Swipe Coordinates    0    563    294    563
        END
    END

*** Settings ***
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
Variables         ../variables/target_images.py
Library           ../libraries/AdbLib.py
Library           ../libraries/ImageCompare.py
Library           ../libraries/LogCat.py
Library           ../libraries/UiAutomatorLib.py
