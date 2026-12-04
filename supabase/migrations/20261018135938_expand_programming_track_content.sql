/*
# Expand programming track with real multi-lesson Arabic content

1. What changes
- Update the 7 existing placeholder lessons in the programming track with real, detailed Arabic educational content.
- Add 2 additional lessons per module (positions 2 and 3), bringing each module to 3 lessons.
- All new lessons are published and ready for learners.

2. Content scope
- Module 1: Programming concepts and computational thinking (3 lessons)
- Module 2: HTML and CSS fundamentals (3 lessons)
- Module 3: JavaScript basics (3 lessons)
- Module 4: Interactive web pages (3 lessons)
- Module 5: Mobile app concepts (3 lessons)
- Module 6: Database fundamentals (3 lessons)
- Module 7: Final project (3 lessons)

3. Security
- No schema changes. All inserts respect existing RLS policies.
- No new tables or columns.

4. Safety
- Existing lesson IDs are preserved (UPDATE only).
- New lessons use INSERT with explicit slug to avoid conflicts.
*/

-- Module 1: مقدمة في البرمجة والتفكير المنطقي
UPDATE lessons SET
  title = 'ما هي البرمجة ولماذا نتعلمها؟',
  slug = 'prog-1-1-what-is-programming',
  objectives = ARRAY['تعريف البرمجة وأهميتها في حياتنا اليومية','تمييز أنواع لغات البرمجة','فهم دور المبرمج في حل المشكلات'],
  content = 'البرمجة هي كتابة مجموعة من التعليمات التي يفهمها الحاسوب لتنفيذ مهمة معينة. تخيل أنك تعطي وصفة طبخ لشخص لا يعرف الطبخ إطلاقاً: كل خطوة يجب أن تكون واضحة ودقيقة. البرمجة بهذا المعنى هي فن تحويل الأفكار إلى تعليمات قابلة للتنفيذ. البرنامج هو مجموعة من التعليمات المرتبة التي تعالج بيانات وتنتج نتيجة. في عالمنا اليوم، البرمجة تدخل في كل شيء: تطبيقات الهاتف، المواقع، أنظمة البنوك، السيارات الذكية، وحتى الألعاب. تعلم البرمجة ينمي التفكير المنطقي وحل المشكلات ويفتح أبواباً مهنية واسعة.',
  examples = 'مثال: تطبيق "واتساب" هو برنامج كتبه مبرمجون بلغات برمجة مختلفة. عندما تضغط زر الإرسال، ينفذ التطبيق تعليمات برمجية تأخذ رسالتك وترسلها عبر الإنترنت إلى صديقك. مثال آخر: آلة البيع في النادي الشبابي — داخلها برنامج بسيط يتحقق من قيمة العملة المُدخلة ثم يُسقط المشروب المختار.',
  practical_activity = 'اكتب قائمة بـ 5 تطبيقات أو برامج تستخدمها يومياً. لكل واحد، اكتب سطراً واحداً يصف المشكلة التي يحلها. مثلاً: "تطبيق الخريطة — يحل مشكلة العثور على طريق لمكان لم أزره من قبل".',
  review_questions = ARRAY['بكلماتك الخاصة، ما هي البرمجة؟','اذكر مثالين على برامج تستخدمها في حياتك اليومية','لماذا يُقال إن البرمجة تنمي التفكير المنطقي؟'],
  resources = ARRAY['موقع code.org لدروس تفاعلية مجانية','قناة YouTube: مقالات تعليمية للبرمجة بالعربية'],
  estimated_minutes = 30,
  updated_at = now()
WHERE id = '4867c606-2678-4687-9ca3-5cda19d07e25';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('33542f3a-d8c0-4a88-b799-ee509d6ce2cf', 'التفكير الحاسوبي وحل المشكلات', 'prog-1-2-computational-thinking',
  ARRAY['فهم مفهوم التفكير الحاسوبي وأركانه الأربعة','تطبيق التحليل decomposition على مشكلة واقعية','تمييز الأنماط pattern recognition في البيانات'],
  'التفكير الحاسوبي هو أسلوب في حل المشكلات يعتمد على أربعة أركان: التحليل (تفكيك المشكلة الكبيرة إلى أجزاء صغيرة)، التعرف على الأنماط (البحث عن تشابهات بين المشكلات)، التجريد (تجاهل التفاصيل غير المهمة والتركيز على الجوهر)، وتصميم الخوارزميات (كتابة خطوات الحل بشكل مرتب وواضح). هذه المهارات ليست مقتصرة على المبرمجين فقط —它们 تساعد في تنظيم أي عمل معقد.',
  'مثال: تنظيم حفل شبابي في المؤسسة. بدل التعامل مع الحفل ككتلة واحدة، نفككه: المكان، الضيوف، البرنامج، الضيافة، النقل. نلاحظ أنماط من حفلات سابقة (مثلاً الحضور يزيد عند توفير وسائل نقل). نتجاهل تفاصيل غير مهمة (لون المناديل). ونكتب خوارزمية: 1) حجز القاعة 2) إرسال الدعوات 3) تجهيز البرنامج 4) تأكيد الضيوف.',
  'اختر مشكلة من حياتك اليومية (مثلاً: تنظيم دروسك أو ترتيب غرفتك). طبق أركان التفكير الحاسوبي الأربعة عليها واكتب نتيجة كل ركن.',
  ARRAY['ما هي أركان التفكير الحاسوبي الأربعة؟','كيف يساعد التحليل (decomposition) في حل مشكلة معقدة؟','اذكر مثالاً على التعرف على الأنماط في موقف يومي'],
  ARRAY['موقع CS Unplugged بأنشطة تفاعلية بدون حاسوب','كتاب "التفكير الحاسوبي" لمؤلفين متخصصين'],
  35, 'مبتدئ', 2, 'published'),

