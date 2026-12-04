/*
# Add quizzes for programming track lessons

1. What changes
- Add a 3-question quiz for the JavaScript variables lesson (module 3, lesson 1)
- Add a 3-question quiz for the HTML structure lesson (module 2, lesson 1)
- Add a 3-question quiz for the computational thinking lesson (module 1, lesson 2)
- Each quiz has questions, options, and a private answer key (quiz_answers)
- All quizzes are published and grade server-side via submit_quiz_attempt

2. Security
- No schema changes. quiz_answers table is already restricted to editor/admin SELECT.
- Scores computed by SECURITY DEFINER function, not client-supplied.
*/

-- Quiz for "التفكير الحاسوبي وحل المشكلات" (lesson slug: prog-1-2-computational-thinking)
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid;
  v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid;
  v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid;
  v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-1-2-computational-thinking' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;

  INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
  VALUES (v_lesson_id, 'اختبار التفكير الحاسوبي', 'اختبر فهمك لأركان التفكير الحاسوبي', 60, 'published')
  RETURNING id INTO v_quiz_id;

  -- Q1
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما هي الأركان الأربعة للتفكير الحاسوبي؟', 'multiple_choice', 'التفكير الحاسوبي يشمل: التحليل، التعرف على الأنماط، التجريد، وتصميم الخوارزميات.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'التحليل، الأنماط، التجريد، الخوارزميات', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'القراءة، الكتابة، الحفظ، المراجعة', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'الجمع، الطرح، الضرب، القسمة', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'الأركان الأربعة هي: التحليل (decomposition)، التعرف على الأنماط (pattern recognition)، التجريد (abstraction)، وتصميم الخوارزميات (algorithm design).');

  -- Q2
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما معنى التحليل (decomposition) في التفكير الحاسوبي؟', 'multiple_choice', 'التحليل يعني تفكيك مشكلة كبيرة إلى أجزاء صغيرة قابلة للإدارة.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'تفكيك المشكلة الكبيرة إلى أجزاء صغيرة', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'حذف المشكلة وتجاهلها', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'تكرار المشكلة عدة مرات', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, 'التحليل هو تفكيك المشكلة المعقدة إلى أجزاء أصغر وأسهل للحل.');

  -- Q3
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي مما يلي مثال على التعرف على الأنماط؟', 'multiple_choice', 'التعرف على الأنماط يعني ملاحظة تشابهات بين مشكلات أو مواقف مختلفة.', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'ملاحظة أن الحضور يزيد دائماً عند توفير وسائل نقل', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'كتابة قائمة بأسماء الحضور', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'حجز القاعة للحدث', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'التعرف على الأنماط هو ملاحظة تكرار ظاهرة معينة (مثل زيادة الحضور عند توفير النقل) والاستفادة منها.');
END $$;

-- Quiz for "هيكل صفحة الويب: HTML" (lesson slug: prog-2-1-html-structure)
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid; v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid; v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid; v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-2-1-html-structure' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;

  INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
  VALUES (v_lesson_id, 'اختبار HTML', 'اختبر فهمك لهيكل صفحة الويب', 60, 'published')
  RETURNING id INTO v_quiz_id;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما الفرق بين head و body في HTML؟', 'multiple_choice', 'head يحتوي معلومات غير مرئية و body يحتوي المحتوى المرئي.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'head لمعلومات الصفحة غير المرئية و body للمحتوى المرئي', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'head للعناوين و body للصور فقط', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'لا يوجد فرق بينهما', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'head يحتوي على معلومات مثل العنوان والروابط غير المرئية، بينما body يحتوي كل ما يراه الزائر.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي وسم يُستخدم لعنوان كبير في الصفحة؟', 'multiple_choice', 'وسم h1 يُستخدم للعنوان الرئيسي الأكبر.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '<h1>', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '<p>', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '<div>', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, 'وسم <h1> يُستخدم للعنوان الرئيسي. هناك أيضاً h2، h3... بترتيب تنازلي في الحجم.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'لماذا نضع <!DOCTYPE html> في بداية الصفحة؟', 'multiple_choice', 'DOCTYPE يخبر المتصفح بنوع وإصدار الصفحة (HTML5).', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'لإخبار المتصفح أن الصفحة HTML5', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'لإظهار عنوان الصفحة', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'لإضافة تنسيق CSS', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'DOCTYPE يخبر المتصفح بأن المستند HTML5 حتى يعرضه بشكل صحيح.');
