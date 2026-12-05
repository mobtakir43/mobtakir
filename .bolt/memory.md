# Project memory

## Product intent & audience

- منصة «مُبتكر» (موقع + نسخة أندرويد سابقاً) — تُنشر على دومين مخصص `https://mobtakirdz.dpdns.org` عبر GitHub Pages (مستودع `mobtakir43/mobtakir`، فرع `main`).
- الجمهور: أعضاء النادي؛ الواجهة عربية (RTL) بالكامل.
- الوظائف الأساسية: صفحة رئيسية، تسجيل دخول/تسجيل، صفحات أعضاء، لوحة إدارة، صفحة `/reset-password` (الرابط الداخلي الوحيد).
- الاعتماد الخلفي: Supabase (قاعدة بيانات + مصادقة) — لا يُمسّ أي من الجداول أو السياسات أو المفاتيح.

## Brand personality & voice

- الهوية الرسمية: شعار نادي المسار للعلوم والتكنولوجيا والسياحة + الاسم الكامل؛ نبرة عربية رسمية-مجتمعية.
- هوية قديمة باسم «مُبْتَكِر» أُزيلت ولا يُعاد استخدامها.

## Visual design & UX direction

- الشعار والاسم في: Splash (ويب + أندرويد)، شاشة الدخول، والهيدر العام؛ أيقونة الأندرويد من شعار النادي.
- رسائل الأخطاء والواجهات الاحتياطية بالعربية واحترافية (مثل شاشة Error Boundary وزر إعادة تحميل)؛ التفاصيل التقنية في Console فقط، لا تُعرض للمستخدم النهائي.

## Decisions, constraints & rationale

- **سبب الصفحة البيضاء الجذري**: `src/lib/supabase.ts` كان ينهار عند غياب `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` وقت البناء على GitHub Actions (لا أسرار ولا تمرير في الـ Workflow) — أُصلح بحيث لا ينهار التطبيق، وتُمرر القيم في الـ Workflow من أسرار المستودع بنفس الاسمين.
- **النشر**: workflow واحد `.github/workflows/deploy-vite.yml` (npm ci → typecheck → build مع متغيرات البيئة → تحقق من `dist/index.html` و`dist/assets` → Pages artifact → deploy). حُذف workflow القديم `jekyll-gh-pages.yml` لمنع تضارب النشر. Source في Pages = GitHub Actions.
- **التنقل**: بلا React Router — تنقل داخلي بالحالة؛ أُضيف `public/404.html` لإعادة توجيه الروابط المباشرة/تحديث الصفحة (يغطي `/reset-password`).
- **Vite**: `base: '/'` صحيح للدومين المخصص؛ لا استخدام `/mobtakir/` في المسارات.
- **Error handling**: Error Boundary في `src/main.tsx`؛ فشل الخدمات الثانوية (أخبار/إشعارات) لا يُسقط التطبيق؛ يُمنع try/catch فارغ أو بيانات Mock.
- بناء + typecheck يجب أن ينجحا قبل اعتماد أي تغيير؛ لا mock data ولا إخفاء أخطاء.
- حفاظ صارم: لا تغيير في التصميم/الهوية/الألوان/الخطوط/الصفحات/الميزات/بيانات Supabase/RLS/الأسرار.
- إرشادات عامة من `.bolt/prompt` مطبقة (JSX + Tailwind + lucide-react فقط، alias `@/`).

## Open questions & assumptions

- المستخدم لم يرفع بعد التغييرات إلى GitHub ولا أضاف السرّين `VITE_SUPABASE_URL` و`VITE_SUPABASE_ANON_KEY` في أسرار Actions — الجاهزية الفعلية على الدومين غير مؤكدة (لا يمكن اختبار الدومين/GitHub Actions من البيئة).
- لم يُحدد دليل ألوان/هوية رسمي — الألوان مستنتجة من الشعار.
- افتراض أن الصورة المرفقة هي الشعار الرسمي المعتمد الوحيد.