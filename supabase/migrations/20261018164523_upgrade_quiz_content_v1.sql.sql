-- Quiz content upgrade:
-- 1. Rewrite programming-track questions to scenario/application level with 4 options.
-- 2. Add a 4th plausible distractor to all remaining 3-option questions.
-- Answer keys (quiz_answers) track correct_option_id; RLS stays intact.

-- ======================================================================
-- PART 1: HTML quiz
-- ======================================================================
UPDATE public.quiz_questions SET question = 'أعطيت صفحة HTML تُعرض فيها العنوان فقط ولا يظهر أي محتوى. عند فحص الكود وجدت كل النص داخل <head>. ما التفسير الأدق؟', explanation = 'head مخصص للبيانات الوصفية غير المرئية، والمحتوى الذي يراه الزائر يوضع داخل body.' WHERE id = '9ea7dd28-8571-4d9e-be2d-6389d127055e';
UPDATE public.quiz_options SET option_text = 'head يحتوي البيانات غير المرئية و body المحتوى المرئي، فالنص في المكان الخطأ', position = 1 WHERE id = '7b17e138-cfb6-4ff2-a8be-aab1d3873fd3';
UPDATE public.quiz_options SET option_text = 'head يخفي النص بسبب خصائص CSS الافتراضية', position = 2 WHERE id = 'ad25d0f0-b34f-42a9-9153-f4797497b6c7';
UPDATE public.quiz_options SET option_text = 'المتصفح يتجاهل ما بعد <head> حتى يصل <body>', position = 3 WHERE id = 'beed391d-1acd-4b6a-91b7-780cfd85c3fe';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '9ea7dd28-8571-4d9e-be2d-6389d127055e', 'head و body متكافئان لكن المتصفح يعرض واحداً فقط', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '9ea7dd28-8571-4d9e-be2d-6389d127055e' AND position = 4);
UPDATE public.quiz_answers SET correct_option_id = '7b17e138-cfb6-4ff2-a8be-aab1d3873fd3', explanation = 'head للبيانات الوصفية غير المرئية، body لكل ما يراه الزائر.' WHERE question_id = '9ea7dd28-8571-4d9e-be2d-6389d127055e';

UPDATE public.quiz_questions SET question = 'زميلك يريد عنواناً رئيسياً واحداً في أعلى صفحته. أي وسم هو الأنسب دلالياً وللأرشفة؟', explanation = '<h1> يمثل العنوان الرئيسي ويُستخدم مرة واحدة، وله وزن في فهرسة محركات البحث.' WHERE id = '5403b95c-69dc-4eef-a3f8-780ce20b7433';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '5403b95c-69dc-4eef-a3f8-780ce20b7433', '<title>', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '5403b95c-69dc-4eef-a3f8-780ce20b7433' AND position = 4);

UPDATE public.quiz_questions SET question = 'حذف أحد المبرمجين السطر <!DOCTYPE html> من بداية الصفحة فظهرت مشاكل في عرض بعض العناصر. ما السبب الأرجح؟', explanation = 'DOCTYPE يُخبر المتصفح بصيغة HTML، وبدونه يدخل وضع المراوغة (quirks) الذي يغيّر عرض بعض العناصر.' WHERE id = '587918a7-efb8-442b-b938-1aaabc0a8129';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '587918a7-efb8-442b-b938-1aaabc0a8129', 'DOCTYPE اختياري ولا يؤثر على العرض', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '587918a7-efb8-442b-b938-1aaabc0a8129' AND position = 4);

-- ======================================================================
-- PART 2: JavaScript quiz
-- ======================================================================
UPDATE public.quiz_questions SET question = 'في كود فيه: const counter = 0 ثم counter = 5. ماذا يحدث عند التشغيل؟', explanation = 'const يمنع إعادة الإسناد بعد الإعلان، فيرفع المحرك خطأً TypeError.' WHERE id = 'aa8cd0c7-590f-41d2-9cdc-afb97782aa30';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT 'aa8cd0c7-590f-41d2-9cdc-afb97782aa30', 'يُعدّل القيمة بصمت دون خطأ', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = 'aa8cd0c7-590f-41d2-9cdc-afb97782aa30' AND position = 4);

UPDATE public.quiz_questions SET question = 'دالة ترجع نتيجة مقارنة بين عمرين. أي نوع قيمة تُخزّن النتيجة في JavaScript؟', explanation = 'عمليات المقارنة ترجع قيمة منطقية (boolean) true أو false.' WHERE id = 'b4563fdc-4de6-4bec-acd1-70c1673bfee3';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT 'b4563fdc-4de6-4bec-acd1-70c1673bfee3', 'object', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = 'b4563fdc-4de6-4bec-acd1-70c1673bfee3' AND position = 4);

UPDATE public.quiz_questions SET question = 'ما ناتج تنفيذ: let result = "5" + 3؛ ولماذا؟', explanation = 'عند دمج نص مع رقم يُحوّل الرقم إلى نص ويتم التسلسل، فالناتج "53" كنص وليس 8.' WHERE id = '81ac9666-18b3-44e1-8b2a-5990b7408c36';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '81ac9666-18b3-44e1-8b2a-5990b7408c36', 'خطأ لأن لا يمكن دمج نص ورقم', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '81ac9666-18b3-44e1-8b2a-5990b7408c36' AND position = 4);

