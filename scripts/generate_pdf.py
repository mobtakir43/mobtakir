#!/usr/bin/env python3
"""Generate the official technical card as PDF with Arabic RTL using WeasyPrint."""

from weasyprint import HTML
import os

html_content = """
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<style>
@page {
  size: A4;
  margin: 2.5cm;
  @bottom-center {
    content: "مُبْتَكِر MOBTAKIR — البطاقة التقنية الرسمية";
    font-family: 'Arial', sans-serif;
    font-size: 9px;
    color: #999;
  }
}
body {
  font-family: 'Arial', 'DejaVu Sans', sans-serif;
  font-size: 11pt;
  color: #10213a;
  line-height: 1.6;
  direction: rtl;
}
h1 {
  font-size: 22pt;
  color: #0b2545;
  text-align: center;
  margin-bottom: 4px;
  border-bottom: 3px solid #c9a227;
  padding-bottom: 8px;
}
h2 {
  font-size: 16pt;
  color: #0b2545;
  margin-top: 24px;
  margin-bottom: 8px;
  border-bottom: 2px solid #c9a227;
  padding-bottom: 4px;
}
h3 {
  font-size: 13pt;
  color: #0b2545;
  margin-top: 16px;
  margin-bottom: 6px;
}
.subtitle {
  text-align: center;
  font-size: 18pt;
  color: #c9a227;
  font-weight: bold;
  margin-bottom: 2px;
}
.tagline {
  text-align: center;
  font-size: 13pt;
  color: #4a5868;
  margin-bottom: 20px;
}
.divider {
  border: none;
  border-top: 3px double #c9a227;
  margin: 20px 0;
}
table {
  width: 100%;
  border-collapse: collapse;
  margin: 12px 0;
  direction: rtl;
}
th {
  background-color: #0b2545;
  color: white;
  padding: 8px 10px;
  text-align: center;
  font-size: 10pt;
  border: 1px solid #0b2545;
}
td {
  padding: 6px 10px;
  border: 1px solid #d0d8e0;
  font-size: 10pt;
  text-align: center;
}
tr:nth-child(even) td {
  background-color: #f0f4f8;
}
tr:nth-child(odd) td {
  background-color: #ffffff;
}
td:first-child {
  text-align: right;
  font-weight: bold;
}
ul {
  padding-right: 20px;
  padding-left: 0;
  list-style-type: disc;
}
li {
  margin-bottom: 4px;
  line-height: 1.7;
}
p { margin-bottom: 6px; }
.note {
  font-size: 10pt;
  color: #666;
  font-style: italic;
  text-align: center;
  margin-top: 30px;
  border-top: 1px solid #ddd;
  padding-top: 10px;
}
.status-warning {
  color: #c9a227;
  font-weight: bold;
}
</style>
</head>
<body>

<h1>البطاقة التقنية الرسمية</h1>
<div class="subtitle">مشروع مُبْتَكِر MOBTAKIR</div>
<div class="tagline">فضاء الشباب للتعلم والممارسة والإبداع</div>
<hr class="divider">

<h2>1. اسم المشروع</h2>
<p><strong>مُبْتَكِر (MOBTAKIR)</strong> — فضاء الشباب للتعلم والممارسة والإبداع</p>

<h2>2. وصف مختصر</h2>
<p>منصة تعليمية تفاعلية موجَّهة للشباب، تتيح اكتساب مهارات في ثمانية مجالات عبر مسارات منظَّمة في دروس واختبارات، مع نظام نقاط وشهادات إتمام موثقة. تتكوَّن من منصة ويب وتطبيق أندرويد (مُعدّ تقنياً)، وتخدم حالياً 29 مستخدماً مسجَّلاً مع 171 درساً و27 اختباراً.</p>

<h2>3. الأهداف</h2>
<h3>الأهداف العامة</h3>
<ul>
<li>تمكين الشباب من اكتساب مهارات القرن الحادي والعشرين في فضاء رقمي آمن.</li>
<li>توفير محتوى تعليمي تأسيسي باللغة العربية يربط المعرفة بالممارسة.</li>
<li>توثيق الإنجاز التعليمي بشهادات قابلة للتحقق.</li>
</ul>
<h3>الأهداف الخاصة</h3>
<ul>
<li>تقديم 8 مسارات تعليمية في مجالات متنوعة (برمجة، ذكاء اصطناعي، ريادة أعمال، قيادة، وغيرها).</li>
<li>متابعة تقدم المتعلم درساً بدرس مع نظام اختبارات تفاعلي.</li>
<li>منح نقاط تحفيزية تُحتسب مرة واحدة لكل إنجاز.</li>
<li>إصدار شهادات PDF موثقة برمز QR عند إكمال المسار.</li>
</ul>

<h2>4. الفئة المستهدفة</h2>
<p>الشباب (الفئة العمرية غير محددة بدقة في المشروع؛ جميع المسارات بمستوى «مبتدئ»).</p>

<h2>5. الخدمات والوظائف</h2>
<ul>
<li>تسجيل الحساب والمصادقة واستعادة كلمة المرور.</li>
<li>تصفح المسارات التعليمية والبحث فيها.</li>
<li>دراسة الدروس (أهداف، شرح، أمثلة، أنشطة عملية، مراجعة، موارد).</li>
<li>اختبارات تفاعلية مع تصحيح فوري ومراجعة الإجابات.</li>
<li>متابعة التقدم ونسبة الإكمال لكل مسار.</li>
<li>نظام نقاط مع منع تكرار المكافآت.</li>
<li>إصدار وتحميل شهادات PDF بتصميم احترافي.</li>
<li>ملف شخصي مع صورة وبيانات.</li>
<li>إنشاء وحفظ المشاريع كمسودات.</li>
<li>لوحة إدارة المحتوى (للمسؤولين والمحررين).</li>
</ul>

<h2>6. مكونات المشروع</h2>
<h3>منصة الويب</h3>
<ul>
<li>تطبيق صفحة واحدة (SPA) مبني بـ React + TypeScript.</li>
<li>14 صفحة/واجهة وظيفية.</li>
<li>تصميم متجاوب يدعم الحاسوب والهاتف.</li>
<li>دعم كامل للغة العربية واتجاه RTL.</li>
</ul>
<h3>تطبيق الهاتف المحمول</h3>
<ul>
<li>تطبيق أندرويد مغلَّف عبر Capacitor (تطبيق ويب مغلف، ليس تطبيقاً أصلياً).</li>
<li>معرّف التطبيق: dz.mila.mobtakir — الإصدار 1.0.</li>
<li>يتصل بنفس قاعدة البيانات والخدمات الخلفية.</li>
<li><span class="status-warning">الحالة: مُعدّ تقنياً، غير مُختبَر على جهاد، لا توجد نسخة APK أو AAB جاهزة، غير منشور.</span></li>
</ul>

<h2>7. التقنيات المستخدمة</h2>
<table>
<tr><th>المجال</th><th>التقنية</th></tr>
<tr><td>الواجهة الأمامية</td><td>React 18</td></tr>
<tr><td>لغة البرمجة</td><td>TypeScript 5</td></tr>
<tr><td>أداة البناء</td><td>Vite 5</td></tr>
<tr><td>التنسيق</td><td>CSS مخصص + Tailwind CSS 3</td></tr>
<tr><td>قاعدة البيانات</td><td>PostgreSQL (عبر Supabase)</td></tr>
<tr><td>المصادقة</td><td>Supabase Auth</td></tr>
<tr><td>التخزين</td><td>Supabase Storage</td></tr>
<tr><td>الأيقونات</td><td>Lucide React</td></tr>
<tr><td>توليد PDF</td><td>jsPDF 4 + Canvas API</td></tr>
<tr><td>توليد QR</td><td>مكتبة مكتوبة من الصفر (Reed-Solomon)</td></tr>
<tr><td>تطبيق الهاتف</td><td>Capacitor 8 (Android)</td></tr>
<tr><td>الاختبارات</td><td>Vitest 2 + Testing Library</td></tr>
<tr><td>فحص الكود</td><td>ESLint 9</td></tr>
</table>

<h2>8. البنية التقنية</h2>
<ul>
<li><strong>الواجهة:</strong> تطبيق React يحمّل البيانات مباشرة من Supabase عبر مكتبة @supabase/supabase-js.</li>
<li><strong>الخادم:</strong> لا يوجد خادم وسيط — التطبيق يتصل مباشرة بقاعدة البيانات عبر REST API.</li>
<li><strong>المنطق الحساس:</strong> مُنفَّذ كدوال PostgreSQL (RPC) مع صلاحيات SECURITY DEFINER.</li>
<li><strong>الأمان:</strong> Row Level Security مُفعَّل على جميع الجداول الـ23 مع 71 سياسة وصول.</li>
</ul>

<h2>9. متطلبات التشغيل</h2>
<ul>
<li>متصفح ويب حديث يدعم JavaScript ES2020+ (Chrome, Firefox, Safari, Edge).</li>
<li>اتصال بالإنترنت (التطبيق يتصل بقاعدة البيانات السحابية).</li>
<li>لحساب المسؤول: بريد مسجَّل في قائمة admin_allowlist.</li>
<li>لتطبيق أندرويد: Android 5.0+ (SDK 21+).</li>
</ul>

<h2>10. حالة الإنجاز والجاهزية</h2>
<table>
<tr><th>المكوّن</th><th>الحالة</th></tr>
<tr><td>منصة الويب</td><td>جاهزة للاستخدام</td></tr>
<tr><td>قاعدة البيانات</td><td>مُعدَّة بالكامل (23 جدولاً، 8 مسارات، 171 درساً)</td></tr>
<tr><td>نظام المصادقة</td><td>مكتمل</td></tr>
<tr><td>المسارات التعليمية</td><td>مكتملة (محتوى منشور)</td></tr>
<tr><td>الاختبارات</td><td>مكتملة (27 اختباراً، 91 سؤالاً)</td></tr>
<tr><td>النقاط والإنجازات</td><td>مكتمل للنقاط، غير مكتمل لعرض الإنجازات</td></tr>
<tr><td>الشهادات</td><td>مكتمل للإصدار والتحميل، غير مكتمل للتحقق العام</td></tr>
<tr><td>لوحة الإدارة</td><td>مكتملة جزئياً (لا تدعم الأسئلة)</td></tr>
<tr><td>تطبيق الأندرويد</td><td>مُعدّ غير مُختبَر (لا توجد نسخة APK/AAB)</td></tr>
<tr><td>الاختبارات البرمجية</td><td>5 اختبارات ناجحة</td></tr>
<tr><td>البناء (Build)</td><td>ناجح</td></tr>
</table>

<h2>11. الموارد والشروط اللازمة للتشغيل والصيانة</h2>
<ul>
<li>مشروع Supabase نشط (قاعدة بيانات + مصادقة + تخزين).</li>
<li>متغيرات البيئة: VITE_SUPABASE_URL و VITE_SUPABASE_ANON_KEY.</li>
<li>مسؤول تقني لإدارة المحتوى وإدخال الأسئلة (حالياً عبر قاعدة البيانات).</li>
<li>لاختبار ونشر تطبيق أندرويد: Android Studio + Gradle + جهاز اختبار.</li>
<li>لإصدار الشهادات: متصفح يدعم Canvas API.</li>
</ul>

<h2>12. نقاط القوة والقيمة المضافة</h2>
<ul>
<li>محتوى تعليمي تأسيسي كامل بالعربية (171 درساً في 8 مسارات).</li>
<li>نظام أمان متقدم (RLS + SECURITY DEFINER + منع تكرار النقاط).</li>
<li>شهادات احترافية بتصميم ذهبي/كحلي مع QR code مولَّد محلياً.</li>
<li>اختبارات تفاعلية مع خلط الخيارات ومراجعة الإجابات.</li>
<li>تصميم متجاوب يدعم الهاتف والحاسوب.</li>
<li>تغليف كتطبيق أندرويد جاهز تقنياً.</li>
<li>اختبارات برمجية تضمن جودة منطق إتمام الدروس.</li>
</ul>

<h2>13. آفاق التطوير</h2>
<ul>
<li>إضافة صفحة تحقق عامة من الشهادات.</li>
<li>تفعيل نظام الإشعارات.</li>
<li>إضافة إدارة الأسئلة لواجهة الإدارة.</li>
<li>نشر تطبيق الأندرويد في متجر Google Play.</li>
<li>دعم اللغة الفرنسية.</li>
<li>إضافة محتوى بمستويات متقدمة.</li>
<li>لوحة تحليلات للمسؤولين.</li>
</ul>

<h2>14. معلومات إضافية</h2>
<table>
<tr><th>البند</th><th>القيمة</th></tr>
<tr><td>الجهة المُصدِرة</td><td>ديوان مؤسسات الشباب — ولاية ميلة</td></tr>
<tr><td>تطوير المحتوى</td><td>أهراو زياد (مدرّب — منصة مُبْتَكِر)</td></tr>
<tr><td>رقم إصدار التطبيق</td><td>1.0</td></tr>
<tr><td>عدد الجداول في قاعدة البيانات</td><td>23</td></tr>
<tr><td>عدد الإجراءات المخزنة (RPC)</td><td>6</td></tr>
<tr><td>عدد سياسات الأمان (RLS)</td><td>71</td></tr>
<tr><td>إجمالي المدة التعليمية المقدرة</td><td>3,420 دقيقة (~57 ساعة)</td></tr>
</table>

<p class="note">هذه البطاقة التقنية جاهزة للتقديم الرسمي — مُبْتَكِر MOBTAKIR</p>

</body>
</html>
"""

out_path = os.path.join(os.path.dirname(__file__), '..', 'docs', 'البطاقة_التقنية_الرسمية.pdf')
HTML(string=html_content).write_pdf(out_path)
print(f'PDF created: {out_path}')
