-- Fix misplaced content from v1 migration and upgrade remaining quizzes.
-- v1 updated questions by ID but some IDs belonged to different quizzes than expected.

-- ======================================================================
-- FIX 1: Restore the AI quiz Q3 (587918a7) that got HTML DOCTYPE content
-- ======================================================================
UPDATE public.quiz_questions SET question = 'نظام توصيات يقترح أفلاماً بناءً على ما شاهدته سابقاً فقط. أي نوع من الذكاء الاصطناعي يمثل هذا النظام؟', explanation = 'هذا ذكاء اصطناعي ضيق (Narrow AI) — مصمم لمهمة محددة (التوصية) ولا يفهم سياقاً عاماً.' WHERE id = '587918a7-efb8-442b-b938-1aaabc0a8129';

-- Restore its options to AI-appropriate content
UPDATE public.quiz_options SET option_text = 'ذكاء اصطناعي ضيق (Narrow AI)', position = 1 WHERE id = (SELECT correct_option_id FROM public.quiz_answers WHERE question_id = '587918a7-efb8-442b-b938-1aaabc0a8129');
-- Update the answer key explanation
UPDATE public.quiz_answers SET explanation = 'نظام التوصيات ذكاء اصطناعي ضيق، مصمم لمهمة محددة فقط.' WHERE question_id = '587918a7-efb8-442b-b938-1aaabc0a8129';

-- ======================================================================
-- FIX 2: Restore AI prompt-writing quiz Q2 (aa8cd0c7) that got JS const content
-- ======================================================================
UPDATE public.quiz_questions SET question = 'أعطيت أداة ذكية تعليمة: "اكتب قصيدة". فكانت النتيجة عامة وضعيفة. ما التحسين الأفضل للتعبير عن التعليمة؟', explanation = 'التعليمات الفعالة للأدوات الذكية تتطلب تحديد الموضوع، الأسلوب، الطول، والجمهور بدقة.' WHERE id = 'aa8cd0c7-590f-41d2-9cdc-afb97782aa30';
UPDATE public.quiz_answers SET explanation = 'تخصيص التعليمة بالمعايير (الموضوع، الأسلوب، الطول) يحسّن جودة المخرجات.' WHERE question_id = 'aa8cd0c7-590f-41d2-9cdc-afb97782aa30';

-- ======================================================================
-- FIX 3: Restore AI prompt-writing quiz Q3 (b4563fdc) that got JS boolean content
-- ======================================================================
UPDATE public.quiz_questions SET question = 'أي من التعليمات التالية أكثر وضوحاً لبرنامج توليد الصور؟', explanation = 'التعليمة الواضحة تحدد الموضوع، الأسلوب الفني، الألوان، والتكوين بدقة.' WHERE id = 'b4563fdc-4de6-4bec-acd1-70c1673bfee3';
UPDATE public.quiz_answers SET explanation = 'كلما كانت التعليمة أكثر تحديداً (موضوع + أسلوب + تفاصيل) كانت النتيجة أدق.' WHERE question_id = 'b4563fdc-4de6-4bec-acd1-70c1673bfee3';

-- ======================================================================
-- FIX 4: Restore Soroban addition quiz Q1 (81ac9666) that got JS coercion content
-- ======================================================================
UPDATE public.quiz_questions SET question = 'عند الجمع على السوروبان: 7 + 5. ما الخطوة الأولى الصحيحة؟', explanation = 'تمثل 7 على عمود الآحاد، ثم تضيف 5 بدفع خرزة علوية واحدة. لكن القيمة 12 تحتاج ترحيلاً: تنزل الخرزات وترحّل 1 لعمود العشرات.' WHERE id = '81ac9666-18b3-44e1-8b2a-5990b7408c36';
UPDATE public.quiz_answers SET explanation = 'في الجمع الذي يتجاوز 9 في عمود واحد، نطبق الترحيل: نحتفظ بالآحاد وننقل 1 للعمود الأيسر.' WHERE question_id = '81ac9666-18b3-44e1-8b2a-5990b7408c36';

-- ======================================================================
-- UPGRADE: Real HTML quiz Q3 (4213b3b7) — was still the old simple question
-- ======================================================================
UPDATE public.quiz_questions SET question = 'حذف أحد المبرمجين السطر <!DOCTYPE html> من بداية الصفحة فظهرت مشاكل في عرض بعض العناصر. ما السبب الأرجح؟', explanation = 'DOCTYPE يُخبر المتصفح بصيغة HTML، وبدونه يدخل وضع المراوغة (quirks) الذي يغيّر عرض بعض العناصر.' WHERE id = '4213b3b7-9c57-496a-a80f-29fbc8c6bbb7';

-- ======================================================================
-- UPGRADE: Real JavaScript quiz questions (3a687ea1, e9b85af6, ab6ef430)
-- ======================================================================
UPDATE public.quiz_questions SET question = 'في كود فيه: const counter = 0 ثم counter = 5. ماذا يحدث عند التشغيل؟', explanation = 'const يمنع إعادة الإسناد بعد الإعلان، فيرفع المحرك خطأً TypeError.' WHERE id = '3a687ea1-0a3b-4fdc-85c5-30188f558c89';

UPDATE public.quiz_questions SET question = 'دالة ترجع نتيجة مقارنة بين عمرين (age1 > age2). أي نوع قيمة تُخزّن النتيجة في JavaScript؟', explanation = 'عمليات المقارنة ترجع قيمة منطقية (boolean) true أو false.' WHERE id = 'e9b85af6-6f2f-48fe-a852-520acaaeaea0';

UPDATE public.quiz_questions SET question = 'ما ناتج تنفيذ: let result = "5" + 3؛ ولماذا؟', explanation = 'عند دمج نص مع رقم يُحوّل الرقم إلى نص ويتم التسلسل، فالناتج "53" كنص وليس 8.' WHERE id = 'ab6ef430-f5e1-4265-9b27-bcf85c38359d';
