/*
# Add quizzes for mental math track

1. What changes
- Add 3 quizzes for key lessons in the mental math track
- Each quiz has 3 questions with options and answer keys
- All published and grade server-side
*/

DO $$
DECLARE
  v_lesson_id uuid; v_quiz_id uuid;
  v_q1_id uuid; v_q1o1 uuid; v_q1o2 uuid; v_q1o3 uuid;
  v_q2_id uuid; v_q2o1 uuid; v_q2o2 uuid; v_q2o3 uuid;
  v_q3_id uuid; v_q3o1 uuid; v_q3o2 uuid; v_q3o3 uuid;
BEGIN
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'math-2-1-soroban-components' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: مكونات السوروبان', 'اختبر فهمك لأجزاء السوروبان', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما قيمة الخرزة العلوية في عمود الآحاد؟', 'multiple_choice', 'الخرزة العلوية قيمتها 5.', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '5', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '1', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '10', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, 'الخرزة العلوية في عمود الآحاد قيمتها 5. الخرزات السفلية قيمة كل منها 1.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'كيف تمثل الرقم 9 على السوروبان؟', 'multiple_choice', '9 = خرزة علوية (5) + 4 سفلية (4).', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'خرزة علوية + 4 خرزات سفلية', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, '9 خرزات سفلية', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'خرزة علوية واحدة فقط', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'الرقم 9 = 5 (خرزة علوية) + 4 (4 خرزات سفلية) في عمود الآحاد.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ماذا يعني أن جميع الخرزات بعيدة عن الخط الفاصل؟', 'multiple_choice', 'الرقم صفر.', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'الرقم هو صفر', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'الرقم هو 10', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'السوروبان معطل', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, 'عندما تكون جميع الخرزات بعيدة عن الخط الفاصل، لا تُحسب أي خرزة، فالرقم هو صفر.');

  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'math-3-1-addition-soroban' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: الجمع على السوروبان', 'اختبر فهمك لعملية الجمع', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما ناتج 7 + 5 على السوروبان؟', 'multiple_choice', '7 + 5 = 12 مع ترحيل.', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '12', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '11', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '13', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, '7 + 5 = 12. اطرح 5 (أعد الخرزة العلوية) وأضف 1 في العشرات (ترحيل).');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما المقصود بالترحيل في الجمع؟', 'multiple_choice', 'نقل قيمة للعمود الأعلى عند تجاوز 10.', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'نقل قيمة من عمود إلى العمود الأعلى عند تجاوز 10', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'حذف قيمة من السوروبان', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'إعادة تعيين السوروبان', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'الترحيل (carry) يحدث عندما تتجاوز نتيجة عمود 10، فنضيف 1 إلى العمود الأعلى.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما ناتج 25 + 18؟', 'multiple_choice', '25 + 18 = 43.', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '43', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '33', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '53', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, '25 + 18 = 43. آحاد: 5 + 8 = 13 (اكتب 3، رحّل 1). عشرات: 2 + 1 + 1 = 4.');

  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'math-4-1-multiplication-soroban' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: الضرب على السوروبان', 'اختبر فهمك للضرب', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما ناتج 23 × 4؟', 'multiple_choice', '92', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '92', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '82', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, '102', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, '23 × 4 = (20 × 4) + (3 × 4) = 80 + 12 = 92.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما الخطوة الأولى في ضرب 15 × 6؟', 'multiple_choice', 'ضرب العشرات أولاً.', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'ضرب العشرات: 10 × 6 = 60', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'ضرب الآحاد: 5 × 6 = 30', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'جمع 15 + 6', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'نبدأ بضرب العشرات أولاً: 10 × 6 = 60، ثم الآحاد: 5 × 6 = 30، ثم نجمع: 90.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما ناتج 25 × 4؟', 'multiple_choice', '100', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '100', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '90', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, '110', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, '25 × 4 = (20 × 4) + (5 × 4) = 80 + 20 = 100.');
END $$;