END $$;

-- Quiz for "المتغيرات وأنواع البيانات في JavaScript" (lesson slug: prog-3-1-variables-datatypes)
-- Note: A quiz already exists for the JS lesson from seed_learning_quizzes. We update it.
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid; v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid; v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid; v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-3-1-variables-datatypes' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  -- The existing quiz for this lesson was seeded with the old lesson ID.
  -- Since the lesson ID hasn't changed, the quiz is still linked. Let's check and update.
  SELECT id INTO v_quiz_id FROM quizzes WHERE lesson_id = v_lesson_id LIMIT 1;
  IF v_quiz_id IS NULL THEN
    INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
    VALUES (v_lesson_id, 'اختبار JavaScript: المتغيرات والأنواع', 'اختبر فهمك للمتغيرات وأنواع البيانات', 60, 'published')
    RETURNING id INTO v_quiz_id;
  ELSE
    UPDATE quizzes SET title = 'اختبار JavaScript: المتغيرات والأنواع', description = 'اختبر فهمك للمتغيرات وأنواع البيانات', status = 'published', updated_at = now() WHERE id = v_quiz_id;
    DELETE FROM quiz_questions WHERE quiz_id = v_quiz_id;
  END IF;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما الفرق بين let و const في JavaScript؟', 'multiple_choice', 'let للقيمة المتغيرة و const للقيمة الثابتة.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'let للقيمة المتغيرة و const للقيمة الثابتة', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'let و const متطابقان تماماً', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'const للقيمة المتغيرة و let للثابتة', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'let يسمح بتغيير القيمة لاحقاً، بينما const لا يمكن تغييره بعد تعريفه.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي نوع بيانات يمثل قيمة صحيحة أو خاطئة؟', 'multiple_choice', 'النوع boolean يقبل true أو false فقط.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'boolean', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'string', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'number', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, 'النوع boolean يقبل قيمتين فقط: true (صحيح) أو false (خطأ).');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما ناتج: let x = "5" + 3 ؟', 'multiple_choice', 'عامل + مع نص يحوّل الرقم إلى نص ويدمجهما.', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '"53" (دمج النصوص)', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '8 (جمع رقمي)', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'خطأ (Error)', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'عند استخدام + مع نص ورقم، يتحول الرقم إلى نص ويُدمج معه. فالناتج "53" وليس 8.');
END $$;

-- Quiz for "الشروط والقرارات في JavaScript" (lesson slug: prog-3-2-conditions)
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid; v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid; v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid; v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-3-2-conditions' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;

  INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
  VALUES (v_lesson_id, 'اختبار الشروط والقرارات', 'اختبر فهمك للجمل الشرطية', 60, 'published')
  RETURNING id INTO v_quiz_id;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما الذي تفعله جملة else؟', 'multiple_choice', 'else تُنفذ كوداً بديلاً عندما يكون شرط if خاطئاً.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'تنفذ كوداً بديلاً عندما يكون شرط if خاطئاً', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'تعيد تنفيذ جملة if مرة أخرى', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'تنهي البرنامج فوراً', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'else تقدم مساراً بديلاً ينفذ عندما لا يتحقق شرط if.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي عامل يتحقق من المساواة الصارمة (نفس القيمة ونفس النوع)؟', 'multiple_choice', '=== يتحقق من القيمة والنوع معاً.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '===', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '==', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '=', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, '=== يقارن القيمة والنوع معاً (strict equality). == يقارن القيمة فقط وقد يحوّل النوع.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما ناتج: if (5 > 3 && 2 > 8) { ... } ؟', 'multiple_choice', '&& تتطلب كلا الشرطين صحيحاً، والثاني خاطئ فالنتيجة false.', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'false (لا يُنفذ الكود)', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'true (يُنفذ الكود)', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'خطأ في الكتابة', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'العامل && (و) يتطلب أن يكون كلا الشرطين صحيحاً. 5 > 3 صحيح لكن 2 > 8 خاطئ، فالنتيجة false ولا يُنفذ الكود.');
END $$;

