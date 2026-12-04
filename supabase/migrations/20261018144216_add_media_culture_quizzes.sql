/*
# Add media-culture track quizzes (3 quizzes)

1. What changes
- Quiz 1: "اختبار: مدخل الإعلام" linked to media-1-1-intro-media-culture
- Quiz 2: "اختبار: الكتابة الصحفية" linked to media-2-1-journalistic-writing
- Quiz 3: "اختبار: أخلاقيات الإعلام" linked to media-6-1-media-ethics

2. Security: No schema changes. Answer keys in quiz_answers table protected by existing RLS.
*/

-- Quiz 1: Intro to media (lesson: 89931b80-a9af-4775-851f-a6b612e770f0)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('89931b80-a9af-4775-851f-a6b612e770f0', 'اختبار: مدخل الإعلام والثقافة', 'اختبر فهمك لأنواع الإعلام ودوره', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الإعلام هو:', 'multiple_choice', 'الإعلام نقل المعلومات والأفكار للجمهور.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'نقل المعلومات والأفكار للجمهور', 1), (v_q, 'بيع المنتجات فقط', 2), (v_q, 'الترفيه فقط', 3), (v_q, 'الإعلانات', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الإعلام أوسع من الإعلان والترفيه.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الفرق بين الوسائط التقليدية والرقمية هو:', 'multiple_choice', 'الرقمية تتيح التفاعل ثنائي الاتجاه.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التقليدية أسرع', 1), (v_q, 'الرقمية تتيح التفاعل ثنائي الاتجاه', 2), (v_q, 'لا فرق بينهما', 3), (v_q, 'الرقمية موثوقة أكثر دائماً', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الرقمية تتميز بالتفاعل.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من أسئلة القراءة النقدية للإعلام:', 'multiple_choice', 'نسأل من يقول وماذا ولماذا وكيف ولمن وماذا يغيب.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'هل الخبر طويل؟', 1), (v_q, 'من يقول؟ وماذا يقول؟ ولماذا؟', 2), (v_q, 'كم سعر الجريدة؟', 3), (v_q, 'ما لون الصفحة؟', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'القراءة النقدية تطرح أسئلة عن المصدر والرسالة والهدف.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الإعلام المجتمعي هو:', 'multiple_choice', 'إعلام محلي من المجتمع ومن أجله.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'إعلام المؤسسات الكبيرة', 1), (v_q, 'إعلام محلي يعالج قضايا الحي والنادي', 2), (v_q, 'إعلام أجنبي', 3), (v_q, 'إعلام حكومي فقط', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الإعلام المجتمعي يعطي صوتاً للمجتمع المحلي.');
END $$;

-- Quiz 2: Journalistic writing (lesson: 25073572-4223-4cc8-902d-99eeadb36d7d)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('25073572-4223-4cc8-902d-99eeadb36d7d', 'اختبار: الكتابة الصحفية', 'اختبر فهمك لعناصر الخبر والهرم المقلوب', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الخبر الصحفي يجب أن يجيب على:', 'multiple_choice', 'خمسة أسئلة: من، ماذا، متى، أين، لماذا.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'سؤالين فقط', 1), (v_q, 'خمسة أسئلة: من، ماذا، متى، أين، لماذا', 2), (v_q, 'عشرة أسئلة', 3), (v_q, 'سؤال واحد', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الأسئلة الخمسة أساس الخبر الصحفي.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الهرم المقلوب يعني:', 'multiple_choice', 'ابدأ بالأهم ثم التفاصيل ثم العام.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'ابدأ بالأهم ثم التفاصيل ثم العام', 1), (v_q, 'ابدأ بالعام ثم الأهم', 2), (v_q, 'اكتب عشوائياً', 3), (v_q, 'الأهم في النهاية', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الأهم أولاً لجذب القارئ.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الفرق بين الخبر والتحقيق:', 'multiple_choice', 'الخبر يخبر بما حدث، التحقيق يفسر لماذا وكيف.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'لا فرق بينهما', 1), (v_q, 'الخبر أطول من التحقيق', 2), (v_q, 'الخبر يخبر بما، التحقيق يفسر لماذا وكيف', 3), (v_q, 'التحقيق أسهل', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التحقيق أعمق ويفسر الأسباب.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'قبل نشر صورة لأشخاص يجب:', 'multiple_choice', 'استجاز إذنهم واحترام خصوصيتهم.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'نشرها مباشرة', 1), (v_q, 'سؤالهم إن كانوا موافقين على النشر', 2), (v_q, 'تعديل وجوههم', 3), (v_q, 'إضافة فلاتر', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'احترام الخصوصية واجب أخلاقي وقانوني.');
END $$;

-- Quiz 3: Media ethics (lesson: 66ea75b0-821d-4377-85fe-80885ba13906)
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('66ea75b0-821d-4377-85fe-80885ba13906', 'اختبار: أخلاقيات الإعلام', 'اختبر فهمك لمبادئ الأخلاقيات الإعلامية', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'أول مبادئ أخلاقيات الإعلام:', 'multiple_choice', 'الصدق وعدم التضليل.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'السرعة في النشر', 1), (v_q, 'الصدق وعدم التضليل', 2), (v_q, 'كثرة المنشورات', 3), (v_q, 'استخدام الصور', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الصدق أساس المصداقية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'التحقق من المعلومة قبل النشر يعني:', 'multiple_choice', 'التأكد من المصدر والمعلومة قبل النشر.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'نشر فوراً ثم تصحيح', 1), (v_q, 'التأكد من المصدر قبل النشر', 2), (v_q, 'الانتظار أسبوعاً', 3), (v_q, 'نسأل الأصدقاء فقط', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الدقة قبل السرعة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'حق الرد يعني:', 'multiple_choice', 'إعطاء طرف الخبر فرصة للرد.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الرد على التعليقات فقط', 1), (v_q, 'إعطاء طرف الخبر فرصة للرد', 2), (v_q, 'حذف الخبر', 3), (v_q, 'إغلاق التعليقات', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'العدالة تقتضي سماع الطرفين.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'ما الذي يُعد تزييفاً للصورة الصحفية؟', 'multiple_choice', 'إضافة أو حذف عناصر من الصورة.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'تعديل السطوع', 1), (v_q, 'قص الحواف', 2), (v_q, 'إضافة أو حذف عناصر من الصورة', 3), (v_q, 'تغيير الحجم', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'القص وضبط السطوع مسموح، تغيير المحتوى تزييف.');
END $$;