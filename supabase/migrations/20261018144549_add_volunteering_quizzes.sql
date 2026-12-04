/*
# Add volunteering track quizzes (3 quizzes)
*/
DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 1: Volunteerism concept (lesson: a50b3c21-186e-4066-b07a-4b96c2242b14)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('a50b3c21-186e-4066-b07a-4b96c2242b14', 'اختبار: مفهوم التطوع', 'اختبر فهمك لمفهوم التطوع وأنواعه', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'التطوع هو:', 'multiple_choice', 'تقديم الوقت والجهد دون مقابل مادي.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'العمل بأجر', 1), (v_q, 'تقديم الوقت والجهد دون مقابل مادي', 2), (v_q, 'العمل الإلزامي', 3), (v_q, 'التدريب المدفوع', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التطوع اختياري ومجاني.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من أنواع التطوع:', 'multiple_choice', 'فردي، جماعي، مؤسسي، رقمي.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'العمل الحر', 1), (v_q, 'التطوع الرقمي عن بعد', 2), (v_q, 'العمل الإجباري', 3), (v_q, 'الاستثمار', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التطوع الرقمي نوع حديث من التطوع.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من فوائد التطوع للمتطوع:', 'multiple_choice', 'تنمية المهارات واكتساب الخبرة.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الكسب المادي', 1), (v_q, 'تنمية المهارات واكتساب الخبرة', 2), (v_q, 'التجاوز عن الضرائب', 3), (v_q, 'الحصول على سلطة', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التطوع ينمي المهارات والخبرة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من حقوق المتطوع:', 'multiple_choice', 'بيئة آمنة وتدريب لازم.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الأجر المرتفع', 1), (v_q, 'التحكم في المؤسسة', 2), (v_q, 'بيئة آمنة وتدريب لازم', 3), (v_q, 'اختيار زملاء العمل', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'السلامة والتدريب من حقوق المتطوع.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 2: Designing initiative (lesson: 0dbe42e4-48f3-42b2-826d-8bdcc81663ad)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('0dbe42e4-48f3-42b2-826d-8bdcc81663ad', 'اختبار: تصميم المبادرة الشبابية', 'اختبر فهمك لتخطيط المبادرات التطوعية', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'عنصر أساسي في خطة المبادرة:', 'multiple_choice', 'الاحتياج والهدف والمستفيدون والأنشطة.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'الاحتياج والهدف والمستفيدون والأنشطة', 1), (v_q, 'اسم المؤسس فقط', 2), (v_q, 'عدد الصور', 3), (v_q, 'لون الملابس', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الخطة تحتاج احتياج وهدف ومستفيدين وأنشطة.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'لماذا نبدأ بمبادرة صغيرة؟', 'multiple_choice', 'المبادرة الصغيرة أنجح من مشروع ضخم لا ينفذ.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'لأنها أسهل في التنفيذ وضمان النجاح', 1), (v_q, 'لأن المشاريع الكبيرة ممنوعة', 2), (v_q, 'لأننا لا نستطيع', 3), (v_q, 'لا سبب', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'ابدأ صغيراً ثم وسّع.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'معيار ترتيب أولويات الاحتياجات:', 'multiple_choice', 'الإلحاح وعدد المتأثرين والقابلية.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'التكلفة فقط', 1), (v_q, 'الإلحاح وعدد المتأثرين والقابلية', 2), (v_q, 'الموقع', 3), (v_q, 'الاسم', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الإلحاج والتأثر والقابلية معايير الأولوية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من أدوار فريق المبادرة:', 'multiple_choice', 'المنسق واللوجستي والإعلامي والمنفذون.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'المنسق واللوجستي والإعلامي والمنفذون', 1), (v_q, 'المدير فقط', 2), (v_q, 'الكل يقوم بكل شيء', 3), (v_q, 'متطوع واحد', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'توزيع الأدوار أساس نجاح الفريق.');
END $$;

DO $$
DECLARE
  v_quiz uuid;
  v_q uuid;
  v_a uuid;
BEGIN
  -- Quiz 3: Evaluation and impact (lesson: 31ea6051-1512-41f3-b636-77026725186e)
  INSERT INTO quizzes (lesson_id, title, description, passing_score, allow_retry, status)
  VALUES ('31ea6051-1512-41f3-b636-77026725186e', 'اختبار: تقييم النتائج والأثر', 'اختبر فهمك لتقييم المبادرات التطوعية', 70, true, 'published')
  RETURNING id INTO v_quiz;

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'التقييم يعني:', 'multiple_choice', 'مقارنة ما خططت به بما أنجزته.', 1) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'مقارنة المخطط بالمنجز', 1), (v_q, 'إلغاء المبادرة', 2), (v_q, 'توزيع المهام', 3), (v_q, 'جمع التبرعات', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التقييم مقارنة المخطط بالمنجز.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'من مؤشرات تقييم المبادرة:', 'multiple_choice', 'عدد المستفيدين ورضاهم وساعات التطوع.', 2) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'عدد المستفيدين ورضاهم وساعات التطوع', 1), (v_q, 'لون القمصان', 2), (v_q, 'عدد الصور', 3), (v_q, 'حجم الأكياس', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 1;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الأرقام ورضا المستفيدين مؤشرات حقيقية.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'لماذا نوثق المبادرة بالصور؟', 'multiple_choice', 'لإثبات الأثر وتشجيع الآخرين.', 3) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'للتباهي', 1), (v_q, 'لإثبات الأثر وتشجيع الآخرين على التطوع', 2), (v_q, 'لا فائدة', 3), (v_q, 'لإخفاء الأخطاء', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'التوثيق يبني الثقة ويحفز.');

  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES
  (v_quiz, 'التطوع المستدام يعني:', 'multiple_choice', 'جعل التطوع عادة لا حدثاً منفرداً.', 4) RETURNING id INTO v_q;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES
  (v_q, 'تطوع مرة واحدة ثم توقف', 1), (v_q, 'جعل التطوع عادة مستمرة وفريق دائم', 2), (v_q, 'تطوع مدفوع', 3), (v_q, 'تطوع إلزامي', 4);
  SELECT id INTO v_a FROM quiz_options WHERE question_id = v_q AND position = 2;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q, v_a, 'الاستدامة تعني الاستمرارية.');
END $$;