-- Quiz for "أنواع تطبيقات الهاتف ومنصاتها" (lesson slug: prog-5-1-mobile-app-types)
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid; v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid; v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid; v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-5-1-mobile-app-types' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;

  INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
  VALUES (v_lesson_id, 'اختبار أنواع تطبيقات الهاتف', 'اختبر فهمك لأنواع التطبيقات', 60, 'published')
  RETURNING id INTO v_quiz_id;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما ميزة التطبيقات الهجينة (Hybrid)؟', 'multiple_choice', 'التطبيقات الهجينة تكتب مرة واحدة وتعمل على منصتين.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'كتابة كود واحد يعمل على iOS و Android', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'أداء أعلى من التطبيقات الأصلية', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'لا تحتاج إلى كتابة كود إطلاقاً', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'الميزة الرئيسية للتطبيقات الهجينة هي كتابة الكود مرة واحدة وتشغيله على عدة منصات.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي لغة تُستخدم لتطبيقات iOS الأصلية؟', 'multiple_choice', 'Swift هي لغة iOS الأصلية.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'Swift', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'Kotlin', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'Python', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, 'Swift هي لغة البرمجة الأصلية لتطبيقات iOS. أما Kotlin فهو لنظام Android.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما المقصود بتطبيقات الويب (PWA)؟', 'multiple_choice', 'PWA مواقع تعمل كتطبيقات داخل المتصفح بدون تثبيت.', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'مواقع تعمل كتطبيقات داخل المتصفح بدون تثبيت', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'تطبيقات تُثبت من المتجر فقط', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'تطبيقات تعمل بدون إنترنت إطلاقاً', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'تطبيقات الويب التقدمية (PWA) هي مواقع تتصرف كتطبيقات داخل المتصفح ولا تحتاج تثبيتاً من المتجر.');
END $$;

-- Quiz for "ما هي قاعدة البيانات ولماذا نحتاجها؟" (lesson slug: prog-6-1-what-is-database)
DO $$
DECLARE
  v_lesson_id uuid;
  v_quiz_id uuid;
  v_q1_id uuid; v_q1_opt1 uuid; v_q1_opt2 uuid; v_q1_opt3 uuid;
  v_q2_id uuid; v_q2_opt1 uuid; v_q2_opt2 uuid; v_q2_opt3 uuid;
  v_q3_id uuid; v_q3_opt1 uuid; v_q3_opt2 uuid; v_q3_opt3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'prog-6-1-what-is-database' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;

  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;

  INSERT INTO quizzes (lesson_id, title, description, passing_score, status)
  VALUES (v_lesson_id, 'اختبار قواعد البيانات', 'اختبر فهمك لأساسيات قواعد البيانات', 60, 'published')
  RETURNING id INTO v_quiz_id;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'ما الذي يمثله الصف (row) في جدول قاعدة البيانات؟', 'multiple_choice', 'الصف يمثل سجلاً واحداً.', 1)
  RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'سجل واحد من البيانات', 1) RETURNING id INTO v_q1_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'نوع البيانات', 2) RETURNING id INTO v_q1_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'اسم الجدول', 3) RETURNING id INTO v_q1_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1_opt1, 'الصف (row) يمثل سجلاً واحداً في الجدول، مثل بيانات طالب واحد.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'لماذا نفضل قاعدة البيانات على الملفات النصية؟', 'multiple_choice', 'قواعد البيانات منظمة وقابلة للاستعلام والبحث بكفاءة.', 2)
  RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'لأنها منظمة وقابلة للاستعلام والبحث بكفاءة', 1) RETURNING id INTO v_q2_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'لأنها أرخص من الملفات', 2) RETURNING id INTO v_q2_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'لأنها لا تحتاج حاسوباً', 3) RETURNING id INTO v_q2_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2_opt1, 'قواعد البيانات توفر تنظيماً واستعلاماً وكفاءة لا توفرها الملفات النصية العادية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position)
  VALUES (v_quiz_id, 'أي مما يلي مثال على قاعدة بيانات علائقية؟', 'multiple_choice', 'PostgreSQL قاعدة بيانات علائقية تستخدم الجداول والعلاقات.', 3)
  RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'PostgreSQL', 1) RETURNING id INTO v_q3_opt1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'Microsoft Word', 2) RETURNING id INTO v_q3_opt2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'Photoshop', 3) RETURNING id INTO v_q3_opt3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3_opt1, 'PostgreSQL قاعدة بيانات علائقية (Relational) تنظم البيانات في جداول مرتبطة بعلاقات.');
END $$;