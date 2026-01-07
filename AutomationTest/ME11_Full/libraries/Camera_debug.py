import cv2
#参数 0 表示使用系统默认的摄像头设备
cap = cv2.VideoCapture(1)
def main():
    while True:
        ret, frame = cap.read()
        if not ret:
            print("无法读取视频帧，退出...")
            break
        cv2.imwrite('temp.jpg', frame,[cv2.IMWRITE_JPEG_QUALITY, 90])
        cv2.imshow('Camera', frame)
        key = cv2.waitKey(1)
        if key == ord('q'):
            break
        elif key == ord('s'):
            cv2.imwrite('desk.png', frame)
    cap.release()
    cv2.destroyAllWindows()
if __name__=="__main__":
    main()