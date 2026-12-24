# نشر صفحة دخول التجربة

هذه الصفحة مستقلة عن `index.html` وعن الموقع المنشور الحالي. سير العمل ينشر فقط `supabase/staging-login.html` كصفحة GitHub Pages باسم `index.html`.

## تفعيل GitHub Pages مرة واحدة

1. افتح إعدادات المستودع: https://github.com/mhmmdalse2007-spec/sports-portal/settings/pages
2. ضمن **Build and deployment** اختر **Source: GitHub Actions**.
3. لا تغيّر إعدادات الفرع الرئيسي ولا تنفّذ أي دمج إلى `main`.

## تشغيل النشر

بعد اختيار GitHub Actions:
- افتح تبويب Actions في المستودع.
- اختر **Deploy staging login page**.
- اضغط **Run workflow** إذا لم يبدأ تلقائياً بعد حفظ إعداد Pages.
- انتظر حتى يصبح التشغيل أخضر (Success).

## رابط الصفحة

بعد أول نشر ناجح، سيظهر رابط الصفحة في سجل الـ workflow، وغالباً سيكون:
https://mhmmdalse2007-spec.github.io/sports-portal/

إذا كان للمستودع إعداد Pages مخصص أو نطاق خاص، استخدم الرابط الذي تعرضه GitHub في Settings > Pages بدلاً من الرابط المتوقع أعلاه.

## حدود هذه النسخة

- الصفحة تختبر تسجيل الدخول وقراءة دور `admin` من جدول `profiles` فقط.
- لا تعرض إدارة البطولات أو بيانات الطلاب.
- لا تتصل بـ npoint ولا تغيّر الموقع الحالي.
- لا تضف مفاتيح سرية أو `service_role` إلى ملفات المستودع. صفحة الاختبار تستخدم مفتاح Publishable العام المخصص للمتصفح.
