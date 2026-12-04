/*
# Add leadership-teamwork track quizzes (3 quizzes)
*/
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 1: Effective communication (lesson: 65bdf45f-01f8-4813-a246-9783104434ca)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('65bdf45f-01f8-4813-a246-9783104434ca', 'اختبار: التواصل الفعال', 'اختبر فهمك لعناصر التواصل وأنواعه', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من عناصر التواصل الفعال:', 'multiple_choice', 'المرسل والرسالة والقناة والمستقبل والتغذية الراجعة.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'المرسل والرسالة والقناة والمستقبل والتغذية الراجعة', 1), (v_q, 'المتحدث فقط', 2), (v_q, 'المكان فقط', 3), (v_q, 'الوقت فقط', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التواصل عملية متكاملة بـ 5 عناصر.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الاستماع النشط يعني:', 'multiple_choice', 'تركيز كامل على المتحدث بلا مقاطعة مع إعادة صياغة.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'السكوت فقط', 1), (v_q, 'تركيز كامل وإعادة صياغة ما سمعته', 2), (v_q, 'المقاطعة بأسئلة', 3), (v_q, 'التفكير في الرد', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الاستماع النشط يتطلب تركيزاً وإعادة صياغة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'نسبة لغة الجسد في التواصل (قاعدة مهرابيان):', 'multiple_choice', '55 بالمئة من الرسالة لغة جسد.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, '7 بالمئة', 1), (v_q, '38 بالمئة', 2), (v_q, '55 بالمئة', 3), (v_q, '100 بالمئة', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'لغة الجسد 55%، نبرة الصوت 38%، الكلمات 7%.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 2: Teamwork (lesson: 8e18a7f9-5698-4955-831a-26ce0e6fc52d)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('8e18a7f9-5698-4955-831a-26ce0e6fc52d', 'اختبار: العمل ضمن فريق', 'اختبر فهمك لمراحل تطور الفريق وأدواره', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'مراحل تطور الفريق (Tuckman) تشمل:', 'multiple_choice', 'التشكيل، الصراع، التوافق، الأداء، الحل.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التشكيل والصراع والتوافق والأداء والحل', 1), (v_q, 'البداية والنهاية فقط', 2), (v_q, 'التخطيط فقط', 3), (v_q, 'لا توجد مراحل', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'فرق تمر بـ 5 مراحل.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'مرحلة الصراع (Storming) في الفريق تعني:', 'multiple_choice', 'ظهور خلافات واختلافات بين الأعضاء.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التعارف الأول', 1), (v_q, 'ظهور خلافات واختلافات', 2), (v_q, 'الإنجاز الأقصى', 3), (v_q, 'انتهاء المشروع', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الصراع مرحلة طبيعية للوصول للتوافق.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من استراتيجيات حل الخلافات:', 'multiple_choice', 'التعاون والتوافق وحل الوسط.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التجاهل دائماً', 1), (v_q, 'التعاون والتوافق', 2), (v_q, 'فرض الرأي', 3), (v_q, 'الهروب', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التعاون يبني حلولاً مرضية للجميع.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 3: Time management (lesson: eb0f138b-64cf-488a-8d04-39e420b72625)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('eb0f138b-64cf-488a-8d04-39e420b72625', 'اختبار: تنظيم الوقت', 'اختبر فهمك لإدارة الوقت وتحديد الأولويات', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'مصفوفة آيزنهاور تقسم المهام إلى:', 'multiple_choice', 'عاجل ومهم، مهم غير عاجل، عاجل غير مهم، غير عاجل غير مهم.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'عاجل ومهم ومهم غير عاجل وعاجل غير مهم وغير عاجل غير مهم', 1), (v_q, 'كبير وصغير', 2), (v_q, 'سهل وصعب', 3), (v_q, 'صباح ومساء', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'المصفوفة بأربعة أرباع.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'قاعدة 80/20 تعني:', 'multiple_choice', '80 بالمئة من النتائج من 20 بالمئة من المهام.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, '80 بالمئة من النتائج من 20 بالمئة من المهام', 1), (v_q, '80 شخصاً من 20', 2), (v_q, '80 دقيقة من 20', 3), (v_q, 'لا معنى لها', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'ركّز على الـ 20% الأكثر تأثيراً.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'التفويض يعني:', 'multiple_choice', 'إسناد مهمة لشخص آخر مع منحه الصلاحية.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'إسناد مهمة لشخص آخر مع منحه الصلاحية', 1), (v_q, 'إلغاء المهمة', 2), (v_q, 'تأجيل المهمة', 3), (v_q, 'إنجازها بمفردك', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التفويض يوفر وقتك وينمي الآخرين.');
END $$;