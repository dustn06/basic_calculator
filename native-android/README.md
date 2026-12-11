# Native Android calculator

This standalone Android Studio project adds a Java touchscreen interface and a
C++ expression engine through JNI. It lives beside the existing Flutter app, so
the Flutter sources remain unchanged.

Open `native-android` in Android Studio with Android SDK 35, NDK, and CMake
3.22.1 installed, then run the `app` configuration on an emulator or device. The
same project can be built with `./gradlew assembleDebug`.

The interface uses a generic physical scientific-calculator layout rather than
Casio logos or product artwork. Its clickable keys support arithmetic,
factorials, constants, powers, roots, logarithms, trigonometric functions, DEG
/ RAD mode, answer recall, and a short calculation history.
