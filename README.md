# Basic Calculator

Ứng dụng máy tính khoa học phục vụ học tập, gồm phiên bản Flutter hiện tại và
một ứng dụng Android native viết bằng Java với engine tính toán C++/JNI.

## Phiên bản Flutter

Flutter là phiên bản đầy đủ tính năng hiện có: phép tính khoa học, DEG/RAD,
lịch sử, giải nghiệm phương trình một ẩn, đạo hàm ký hiệu và tích phân xác
định gần đúng.

```bash
flutter pub get
flutter run
```

Chạy kiểm thử:

```bash
flutter test
```

Bộ giải phương trình tìm nghiệm số trong khoảng `[-100, 100]`. Tích phân xác
định được tính gần đúng.

## Ứng dụng Android native

Dự án Android Studio độc lập nằm trong thư mục `native-android`. Giao diện
Java mô phỏng bố cục máy tính khoa học với các nút tương tác; engine C++ được
kết nối qua JNI. Phiên bản này hỗ trợ số học, lũy thừa, căn, giai thừa, lượng
giác, logarit, hằng số `π`/`e`, DEG/RAD, Ans và lịch sử tính toán.

Yêu cầu: Android SDK 35, Android NDK, CMake 3.22.1 và JDK 17 trở lên. Mở thư
mục `native-android` bằng Android Studio, hoặc build APK debug bằng:

```bash
cd native-android
./gradlew assembleDebug
```

APK được tạo tại `native-android/app/build/outputs/apk/debug/app-debug.apk`.
Có thể cài lên thiết bị đã kết nối bằng `./gradlew installDebug`.

Ứng dụng native hiện là phiên bản máy tính khoa học cơ bản; chưa có đầy đủ các
công cụ giải phương trình/đạo hàm/tích phân của phiên bản Flutter. Giao diện
dùng thiết kế máy tính khoa học phổ thông, không kèm logo hoặc hình ảnh sản
phẩm Casio.
