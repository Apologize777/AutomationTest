*** Keywords ***
Open BT Settings and Close BT Switch
    Open BT Settings
    Click Element    ${Swt_BtResId}
    Sleep    1s
    Click Element    ${Btn_SettingsCloseId}
    Sleep    0.5s

Open BT Settings and Reopen BT Switch
    ${res}=    Is Element Exist    ${Img_BTTopBarId}
    IF    ${res}==$False
        Open BT Settings and Open BT Switch
    ELSE
        Open BT Settings
        Click Element    ${Swt_BtResId}
        Sleep    2s
        Click Element    ${Swt_BtResId}
        Sleep    5s
    END
Open BT Settings and Open BT Switch
    Open BT Settings
    Click Element    ${Swt_BtResId}
    Sleep    5s

Open BT Settings and Forget All
    ${res}=    Is Element Exist    ${Img_BTTopBarId}
    IF    ${res}==$False
        Open BT Settings and Open BT Switch
    ELSE
        Open BT Settings
    END
    ${res}=    Is Element Exist    ${Txt_DevcieMgmt}
    IF    ${res}==${False}
        ${srcimage}    Take Screenshot    ${ScreenshotPath}
        Log    <img src=${srcimage} heigth=80% width=80%>    HTML
        Log    没有连接过的蓝牙设备
    ELSE
        ${res}    Is Element Exist    ${Img_BTConnectedResId}
        IF    ${res}==${True}
            Log    断开已连接开BT设备
            Click Element    ${Img_BTMenuResId}
            Sleep    0.5s
            Click Element    ${Btn_DisconnectBTResId}
            Sleep    1s
            ${res}    Is Element Exist    ${Img_BTConnectedResId}
            Should Not Be True    ${res}
        END
        FOR    ${I}    IN RANGE    10
            ${res}=    Is Element Exist    ${Img_BTMenuResId}
            IF    ${res}==${True}
                Log    FORGET BT device
                Click Element    ${Img_BTMenuResId}
                Sleep    0.5s
                Click Element    ${Txt_SystemSettingsBTForgetId}
                Sleep    0.5s
                Click Element    ${Img_AffirmId}
                Sleep    0.5s
            ELSE
                BREAK
            END
        END
        
        ${res}=    Is Element Exist    ${Txt_DevcieMgmt}
        Should Not Be True   ${res}
    END
Is BT Switch Exists 
    Log     swipe down to ensure BT switch button appear
    Swipe Coordinates    1251    199    1251    500
    Run Keyword And Return    Is Element Exist    ${Swt_BtResId}
Open BT Phone
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击系统设置（文本点击无效，使用坐标）
    # Click Element    ${Txt_AppListBTPhone}
    Click Coordinate    949    199
    Sleep    1s


Open BT Music
    Wait For Element    ${Btn_AppResId}    timeout=10
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Wait For Element    ${Txt_AppListMusic}    timeout=3
    Click Coordinate    509    198
    Sleep    0.5s
    Click Element    ${Txt_MusicBTMusicTabId}
    Sleep    0.5s
*** Settings ***
Variables         ../variables/common.py
Variables         ../variables/element_locators.py
# Variables         ../variables/target_images.py
# Library           ../libraries/AdbLib.py
# Library           ../libraries/ImageCompare.py
# Library           ../libraries/LogCat.py
Library           ../libraries/UiAutomatorLib.py
Resource          ../resources/CommonUsed.robot
# Library           ../libraries/Common.py
