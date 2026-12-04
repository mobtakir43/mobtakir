/*
# Add entrepreneurship track quizzes (3 quizzes)

1. What changes
- Quiz 1: "اختبار: اكتشاف المشكلات" linked to lesson ent-1-1-discovering-problems
- Quiz 2: "اختبار: نموذج العمل التجاري" linked to lesson ent-2-2-business-model-canvas
- Quiz 3: "اختبار: الأهداف الذكية SMART" linked to lesson ent-5-2-smart-goals
- Each quiz has 4-5 questions with 4 options each, answer keys stored in quiz_answers

2. Security: No schema changes. Answer keys in quiz_answers table protected by existing RLS policies.
*/

-- Quiz 1: Discovering problems (lesson: 46c74424-dd77-4c59-8382-3e0d03a49c88)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('46c74424-dd77-4c59-8382-3e0d03a49c88', 'اختبار: اكتشاف المشكلات والاحتياجات', 'اختبر فهمك لاكتشاف المشكلات وتقييم الأفكار', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'ريادة الأعمال تبدأ من:', 'multiple_choice', 'ريادة الأعمال تبدأ من مشكلة حقيقية لا من فكرة مجردة.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'فكرة عبقرية', 1), (v_q, 'مشكلة حقيقية يحس بها الناس', 2), (v_q, 'رأس مال كبير', 3), (v_q, 'فريق متكامل', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'المشاريع الناجحة تحل مشاكل حقيقية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من صفات المشكلة الجيدة:', 'multiple_choice', 'المشكلة الجيدة محددة ومتكررة ويحس بها كثيرون.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'معقدة جداً', 1), (v_q, 'تظهر مرة واحدة', 2), (v_q, 'محددة ومتكررة ويحس بها كثيرون', 3), (v_q, 'لا يمكن حلها', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'المشكلة الجيدة تكون واضحة ومتكررة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'تقنية العصف الذهني تعني:', 'multiple_choice', 'تكتب أكبر عدد من الأفكار بدون فلترة.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'تقييم كل فكرة قبل كتابتها', 1), (v_q, 'كتابة أكبر عدد من الأفكار بدون فلترة', 2), (v_q, 'اختيار فكرة واحدة فقط', 3), (v_q, 'نسخ أفكار المشاريع الناجحة', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الكمية قبل الجودة في العصف الذهني.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'معيار القابلية في تقييم الأفكار يقصد به:', 'multiple_choice', 'القابلية تعني هل يمكن تنفيذها بمواردك الحالية.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'هل يحتاجها الناس؟', 1), (v_q, 'هل يمكن تنفيذها بمواردك؟', 2), (v_q, 'كم شخصاً ستفيده؟', 3), (v_q, 'هل تستمر بعد البداية؟', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'القابلية تقيس إمكانية التنفيذ.');
END $$;

-- Quiz 2: Business Model Canvas (lesson: ed23d216-f4e0-4288-9813-80fc73a7f797)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('ed23d216-f4e0-4288-9813-80fc73a7f797', 'اختبار: نموذج العمل التجاري', 'اختبر فهمك لنموذج Business Model Canvas', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'كم عدد عناصر Business Model Canvas؟', 'multiple_choice', 'يتكون من 9 عناصر أساسية.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, '5 عناصر', 1), (v_q, '7 عناصر', 2), (v_q, '9 عناصر', 3), (v_q, '12 عنصراً', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'البطاقة تتكون من 9 خانات.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'القيمة المضافة في نموذج العمل التجاري تعني:', 'multiple_choice', 'القيمة المضافة هي ما تقدمه لمستفيديك.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'من يساعدك في المشروع', 1), (v_q, 'ماذا تقدم لمستفيديك', 2), (v_q, 'كم تنفق على المشروع', 3), (v_q, 'كيف تصل للمستفيدين', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'القيمة المضافة هي جوهر ما تقدمه.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'النموذج الأولي (Prototype) يهدف إلى:', 'multiple_choice', 'اختبار الفكرة بأقل تكلفة قبل الاستثمار الكامل.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'استثمار كامل قبل الاختبار', 1), (v_q, 'اختبار الفكرة قبل الاستثمار الكامل', 2), (v_q, 'تسويق المنتج النهائي', 3), (v_q, 'تسجيل المشروع رسمياً', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'النموذج الأولي يوفر الوقت والمال.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'Pivot في ريادة الأعمال يعني:', 'multiple_choice', 'تغيير جزء من المشروع بناءً على ما تعلمته.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'إغلاق المشروع نهائياً', 1), (v_q, 'تغيير جزء من المشروع بناءً على ما تعلمته', 2), (v_q, 'زيادة الميزانية', 3), (v_q, 'تكرار نفس الخطة', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'Pivot تكيف وليس فشلاً.');
END $$;

-- Quiz 3: SMART Goals (lesson: 29aac784-1a9d-4c03-b8ee-361752319d29)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('29aac784-1a9d-4c03-b8ee-361752319d29', 'اختبار: الأهداف الذكية SMART', 'اختبر فهمك لمعايير SMART وكتابة الأهداف', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'ماذا يعني الحرف S في SMART؟', 'multiple_choice', 'S تعني Specific أي محدد.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'Simple (بسيط)', 1), (v_q, 'Specific (محدد)', 2), (v_q, 'Standard (قياسي)', 3), (v_q, 'Strategic (استراتيجي)', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'S = Specific = محدد.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'أي هدف يعتبر SMART؟', 'multiple_choice', 'الهدف SMART يكون محدداً وقابلاً للقياس والتحقيق وذو صلة ومحدد بزمن.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'نريد نجاح المشروع', 1), (v_q, 'تحسين الوضع', 2), (v_q, 'تسجيل 20 مشاركاً وإكمال 12 ورشة في 3 أشهر', 3), (v_q, 'زيادة الحضور', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'هدف محدد وقابل للقياس والتحقيق ومحدد بزمن.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'إدارة المخاطر تبدأ بـ:', 'multiple_choice', 'الخطوة الأولى هي تحديد المخاطر المحتملة.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'وضع خطة بديلة', 1), (v_q, 'تحديد المخاطر المحتملة', 2), (v_q, 'تجاهل المخاطر', 3), (v_q, 'زيادة الميزانية', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'لا يمكنك إدارة ما لم تحدده.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'مصدر تمويل مناسب لمشروع اجتماعي غير ربحي:', 'multiple_choice', 'المنح والتمويل الجماعي مناسب للمشاريع الاجتماعية.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'قرض بنك بفائدة', 1), (v_q, 'منحة أو تمويل جماعي', 2), (v_q, 'بيع أسهم الشركة', 3), (v_q, 'لا يحتاج تمويلاً', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'المنح والتمويل الجماعي مناسبان للمشاريع الاجتماعية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'قياس أثر المشروع يكون بـ:', 'multiple_choice', 'الأرقام والمؤشرات والاستبيان قبل/بعد هي الأدوات الموضوعية.', 5) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'انطباعات شخصية فقط', 1), (v_q, 'أرقام ومؤشرات واستبيان قبل/بعد', 2), (v_q, 'عدد المعجبين على فيسبوك', 3), (v_q, 'رأي المؤطر فقط', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'البيانات الموضوعية أقوى من الانطباعات.');
END $$;