*** Keywords ***
Stop Capture Logs and Back To Home
    Log    停止记录日志并返回桌面
    Stop Logcat
    Back To Home

Open Tuner
    Log    打开应用列表
    Click Element    ${Btn_AppResId}
    Sleep    0.5s
    Log    点击收音机图标（文本点击无效，使用坐标）
    Click Coordinate    509    370
Stop Capture Logs and Exit Tuner
    Log    停止记录日志并退出收音机
    Stop Logcat
    Log    退出收音机
    ${res}=    Is Element Exist    ${Btn_FM_Detail_Exit_Id}
    IF    $res == $True
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END
    ${res}=    Is Element Exist    ${Btn_FM_Exit_Id}
    IF    $res == $True
        Click Element    ${Btn_FM_Exit_Id}
        Sleep    1s
    END
    ${res}=    Is Element Exist    ${Btn_ExitResId}
    IF    $res == $True
        Click Element    ${Btn_ExitResId}
        Sleep    1s
    END
    
    
*** Settings ***
Suite Setup       Connect TSMaster Load DBC And Set PowerMode On
Suite Teardown    Stop All Signals And Disconnect TSMaster
Default Tags      Tuner
Resource          ../../resources/CanCommunication.robot
Resource          ../../resources/CommonUsed.robot

*** Test Cases ***
2.2 FM波段
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
    END
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cover_Id}
    Should Be True    ${res}

    Log    检查波段
    ${res}=    Get Target Image And Compare    ${Btn_FM_Cover_Id}    ${Img_FM_Cover}
    Should Be True    ${res}

    Log    检查当前播放频率
    ${res}=    Get Element Text And Match    ${Btn_FM_Num_Id}    [0-9]{2,3}\.[0-9]{1,1}MHz
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Exit Tuner

# 2.3.1 电台列表界面-可搜索到电台
#     [Setup]    Start Capture Logs
#     Open Tuner
#     Take Screenshot And Log To Report
#     ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
#     IF    $res == $True
#         Log    点击取消搜索按钮
#         Click Element    ${Btn_FM_Cancel_Search_Id}
#     END

#     ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
#     IF    $res == $True
#         Log    点击关闭detail按钮
#         Click Element    ${Btn_FM_Detail_Exit_Id}
#     END
#     Take Screenshot And Log To Report
#     Log    应存在电台列表
#     ${res}=    Is Element Exist    ${Txt_Item_FM_Freq_Id}
#     Should Be True    ${res}

#     [Teardown]    Stop Capture Logs and Exit Tuner

