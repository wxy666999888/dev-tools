#!/usr/bin/env python3
"""解码图片中的二维码。依赖: pip install opencv-python"""
import sys
import cv2

def decode(image_path):
    img = cv2.imread(image_path)
    if img is None:
        print(f"无法读取图片: {image_path}", file=sys.stderr)
        return None
    detector = cv2.QRCodeDetector()
    data, points, _ = detector.detectAndDecode(img)
    if data:
        print(data)
        return data
    print("未检测到二维码", file=sys.stderr)
    return None

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("用法: python qr-decode.py <图片路径>")
        sys.exit(1)
    decode(sys.argv[1])