('33542f3a-d8c0-4a88-b799-ee509d6ce2cf', 'الخوارزميات والمخططات الانسيابية', 'prog-1-3-algorithms-flowcharts',
  ARRAY['تعريف الخوارزمية وخصائصها','قراءة وفهم المخططات الانسيابية','كتابة خوارزمية بسيطة لمشكلة يومية'],
  'الخوارزمية هي مجموعة مرتبة من الخطوات المنتهية التي تحل مشكلة معينة. لكي تكون الخوارزمية صحيحة يجب أن تكون: محددة (كل خطوة واضحة بلا لبس)، منتهية (تنتهي بعد عدد محدود من الخطوات)، فعالة (لا تحتوي على خطوات زائدة)، وتنتج نتيجة صحيحة. المخطط الانسيابي (Flowchart) هو رسم بياني للخوارزمية يستخدم أشكالاً قياسية: بيضاوي للبداية والنهاية، مستطيل للعمليات، معين للقرارات، وسهم لتدفق الخطوات.',
  'مثال: خوارزمية تحضير كوب شاي. 1) اغلي الماء 2) ضع كيس الشاي في الكوب 3) اسكب الماء 4) انتظر 3 دقائق 5) أضف السكر حسب الرغبة 6) قدم الشاي. مخطط انسيابي: بيضاوي "بداية" → مستطيل "اغلي الماء" → مستطيل "ضع كيس الشاي" → معين "هل تريد سكر؟" ← نعم → "أضف سكر" / لا → بيضاوي "نهاية".',
  'اكتب خوارزمية من 5-7 خطوات لتنظيم مكتبتك. ثم ارسم مخططاً انسيابياً بسيطاً لها على ورقة مع استخدام الأشكال القياسية.',
  ARRAY['ما هي الخصائص الأربع للخوارزمية الصحيحة؟','ما الفرق بين المستطيل والمعين في المخطط الانسيابي؟','اكتب خوارزمية بسيطة لعملية يومية'],
  ARRAY['موقع Lucidchart لرسم المخططات الانسيابية مجاناً','فيديوهات تعليمية عن الخوارزميات بالعربية'],
  35, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 2: التعرف على HTML وCSS
UPDATE lessons SET
  title = 'هيكل صفحة الويب: HTML',
  slug = 'prog-2-1-html-structure',
  objectives = ARRAY['فهم دور HTML في بناء صفحات الويب','تمييز الوسوم الأساسية وترويسة الصفحة','كتابة صفحة HTML بسيطة'],
  content = 'HTML (HyperText Markup Language) هي اللغة التي تصف هيكل صفحة الويب. تتكون من وسوم (tags) تُحاط بأقواس زاوية. كل وسم له معنى: <h1> لعنوان كبير، <p> لفقرة نص، <img> لصورة، <a> لرابط. الصفحة تبدأ بـ <!DOCTYPE html> ثم وسم <html> يحتوي على <head> (معلومات الصفحة غير المرئية) و <body> (المحتوى الذي يراه الزائر). المتصفح يقرأ هذه الوسوم ويعرضها بشكل منظم.',
  examples = 'مثال صفحة بسيطة:\n<!DOCTYPE html>\n<html>\n  <head>\n    <title>نادي الشباب</title>\n  </head>\n  <body>\n    <h1>مرحباً بكم في نادي الشباب</h1>\n    <p>هنا نتعلم البرمجة والابتكار.</p>\n  </body>\n</html>',
  practical_activity = 'أنشئ ملفاً نصياً وسمّه index.html. اكتب فيه صفحة HTML تعرّف بك (عنوان، فقرة عن اهتماماتك، وقائمة بثلاث مهارات تريد تعلمها). افتح الملف في المتصفح.',
  review_questions = ARRAY['ما الفرق بين head و body؟','اكتب وسم عنوان كبير ووسم فقرة','لماذا نحتاج DOCTYPE في بداية الصفحة؟'],
  resources = ARRAY['موقع MDN Web Docs مرجع شامل للـ HTML','موقع W3Schools دروس تفاعلية مجانية'],
  estimated_minutes = 40,
  updated_at = now()
WHERE id = '193cf92c-b035-4641-a518-6bc410005761';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('cd45015c-f0ea-4aca-bd48-4fedc1963e20', 'الوسوم المتقدمة في HTML', 'prog-2-2-advanced-html',
  ARRAY['استخدام وسوم القوائم والجداول','إدراج الصور والروابط بشكل صحيح','فهم وسوم الدلالة (semantic tags)'],
  'القوائم نوعان: مرقمة <ol> وغير مرقمة <ul>، كل عنصر داخل <li>. الجدول يُبنى بـ <table> ويحتوي صفوف <tr> وخلايا <td>. الروابط تُكتب: <a href="https://example.com">نص الرابط</a>. الصور: <img src="photo.jpg" alt="وصف الصورة">. وسوم الدلالة الحديثة تساعد المحركات على فهم الصفحة: <header> للترويسة، <nav> للقائمة، <main> للمحتوى، <footer> للتذييل، <section> للأقسام.',
  'مثال قائمة:\n<ul>\n  <li>البرمجة</li>\n  <li>التصميم</li>\n  <li>التطوع</li>\n</ul>\n\nمثال جدول:\n<table>\n  <tr><th>الاسم</th><th>العمر</th></tr>\n  <tr><td>يوسف</td><td>17</td></tr>\n</table>',
  'أضف إلى صفحتك السابقة: قائمة باهتماماتك، صورة (يمكن استخدام رابط صورة من الإنترنت)، جدولاً بمعلوماتك (الاسم، العمر، المؤسسة)، وقسم ترويسة وتذييل.',
  ARRAY['ما الفرق بين ul و ol؟','اكتب كود لإدراج صورة بوصف بديل','اذكر ثلاثة وسوم دلالة حديثة ووظيفة كل منها'],
  ARRAY['موقع MDN قسم HTML Elements','موقع HTML.com دروس للمبتدئين'],
  40, 'مبتدئ', 2, 'published'),

('cd45015c-f0ea-4aca-bd48-4fedc1963e20', 'تنسيق الصفحات بـ CSS', 'prog-2-3-css-styling',
  ARRAY['فهم دور CSS في تنسيق صفحات الويب','استخدام الخصائص الأساسية: الألوان والخطوط والهوامش','تطبيق التنسيق بثلاث طرق: سطري، داخلي، خارجي'],
  'CSS (Cascading Style Sheets) هي لغة تنسق مظهر صفحة HTML. بدون CSS تكون الصفحة بيضاء وغير جذابة. القاعدة الأساسية: selector { property: value; } مثلاً: h1 { color: blue; font-size: 24px; }. يمكن تطبيق CSS ثلاث طرق: سطري (داخل وسم style="...")، داخلي (داخل <style> في head)، خارجي (ملف .css منفصل يُربط بـ <link>). الطريقة الخارجية أفضل لأنها تفصل المحتوى عن التنسيق.',
  'مثال ملف style.css:\nbody {\n  font-family: Arial, sans-serif;\n  background: #f0f4f8;\n  margin: 0;\n  padding: 20px;\n}\nh1 {\n  color: #073b4c;\n  text-align: center;\n}\np {\n  line-height: 1.6;\n  color: #333;\n}',
  'أنشئ ملف style.css واربطه بصفحتك. أضف تنسيقاً: لون خلفية، خط مناسب، هوامش، ولون لعنوان h1. جرّب تغيير قيم الخصائص ولاحظ الفرق.',
  ARRAY['اكتب قاعدة CSS تجعل كل الفقرات بلون رمادي','ما الفرق بين الطريقة الخارجية والسطرية لتطبيق CSS؟','اكتب selector ينسق جميع عناصر القائمة'],
  ARRAY['موقع CSS Tricks','موقع MDN قسم CSS'],
  40, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 3: أساسيات JavaScript
UPDATE lessons SET
  title = 'المتغيرات وأنواع البيانات في JavaScript',
  slug = 'prog-3-1-variables-datatypes',
  objectives = ARRAY['فهم مفهوم المتغير وتعريفه في JavaScript','تمييز أنواع البيانات الأساسية','إجراء عمليات حسابية ومنطقية بسيطة'],
  content = 'المتغير هو صندوق نضع فيه قيمة يمكن استخدامها لاحقاً في البرنامج. في JavaScript نُعرف المتغير بـ let أو const. let للقيمة التي تتغير، const للقيمة الثابتة. أنواع البيانات الأساسية: number (أرقام)، string (نص بين علامتي تنصيص)، boolean (true/false)، null (قيمة فارغة مقصودة)، undefined (قيمة غير معرفة). يمكن جمع الأرقام (+) وضربها (*) وقسمتها (/). النصوص تُجمع بعامل + أيضاً.',
  examples = 'let age = 17;\nconst name = "يوسف";\nlet isStudent = true;\nlet result = 5 + 3; // = 8\nlet greeting = "مرحباً " + name; // = مرحباً يوسف\n\n// تغيير قيمة let\nage = 18; // صحيح\n// name = "أحمد"; // خطأ! const لا يتغير',
  practical_activity = 'افتح أدوات المطوّر في المتصفح (F12 ثم Console). عرّف 3 متغيرات: اسمك، عمرك، ومؤسستك. اطبعها باستخدام console.log. جرّب جمع رقمين وطباعة الناتج.',
  review_questions = ARRAY['ما الفرق بين let و const؟','اذكر أربعة أنواع بيانات في JavaScript','اكتب كود يجمع بين نص ورقم ويطبعه'],
  resources = ARRAY['موقع MDN JavaScript Guide','موقع JavaScript.info دروس شاملة'],
  estimated_minutes = 45,
  updated_at = now()
WHERE id = 'b593a035-ea87-4faf-ae40-473582725552';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('531803e1-4082-4721-8629-ac423b8d6af8', 'الشروط والقرارات في JavaScript', 'prog-3-2-conditions',
  ARRAY['فهم الجمل الشرطية if/else','استخدام عوامل المقارنة والمنطق','كتابة برامج تتخذ قرارات حسب المدخلات'],
  'الجملة الشرطية if تُنفذ كوداً فقط إذا كان شرط معين صحيحاً. البنية: if (شرط) { كود } else { كود بديل }. عوامل المقارنة: === (يساوي)، !== (لا يساوي)، > (أكبر)، < (أصغر)، >= (أكبر أو يساوي)، <= (أصغر أو يساوي). العوامل المنطقية: && (و)، || (أو)، ! (نفي). يمكن استخدام else if لعدة شروط.',
  'مثال:\nlet grade = 85;\nif (grade >= 90) {\n  console.log("ممتاز");\n} else if (grade >= 70) {\n  console.log("جيد");\n} else {\n  console.log("يحتاج تحسين");\n}\n// الناتج: جيد',
  'اكتب برنامجاً يسأل عمر المستخدم (باستخدام prompt) ثم يطبع رسالة مناسبة: "أنت قاصر" إذا كان العمر أقل من 18، و "أنت بالغ" إذا كان 18 أو أكثر. جرّب قيماً مختلفة.',
  ARRAY['اكتب جملة if تتحقق من أن الرقم أكبر من 10','ما الفرق بين === و == ؟','كيف تستخدم && للتحقق من شرطين معاً؟'],
  ARRAY['موقع MDN: Conditional Statements','كورس JavaScript مجاني على freeCodeCamp'],
  40, 'مبتدئ', 2, 'published'),

('531803e1-4082-4721-8629-ac423b8d6af8', 'الحلقات التكرارية (Loops)', 'prog-3-3-loops',
  ARRAY['فهم دور الحلقات في تكرار العمليات','استخدام for و while بشكل صحيح','كتابة برامج تستخدم الحلقات لحل مشكلات'],
  'الحلقة تكرر تنفيذ كود عدة مرات. حلقة for تُستخدم عندما نعرف عدد المرات: for (let i = 0; i < 5; i++) { ... } تنفذ الكود 5 مرات. حلقة while تُستخدم عندما لا نعرف العدد بالضبط: while (شرط) { ... } تتكرر طالما الشرط صحيح. انتبه: إذا لم يتغير الشرط داخل الحلقة، ستتكرر إلى ما لا نهاية (حلقة لانهائية).',
  'مثال for:\nfor (let i = 1; i <= 5; i++) {\n  console.log("التكرار رقم " + i);\n}\n// يطبع: التكرار رقم 1 ... التكرار رقم 5\n\nمثال while:\nlet count = 3;\nwhile (count > 0) {\n  console.log(count);\n  count--;\n}\n// يطبع: 3، 2، 1',
  'اكتب برنامجاً يطبع جدول الضرب للرقم 7 (من 7×1 إلى 7×10) باستخدام حلقة for. ثم اكتب نسخة أخرى باستخدام while.',
  ARRAY['اكتب حلقة for تطبع الأرقام من 1 إلى 10','متى تستخدم while بدلاً من for؟','ما الذي يسبب الحلقة اللانهائية وكيف تتجنبها؟'],
  ARRAY['موقع MDN: Loops and iteration','موقع JavaScript.info قسم Loops'],
  40, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 4: إنشاء صفحة ويب تفاعلية
UPDATE lessons SET
  title = 'التفاعل مع المستخدم: الأحداث والدوال',
  slug = 'prog-4-1-events-functions',
  objectives = ARRAY['فهم مفهوم الدالة (function) وكيفية تعريفها','استخدام أحداث DOM مثل النقر والإدخال','ربط الأحداث بالدوال لإنشاء تفاعل'],
  content = 'الدالة (function) هي كتلة كود تُنفذ عند استدعائها. تُعرّف بـ: function greet(name) { return "مرحباً " + name; }. الأحداث (events) هي تفاعلات المستخدم: نقر بالماوس (click)، إدخال نص (input)، تحميل الصفحة (load). نربط الحدث بالعنصر عبر addEventListener. DOM (Document Object Model) هو تمثيل الصفحة كشجرة عناصر يمكن التعامل معها عبر JavaScript: document.getElementById أو querySelector.',
  examples = 'HTML:\n<button id="myBtn">اضغط هنا</button>\n\nJavaScript:\nconst btn = document.getElementById("myBtn");\nbtn.addEventListener("click", function() {\n  alert("تم النقر على الزر!");\n});\n\n// دالة مع 参数\nfunction add(a, b) {\n  return a + b;\n}\nlet result = add(5, 3); // 8',
  practical_activity = 'أنشئ صفحة فيها زر وعدّاد. في كل مرة تضغط الزر يزيد العداد بواحد ويعرض الرقم الجديد على الصفحة. تلميح: استخدم متغيراً لتخزين العدد وحدث click لتحديثه.',
  review_questions = ARRAY['اكتب دالة تستقبل رقمين وتعيد الأكبر','كيف تربط حدث النقر بزر معين؟','ما هو DOM وما دوره في التفاعل؟'],
  resources = ARRAY['موقع MDN: DOM Events','موقع JavaScript.info قسم Events'],
  estimated_minutes = 45,
  updated_at = now()
WHERE id = '607cc1bf-9e59-43a7-bc75-ddba0ee22319';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('e741c3e4-ec52-4b67-b25f-946e82ae3d66', 'التحكم بعناصر الصفحة بـ DOM', 'prog-4-2-dom-manipulation',
  ARRAY['تحديد عناصر الصفحة وتعديلها بالـ JavaScript','تغيير النصوص والأنماط ديناميكياً','إنشاء عناصر جديدة وإضافتها للصفحة'],
  'التحكم بـ DOM يعني تعديل الصفحة من خلال JavaScript. يمكن تحديد العنصر: document.getElementById("id") أو document.querySelector(".class"). تعديل النص: element.textContent = "نص جديد". تعديل التنسيق: element.style.color = "red". إنشاء عنصر جديد: const p = document.createElement("p"); p.textContent = "فقرة جديدة"; document.body.appendChild(p). إخفاء عنصر: element.style.display = "none".',
  'مثال:\nconst title = document.querySelector("h1");\ntitle.textContent = "عنوان جديد";\ntitle.style.color = "#073b4c";\n\n// إضافة عنصر\nconst newP = document.createElement("p");\nnewP.textContent = "هذه فقرة أُضيفت بالـ JavaScript";\ndocument.body.appendChild(newP);',
  'أنشئ صفحة فيها قائمة مهام بسيطة: حقل إدخال وزر "إضافة". عند الضغط على الزر، يُضاف ما كتبه المستخدم كعنصر جديد في القائمة. تلميح: استخدم createElement و appendChild.',
  ARRAY['كيف تغيّر نص عنصر بـ id="title"؟','اكتب كوداً ينشئ عنصر <li> ويضيفه لقائمة موجودة','كيف تخفي عنصراً من الصفحة؟'],
  ARRAY['موقع MDN: DOM Manipulation','كورس DOM على freeCodeCamp'],
  45, 'متوسط', 2, 'published'),

('e741c3e4-ec52-4b67-b25f-946e82ae3d66', 'تخزين البيانات في المتصفح', 'prog-4-3-local-storage',
  ARRAY['فهم LocalStorage وحفظ البيانات في المتصفح','استخدام setItem و getItem','ربط التخزين بواجهة تفاعلية'],
  'LocalStorage يسمح بحفظ بيانات في متصفح المستخدم تبقى موجودة حتى بعد إغلاق الصفحة. التخزين: localStorage.setItem("key", "value"). الاسترجاع: localStorage.getItem("key"). الحذف: localStorage.removeItem("key"). القيم تُحفظ كنصوص، لذا نستخدم JSON.stringify و JSON.parse لحفظ الكائنات والقوائم.',
  'مثال حفظ قائمة:\nlet tasks = ["دراسة", "رياضة", "تطوع"];\nlocalStorage.setItem("tasks", JSON.stringify(tasks));\n\n// استرجاعها\nlet saved = JSON.parse(localStorage.getItem("tasks"));\nconsole.log(saved); // ["دراسة", "رياضة", "تطوع"]',
  'حسّن تطبيق قائمة المهام من الدرس السابق: اجعل المهام تُحفظ في LocalStorage بحيث تبقى موجودة بعد إعادة تحميل الصفحة. عند فتح الصفحة، اقرأ المهاس من LocalStorage واعرضها.',
  ARRAY['كيف تحفظ قيمة في LocalStorage؟','لماذا نستخدم JSON.stringify عند حفظ قائمة؟','اكتب كوداً يحذف عنصراً من LocalStorage'],
  ARRAY['موقع MDN: Web Storage API','موقع JavaScript.info قسم LocalStorage'],
  35, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 5: التعرف على تطبيقات الهاتف
UPDATE lessons SET
  title = 'أنواع تطبيقات الهاتف ومنصاتها',
  slug = 'prog-5-1-mobile-app-types',
  objectives = ARRAY['تمييز أنواع تطبيقات الهاتف: أصلية، هجينة، وويب','فهم مزايا وعيوب كل نوع','اختيار النوع المناسب لمشروع شبابي'],
  content = 'تطبيقات الهاتف ثلاثة أنواع: 1) التطبيقات الأصلية (Native): تُكتب بلغة خاصة بكل نظام (Swift لنظام iOS و Kotlin لنظام Android). سريعة وقوية لكن تتطلب كتابة كودين منفصلين. 2) التطبيقات الهجينة (Hybrid/Cross-platform): تُكتب مرة واحدة وتعمل على النظامين. أمثلة: React Native، Flutter، Capacitor. أسرع في التطوير لكن قد تكون أقل أداءً. 3) تطبيقات الويب (PWA): مواقع تعمل كتطبيقات داخل المتصفح. لا تحتاج تثبيت لكنها محدودة الميزات.',
  examples = 'مثال من الواقع: تطبيق "أناس" (Anghami) لل música هو تطبيق هجين مكتوب بـ React Native — كود واحد يعمل على iOS و Android. تطبيق "يوتيوب" الأصلي مكتوب بلغات أصلية لكل نظام. موقع إذاعة الشباب可以作为 PWA يعمل داخل المتصفح بدون تثبيت.',
  practical_activity = 'اكتب قائمة بـ 5 تطبيقات على هاتفك. لكل واحد، خمّن هل هو أصلي أم هجين أم ويب. ابحث في الإنترنت للتأكد من تخمينك واكتب النتيجة.',
  review_questions = ARRAY['ما الفرق بين التطبيقات الأصلية والهجينة؟','اذكر ميزة وعيباً لتطبيقات الويب (PWA)','أي نوع تنصح به لمشروع شبابي بميزانية محدودة ولماذا؟'],
  resources = ARRAY['مقال مقارنة Flutter و React Native','موقع Capacitor.js لتحويل الويب لتطبيق'],
  estimated_minutes = 35,
  updated_at = now()
WHERE id = '22266101-0e43-4e60-be3f-ff5b2d31b00c';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('5fe172a0-18f5-4c46-ba60-013cb75bf58e', 'مقدمة إلى React Native و Capacitor', 'prog-5-2-react-native-capacitor',
  ARRAY['فهم فكرة كتابة كود واحد لمنصتين','التعرف على بنية مشروع Capacitor','تحويل صفحة ويب لتطبيق هاتف بسيط'],
  'Capacitor أداة تحول تطبيق الويب (HTML/CSS/JS) إلى تطبيق هاتف حقيقي يمكن تثبيته من المتجر. الفكرة: تكتب موقعاً عادياً، ثم يُغلّفه Capacitor داخل "متصفح" خاص يعمل كتطبيق أصلي. React Native مختلف: لا يستخدم HTML بل مكوّنات خاصة (Views) تتحول إلى عناصر أصلية. Capacitor أبسط للمبتدئين لأنه يستخدم مهارات الويب التي تعلمتها. خطوات Capacitor: 1) أنشئ موقعاً 2) ثبّت Capacitor 3) أضف منصة Android/iOS 4) ابنِ التطبيق 5) شغّله على الهاتف.',
  'مثال بنية المشروع:\nmy-app/\n  dist/          ← ملفات الويب بعد البناء\n  android/       ← مشروع Android\n  capacitor.config.ts\n\nأوامر أساسية:\nnpx cap add android\nnpx cap sync\nnpx cap open android',
  'إذا كان لديك مشروع ويب بسيط (مثل صفحة قائمة المهام من الدروس السابقة)، اتبع خطوات Capacitor لتحويله إلى تطبيق Android. إذا لم يكن لديك بيئة Android، اكتب الخطوات على ورقة كخطة عمل.',
  ARRAY['ما الذي يفعله Capacitor بمشروع الويب؟','اكتب أمر إضافة منصة Android في Capacitor','ما الفرق بين Capacitor و React Native؟'],
  ARRAY['وثائق Capacitor الرسمية: capacitorjs.com','مقال: تحويل تطبيق ويب لتطبيق هاتف'],
  40, 'متوسط', 2, 'published'),

('5fe172a0-18f5-4c46-ba60-013cb75bf58e', 'تجربة المستخدم في تطبيقات الهاتف', 'prog-5-3-mobile-ux',
  ARRAY['فهم مبادئ تصميم تجربة المستخدم للهاتف','تمييز الفرق بين تصميم الهاتف والمكتب','تطبيق إرشادات الاستخدام بيد واحدة'],
  'تصميم تطبيقات الهاتف يختلف عن المواقع: الشاشة أصغر، الإصبع بدل الفأرة، والاستخدام أثناء الحركة. مبادئ مهمة: 1) الأزرار الكبيرة (44px على الأقل) للنقر السهل. 2) التخطيط بيد واحدة: العناصر المهمة في النصف السفلي حيث يصل الإبهام. 3) تنقل بسيط: شريط سفلي بـ 3-5 أزرار. 4) نصوص قصيرة وواضحة. 5) ألوان متباينة لقراءة في الشمس. 6) أيقونات مفهومة بدل نصوص طويلة. 7) ردود فعل فورية: اهتزاز أو لون عند النقر.',
  'مثال سيئ: زر صغير 20px في أعلى الشاشة — صعب الوصول بيد واحدة. مثال جيد: زر "إضافة" دائري كبير في أسفل اليمين — سهل الوصول بالأبهام. مثال على شريط سفلي: واتساب يستخدم 4 تبويبات (مكالمات، محادثات، حالة، إعدادات) كلها متاحة بإصبع واحد.',
  'ارسم على ورقة تخطيطاً (wireframe) لتطبيق إدارة أنشطة النادي الشبابي. ضع: شريط تنقل سفلي بـ 3 أقسام، زر إضافة بارز، وقائمة بالأنشطة. تأكد أن كل عناصر التحكم في النصف السفلي.',
  ARRAY['لماذا يجب أن تكون الأزرار كبيرة في تطبيقات الهاتف؟','ما مبدأ "الاستخدام بيد واحدة"؟','اذكر ثلاثة فروق بين تصميم الهاتف والمكتب'],
  ARRAY['مقال: Mobile UX Best Practices','موقع Material Design guidelines'],
  35, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 6: مقدمة إلى قواعد البيانات
UPDATE lessons SET
  title = 'ما هي قاعدة البيانات ولماذا نحتاجها؟',
  slug = 'prog-6-1-what-is-database',
  objectives = ARRAY['تعريف قاعدة البيانات وفهم دورها','تمييز بين قواعد البيانات العلائقية وغير العلائقية','فهم مفهوم الجدول والصف والعمود'],
  content = 'قاعدة البيانات هي مجموعة منظمة من البيانات تُخزن إلكترونياً وتُسترجع بسهولة. بدل حفظ البيانات في ملفات نصية مبعثرة، نضعها في جداول منظمة. القاعدة العلائقية (Relational) مثل PostgreSQL و MySQL تنظم البيانات في جداول مرتبطة بعلاقات. كل جدول له أعمدة (columns) تصف نوع البيانات وصفوف (rows) تمثل كل سجل. مثلاً جدول "الطلاب" يحتوي أعمدة: id، الاسم، العمر، المؤسسة. كل صف يمثل طالباً واحداً.',
  examples = 'مثال جدول "الطلاب":\n| id | الاسم    | العمر | المؤسسة     |\n| 1  | يوسف    | 17    | نادي ميلة   |\n| 2  | أمين    | 18    | نادي سيدي   |\n| 3  | سارة    | 16    | نادي ميلة   |\n\nعلاقة: جدول "التسجيلات" يربط الطلاب بالمسارات:\n| student_id | track_id |\n| 1          | prog     |\n| 2          | math     |',
  practical_activity = 'صمم على ورقة جدولين: "المسارات" (id، العنوان، المستوى) و"الدروس" (id، العنوان، المسار_id). املأ كل جدول بـ 3 صفوف. ارسم خطاً يربط كل درس بمساره لإظهار العلاقة.',
  review_questions = ARRAY['ما الفرق بين العمود والصف في جدول قاعدة البيانات؟','لماذا نفضل قاعدة البيانات على الملفات النصية؟','اكتب مثالاً على جدولين مرتبطين بعلاقة'],
  resources = ARRAY['موقع PostgreSQL Tutorial','كورس SQL مجاني على Khan Academy'],
  estimated_minutes = 35,
  updated_at = now()
WHERE id = 'da3304b2-cdfa-4374-8ce7-a1f7226f8b0b';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('17f1b9fc-537d-45c8-8816-ca6ec8104978', 'أساسيات SQL: الاستعلام والتصفية', 'prog-6-2-sql-basics',
  ARRAY['فهم جملة SELECT لاسترجاع البيانات','استخدام WHERE لتصفية النتائج','تطبيق ORDER BY و LIMIT لترتيب وتحديد النتائج'],
  'SQL (Structured Query Language) هي اللغة التي نتخاطب بها مع قاعدة البيانات. SELECT للاسترجاع: SELECT name, age FROM students;. WHERE للتصفية: SELECT * FROM students WHERE age > 17;. ORDER BY للترتيب: SELECT * FROM students ORDER BY name ASC;. LIMIT لتقييد العدد: SELECT * FROM students LIMIT 5;. النجمة (*) تعني "كل الأعمدة".',
  'أمثلة:\n-- جميع الطلاب الأكبر من 17\nSELECT * FROM students WHERE age > 17;\n\n-- أسماء الطلاب مرتبة تصاعدياً\nSELECT name FROM students ORDER BY name ASC;\n\n-- أول 3 طلاب فقط\nSELECT * FROM students LIMIT 3;\n\n-- طلاب من نادي ميلة\nSELECT * FROM students WHERE institution = "نادي ميلة";',
  'اكتب 5 استعلامات SQL على جدول افتراضي "الدروس" (id، title، level، duration_minutes): 1) كل الدروس 2) الدروس المتقدمة فقط 3) الدروس مرتبة بالمدة 4) أقصر 3 دروس 5) دروس المستوى المبتدئ.',
  ARRAY['اكتب استعلاماً يجيب كل أعمدة جدول students','كيف تختار الطلاب الأكبر من 16 سنة؟','اكتب استعلاماً يرتب النتائج تنازلياً ويأخذ أول 5'],
  ARRAY['موقع SQLBolt دروس تفاعلية مجانية','موقع W3Schools SQL Tutorial'],
  40, 'مبتدئ', 2, 'published'),

('17f1b9fc-537d-45c8-8816-ca6ec8104978', 'إدخال وتحديث وحذف البيانات', 'prog-6-3-insert-update-delete',
  ARRAY['استخدام INSERT لإضافة صفوف جديدة','استخدام UPDATE لتعديل بيانات موجودة','استخدام DELETE لحذف صفوف بشكل آمن'],
  'ثلاث عمليات أساسية بعد الاسترجاع: INSERT تضيف صفّاً: INSERT INTO students (name, age) VALUES ("خالد", 17);. UPDATE تعدّل صفوفاً موجودة: UPDATE students SET age = 18 WHERE id = 1;. DELETE تحذف صفوفاً: DELETE FROM students WHERE id = 3;. تحذير: إذا نسيت WHERE في UPDATE أو DELETE، سيتأثر كل الجدول! احرص دائماً على تحديد الصفوف بدقة.',
  'أمثلة:\n-- إضافة طالب جديد\nINSERT INTO students (name, age, institution)\nVALUES ("خالد", 17, "نادي ميلة");\n\n-- تحديث عمر طالب\nUPDATE students SET age = 18 WHERE id = 2;\n\n-- حذف طالب\nDELETE FROM students WHERE id = 5;\n\n-- خطير! يحذف كل الطلاب (بدون WHERE)\n-- DELETE FROM students; -- لا تفعل هذا!',
  'اكتب SQL لتنفيذ ما يلي على جدول "الدروس": 1) أضف درساً جديداً 2) غيّر مستوى درس من مبتدئ إلى متوسط 3) احذف درساً بمعرف معين. انتبه: استخدم WHERE في كل عملية تحديث أو حذف.',
  ARRAY['اكتب جملة INSERT تضيف طالباً جديداً','لماذا يجب دائماً استخدام WHERE مع UPDATE؟','اكتب جملة DELETE تحذف طالباً بمعرف 3'],
  ARRAY['موقع SQLBolt قسم INSERT/UPDATE/DELETE','موقع Mode Analytics SQL Tutorial'],
  35, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 7: مشروع تطبيقي نهائي
UPDATE lessons SET
  title = 'تخطيط المشروع النهائي وتحديد المتطلبات',
  slug = 'prog-7-1-project-planning',
  objectives = ARRAY['تحديد فكرة مشروع ويب عملي','كتابة متطلبات المشروع ووظائفه','رسم تخطيط أولي للواجهات'],
  content = 'قبل كتابة أي كود، يجب التخطيط. ابدأ بفكرة تحل مشكلة حقيقية في محيطك: مثلاً "موقع لتسجيل أنشطة النادي الشبابي" أو "تطبيق لإدارة حضور الورشات". اكتب: 1) المشكلة: ما الذي يعاني منه المستخدم حالياً؟ 2) الحل: كيف يساعد تطبيقك؟ 3) المتطلبات الوظيفية: ماذا يجب أن يفعل التطبيق؟ (قائمة ميزات). 4) المتطلبات غير الوظيفية: السرعة، سهولة الاستخدام، العمل على الهاتف. 5) الجمهور المستهدف: من سيستخدم التطبيق؟',
  examples = 'مثال وثيقة متطلبات:\nالمشكلة: المسؤول عن النادي يكتتب حضور الورشات يدوياً في ورق يُفقد.\nالحل: صفحة ويب تسجّل الحضور رقمياً وتحفظه.\nالمتطلبات الوظيفية:\n- إضافة مشارك جديد\n- تسجيل الحضور لكل ورشة\n- عرض إحصائيات الحضور\n- البحث عن مشارك بالاسم\nالمتطلبات غير الوظيفية: يعمل على الهاتف، سريع، واجهة عربية.',
  practical_activity = 'اكتب وثيقة متطلبات لمشروعك (نصف صفحة). حدد: المشكلة، الحل، 4 ميزات أساسية، الجمهور المستهدف. ثم ارسم تخطيطاً (wireframe) للواجهة الرئيسية على ورقة.',
  review_questions = ARRAY['لماذا نخطط للمشروع قبل كتابة الكود؟','ما الفرق بين المتطلبات الوظيفية وغير الوظيفية؟','اكتب 3 متطلبات وظيفية لمشروع تحبه'],
  resources = ARRAY['قالب وثيقة متطلبات (PRD) مجاني','موقع Excalidraw للرسم التخطيطي'],
  estimated_minutes = 40,
  updated_at = now()
WHERE id = 'd7a45e42-e8c6-452a-a496-0a9caf1992b4';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
VALUES
('d8904741-5f5b-4a32-942d-bd8e97b1c49e', 'بناء المشروع خطوة بخطوة', 'prog-7-2-build-project',
  ARRAY['تقسيم المشروع إلى مهام صغيرة قابلة للتنفيذ','تطبيق مهارات HTML/CSS/JS المكتسبة','اختبار كل جزء قبل الانتقال للتيالي'],
  'الآن نبدأ البناء. قسّم المشروع إلى مهام صغيرة: 1) الهيكل HTML: أنشئ index.html مع الترويسة والتنقل والمحتوى. 2) التنسيق CSS: أضف style.css بألوان وخطوط وتخطيط متجاوب. 3) التفاعل JavaScript: أضف main.js للوظائف (إضافة، حذف، بحث). 4) الحفظ: استخدم LocalStorage لحفظ البيانات. 5) الاختبار: جرّب كل ميزة على المتصفح. لا تنتقل لميزة جديدة حتى تعمل الحالية. ابدأ بالأبسط (عرض قائمة) ثم أضف التعقيد تدريجياً.',
  'مثال هيكلة الملفات:\nmy-project/\n  index.html      ← الهيكل\n  style.css        ← التنسيق\n  main.js          ← التفاعل\n\nمثال ربط الملفات في index.html:\n<link rel="stylesheet" href="style.css">\n<script src="main.js"></script>',
  'ابدأ بكتابة ملف index.html لمشروعك. أضف الترويسة والتنقل والمحتوى الأساسي. ثم أضف style.css بتنسيق أساسي. اختبر الصفحة في المتصفح قبل المتابعة.',
  ARRAY['لماذا نقسّم المشروع إلى مهام صغيرة؟','اكتب هيكلة ملفات مشروع بسيط','متى تنتقل من ميزة إلى أخرى؟'],
  ARRAY['مقال: كيف تبني أول مشروع ويب','موقع Frontend Mentor لمشاريع تدريبية'],
  50, 'متوسط', 2, 'published'),

('d8904741-5f5b-4a32-942d-bd8e97b1c49e', 'اختبار المشروع وعرضه', 'prog-7-3-test-present',
  ARRAY['اختبار المشروع وتحديد الأخطاء وإصلاحها','تحسين تجربة المستخدم بناءً على ملاحظات','عرض المشروع وتوثيقه للاستفادة منه'],
  'الاختبار جزء أساسي من التطوير. اختبر: 1) كل زر يعمل كما متوقع. 2) المدخلات الفارغة أو الخاطئة لا تكسر التطبيق. 3) التطبيق يعمل على الهاتف (استخدم أدوات المطوّر F12 ثم Toggle Device). 4) البيانات تُحفظ وتُسترجع بشكل صحيح. اعرض المشروع لزميل أو مؤطر واطلب ملاحظاته. ثم حسّن بناءً عليها. أخيراً، اكتب ملف README قصير يشرح: ما المشروع، كيف يشغل، ما الميزات.',
  'مثال ملف README:\n# نادي الحضور\nتطبيق ويب لإدارة حضور ورشات النادي الشبابي.\n\n## الميزات\n- إضافة مشارك جديد\n- تسجيل الحضور\n- عرض الإحصائيات\n- البحث بالاسم\n\n## التشغيل\nافتح index.html في المتصفح.\n\n## التقنيات\nHTML, CSS, JavaScript, LocalStorage',
  'اختبر مشروعك بـ 5 سيناريوهات (إضافة، حذف، بحث، حفظ، تحميل). اكتب قائمة بالأخطاء التي وجدتها وأصلحها. اعرض المشروع لشخص واحد على الأقل واكتب ملاحظته. أنشئ ملف README.',
  ARRAY['ما هي أنواع الاختبار التي تجريها على مشروعك؟','لماذا تطلب ملاحظات من مستخدمين آخرين؟','اكتب هيكل ملف README لمشروعك'],
  ARRAY['مقال: Manual Testing for Web Apps','موقع makeareadme.com لإنشاء README'],
  40, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;