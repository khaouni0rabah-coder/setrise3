# إعداد توقيع إصدار SetRise — Android

## لماذا هذا الملف مهم؟

لم يعد بناء Release يستخدم شهادة Debug تلقائياً. هذا يمنع إخراج نسخة تبدو قابلة للنشر لكنها موقعة بمفتاح التطوير. بناء `assembleRelease` أو `bundleRelease` يتوقف برسالة واضحة إذا لم تتوفر شهادة حقيقية وبياناتها.

## 1) إنشاء keystore مرة واحدة

من جذر المشروع شغّل:

```bash
keytool -genkeypair -v \
  -keystore android/release-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias setrise-release
```

احتفظ بنسخة احتياطية آمنة من ملف `release-keystore.jks` وكلمات مروره. فقدان المفتاح قد يمنع تحديث التطبيق المنشور بنفس هوية الحزمة.

## 2) إنشاء ملف الإعداد المحلي

أنشئ `android/key.properties` محلياً، ولا ترفعه إلى Git:

```properties
storeFile=release-keystore.jks
storePassword=ضع_كلمة_مرور_المخزن
keyAlias=setrise-release
keyPassword=ضع_كلمة_مرور_المفتاح
```

المسار `storeFile` محسوب نسبةً إلى مجلد `android/`. ملف `key.properties` وامتدادات `.jks` و`.keystore` مستثناة بالفعل في `android/.gitignore`.

## 3) بديل: متغيرات البيئة أو Gradle properties

يمكن استعمال الأسماء التالية بدلاً من ملف الخصائص:

- `RELEASE_STORE_FILE`
- `RELEASE_STORE_PASSWORD`
- `RELEASE_KEY_ALIAS`
- `RELEASE_KEY_PASSWORD`

ويجب أن يشير `RELEASE_STORE_FILE` إلى ملف موجود، ومساره نسبةً إلى مجلد `android/` عند استعمال مسار نسبي.

## 4) البناء

```bash
flutter build appbundle --release
```

لا تضع كلمات المرور أو keystore داخل المستودع أو سجلات CI. في GitHub Actions خزّنها في Secrets، ثم مرّرها كمتغيرات بيئة للخطوة التي تبني Release. لا تضع قيمة فعلية في ملف YAML.

## Google Maps

مفتاح الخرائط مستقل عن توقيع التطبيق. يُمرر عبر `MAPS_API_KEY` كـ Gradle property أو متغير بيئة، ولا يوضع داخل هذا الملف أو داخل Manifest كنص ثابت.
