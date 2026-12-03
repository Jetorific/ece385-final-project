import cv2
import numpy as np

THRESHOLD = 30

img = cv2.imread("images/colors.jpg")

b = img[:, :, 0].astype(np.int16)
g = img[:, :, 1].astype(np.int16)
r = img[:, :, 2].astype(np.int16)

def threshold_red(threshold):
    condition = (r > threshold)[:, :, np.newaxis] & (g < threshold)[:, :, np.newaxis] & (b < threshold)[:, :, np.newaxis]
    # condition = np.clip(r[:, :, np.newaxis] - np.maximum(g[:, :, np.newaxis], b[:, :, np.newaxis]), 0, 255) > threshold
    # condition = np.clip(2*r[:, :, np.newaxis] - g[:, :, np.newaxis] - b[:, :, np.newaxis], 0, 255) > threshold
    processed_img = np.where(condition, np.array([0, 0, 255]), img).astype(np.uint8)
    return processed_img

def show_thresholded_image(threshold):
    cv2.imshow(f"Processed Image", threshold_red(threshold))
    cv2.waitKey(0)
    

# cv2.imshow("Input Image", img)
for i in range(0, 256, 32):
    show_thresholded_image(i)

cv2.destroyAllWindows()