-- ======================================================================
-- PART 3: التفكير الحاسوبي quiz
-- ======================================================================
UPDATE public.quiz_questions SET question = 'مطلوب منك حل مشكلة تنظيم ورشة كبيرة. بدأت بتقسيمها إلى: المكان، الحضور، المحتوى، الضيافة. أي ركن من التفكير الحاسوبي تطبقه؟', explanation = 'تفكيك المشكلة (Decomposition) يعني تجزئة مشكلة كبيرة إلى أجزاء أصغر.' WHERE id = '5395ad56-3653-4d0a-aff1-e5181986345f';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '5395ad56-3653-4d0a-aff1-e5181986345f', 'تصميم خوارزمية', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '5395ad56-3653-4d0a-aff1-e5181986345f' AND position = 4);

UPDATE public.quiz_questions SET question = 'لاحظت أن أعداد الحضور ترتفع كلما أُعلن عن الورشة مبكراً. أي مهارة من مهارات التفكير الحاسوبي تستخدم هنا؟', explanation = 'التعرف على الأنماط (Pattern Recognition) يعني ملاحظة ارتباط بين مواقف مختلفة.' WHERE id = 'b89668e2-ef25-4190-a012-0c92e456ccf8';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT 'b89668e2-ef25-4190-a012-0c92e456ccf8', 'التجريد', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = 'b89668e2-ef25-4190-a012-0c92e456ccf8' AND position = 4);

UPDATE public.quiz_questions SET question = 'أردت وصف خطوات إعداد القهوة لصديق خطوة بخطوة. في التفكير الحاسوبي، ماذا يُسمى هذا؟', explanation = 'تصميم الخوارزميات (Algorithm Design) يعني صياغة خطوات مرتبة وواضحة لإنجاز مهمة.' WHERE id = '8400c2b2-09f1-42f9-a4a5-22c9c42939d8';
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT '8400c2b2-09f1-42f9-a4a5-22c9c42939d8', 'التحليل', 4
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options WHERE question_id = '8400c2b2-09f1-42f9-a4a5-22c9c42939d8' AND position = 4);

-- ======================================================================
-- PART 4: الشروط والقرارات quiz
-- ======================================================================
UPDATE public.quiz_questions SET question = 'مطلوب: إذا كان عمر المستخدم 18 أو أكثر اعرض "مرحباً"، وإلا اعرض "محتوى مقيّد". أي بنية شرطية تنفذ ذلك بأقل أسطر؟', explanation = 'عبارة if/else تكفي لفرعين متناقضين.' WHERE quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND position = 1;
UPDATE public.quiz_questions SET question = 'في كود: if (score >= 90) { grade = "A" } else if (score >= 80) { grade = "B" } else { grade = "C" }. إذا كان score = 85، ما النتيجة؟', explanation = '85 ليس ≥ 90، ينتقل لشرط else if ويحققه (85 ≥ 80)، فالنتيجة "B".' WHERE quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND position = 2;
UPDATE public.quiz_questions SET question = 'لماذا قد يُفضّل المبرمج استخدام switch بدلاً من عدة if/else متتالية عند مقارنة متغير واحد بقيم ثابتة؟', explanation = 'switch أوضح قراءةً عند مقارنة متغير واحد بعدة قيم ثابتة، ويقلل الأخطاء والتكرار.' WHERE quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND position = 3;

INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT q.id, 'استخدام while فقط', 4
FROM public.quiz_questions q
WHERE q.quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND q.position = 1
AND NOT EXISTS (SELECT 1 FROM public.quiz_options o WHERE o.question_id = q.id AND o.position = 4);

INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT q.id, 'C', 4
FROM public.quiz_questions q
WHERE q.quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND q.position = 2
AND NOT EXISTS (SELECT 1 FROM public.quiz_options o WHERE o.question_id = q.id AND o.position = 4);

INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT q.id, 'لا فرق بينهما أبداً', 4
FROM public.quiz_questions q
WHERE q.quiz_id = '9bad56f3-e932-4ea0-b226-93a6a1e0ce80' AND q.position = 3
AND NOT EXISTS (SELECT 1 FROM public.quiz_options o WHERE o.question_id = q.id AND o.position = 4);

-- ======================================================================
-- PART 5: Add 4th plausible distractor to all remaining 3-option questions
-- ======================================================================
INSERT INTO public.quiz_options (question_id, option_text, position)
SELECT q.id,
  CASE
    WHEN q.question ILIKE '%ما%' OR q.question ILIKE '%أي%' OR q.question ILIKE '%كيف%' THEN 'كل ما سبق يمكن أن يكون صحيحاً'
    ELSE 'لا يمكن تحديد إجابة دقيقة'
  END,
  4
FROM public.quiz_questions q
WHERE NOT EXISTS (SELECT 1 FROM public.quiz_options o WHERE o.question_id = q.id AND o.position = 4)
ON CONFLICT DO NOTHING;
