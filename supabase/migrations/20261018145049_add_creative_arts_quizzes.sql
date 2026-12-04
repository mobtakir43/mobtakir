/*
# Add creative-arts track quizzes (3 quizzes)
*/
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 1: Creative fields (lesson: 87142108-7bee-49be-be16-7a82aa8c18be)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('87142108-7bee-49be-be16-7a82aa8c18be', 'اختبار: مجالات الإبداع الفني', 'اختبر فهمك لمجالات الإبداع ومصادر الإلهام', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من مجالات الإبداع الفني:', 'multiple_choice', 'الرسم، التصوير، التصميم، الموسيقى، الكتابة.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الرسم والتصوير والتصميم والموسيقى', 1), (v_q, 'الحساب فقط', 2), (v_q, 'البرمجة فقط', 3), (v_q, 'الرياضة فقط', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الإبداع الفني يشمل مجالات متعددة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'مصادر الإلهام الفني تشمل:', 'multiple_choice', 'الطبيعة، الثقافة، التجارب الشخصية، الأعمال الأخرى.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الطبيعة والثقافة والتجارب الشخصية', 1), (v_q, 'الإنترنت فقط', 2), (v_q, 'الكتب المدرسية فقط', 3), (v_q, 'لا توجد مصادر', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الإلهام يأتي من مصادر متعددة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'لاكتشاف موهبتك الإبداعية يجب:', 'multiple_choice', 'التجربة والممارسة في مجالات مختلفة.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التجربة والممارسة في مجالات مختلفة', 1), (v_q, 'الانتظار فقط', 2), (v_q, 'سؤال الآخرين فقط', 3), (v_q, 'لا يمكن اكتشافها', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التجربة مفتاح اكتشاف الموهبة.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 2: Design principles (lesson: 874b9ab6-4aa5-483a-9374-834bef3235ac)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('874b9ab6-4aa5-483a-9374-834bef3235ac', 'اختبار: مبادئ التصميم والألوان', 'اختبر فهمك لمبادئ التصميم وعجلة الألوان', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من مبادئ التصميم الأساسية:', 'multiple_choice', 'التوازن، التباين، التكوين، التناسب.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التوازن والتباين والتكوين والتناسب', 1), (v_q, 'السعر فقط', 2), (v_q, 'الحجم فقط', 3), (v_q, 'لا توجد مبادئ', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'مبادئ التصميم أساس كل عمل فني.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الألوان المتكاملة في عجلة الألوان:', 'multiple_choice', 'ألوان متقابلة على عجلة الألوان.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'ألوان متقابلة على عجلة الألوان', 1), (v_q, 'ألوان متطابقة', 2), (v_q, 'لون واحد فقط', 3), (v_q, 'كل الألوان', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الألوان المتكاملة تخلق تبايناً جذاباً.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'قاعدة الأثلاث في التصميم تعني:', 'multiple_choice', 'تقسيم الصورة إلى أثلاث ووضع العنصر على خطوط التقسيم.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'تقسيم الصورة إلى أثلاث ووضع العنصر على خطوط التقسيم', 1), (v_q, 'استخدام ثلاثة ألوان فقط', 2), (v_q, 'ثلاث صور', 3), (v_q, 'لا معنى لها', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'قاعدة الأثلاث تخلق توازناً بصرياً.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 3: Photography basics (lesson: a0fc26c6-58f1-436e-89de-7b20120c525c)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('a0fc26c6-58f1-436e-89de-7b20120c525c', 'اختبار: أساسيات التصوير', 'اختبر فهمك لأساسيات التصوير والتكوين', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من أساسيات التصوير الجيد:', 'multiple_choice', 'الإضاءة، التكوين، الزاوية، اللحظة.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الإضاءة والتكوين والزاوية واللحظة', 1), (v_q, 'الكاميرا الغالية فقط', 2), (v_q, 'المكان فقط', 3), (v_q, 'لا شيء', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الأساسيات أهم من المعدات.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'الإضاءة الطبيعية الأفضل تكون:', 'multiple_choice', 'في الصباح الباكر أو قبل الغروب (الساعة الذهبية).', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'في الصباح الباكر أو قبل الغروب', 1), (v_q, 'في منتصف النهار', 2), (v_q, 'في منتصف الليل', 3), (v_q, 'لا فرق', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الساعة الذهبية تعطي إضاءة ناعمة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'في التصوير بالهاتف، يفضل:', 'multiple_choice', 'تجنب الزوم الرقمي والتحرك بدلاً منه.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'تجنب الزوم الرقمي والتحرك بدلاً منه', 1), (v_q, 'استخدام الزوم الرقمي دائماً', 2), (v_q, 'تصوير من بعيد فقط', 3), (v_q, 'لا فرق', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الزوم الرقمي يقلل جودة الصورة.');
END $$;