/*
# Add first interactive quizzes

1. New content
- Add an original three-question quiz to the JavaScript lesson in the programming track.
- Add an original three-question quiz to the addition and subtraction lesson in the mental-math track.

2. Security
- Questions and options are readable only when the parent quiz is published.
- Correct answers remain in `quiz_answers` and are not readable by normal learners.
- Scores are calculated by the existing `submit_quiz_attempt` database function.

3. Important notes
- Attempts belong to the signed-in user.
- Existing lessons and progress are not deleted or changed.
*/

DO $$
DECLARE
  v_lesson uuid;
  v_quiz uuid;
  v_question uuid;
  v_a uuid;
  v_b uuid;
  v_c uuid;
BEGIN
  SELECT l.id INTO v_lesson FROM public.lessons l JOIN public.track_modules m ON m.id = l.module_id JOIN public.tracks t ON t.id = m.track_id WHERE t.slug = 'programming-apps' AND m.position = 3;
  INSERT INTO public.quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson, 'اختبار أساسيات JavaScript', 'تحقق من فهمك للمفاهيم الأولى في JavaScript.', 60, 'published') ON CONFLICT (lesson_id) DO UPDATE SET title = EXCLUDED.title, description = EXCLUDED.description, passing_score = EXCLUDED.passing_score, status = EXCLUDED.status RETURNING id INTO v_quiz;
  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'ما وظيفة المتغير في JavaScript؟', 'multiple_choice', 'المتغير يحفظ قيمة يمكن استعمالها أثناء تنفيذ البرنامج.', 1) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, 'حفظ قيمة أو معلومة', 1), (v_question, 'تغيير لون الشاشة فقط', 2), (v_question, 'إيقاف الإنترنت', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'المتغير هو اسم يشير إلى قيمة محفوظة.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;

  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'ماذا يحدث عادة عند الضغط على زر مرتبط بحدث؟', 'multiple_choice', 'يمكن للحدث تشغيل دالة تنفذ خطوات محددة.', 2) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, 'تُنفذ دالة أو استجابة مبرمجة', 1), (v_question, 'تُحذف الصفحة دائماً', 2), (v_question, 'يتوقف المتصفح', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'الأحداث تربط تفاعل المستخدم بسلوك برمجي.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;

  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'أي عبارة تساعد على كتابة كود أوضح؟', 'multiple_choice', 'الأسماء الواضحة وتقسيم العمل إلى دوال يسهلان القراءة.', 3) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, 'استخدام أسماء واضحة وتقسيم الخطوات', 1), (v_question, 'كتابة كل شيء في سطر واحد', 2), (v_question, 'تجنب اختبار النتيجة', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'الكود الواضح أسهل في الفهم والمراجعة.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;

  SELECT l.id INTO v_lesson FROM public.lessons l JOIN public.track_modules m ON m.id = l.module_id JOIN public.tracks t ON t.id = m.track_id WHERE t.slug = 'mental-math-soroban' AND m.position = 3;
  INSERT INTO public.quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson, 'اختبار الجمع والطرح', 'تأكد من فهمك لاستراتيجية التفكيك إلى عشرات ووحدات.', 60, 'published') ON CONFLICT (lesson_id) DO UPDATE SET title = EXCLUDED.title, description = EXCLUDED.description, passing_score = EXCLUDED.passing_score, status = EXCLUDED.status RETURNING id INTO v_quiz;
  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'ما ناتج 27 + 15؟', 'multiple_choice', '27 + 10 = 37، ثم نضيف 5 لنحصل على 42.', 1) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, '42', 1), (v_question, '32', 2), (v_question, '52', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'فكك 15 إلى 10 و5.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;

  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'ما ناتج 50 - 18؟', 'multiple_choice', '50 - 10 = 40، ثم نطرح 8 لنحصل على 32.', 2) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, '32', 1), (v_question, '38', 2), (v_question, '28', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'فكك 18 إلى 10 و8.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;

  INSERT INTO public.quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz, 'أي طريقة تساعد على تقليل الخطأ؟', 'multiple_choice', 'التحقق من العملية بإعادة الحساب أو العملية العكسية يساعد على اكتشاف الخطأ.', 3) ON CONFLICT (quiz_id, position) DO UPDATE SET question = EXCLUDED.question, explanation = EXCLUDED.explanation RETURNING id INTO v_question;
  INSERT INTO public.quiz_options (question_id, option_text, position) VALUES (v_question, 'التحقق بعد الحل', 1), (v_question, 'السرعة دون قراءة السؤال', 2), (v_question, 'تخمين الإجابة', 3) ON CONFLICT (question_id, position) DO UPDATE SET option_text = EXCLUDED.option_text;
  SELECT id INTO v_a FROM public.quiz_options WHERE question_id = v_question AND position = 1;
  INSERT INTO public.quiz_answers (question_id, correct_option_id, explanation) VALUES (v_question, v_a, 'المراجعة الهادئة تحمي من أخطاء القراءة والحساب.') ON CONFLICT (question_id) DO UPDATE SET correct_option_id = EXCLUDED.correct_option_id, explanation = EXCLUDED.explanation;
END $$;
