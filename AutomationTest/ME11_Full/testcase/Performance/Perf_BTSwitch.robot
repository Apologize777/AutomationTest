*** Keywords ***
Complete Cleanup
    [Documentation]    完整的清理流程
    Log    开始执行完整的清理流程...
    # 1. 执行原来的清理（CAN信号 + TSMaster断开）
    Stop All Signals And Disconnect TSMaster
    # 2. 清理Python/ADB后台进程
    清理测试进程
    Log    所有清理工作已完成
清理测试进程
    Run    python kill_process.py
Stop Capture Logs and Back To Home
    Log    EV48 BT SWTICH PRESSURE
    Stop Logcat
    Back To Home
Ensure Vehicle In N Gear
    # 先把车速打到 0，避免 ECU 拒绝换挡
    Log    设置车速为0 km/h
    ${spd_msg}=    Generate Can Message By Signal Name    VCU_VehicleSpd    0
    send_tsmaster_can_message_cyclic    ${spd_msg[0]}    ${spd_msg[1]}    ${spd_msg[2]}
    Sleep    1s
    # 发送正确的N档数据（从成功报文得知）
    Log    发送N档成功数据: 09 08 00 00 00 00 00 00

    # 创建正确的字节数据
    ${n_gear_bytes}=    Evaluate    bytes([0x09, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
    Log    字节数据: ${n_gear_bytes}

    # 发送到正确的CAN通道
    send_tsmaster_can_message_cyclic    0x350    ${n_gear_bytes}    100
    Sleep    3s

    Log    车辆应已进入N档
*** Settings ***
Default Tags      Perf_BTSwitch
Resource          ../../resources/CommonUsed.robot
Resource          ../../resources/CanCommunication.robot
Library           Process

Suite Setup       Connect TSMaster Load DBC
Suite Teardown    Complete Cleanup    # 统一清理入口


*** Test Cases ***
BTSwitchPressure With Soft Reboot
    [Setup]    adb_start_server
    Ensure Vehicle In N Gear
    Start Capture Logs AND APPEND
    Open BT Settings
    ${LastMode}=    Is Element Checked    ${Swt_BtResId}
    #验证蓝牙图标
    ${icon_exists}=    Is Element Exist    ${Img_BTOnResId}
    ${bluetooth_state}=    Evaluate    ${LastMode} or ${icon_exists}
    Log     重启前Checked 结果: ${bluetooth_state}
    FOR    ${i}    IN RANGE    1    600
        Log    "try to SOFT reboot CDC"
        Soft Reboot
        sleep    60s
        Log    重启后检查adb是否正常
        ${result}=    Run Process    adb    devices    shell=True    timeout=15s
        ${output}=    Convert To String    ${result.stdout}
        Log    ADB设备列表: ${output}
        Should Contain    ${output}    device    设备重启后未检测到ADB连接
        Log    设备重启完成，已重新连接
        Start Capture Logs AND APPEND
        Open BT Settings
        ${LastMode}=    Is Element Checked    ${Swt_BtResId}
        ${icon_exists}=    Is Element Exist    ${Img_BTOnResId}
        ${bluetooth_state2}=     Evaluate    ${LastMode} or ${icon_exists}
        Log    重启之后的Checked 结果：${bluetooth_state2}
        Run Keyword And Continue On Failure    Should Be Equal    ${bluetooth_state}    ${bluetooth_state2}
        IF    ${bluetooth_state2}==${True}
            Sleep    2s
            Log    关闭蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${srcimage}    Take Screenshot    ${ScreenshotPath}
            Sleep    1s
            # 双重验证蓝牙是否关闭（#False）
            ${res}=    Is Element Checked    ${Swt_BtResId}
            #验证蓝牙图标(#False)
            ${icon_exists}=    Is Element Exist    ${Img_BTOnResId}
            # 综合验证：开关状态和图标都为False即表示关闭
            ${bluetooth_close}=    Evaluate    (not ${res}) and (not ${icon_exists})
            # not False = True"开关未选中"为真和"图标不存在"为真
            Log    最终状态${bluetooth_close}
            #（${status}）表示被运行关键字的执行状态（PASS 或 FAIL），第二个值（${result}）是被运行关键字的返回结果
            # Should Be True 这是一个断言关键字，用于验证传入的值是否为 True
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${bluetooth_close}
            #根据条件判断是否运行指定的关键字。只有当条件为真时，才会运行后续关键字
            Run Keyword If    '${status}' == ''FAIL'    Log Image As Base64 With Style    ${srcimage}
        ELSE
            Log    打开蓝牙开关
            Sleep    2s
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${srcimage}    Take Screenshot    ${ScreenshotPath}
            Sleep    1s
            # 双重验证蓝牙是否打开
            ${res}=    Is Element Checked    ${Swt_BtResId}
            #验证蓝牙图标
            ${icon_exists}=    Is Element Exist    ${Img_BTOnResId}
            ${bluetooth_opened}=    Evaluate    ${res} or ${icon_exists}
            # 综合验证：开关状态或图标任一为True即表示打开
            Log    最终状态${bluetooth_opened}
            #（${status}）表示被运行关键字的执行状态（PASS 或 FAIL），第二个值（${result}）是被运行关键字的返回结果
            # Should Be True 这是一个断言关键字，用于验证传入的值是否为 True
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${bluetooth_opened}
            #根据条件判断是否运行指定的关键字。只有当条件为真时，才会运行后续关键字
            Run Keyword If    '${status}' == 'FAIL'    Log Image As Base64 With Style    ${srcimage}
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home

BTSwitchPressure_Random
    [Setup]    adb_start_server
    Ensure Vehicle In N Gear
    Start Capture Logs AND APPEND
    Log    "Start 500 times BT SWITCH ON/OFF"
    Open BT Settings
    FOR    ${i}    IN RANGE    10
        ${res}=    Is Element Exist    ${Img_BTOnResId}
        IF    ${res}==${True}
            Log    关闭蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            Sleep    1s
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}    点击后蓝牙开关未关闭并且有蓝牙图标
            Run Keyword If   '${status}' == 'FAIL'   Run Keywords
            ...   Take Screenshot    ${ScreenshotPath}
            ...   AND   Log Image As Base64 With Style   ${ScreenshotPath}
            Log    打开蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}    打开蓝牙开关后、态栏无蓝牙图标
            Run Keyword If   '${status}' == 'FAIL'   Run Keywords
            ...   Take Screenshot    ${ScreenshotPath}
            ...   AND   Log Image As Base64 With Style   ${ScreenshotPath}
        ELSE
            Log    打开蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Be True    ${res}    打开蓝牙开关后、态栏无蓝牙图标
            Run Keyword If   '${status}' == 'FAIL'   Run Keywords
            ...   Take Screenshot    ${ScreenshotPath}
            ...   AND   Log Image As Base64 With Style   ${ScreenshotPath}
            Log    关闭蓝牙开关
            Click Element    ${Swt_BtResId}
            Sleep    3s
            ${res}=    Is Element Exist    ${Img_BTOnResId}
            ${status}    ${result}=    Run Keyword And Ignore Error    Should Not Be True    ${res}    关闭蓝牙后、状态栏显示蓝牙图标
            Run Keyword If   '${status}' == 'FAIL'   Run Keywords
            ...   Take Screenshot    ${ScreenshotPath}
            ...   AND   Log Image As Base64 With Style   ${ScreenshotPath}
        END
    END
    [Teardown]    Stop Capture Logs and Back To Home
