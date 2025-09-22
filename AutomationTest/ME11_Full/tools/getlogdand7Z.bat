adb root
adb pull /data/misc/logd ./logd
7z a -t7z "logd.7z" logd
adb shell rm -rf /data/misc/logd/*