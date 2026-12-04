/*
# Seed the initial مُبْتَكِر learning catalog

1. Published foundational catalog
- Add the eight requested youth learning tracks.
- Add every requested module title in the correct order.
- Add one original Arabic foundation lesson for each module with objectives, explanation, example, practical activity, review prompts, duration, and level.

2. Editorial status
- These are foundational educational drafts made for the platform, not official certificates or institutional claims.
- They are visible as published learning content so users can begin learning; administrators can revise, archive, or expand them from the future management area.

3. Data safety
- Uses stable slugs and idempotent upserts.
- Does not delete, rename, or overwrite user progress.
*/

DO $$
DECLARE
  track_row record;
  module_row record;
  v_track_id uuid;
  v_module_id uuid;
  v_position integer;
  v_content text;
  v_activity text;
BEGIN
  INSERT INTO public.tracks (slug, title, description, icon, color, level, prerequisites, goals, estimated_minutes, project_title, status)
  VALUES
    ('programming-apps', 'البرمجة وتطوير التطبيقات', 'ابدأ من التفكير المنطقي، ثم اصنع صفحات وحلولاً رقمية بسيطة.', 'code-2', 'blue', 'مبتدئ', 'لا تحتاج إلى خبرة سابقة.', ARRAY['فهم أساسيات التفكير البرمجي', 'إنشاء صفحة ويب تفاعلية', 'التعرف على تطبيقات الهاتف وقواعد البيانات'], 420, 'صفحة تعريفية لنادٍ شبابي', 'published'),
    ('ai-modern-tech', 'الذكاء الاصطناعي والتقنيات الحديثة', 'تعرّف إلى الذكاء الاصطناعي واستخداماته المسؤولة في الحياة والعمل الشبابي.', 'sparkles', 'teal', 'مبتدئ', 'فضول ورغبة في التجربة.', ARRAY['فهم مفهوم الذكاء الاصطناعي', 'صياغة تعليمات واضحة', 'اقتراح حل رقمي مسؤول'], 420, 'حل رقمي لمشكلة في مؤسسة شبابية', 'published'),
    ('mental-math-soroban', 'الحساب الذهني والسوروبان', 'تدريبات متدرجة لبناء التركيز والدقة والسرعة في الحساب.', 'target', 'green', 'مبتدئ', 'معرفة العمليات الحسابية الأساسية.', ARRAY['تطوير التركيز', 'استخدام المعداد', 'حل تحديات حسابية متدرجة'], 420, 'اختبار حسابي متدرج', 'published'),
    ('creative-arts', 'الحرف الإبداعية والفنون', 'مسار عملي لاكتشاف التصميم والألوان والتصوير والحرف اليدوية.', 'palette', 'gold', 'مبتدئ', 'لا توجد متطلبات سابقة.', ARRAY['فهم مبادئ التصميم', 'تخطيط عمل فني', 'توثيق مشروع إبداعي'], 420, 'عمل فني موثق بالصور', 'published'),
    ('entrepreneurship', 'ريادة الأعمال وتحويل الأفكار إلى مشاريع', 'حوّل ملاحظة بسيطة إلى فكرة مشروع قابلة للفهم والتنفيذ.', 'lightbulb', 'navy', 'مبتدئ', 'الاستعداد للملاحظة وطرح الأسئلة.', ARRAY['اكتشاف الاحتياجات', 'تحديد الفئة المستفيدة', 'إعداد عرض مشروع مبسط'], 480, 'عرض مشروع شبابي مبسط', 'published'),
    ('media-culture', 'الإعلام والثقافة والإنتاج الرقمي', 'تعلّم صناعة محتوى شبابي مسؤول يوثق المبادرات والأنشطة.', 'book-open', 'blue', 'مبتدئ', 'اهتمام بالكتابة أو التصوير.', ARRAY['كتابة خبر شبابي', 'إعداد تقرير عن ورشة', 'احترام حقوق الصور'], 420, 'تقرير مصور عن مشروع شبابي', 'published'),
    ('volunteering', 'التطوع والمبادرات المجتمعية', 'صمّم مبادرة صغيرة تستجيب لحاجة حقيقية وتوثق أثرها.', 'heart-handshake', 'rose', 'مبتدئ', 'الرغبة في العمل الجماعي.', ARRAY['اكتشاف احتياج مجتمعي', 'توزيع الأدوار', 'تقييم الأثر'], 420, 'مبادرة شبابية موثقة', 'published'),
    ('leadership-teamwork', 'القيادة والعمل الجماعي', 'طوّر مهارات التواصل والتنظيم وحل المشكلات داخل الفريق.', 'users-round', 'teal', 'مبتدئ', 'لا توجد متطلبات سابقة.', ARRAY['التواصل الفعال', 'تنظيم الوقت', 'التخطيط لنشاط شبابي'], 420, 'خطة نشاط شبابي', 'published')
  ON CONFLICT (slug) DO UPDATE SET title = EXCLUDED.title, description = EXCLUDED.description, icon = EXCLUDED.icon, color = EXCLUDED.color, level = EXCLUDED.level, prerequisites = EXCLUDED.prerequisites, goals = EXCLUDED.goals, estimated_minutes = EXCLUDED.estimated_minutes, project_title = EXCLUDED.project_title, status = EXCLUDED.status, updated_at = now();

  FOR track_row IN SELECT * FROM (VALUES
    ('programming-apps', ARRAY['مقدمة في البرمجة والتفكير المنطقي','التعرف على HTML وCSS','أساسيات JavaScript','إنشاء صفحة ويب تفاعلية','التعرف على تطبيقات الهاتف','مقدمة إلى قواعد البيانات','مشروع تطبيقي نهائي']::text[]),
    ('ai-modern-tech', ARRAY['ما الذكاء الاصطناعي؟','تطبيقاته في الحياة اليومية','الاستخدام المسؤول للذكاء الاصطناعي','كتابة تعليمات واضحة للأدوات الذكية','أساسيات تحليل المعلومات','مقدمة إلى الواقع الافتراضي','مشروع ابتكاري بسيط']::text[]),
    ('mental-math-soroban', ARRAY['مقدمة إلى الحساب الذهني','التعرف على المعداد وطريقة استعماله','تمارين الجمع والطرح','تمارين الضرب والقسمة المناسبة للمستوى','أنشطة التركيز والانتباه','تحديات حسابية متدرجة','اختبار ختامي']::text[]),
    ('creative-arts', ARRAY['التعرف على مجالات الإبداع','مبادئ التصميم والألوان','التفكير الإبداعي','أساسيات التصوير','الحرف اليدوية','التخطيط لإنجاز عمل فني','توثيق المشروع النهائي بالصور']::text[]),
    ('entrepreneurship', ARRAY['اكتشاف المشكلات والاحتياجات','توليد الأفكار','اختيار فكرة قابلة للتنفيذ','تحديد الفئة المستفيدة','وضع خطة مشروع مبسطة','تقدير الموارد والتكاليف الأساسية','إعداد عرض المشروع','تقديم المشروع النهائي']::text[]),
    ('media-culture', ARRAY['مبادئ الإعلام الشبابي','كتابة خبر عن نشاط شبابي','أساسيات التصوير','إعداد تقرير عن ورشة','إنتاج محتوى رقمي مسؤول','حقوق الصور والملكية الفكرية','إنشاء تقرير مصور عن مشروع شبابي']::text[]),
    ('volunteering', ARRAY['مفهوم التطوع','اكتشاف احتياجات المجتمع','تصميم مبادرة شبابية','توزيع الأدوار داخل الفريق','التخطيط للموارد','تنفيذ المبادرة وتوثيقها','تقييم النتائج والأثر']::text[]),
    ('leadership-teamwork', ARRAY['التواصل الفعال','العمل ضمن فريق','تنظيم الوقت','إدارة المبادرات','حل المشكلات','مهارات العرض والإقناع','التخطيط لنشاط شبابي']::text[])
  ) AS catalog(slug, module_titles)
  LOOP
    SELECT id INTO v_track_id FROM public.tracks WHERE slug = track_row.slug;
    v_position := 0;
    FOR module_row IN SELECT value AS title FROM jsonb_array_elements_text(to_jsonb(track_row.module_titles))
    LOOP
      v_position := v_position + 1;
      INSERT INTO public.track_modules (track_id, title, description, position, status)
      VALUES (v_track_id, module_row.title, 'وحدة تأسيسية تساعدك على بناء مهارة عملية خطوة بخطوة.', v_position, 'published')
      ON CONFLICT (track_id, position) DO UPDATE SET title = EXCLUDED.title, description = EXCLUDED.description, status = EXCLUDED.status, updated_at = now()
      RETURNING id INTO v_module_id;

      v_content := 'في هذا الدرس نتعرّف إلى ' || lower(module_row.title) || ' بطريقة مبسطة، ثم نربط الفكرة بموقف يمكن ملاحظته داخل النادي أو المؤسسة الشبابية. ابدأ بتدوين ما تعرفه، ثم قارن ملاحظتك بالمفاهيم الجديدة، واختر خطوة صغيرة لتجربتها عملياً.';
      v_activity := 'اكتب مثالاً من محيطك يوضح فكرة «' || module_row.title || '»، ثم نفّذ تجربة قصيرة أو مخططاً من ثلاث خطوات ودوّن ما تعلمته.';
      IF track_row.slug = 'programming-apps' AND v_position = 2 THEN
        v_content := 'HTML يصف بنية الصفحة، وCSS يهتم بمظهرها وتوزيعها. ابدأ بصفحة فيها عنوان وفقرة وزر، ثم استخدم CSS لتحديد المسافات والألوان. الفكرة المهمة: افصل بين المحتوى وشكله حتى تستطيع تطوير الصفحة بسهولة.';
        v_activity := 'أنشئ مخططاً لصفحة تعريفية لنادٍ شبابي، وحدد العنوان والنبذة وثلاثة أقسام قبل كتابة أي كود.';
      ELSIF track_row.slug = 'programming-apps' AND v_position = 3 THEN
        v_content := 'JavaScript تجعل الصفحة تستجيب لتصرف المستخدم. المتغير يحفظ قيمة، والشرط يختار مساراً، والدالة تجمع خطوات متكررة. ابدأ بسؤال بسيط: ماذا يجب أن يحدث عندما يضغط الزائر على الزر؟';
        v_activity := 'صمّم على الورق تفاعلاً واحداً: زر يغيّر رسالة ترحيبية، واكتب خطواته بالترتيب قبل تنفيذه.';
      ELSIF track_row.slug = 'programming-apps' AND v_position = 7 THEN
        v_content := 'المشروع النهائي يجمع مهاراتك في صفحة تعريفية لنادٍ شبابي. حدّد الجمهور، رتّب المعلومات، صمّم واجهة واضحة، ثم اختبرها على شاشة صغيرة. وثّق قراراتك وما ستطوره لاحقاً.';
        v_activity := 'اكتب بطاقة مشروع من صفحة واحدة تتضمن الهدف، الجمهور، الأقسام، وما الذي ستختبره مع زميل.';
      ELSIF track_row.slug = 'mental-math-soroban' AND v_position = 3 THEN
        v_content := 'لتقوية الجمع والطرح ذهنياً، فكك العدد إلى أجزاء مألوفة مثل العشرات والوحدات. احسب ببطء أولاً مع التحقق، ثم زد السرعة تدريجياً. الدقة تسبق السرعة دائماً.';
        v_activity := 'حل خمس عمليات جمع وخمس عمليات طرح، ثم أعد حلها بطريقة التجميع إلى عشرات ووحدات وسجل الزمن دون التضحية بالدقة.';
      ELSIF track_row.slug = 'mental-math-soroban' AND v_position = 6 THEN
        v_content := 'التحدي المتدرج يعني أن نرفع الصعوبة خطوة واحدة في كل مرة. إذا أخطأت، عُد إلى المستوى السابق وحدد سبب الخطأ: قراءة السؤال، اختيار العملية، أم الحساب نفسه.';
        v_activity := 'أنشئ ثلاث بطاقات: سهلة ومتوسطة وتحدياً واحداً، وحلها مع شرح الخطوة التي اتبعتها.';
      END IF;

      INSERT INTO public.lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status)
      VALUES (v_module_id, module_row.title, 'lesson-1', ARRAY['شرح الفكرة الأساسية بلغة بسيطة', 'ربط المفهوم بمثال عملي', 'تنفيذ نشاط قصير وتسجيل الملاحظة'], v_content, 'مثال تطبيقي: اختر موقفاً من نشاط شبابي قريب منك، وحدد أين تظهر فيه هذه المهارة وما القرار الصغير الذي يمكن تحسينه.', v_activity, ARRAY['ما الفكرة الأساسية التي تعلمتها؟', 'ما المثال الذي يوضحها؟', 'ما الخطوة العملية التالية؟'], ARRAY['دفتر ملاحظات أو ورقة عمل', 'مراجعة النشاط مع زميل أو مؤطر'], CASE WHEN track_row.slug IN ('programming-apps', 'mental-math-soroban') THEN 25 ELSE 20 END, 'مبتدئ', 1, 'published')
      ON CONFLICT (module_id, slug) DO UPDATE SET title = EXCLUDED.title, objectives = EXCLUDED.objectives, content = EXCLUDED.content, examples = EXCLUDED.examples, practical_activity = EXCLUDED.practical_activity, review_questions = EXCLUDED.review_questions, resources = EXCLUDED.resources, estimated_minutes = EXCLUDED.estimated_minutes, status = EXCLUDED.status, updated_at = now();
    END LOOP;
  END LOOP;
END $$;