2.3.2 电台列表界面-搜索电台
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
    END
    Take Screenshot And Log To Report

    Log    点击搜索电台
    ${res}=    Is Element Exist    ${Btn_FM_Search_Id}
    Should Be True    ${res}
    Click Element    ${Btn_FM_Search_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    Should Be True    ${res}
    Sleep    15s
    ${res}=    Is Element Exist    ${Btn_Play_Id}
    Should Be True    ${res}    搜索电台未在15秒内结束

    ${res}=    Is Element Exist    ${Txt_Item_FM_Freq_Id}
    IF    not ${res}
        Log    搜索电台从低到高搜索一圈后未搜索到有效电台，则停在默认第一个电台（如：87.5MHz）
        ${res}=    Is Element Exist    ${Txt_FM_NoneSearched}
        Should Be True    ${res}    
        Log    无信号进入收音机自动搜索一圈后，收音列表为空，则默认播放第一个频点87.5MHZ；
        ${res}=    Get Element Text    ${Btn_FM_Num_Id}
        Should Be Equal As Strings    ${res}    87.5MHz    搜索结束未默认播放第一个频点87.5MHZ
    ELSE
        Log    搜索电台从低到高搜索一圈后，停在搜到的第一个有效电台，并播放
        ${res1}=    Get Element Text    ${Txt_Item_FM_Freq_Id}
        ${res2}=    Get Element Text    ${Btn_FM_Num_Id}
        Should Be Equal As Strings    ${res1}    ${res2}    搜索结束未默认播放电台频率错误
    END
    
    ${res}=    Get Target Image And Compare    ${Btn_Play_Id}    ${Img_FM_Btn_Playing}
    Should Be True    ${res}    搜索结束未默认播放第一个频点87.5MHZ
    [Teardown]    Stop Capture Logs and Exit Tuner

2.4 收音播放界面
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
        Sleep    1s
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END
    Take Screenshot And Log To Report
    Log    获取FM主页频率
    ${freq_main}=    Get Element Text    ${Btn_FM_Num_Id}
    
    Log    点击FMCOVER按钮进入收音播放界面
    ${res}=    Is Element Exist    ${Btn_FM_Cover_Id}
    Should Be True    ${res}
    Click Element     ${Btn_FM_Cover_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    Should Be True    ${res}
    
    Log    收音播放界面，上方主频点显示正在播放的电台
    ${res}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    Should Be Equal As Strings    ${res}MHz    ${freq_main}
    
    Log    收音播放界面，点击左上角 按钮，回到电台列表界面
    ${res}=    Is Element Exist    ${Btn_FM_Detail_Exit_Id}
    Should Be True    ${res}
    Click Element    ${Btn_FM_Detail_Exit_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_Item_FM_Freq_Id}
    Should Be True    ${res}
    
    Log    点击FMCOVER按钮进入收音播放界面
    ${res}=    Is Element Exist    ${Btn_FM_Cover_Id}
    Should Be True    ${res}
    Click Element     ${Btn_FM_Cover_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    Should Be True    ${res}

    Log    点击列表按钮，回到电台列表界面
    Click Element     ${Btn_FM_Detail_List_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Btn_FM_Cover_Id}
    Should Be True    ${res}

    [Teardown]    Stop Capture Logs and Exit Tuner

2.5.1 搜索电台-自动搜台
    [Setup]    Start Capture Logs
    #全频点搜台中，点击左上角 ，退出到车机主界面，后台保持自动搜台中
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
        Sleep    1s
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END
    Take Screenshot And Log To Report
    Log    点击搜索电台
    ${res}=    Is Element Exist    ${Btn_FM_Search_Id}
    Should Be True    ${res}
    Click Element    ${Btn_FM_Search_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Btn_FM_Search_Exit_Id}
    Should Be True    ${res}
    Click Element     ${Btn_FM_Search_Exit_Id}
    Log    全频点搜台中，点击左上角 ，退出到车机主界面，后台保持自动搜台中
    Sleep    1s
    ${res}=    Find Target Image   ${Img_Tuner_App_Icon}
    Should Be True    ${res}
    [Teardown]    Stop Capture Logs and Exit Tuner

2.5.2 搜索电台-手动搜索
    [Setup]    Start Capture Logs
    #	长按 / 图标，可向上/下进行搜台，搜台时，频点显示为“搜台中...”（此时列
    # 表之前播放的电台前不显示频谱图标，声音静音，直到搜到有效电台后停止搜台开始
    # 播放，若搜到的台在列表中，即显示在列表中），搜到有效台时更新显示为搜到的台
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
        Sleep    1s
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END
    
    ${freq_old}=    Get Element Text    ${Btn_FM_Num_Id}

    Take Screenshot And Log To Report
    Log    长按 / 图标，可向上/下进行搜台
    Long Click Element     ${Btn_Next_Id}
    Sleep    1s
    ${res}=    Get Element Text    ${Btn_FM_Num_Id}
    Should Be Equal    ${res}    搜台中...
    
    # Click Element    ${Btn_FM_Num_Id}
    # Log    收音播放界面，上方主频点显示搜台中...
    # ${res}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    # Should Be Equal As Strings    ${res}    搜台中...
    
    # Log    收音播放界面，点击左上角 按钮，回到电台列表界面
    # Click Element    ${Btn_FM_Detail_Exit_Id}
    # Sleep    1s
    # ${res}=    Is Element Exist    ${Btn_FM_Num_Id}
    # Should Be True    ${res}
    Log    等待足够的时间以保证搜索结束
    Sleep    28s
    ${res}=    Get Element Text And Match    ${Btn_FM_Num_Id}    [0-9]{2,3}\.[0-9]{1,1}MHz
    Should Be True    ${res}    手动搜索电台未在15秒内结束

    Log    长按 / 图标，可向上/下进行搜台
    Long Click Element     ${Btn_FM_Previous_Id}
    Sleep    1s
    ${res}=    Get Element Text    ${Btn_FM_Num_Id}
    Should Be Equal    ${res}    搜台中...
    
    [Teardown]    Stop Capture Logs and Exit Tuner

2.5.4 步进调节
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $False
        Log    点击FMCOVER按钮
        Click Element    ${Btn_FM_Cover_Id}
    END
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    Should Be True    ${res}

    Log    点击FMCOVER按钮后，检查频率步进
    ${res}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    IF    ${res} == 87.5
        ${newfreq}=    Evaluate    '{:.1f}'.format(${res} + 0.1)
        Click Element    ${Btn_FM_Step_N_Id}
    ELSE
        ${newfreq}=    Evaluate    '{:.1f}'.format(${res} - 0.1)
        Click Element    ${Btn_FM_Step_P_Id}
    END
    ${res}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    Should Be Equal As Strings    ${res}    ${newfreq}
    [Teardown]    Stop Capture Logs and Exit Tuner

2.5.6 搜索电台-逻辑打断-向上/下搜台中
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
        Sleep    1s
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END

    Take Screenshot And Log To Report
    ${freq_old}=    Get Element Text    ${Btn_FM_Num_Id}

    Log    长按 / 图标，可向上/下进行搜台
    Long Click Element     ${Btn_Next_Id}
    Sleep    1s
    ${res}=    Get Element Text    ${Btn_FM_Num_Id}
    Should Be Equal    ${res}    搜台中...

    Log    点击全频搜索图标打断
    Click Element    locator=${Btn_FM_Search_Id}
    Sleep    1s
    ${res}=    Is Element Exist    ${Btn_FM_Search_Exit_Id}
    Should Be True    ${res}    
    Log    点击左上角 退出按钮，退出全频搜索，手动搜索被打断
    Click Element    ${Btn_FM_Search_Exit_Id}
    Sleep    1s
    Take Screenshot And Log To Report
    ${res}=    Get Element Text    ${Btn_FM_Num_Id}
    Should Be Equal    ${res}    ${freq_old}    手动搜索被自动搜索打断后，频率未恢复到原来的频率
    [Teardown]    Stop Capture Logs and Exit Tuner

2.6.2 收藏电台
    [Setup]    Start Capture Logs
    Open Tuner
    Take Screenshot And Log To Report
    ${res}=    Is Element Exist    ${Btn_FM_Cancel_Search_Id}
    IF    $res == $True
        Log    点击取消搜索按钮
        Click Element    ${Btn_FM_Cancel_Search_Id}
        Sleep    1s
    END

    ${res}=    Is Element Exist    ${Txt_FM_Detail_Freq_Id}
    IF    $res == $True
        Log    点击关闭detail按钮
        Click Element    ${Btn_FM_Detail_Exit_Id}
        Sleep    1s
    END

    ${freq_old}=    Get Element Text    ${Btn_FM_Num_Id}
    
    Take Screenshot And Log To Report

    Log    点击FMCOVER按钮后，检查频率步进
    ${res}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    IF    ${res} == 87.5
        ${newfreq}=    Evaluate    '{:.1f}'.format(${res} + 0.1)
        Click Element    ${Btn_FM_Step_N_Id}
    ELSE
        ${newfreq}=    Evaluate    '{:.1f}'.format(${res} - 0.1)
        Click Element    ${Btn_FM_Step_P_Id}
    END

    ${freq_new}=    Get Element Text    ${Txt_FM_Detail_Freq_Id}
    Log    回到电台列表界面
    Click Element    ${Btn_FM_Cover_Id}
    Sleep    1s

    Log    点击搜藏电台按钮
    Click Element    ${Btn_Item_Collect_Id}
    Sleep    1s
    
    ${res}=    Get Element Text    ${Txt_Item_FM_Freq_Id}
    Should Be Equal    ${freq_new}    ${res}    收藏电台后，列表中第一个电台频率未更新
    [Teardown]    Stop Capture Logs and Exit Tuner