# خطوات إعداد الأندرويد (مرة واحدة)

بعد فك المشروع وفتحه في محرر الأكواد (VS Code / Android Studio):

1. أنشئ ملفات المنصة (لو غير موجودة):
   flutter create .

2. ضع ملف الجرس الصوتي في:
   android/app/src/main/res/raw/bell.mp3
   (استخدم الملف الجاهز في مجلد android_setup/res/raw)

3. افتح ملف:
   android/app/src/main/AndroidManifest.xml
   وأضف صلاحيات الجدولة بداخل وسم <manifest>:
   انسخها من الملف: AndroidManifest.permissions.xml

4. نفّذ:
   flutter pub get
   flutter run
   ثم للبناء: flutter build apk --release