/*
# Expand AI & Modern Tech track with real Arabic content

1. What changes
- Update 7 existing placeholder lessons with real content
- Add 2 new lessons per module (positions 2, 3)
- Add quizzes for 3 key lessons

2. Security: No schema changes. All inserts respect existing RLS.
*/

-- Module 1: ما الذكاء الاصطناعي؟
UPDATE lessons SET
  title = 'تعريف الذكاء الاصطناعي وتاريخه',
  slug = 'ai-1-1-what-is-ai',
  objectives = ARRAY['تعريف الذكاء الاصطناعي بمفهوم بسيط','تمييز أنواع الذكاء الاصطناعي','استيعاب مراحل تطوره التاريخية'],
  content = 'الذكاء الاصطناعي (AI) هو قدرة الآلة على محاكاة الذكاء البشري: التعلم من التجارب، التعرف على الأنماط، اتخاذ القرارات، وحل المشكلات. الذكاء الاصطناعي الضيق (Narrow AI) يُتقن مهمة واحدة مثل التعرف على الصور أو الترجمة. الذكاء الاصطناعي العام (General AI) — وهو حلم المستقبل — يكون قادراً على أي مهمة يقوم بها الإنسان. بدأت الفكرة في خمسينيات القرن الماضي مع عالم الرياضيات آلان تورنغ الذي طرح سؤال "هل تستطيع الآلة أن تفكر؟". اليوم، أصبح الذكاء الاصطناعي جزءاً من حياتنا اليومية.',
  examples = 'مثال: مساعدات الترجمة مثل Google Translate تستخدم الذكاء الاصطناعي لتحليل النصوص وترجمتها بين لغات العالم. تطبيقات الخرائط تستخدمه للتنبؤ بالازدحام واقتراح أسرع طريق. مساعد الصوت في هاتفك يفهم كلامك ويرد عليك — كل هذا ذكاء اصطناعي ضيق.',
  practical_activity = 'اكتب قائمة بـ 5 مواقف تستخدم فيها الذكاء الاصطناعي في يومك (مثل البحث في جوجل، توصيات يوتيوب، التعرف على الوجه). لكل موقف اكتب المهمة التي يقوم بها الذكاء الاصطناعي.',
  review_questions = ARRAY['بكلماتك الخاصة، ما هو الذكاء الاصطناعي؟','ما الفرق بين الذكاء الاصطناعي الضيق والعام؟','اذكر مثالاً تستخدم فيه الذكاء الاصطناعي يومياً'],
  resources = ARRAY['موقع Elements of AI دروس مجانية فنلندية','وثائق IBM: مقدمة في الذكاء الاصطناعي'],
  estimated_minutes = 30,
  updated_at = now()
WHERE id = 'c9936bb9-bfaa-4adf-b770-2fff904d91ae';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('0dfdacf9-698d-43c2-821a-e8eb3558bd60', 'كيف يتعلم الذكاء الاصطناعي؟', 'ai-1-2-how-ai-learns',
  ARRAY['فهم مفهوم تعلم الآلة (Machine Learning)','تمييز التعلم الموجَّه وغير الموجَّه','استيعاب فكرة بيانات التدريب'],
  'تعلم الآلة (Machine Learning) هو فرع من الذكاء الاصطناعي يُعلّم الآلة من البيانات بدل برمجتها بقواعد ثابتة. نعطيها آلاف الأمثلة وتكتشف الأنماط بنفسها. التعلم الموجَّه (Supervised): نعطيها بيانات مُعلَّمة (مثلاً صور قطط مع وسم "قط"). التعلم غير الموجَّه (Unsupervised): تكتشف الأنماط بنفسها بدون تسميات. كلما زادت بيانات التدريب، تحسن أداء النموذج.',
  'مثال: لتعليم الآلة التمييز بين الرسائل العادية والسبام (المزعجة)، نُغذّيها بآلاف الرسائل الموسومة كـ "عادية" أو "سبام". تتعلم الآلة أن كلمات مثل "ربح" و"مجاني" و"اضغط هنا" تظهر كثيراً في السبام. بعد التدريب، تستطيع تصنيف رسائل جديدة لم ترها من قبل.',
  'فكر في تطبيق توصيات يوتيوب. اكتب 3 عوامل قد يتعلم منها الذكاء الاصطناعي ليقترح لك فيديوهات (مثلاً: مدة المشاهدة، إعجاباتك، ما تبحث عنه).',
  ARRAY['ما الفرق بين التعلم الموجَّه وغير الموجَّه؟','لماذا تحتاج الآلة إلى بيانات كثيرة للتدريب؟','اكتب مثالاً لتعليم الآلة مهمة بسيطة'],
  ARRAY['موقع Google ML Crash Course مجاني','قناة StatQuest بالعربية'],
  35, 'مبتدئ', 2, 'published'),
('0dfdacf9-698d-43c2-821a-e8eb3558bd60', 'الذكاء الاصطناعي التوليدي', 'ai-1-3-generative-ai',
  ARRAY['فهم مفهوم الذكاء الاصطناعي التوليدي','تمييز نماذج النص والصورة','إدراك قدرات وحدود هذه الأدوات'],
  'الذكاء الاصطناعي التوليدي (Generative AI) هو نوع قادر على إنشاء محتوى جديد: نصوص، صور، موسيقى، أو حتى كود برمجي. نماذج النص مثل ChatGPT تُولّد نصوصاً بلغة طبيعية. نماذج الصورة مثل DALL-E تُولّد صوراً من وصف نصي. هذه النماذج مُدرَّبة على كميات هائلة من البيانات وتستخدم بنية تُسمى المحوّل (Transformer). رغم قدراتها، لها حدود: قد تُولّد معلومات خاطئة، ولا تفهم المعنى الحقيقي مثل الإنسان.',
  'مثال: كتابة "ارسم صورة لطفل يلعب كرة القدم في حديقة" في أداة توليد الصور تُنتج صورة لم تكن موجودة من قبل. مثال آخر: كتابة "اكتب قصة قصيرة عن برمجة تطبيق" في ChatGPT يُنتج قصة كاملة بأسلوب لغوي سليم.',
  'جرّب أداة ذكاء اصطناعي توليدي مجانية (مثل النسخة المجانية من ChatGPT أو Claude). اكتب لها 3 أوامر مختلفة (مثلاً: اكتب قصة، لخّص مقالاً، اشرح مفهوماً). دوّن ملاحظاتك على جودة النتائج.',
  ARRAY['ما الذي يُولّده الذكاء الاصطناعي التوليدي؟','اذكر مثالين على أدوات توليد نص وصورة','ما حدّ من حدود هذه الأدوات؟'],
  ARRAY['موقع Hugging Face للنماذج المجانية','وثائق OpenAI: مقدمة في النماذج التوليدية'],
  35, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 2: تطبيقاته في الحياة اليومية
UPDATE lessons SET
  title = 'الذكاء الاصطناعي في التعليم والصحة',
  slug = 'ai-2-1-ai-education-health',
  objectives = ARRAY['استيعاب دور الذكاء الاصطناعي في التعليم','فهم تطبيقاته في الصحة والطب','تقييم الفوائد والمخاطر'],
  content = 'في التعليم، يساعد الذكاء الاصطناعي في تخصيص التعلم: يحلل نقاط قوة وضعف كل طالب ويقترح تمارين مناسبة. منصات مثل Khan Academy تستخدمه لتوصية دروس بناءً على أداء الطالب. في الصحة، يساعد الأطباء في تشخيص الأمراض من الصور الطبية، ويوصل الدواء للمرضى في المناطق النائية عبر التطبيقات، ويحلل بيانات المرضى لاكتشاف أنماط مرضية. لكن هناك تحديات: الخصوصية، العدالة، وعدم استبدال الإنسان بالآلة في القرارات الحساسة.',
  examples = 'مثال في التعليم: تطبيق Duolingo يستخدم الذكاء الاصطناعي لتحديد كلماتك الضعيفة ويركز عليها في التمارين. مثال في الصحة: أنظمة الذكاء الاصطناعي تحلل صور الأشعة وتكتشف أوراماً قد لا يلاحظها الطبيب بسرعة، مما يسرع التشخيص.',
  practical_activity = 'اكتب فقرة عن كيف يمكن للذكاء الاصطناعي مساعدة طلاب في مؤسستك الشبابية. اقترح فكرة تطبيق واحد يستخدم الذكاء الاصطناعي لحل مشكلة تعليمية في مجتمعك.',
  review_questions = ARRAY['كيف يساعد الذكاء الاصطناعي في تخصيص التعلم؟','اذكر مثالاً على استخدامه في الطب','ما أحد التحديات الأخلاقية لاستخدامه؟'],
  resources = ARRAY['تقرير UNESCO عن الذكاء الاصطناعي في التعليم','مقال WHO عن الذكاء الاصطناعي في الصحة'],
  estimated_minutes = 30,
  updated_at = now()
WHERE id = 'b20c6a07-c8d9-4c4e-ae20-44737bb516fb';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('fb465b2d-64f1-4390-bbd1-7ad43e20cd04', 'الذكاء الاصطناعي في النقل والزراعة', 'ai-2-2-ai-transport-agriculture',
  ARRAY['فهم تطبيقات الذكاء الاصطناعي في النقل','استيعاب دوره في الزراعة الذكية','تمييز الفوائد الاقتصادية والبيئية'],
  'في النقل، السيارات ذاتية القيادة تستخدم الذكاء الاصطناعي للتعرف على الطريق والمشاة وإشارات المرور. تطبيقات النقل العام تحلل حركة الركاب لتحسين الجداول. في الزراعة، طائرات الدرونز تحلل المحاصيل وتكتشف الآفات مبكراً، وأنظمة الري الذكية تقلل استهلاك الماء بتحليل رطوبة التربة. هذه التطبيقات تزيد الإنتاجية وتقلل التكاليف.',
  'مثال: شركة Tesla تستخدم الذكاء الاصطناعي في سياراتها لتحليل البيئة المحيطة واتخاذ قرارات القيادة. مثال زراعي: تطبيقات الذكاء الاصطناعي في الجزائر تحلل صور الأقمار الصناعية لتوقع موعد حصاد الزيتون.',
  'اكتب قائمة بـ 3 مجالات أخرى (غير النقل والزراعة) يمكن للذكاء الاصطناعي تحسينها في بلدك. لكل مجال اكتب فكرة تطبيق واحدة.',
  ARRAY['كيف تساعد السيارات الذكية في القيادة؟','اذكر مثالاً للذكاء الاصطناعي في الزراعة','ما فائدة استخدام الدرونز في تحليل المحاصيل؟'],
  ARRAY['مقال: AI in Agriculture — FAO','تقرير: Autonomous Vehicles and AI'],
  30, 'مبتدئ', 2, 'published'),
('fb465b2d-64f1-4390-bbd1-7ad43e20cd04', 'الذكاء الاصطناعي في الإعلام والترفيه', 'ai-2-3-ai-media-entertainment',
  ARRAY['فهم دور الذكاء الاصطناعي في المحتوى والإعلام','استيعاب توصيات المحتوى','إدراك أثره على الإبداع البشري'],
  'منصات الترفيه مثل Netflix و YouTube تستخدم الذكاء الاصطناعي لتوصية المحتوى بناءً على تفضيلاتك. الألعاب الذكية تُعدّل صعوبتها حسب مستواك. في الإعلام، يُستخدم في تحليل الأخبار وكشف الشائعات، وأتمتة كتابة التقارير البسيطة. الفنانون يستخدمون أدوات الذكاء الاصطناعي للت inspiration والإبداع. لكن يثار جدل: هل الإبداع الناتج من آلة إبداع حقيقي؟',
  'مثال: خوارزمية YouTube تحلل سجل مشاهداتك وتقترح فيديوهات مشابهة. مثال: لعبة شطرنج تستخدم ذكاء اصطناعياً يتعلم من أسلوبك ويعدّل صعوبته ليكون التحدي مناسباً.',
  'راقب توصيات YouTube أو TikTok لمدة أسبوع. اكتب ملاحظاتك: ما الذي اقترحته المنصة؟ هل كان مناسباً؟ ما العوامل التي رأيت أنها أثرت على التوصيات؟',
  ARRAY['كيف تختار YouTube الفيديوهات التي يقترحها عليك؟','هل تعتقد أن الفن المُولَّد بالذكاء الاصطناعي إبداع حقيقي؟علل','اذكر مثالاً على الذكاء الاصطناعي في الألعاب'],
  ARRAY['مقال: How Netflix Uses AI','وثائق Spotify: Recommendation Systems'],
  30, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 3: الاستخدام المسؤول للذكاء الاصطناعي
UPDATE lessons SET
  title = 'أخلاقيات الذكاء الاصطناعي',
  slug = 'ai-3-1-ai-ethics',
  objectives = ARRAY['فهم المبادئ الأخلاقية للذكاء الاصطناعي','إدراك مخاطر التحيز في البيانات','استيعاب أهمية الشفافية والخصوصية'],
  content = 'أخلاقيات الذكاء الاصطناعي تتناول: 1) التحيز: إذا درّبت الآلة على بيانات متحيزة، ستقرر بشكل متحيز. مثلاً، نظام توظيف درّب على سير الذكور فقط قد يفضلهم. 2) الخصوصية: الأدوات الذكية تجمع بيانات هائلة عن المستخدمين. أين تُخزن؟ من يصل إليها؟ 3) الشفافية: كيف تتخذ الآلة قرارها؟ يجب أن يكون قابلاً للتفسير. 4) المسؤولية: إذا أخطأت الآلة، من المسؤول؟ المبرمج؟ الشركة؟ المستخدم؟',
  examples = 'مثال تحيز: في 2018، ألغت Amazon نظام توظيف بالذكاء الاصطناعي لأنه كان يفضّل الذكور على الإناث — لأنه دُرّب على سير ذاتية مقدمة من ذكور في السنوات السابقة. مثال خصوصية: تطبيق FaceApp يحلل ملامح وجهك — لكن أين تُرسل هذه البيانات؟',
  practical_activity = 'اختر تطبيقاً ذكياً تستخدمه. اكتب قائمة بالبيانات التي يجمعها عنك (موقع، اتصالات، صور...). ثم اكتب سؤالين أخلاقيين تطرحها حول استخدامه.',
  review_questions = ARRAY['ما المقصود بتحيز الذكاء الاصطناعي؟','لماذا الخصوصية مهمة في أدوات الذكاء الاصطناعي؟','اذكر مثالاً على قرار أخلاقي في استخدام الذكاء الاصطناعي'],
  resources = ARRAY['وثائق UNESCO: أخلاقيات الذكاء الاصطناعي','موقع AI Ethics Guidelines'],
  estimated_minutes = 35,
  updated_at = now()
WHERE id = 'c4cc5153-4291-4d5b-8504-50ac4b726191';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('66f69190-66ff-4eb3-9716-68502ad97d02', 'الخصوصية وحماية البيانات', 'ai-3-2-privacy-data-protection',
  ARRAY['فهم مفهوم البيانات الشخصية','استيعاب حقوق المستخدم على بياناته','تطبيق ممارسات آمنة عند استخدام أدوات الذكاء الاصطناعي'],
  'البيانات الشخصية هي أي معلومة تحدد هويتك: الاسم، البريد، رقم الهاتف، الموقع، الصور،甚至 بصمة الإصبع. لك حقوق: معرفة ما يُجمع عنك، طلب حذفه، وعدم مشاركته بدون إذنك. عند استخدام أدوات الذكاء الاصطناعي: لا تشارك معلومات حساسة (كلمات المرور، بيانات صحية)، اقرأ سياسة الخصوصية، واستخدم المصادقة الثنائية. في الجزائر، يحمي القانون 18-07 البيانات الشخصية.',
  'مثال: عند إنشاء حساب في تطبيق ذكي، يطلب الوصول إلى دفتر عناوينك وصورك وموقعك. هل يحتاج فعلاً كل ذلك؟ بعض التطبيقات تطلب أكثر مما تحتاج. اقرأ الأذونات وارفض ما لا ضرورة له.',
  'راجع 3 تطبيقات على هاتفك. اكتب لكل تطبيق: الأذونات التي يطلبها، هل تحتاجها فعلاً، وكيف يمكنك إلغاء الأذونات غير الضرورية من إعدادات الهاتف.',
  ARRAY['ما المقصود بالبيانات الشخصية؟','اكتب ثلاثة حقوق لك على بياناتك','كيف تحمي نفسك عند استخدام أدوات الذكاء الاصطناعي؟'],
  ARRAY['موقع GDPR Arabia شرح مبسط','القانون الجزائري 18-07 لحماية البيانات'],
  30, 'مبتدئ', 2, 'published'),
('66f69190-66ff-4eb3-9716-68502ad97d02', 'التحيز في الذكاء الاصطناعي وكيفية تجنبه', 'ai-3-3-bias-in-ai',
  ARRAY['فهم مصادر التحيز في أنظمة الذكاء الاصطناعي','استيعاب أثر التحيز على القرارات','تقييم طرق تقليل التحيز'],
  'التحيز في الذكاء الاصطناعي يأتي من ثلاثة مصادر: 1) البيانات: إذا كانت البيانات غير ممثلة لكل الفئات، ستكون النتائج متحيزة. 2) المصمم: البرمجة قد تعكس تحيزات المبرمج اللاواعية. 3) السياق: استعمال النموذج في سياق مختلف عن سياق التدريب. لتقليل التحيز: استخدم بيانات متنوعة، اختبر النموذج على فئات مختلفة، وأشرك أشخاصاً من خلفيات متنوعة في التصميم.',
  'مثال: نظام تعرف على الوجوه دُرّب على وجوه أشخاص بيض فقط — سيكون أقل دقة مع الأشخاص السود. هذا تحيز في البيانات. الحل: تدريب النظام على وجوه من كل الأعراق بنسب متساوية.',
  'اكتب سيناريو: نظام ذكاء اصطناعي يختار طلاباً لمنحة دراسية. ما البيانات التي قد تسبب تحيزاً؟ كيف تتأكد من أن النظام عادل لكل الفئات؟',
  ARRAY['من أين يأتي التحيز في الذكاء الاصطناعي؟','اكتب مثالاً على تحيز في بيانات','كيف تقلل من التحيز في نظام ذكاء اصطناعي؟'],
  ARRAY['مقال: Fairness and Machine Learning','موقع AI Fairness 101'],
  35, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 4: كتابة تعليمات واضحة للأدوات الذكية
UPDATE lessons SET
  title = 'فن كتابة التعليمات (Prompt Engineering)',
  slug = 'ai-4-1-prompt-engineering',
  objectives = ARRAY['فهم مفهوم Prompt Engineering','كتابة تعليمات واضحة وفعالة','تجربة تحسين نتائج الأدوات الذكية'],
  content = 'كتابة التعليمات (Prompt Engineering) هي مهارة صياغة أوامر دقيقة للأدوات الذكية للحصول على أفضل النتائج. مبادئ: 1) كن محدداً: بدل "اكتب قصة"، اكتب "اكتب قصة قصيرة من 200 كلمة عن طفل يتعلم البرمجة في نادٍ شبابي بأسلوب شيق للأطفال". 2) أعط السياق: "أنا طالب في الثانوية، اشرح لي مفهوم الخوارزمية بأسلوب مبسط". 3) حدد الشكل: "اكتب الإجابة في 5 نقاط مرقمة". 4) اطرح متطلبات: "تجنب المصطلحات المعقدة". 5) جرّب وحسّن: إذا لم تعجبك النتيجة، أعد الصياغة.',
  examples = 'تعليمات ضعيفة: "اكتب عن البرمجة" → نتيجة عامة وغير مفيدة.\nتعليمات جيدة: "اكتب مقالاً من 300 كلمة عن أهمية تعلم البرمجة للشباب الجزائري، بأسلوب مبسط ومحفّز، مع مثالين من الواقع" → نتيجة دقيقة ومفيدة.',
  practical_activity = 'استخدم أداة ذكاء اصطناعي مجانية. اكتب تعليماً عامياً ("اكتب عن الرياضة") ثم لاحظ النتيجة. أعد الصياغة بتعليمات محددة (الموضوع، الطول، الأسلوب، الجمهور) ولاحظ الفرق.',
  review_questions = ARRAY['ما المقصود بـ Prompt Engineering؟','اكتب تعليماً جيداً لطلب مقال عن البيئة','ما الفرق بين تعليم عام وتعليم محدد؟'],
  resources = ARRAY['دليل OpenAI: Prompt Engineering Guide','موقع Prompt Engineering 101'],
  estimated_minutes = 35,
  updated_at = now()
WHERE id = 'a4cb40d8-8a51-43b8-aa28-8a2a4b1e590f';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('c855f741-0d93-46aa-9352-bdebb383815d', 'تطبيقات عملية للأدوات الذكية', 'ai-4-2-practical-ai-tools',
  ARRAY['استخدام أدوات الذكاء الاصطناعي في المهام اليومية','تطبيق الذكاء الاصطناعي في الدراسة والعمل','استيعاب حدود الأدوات وعدم الاعتماد الكلي عليها'],
  'الأدوات الذكية تساعد في مهام متعددة: 1) التلخيص: تلخيص مقال طويل في فقرة. 2) الترجمة: ترجمة نصوص بين اللغات. 3) العصف الذهني: توليد أفكار لمشروع أو مقال. 4) المراجعة: تصحيح الأخطاء اللغوية. 5) البرمجة: كتابة أو شرح كود. لكن تذكر: الأداة مساعد وليست بديلاً عنك. راجع دائماً النتائج وتأكد من صحتها. لا تنسخ مباشرة دون فهم.',
  'مثال: طالب يكتب بحثاً عن البيئة. يطلب من الأداة: "اقترح 5 محاور لمقال عن حماية البيئة في الجزائر" → يحصل على أفكار. ثم يكتب هو المقال بناءً على المحاور، ويستخدم الأداة لمراجعة اللغة.',
  'استخدم أداة ذكاء اصطناعي لمساعدتك في مهمة حقيقية (تلخيص مقال، اقتراح أفكار، أو شرح مفهوم). اكتب: التعليمات التي استخدمتها، النتيجة، وما حسّنته بنفسك بعد ذلك.',
  ARRAY['اذكر ثلاث مهام يساعدك فيها الذكاء الاصطناعي','لماذا يجب مراجعة نتائج الأدوات الذكية؟','اكتب مثالاً تستخدم فيه الأداة كمساعد وليس بديلاً'],
  ARRAY['مقال: 10 Ways to Use AI in Education','موقع AI for Students'],
  30, 'مبتدئ', 2, 'published'),
('c855f741-0d93-46aa-9352-bdebb383815d', 'التحقق من المعلومات في عصر الذكاء الاصطناعي', 'ai-4-3-verifying-information',
  ARRAY['إدراك خطر المعلومات الخاطئة المُولَّدة بالذكاء الاصطناعي','تطبيق مهارات التحقق من المصادر','استيعاب أهمية التفكير النقدي'],
  'الذكاء الاصطناعي قد يُولّد معلومات خاطئة بطريقة مقنعة (تُسمى Hallucinations). قد يخترع مراجع، تواريخ، أو إحصائيات لا وجود لها. للتحقق: 1) تقاطع المصادر: ابحث في أكثر من مصدر. 2) تحقق من المراجع: هل المقال أو الكتاب المذكور حقيقي؟ 3) استخدم الحس السليم: هل الرقم أو المعلومة منطقية؟ 4) اسأل خبيراً: في المسائل التقنية، اسأل شخصاً متخصصاً. 5) راجع التاريخ: هل الحدث المذكور حصل فعلاً؟',
  'مثال: إذا سألت أداة ذكاء اصطناعي "من هو أول رئيس للجزائر؟" وأجابت "أحمد بن بلة" — صحيح. لكن قد تخترع تفاصيل عن حياته. تحقق من المصادر التاريخية الموثوقة.',
  'اطلب من أداة ذكاء اصطناعي معلومة تاريخية عن الجزائر. ثم تحقق من إجابتها بمصدرين مستقلين (موقع ويكيبيديا، كتاب). اكتب ما وجدته: هل كانت الإجابة دقيقة؟ هل كانت هناك أخطاء؟',
  ARRAY['ما المقصود بـ Hallucination في الذكاء الاصطناعي؟','اكتب ثلاث طرق للتحقق من معلومة','لماذا لا نثق عمياء في نتائج الأدوات الذكية؟'],
  ARRAY['موقع FactCheck.org للتحقق من المعلومات','دليل IFLA: كيف تميز الأخبار الزائفة'],
  35, 'مبتدئ', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 5: أساسيات تحليل المعلومات
UPDATE lessons SET
  title = 'جمع البيانات وتنظيمها',
  slug = 'ai-5-1-collecting-organizing-data',
  objectives = ARRAY['فهم مصادر البيانات المختلفة','استيعاب طرق تنظيم البيانات','تطبيق خطوات جمع بيانات بسيطة'],
  content = 'البيانات هي المادة الخام للذكاء الاصطناعي. مصادرها: 1) الاستبيانات: جمع آراء الناس. 2) المستشعرات: حرارة، رطوبة، حركة. 3) الإنترنت: منصات التواصل، المواقع. 4) قواعد البيانات الحكومية والمؤسسية. بعد الجمع، تنظّم في جداول أو قواعد بيانات. خطوات: حدد الهدف، اختر المصدر، صمم أداة الجمع، اجمع البيانات، نظّفها (أزل الأخطاء والتكرارات)، ثم حللها.',
  examples = 'مثال: نادي شبابي يريد معرفة الأنشطة المفضلة. يُصمم استبياناً بـ 5 أسئلة (العمرك، النشاط المفضل، الوقت المتاح). يوزّعه على 50 شاباً. يدخل البيانات في جدول Excel. ينظّفها (يحذف الإجابات غير المكتملة). يحلل: "40% يفضلون البرمجة، 30% الرياضة".',
  practical_activity = 'صمم استبياناً قصيراً (5 أسئلة) عن اهتمامات الشباب في مؤسستك. اجمع إجابات 10 أشخاص. أدخلها في جدول ورقي أو إلكتروني ونظّفها.',
  review_questions = ARRAY['اذكر ثلاث مصادر لجمع البيانات','ما خطوات تنظيم البيانات بعد جمعها؟','لماذا ننظّف البيانات قبل تحليلها؟'],
  resources = ARRAY['موقع Google Forms لإنشاء استبيانات','موقع Khan Academy: Data Analysis'],
  estimated_minutes = 35,
  updated_at = now()
WHERE id = 'd3a7e2fc-203a-4b9f-aa8a-b0b60cb2dea4';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('a8c89dae-08e3-4af9-bdf8-b58657846202', 'تصور البيانات (Data Visualization)', 'ai-5-2-data-visualization',
  ARRAY['فهم مفهوم تصور البيانات','تمييز أنواع الرسوم البيانية','إنشاء رسوم بسيطة لبيانات حقيقية'],
  'تصور البيانات هو تحويل الأرقام إلى رسوم بيانية لتسهيل الفهم. أنواع الرسوم: 1) الأعمدة (Bar Chart): للمقارنة بين فئات. 2) الدائرة (Pie Chart): لنسب-parts من كل. 3) الخط (Line Chart): للتغيرات الزمنية. 4) المبعثر (Scatter): للعلاقة بين متغيرين. أدوات مجانية: Google Sheets، Excel، Data Wrapper. القاعدة: اختر الرسم الذي يوضح فكرتك بأبسط شكل.',
  'مثال: لعرض توزيع أنشطة النادي: رسم دائري يُظهر النسبة المئوية لكل نشاط. لعرض عدد المشاركين في كل شهر: رسم خطي يُظهر التطور. لعرض مقارنة بين فروع النادي: أعمدة بجانب بعضها.',
  'استخدم Google Sheets أو ورقة. أنشئ بيانات وهمية لأنشطة النادي (5 أنشطة وعدد المشاركين في كل واحد). ارسم رسمين: عمودي ودائري. أيهما أوضح؟ ولماذا؟',
  ARRAY['ما المقصود بتصور البيانات؟','متى تستخدم الرسم الدائري ومتى الخطي؟','ارسم بيانات بسيطة على ورقة باستخدام نوعين من الرسوم'],
  ARRAY['موقع Data Wrapper لإنشاء رسوم مجانية','موقع Flourish.studio للتصور المتقدم'],
  30, 'مبتدئ', 2, 'published'),
('a8c89dae-08e3-4af9-bdf8-b58657846202', 'استخلاص رؤى من البيانات', 'ai-5-3-data-insights',
  ARRAY['تحليل البيانات لاستخلاص رؤى','تمييز الأنماط والاتجاهات','اتخاذ قرارات بناءً على البيانات'],
  'بعد جمع وتنظيم البيانات، الخطوة الأخيرة هي استخلاص الرؤى. نبحث عن: 1) الأنماط: هل هناك تكرار؟ (مثلاً الحضور يزيد أيام الجمعة). 2) الاتجاهات: هل تزيد أم تنقص؟ 3) القيم الشاذة: هل هناك رقم غريب يكسر النمط؟ 4) العلاقات: هل يرتبط متغير بآخر؟ (مثلاً الطلاب الذين يحضرون أكثر ينجحون أكثر). الرؤى تقود إلى قرارات: إذا كان الحضور يزيد في المساء، جدو الورشات مساءً.',
  'مثال: تحليل بيانات حضور النادي: في الصيف الحضور 80%، في الشتاء 40%. الرؤية: الطقس يؤثر. القرار: نظّم أنشطة داخلية في الشتاء وأنشطة خارجية في الصيف.',
  'استخدم بيانات الاستبيان من الدرس الأول. حللها واكتب 3 رؤى (مثلاً: "معظم الشباب يفضلون البرمجة"، "الفتيات أكثر اهتماماً بالفنون"). اقترح قراراً واحداً بناءً على كل رؤية.',
  ARRAY['ما الفرق بين النمط والاتجاه؟','كيف تربط بين رؤية وقرار؟','اذكر مثالاً على قيمة شاذة في بيانات'],
  ARRAY['مقال: How to Extract Insights from Data','موقع Google Analytics Academy'],
  35, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 6: مقدمة إلى الواقع الافتراضي
UPDATE lessons SET
  title = 'الواقع الافتراضي والواقع المعزز',
  slug = 'ai-6-1-vr-ar-basics',
  objectives = ARRAY['تمييز الواقع الافتراضي (VR) والواقع المعزز (AR)','استيعاب كيفية عمل كل منهما','استحضار تطبيقاتهما في التعليم والترفيه'],
  content = 'الواقع الافتراضي (VR) يغمر المستخدم في عالم افتراضي كامل عبر نظارة. يشعرك بأنك في مكان آخر. الواقع المعزز (AR) يضيف عناصر رقمية إلى العالم الحقيقي عبر كاميرا الهاتف. مثال AR: لعبة Pokémon Go التي تُظهر بوكيمونات في شارعك. مثال VR: جولة افتراضية في متحف. VR يحتاج نظارة خاصة (مثل Meta Quest). AR يعمل على هاتفك العادي. كلاهما يُستخدم في التعليم: جولات افتراضية للمواقع التاريخية، تجارب علمية تفاعلية.',
  examples = 'مثال AR في التعليم: تطبيق يُظهر الجهاز الهضمي ثلاثي الأبعاد فوق صورة جسمك عند توجيه الكاميرا. مثال VR: طالب طب يقوم بعملية جراحية افتراضية قبل العملية الحقيقية. مثال تجاري: IKEA تستخدم AR لتُريك كيف يبدو الأثاث في غرفتك قبل الشراء.',
  practical_activity = 'جرّب تطبيق AR مجاني على هاتفك (مثل Google Translate الذي يترجم لافتات الشارع مباشرة، أو Google Measure). اكتب تجربتك: ما الذي أضافه AR إلى واقعك؟',
  review_questions = ARRAY['ما الفرق بين VR و AR؟','اذكر مثالاً على كل منهما','كيف يمكن استخدام AR في التعليم؟'],
  resources = ARRAY['موقع Google AR & VR','مقال: VR in Education — Stanford'],
  estimated_minutes = 30,
  updated_at = now()
WHERE id = '5c634b82-99b5-4790-8b1c-20beab3a4376';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('a0562fda-13d0-4b06-8990-4f51e7db1a8b', 'تطبيقات الواقع الافتراضي في التعلم', 'ai-6-2-vr-in-learning',
  ARRAY['فهم دور VR في تجارب التعلم','استيعاب مزايا التعلم الغامر','تصور تطبيقات VR لمؤسسة شبابية'],
  'التعلم الغامر (Immersive Learning) عبر VR يضع المتعلم في بيئة افتراضية تشبه الواقع. مزاياه: 1) التعلم بالتجربة بدل القراءة فقط. 2) الأمان: تجارب خطرة (كيمياء، كهرباء) بدون مخاطر. 3) التكرار: يمكن إعادة التجربة مرات عديدة. 4) الوصول: زيارة مواقع بعيدة (المريخ، أعماق البحر). في النادي الشبابي: جولة افتراضية في متحف، تجربة علمية تفاعلية، أو تدريب على مهارة (التحدث أمام جمهور).',
  'مثال: تطبيق Google Expeditions (الآن جزء من Arts & Culture) يأخذ الطلاب في جولات افتراضية للمتاحف والمواقع التاريخية. مثال: تدريب الطيارين على طائرة افتراضية قبل قيادة الحقيقية.',
  'اقترح 3 أفكار لاستخدام VR في مؤسستك الشبابية. لكل فكرة اكتب: الهدف، الجمهور، وكيف تضيف VR قيمة لا يوفرها التعلم التقليدي.',
  ARRAY['ما مزايا التعلم الغامر عبر VR؟','اذكر مثالاً على تجربة تعلم بـ VR','كيف تضيف VR قيمة في النادي الشبابي؟'],
  ARRAY['موقع Merge VR Education','تقرير: VR in Training — PwC'],
  30, 'مبتدئ', 2, 'published'),
('a0562fda-13d0-4b06-8990-4f51e7db1a8b', 'إنشاء محتوى واقع افتراضي بسيط', 'ai-6-3-creating-vr-content',
  ARRAY['فهم أساسيات إنشاء محتوى VR/AR','استيعاب الأدوات المتاحة للمبتدئين','تصور مشروع VR بسيط'],
  'إنشاء محتوى VR/AR أصبح في متناول المبتدئين. أدوات: 1) CoSpaces: منصة تعليمية لإنشاء بيئات VR بسحب وإفلات. 2) Google Tour Creator: إنشاء جولات افتراضية بصور 360. 3) AR.js: مكتبة مجانية لإنشاء تجارب AR على الويب. 4) Unity: محرك ألعاب احترافي (منحنى تعلم أطول). خطوات: صمم الفكرة، اختر الأداة، ابنِ البيئة، اختبر على الهاتف، شارك. ابدأ بسيطاً: جولة صور 360 لمؤسستك.',
  'مثال: طالب ينشئ جولة افتراضية للنادي الشبابي: يلتقط صور 360 للقاعات، يضيف معلومات لكل قاعة، ينشر الجولة على الإنترنت. الزوار يتصفحون النادي من منازلهم.',
  'استخدم تطبيق VR مجاني (مثل Google Cardboard Camera أو CoSpaces). التقط صورة 360 لغرفة في مؤسستك. اعرضها على شخص واطلب ملاحظاته. اكتب خطوات لإنشاء جولة كاملة.',
  ARRAY['اذكر أداة مجانية لإنشاء محتوى VR','ما الخطوات الأساسية لإنشاء جولة افتراضية؟','اقترح فكرة مشروع VR لمؤسستك'],
  ARRAY['موقع CoSpaces Edu','موقع AR.js للحلول المجانية'],
  40, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Module 7: مشروع ابتكاري بسيط
UPDATE lessons SET
  title = 'تخطيط مشروع ذكاء اصطناعي بسيط',
  slug = 'ai-7-1-ai-project-planning',
  objectives = ARRAY['تحديد مشكلة يمكن للذكاء الاصطناعي حلها','تصور حل عملي باستخدام الأدوات المتاحة','كتابة خطة مشروع مبدئية'],
  content = 'قبل البدء، اسأل: هل المشكلة تستحق حلاً بالذكاء الاصطناعي؟ بعض المشكلات تحل بقواعد بسيطة أو ورقة وقلم. الذكاء الاصطناعي مفيد عندما: البيانات كثيرة، الأنماط معقدة، والقرارات تتكرر. خطوات التخطيط: 1) اكتب المشكلة بدقة. 2) حدد البيانات المتاحة. 3) اختر الأداة (هل نستخدم أداة جاهزة أم نبني نموذجاً؟). 4) حدد المخرجات. 5) خطط للاختبار. مثال مشروع شبابي: "نظام توصية أنشطة للشباب بناءً على اهتماماتهم".',
  examples = 'مثال مشروع: روبوت دردشة يجيب على أسئلة الشباب عن أنشطة النادي. المشكلة: الشباب يسألون نفس الأسئلة مراراً (مواعيد، أسعار، شروط). الحل: روبوت يجيب فورياً 24/7. الأداة: منصة chatbot مجانية. البيانات: أسئلة شائعة وأجوبتها. المخرجات: روبوت يعمل على الموقع.',
  practical_activity = 'اكتب خطة مشروع ذكاء اصطناعي لمؤسستك: المشكلة، البيانات، الأداة، المخرجات، وكيف ستختبره. اعرضها على مؤطّر واطلب ملاحظاته.',
  review_questions = ARRAY['متى يكون الذكاء الاصطناعي الحل المناسب؟','اكتب خطوات تخطيط مشروع ذكاء اصطناعي','اقترح مشروعاً لمؤسستك'],
  resources = ARRAY['مقال: How to Plan an AI Project','موقع Google AI Project Planning'],
  estimated_minutes = 40,
  updated_at = now()
WHERE id = '8ddb885d-3c74-496d-91ab-f2f7758fc114';

INSERT INTO lessons (module_id, title, slug, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position, status) VALUES
('537528a2-532c-4f59-86ce-a7dba3ddcd1e', 'تنفيذ مشروع ذكاء اصطناعي بسيط', 'ai-7-2-building-ai-project',
  ARRAY['استخدام أداة ذكاء اصطناعي مجانية','تطبيق خطوات المشروع المخطط','اختبار الحل وتقييمه'],
  'الآن ننفذ المشروع. باستخدام أداة مجانية: 1) أنشئ حساباً في الأداة (مثل Dialogflow لروبوت الدردشة أو Teachable Machine للتعرف على الصور). 2) أدخل البيانات (أسئلة وأجوبة، أو صور للتدريب). 3) اختبر النموذج بمدخلات جديدة. 4) حسّن بناءً على النتائج. 5) اربطه بواجهة بسيطة (صفحة ويب أو رابط). لا تنتظر الكمال — ابدأ بنسخة بسيطة وحسّنها تدريجياً.',
  'مثال: Teachable Machine من Google. تُدخل صوراً لثلاثة أنشطة (كرة، رسم، برمجة). تُدرّب النموذج. ثم تُظهر لك كاميرا الهاتف نشاطاً ويُميزه. هذا مشروع ذكاء اصطناعي كامل في 15 دقيقة!',
  'استخدم Teachable Machine (مجاني من Google). أنشئ نموذجاً يُميز بين 3 فئات (مثلاً: صور لأشخاص يبتسمون، يغضبون، محايدون). درّبه واختبره. اكتب تجربتك والنتائج.',
  ARRAY['اذكر أداة مجانية لبناء مشروع ذكاء اصطناعي','ما خطوات تنفيذ المشروع؟','كيف تختبر نموذج ذكاء اصطناعي؟'],
  ARRAY['موقع Teachable Machine','موقع Dialogflow للروبوتات'],
  45, 'متوسط', 2, 'published'),
('537528a2-532c-4f59-86ce-a7dba3ddcd1e', 'عرض مشروعك وتقييمه', 'ai-7-3-present-ai-project',
  ARRAY['عرض مشروع الذكاء الاصطناعي للجمهور','استقبال الملاحظات وتحسين المشروع','التأمل في الدروس المستفادة'],
  'العرض جزء من المشروع. اعرض: المشكلة، الحل، كيف عمل، التحديات، النتائج. كن صادقاً عن حدود المشروع. استقبل الملاحظات بانفتاح — هي فرصة للتحسين. بعد العرض، تأمل: ما الذي تعلمته؟ ما المهارات الجديدة؟ ما الذي ستفعله differently في المرة القادمة؟ هذا التأمل هو ما يحول المشروع إلى خبرة.',
  'مثال عرض: "مشروعي روبوت دردشة لأنشطة النادي. المشكلة: أسئلة متكررة. الحل: روبوت يجيب فوراً. التحدي: بعض الأسئلة لم أتوقعها. التحسين: أضفت 20 سؤالاً جديداً. الدرس: ابدأ بالأسئلة الأكثر شيوعاً قبل إضافة المزيد."',
  'أعرض مشروعك لزميل أو مؤطر (5 دقائق). اكتب: 3 ملاحظات تلقيتها، كيف ستطبقها، ودرسان تعلمتهما من المشروع كله.',
  ARRAY['ما العناصر التي تعرضها في عرض المشروع؟','لماذا التأمل بعد المشروع مهم؟','اكتب درسين تعلمتهما من تجربة بناء مشروع'],
  ARRAY['مقال: How to Present a Project','موقع Pitch Deck Examples'],
  30, 'متوسط', 3, 'published')
ON CONFLICT (module_id, slug) DO NOTHING;

-- Quizzes for AI track
DO $$
DECLARE
  v_lesson_id uuid; v_quiz_id uuid;
  v_q1_id uuid; v_q1o1 uuid; v_q1o2 uuid; v_q1o3 uuid;
  v_q2_id uuid; v_q2o1 uuid; v_q2o2 uuid; v_q2o3 uuid;
  v_q3_id uuid; v_q3o1 uuid; v_q3o2 uuid; v_q3o3 uuid;
BEGIN
  -- Quiz for "تعريف الذكاء الاصطناعي وتاريخه"
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'ai-1-1-what-is-ai' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: ما هو الذكاء الاصطناعي؟', 'اختبر فهمك لأساسيات الذكاء الاصطناعي', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما الفرق بين الذكاء الاصطناعي الضيق والعام؟', 'multiple_choice', 'الضيق يتقن مهمة واحدة والعام أي مهمة.', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'الضيق يتقن مهمة واحدة والعام أي مهمة يقوم بها الإنسان', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'الضريب للأطفال والعام للكبار', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'لا فرق بينهما', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, 'الذكاء الاصطناعي الضيق (Narrow AI) متخصص في مهمة واحدة، أما العام (General AI) فهو قادر على أي مهمة — وهو لم يتحقق بعد.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'من طرح سؤال "هل تستطيع الآلة أن تفكر؟"', 'multiple_choice', 'آلان تورنغ طرح هذا السؤال.', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'آلان تورنغ', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'ألبرت أينشتاين', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'بيل غيتس', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'آلان تورنغ، عالم الرياضيات البريطاني، طرح هذا السؤال في خمسينيات القرن الماضي ويُعتبر مؤسس علم الذكاء الاصطناعي.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'أي مما يلي مثال على ذكاء اصطناعي ضيق؟', 'multiple_choice', 'الترجمة الآلية مثال على الذكاء الضيق.', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'تطبيق الترجمة الآلية', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'روبوت يشعر بالمشاعر كالإنسان', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'حاسوب يفهم كل شيء', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, 'تطبيق الترجمة الآلية مثل Google Translate مثال على الذكاء الاصطناعي الضيق — متخصص في الترجمة فقط.');

  -- Quiz for "فن كتابة التعليمات"
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'ai-4-1-prompt-engineering' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: كتابة التعليمات للأدوات الذكية', 'اختبر مهاراتك في Prompt Engineering', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'أي تعليمة أكثر وضوحاً وفعالية؟', 'multiple_choice', 'التعليمات المحددة تعطي نتائج أفضل.', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'اكتب مقالاً من 300 كلمة عن البيئة للشباب بأسلوب محفّز', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'اكتب عن البيئة', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'اكتب شيئاً', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, 'التعليمة المحددة (الموضوع، الطول، الجمهور، الأسلوب) تعطي نتيجة دقيقة ومفيدة.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما أحد مبادئ Prompt Engineering؟', 'multiple_choice', 'كن محدداً وأعط السياق.', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'كن محدداً وأعط السياق والشكل المطلوب', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'اكتب تعليمات قصيرة وغامضة', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'استخدم لغة أجنبية', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'مبادئ Prompt Engineering تشمل: التحديد، إعطاء السياق، تحديد الشكل، والمتطلبات، ثم التحسين.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'إذا لم تعجبك نتيجة الأداة، ماذا تفعل؟', 'multiple_choice', 'أعد الصياغة وحسّن التعليمات.', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'أعد صياغة التعليمات بمزيد من التفاصيل', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'توقف عن استخدام الأداة', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'اقبل النتيجة كما هي', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, 'Prompt Engineering عملية تكرارية: جرّب، لاحظ النتيجة، أعد الصياغة، وحسّن.');

  -- Quiz for "أخلاقيات الذكاء الاصطناعي"
  SELECT id INTO v_lesson_id FROM lessons WHERE slug = 'ai-3-1-ai-ethics' LIMIT 1;
  IF v_lesson_id IS NULL THEN RETURN; END IF;
  DELETE FROM quizzes WHERE lesson_id = v_lesson_id;
  INSERT INTO quizzes (lesson_id, title, description, passing_score, status) VALUES (v_lesson_id, 'اختبار: أخلاقيات الذكاء الاصطناعي', 'اختبر فهمك للأخلاقيات', 60, 'published') RETURNING id INTO v_quiz_id;
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'ما المقصود بتحيز الذكاء الاصطناعي؟', 'multiple_choice', 'التحيز يأتي من بيانات متحيزة.', 1) RETURNING id INTO v_q1_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'نتائج غير عادلة بسبب بيانات تدريب متحيزة', 1) RETURNING id INTO v_q1o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'سرعة الآلة في الحساب', 2) RETURNING id INTO v_q1o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q1_id, 'استهلاك الطاقة', 3) RETURNING id INTO v_q1o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q1_id, v_q1o1, 'التحيز يحدث عندما تُدرّب الآلة على بيانات لا تمثل كل الفئات بشكل عادل، فتكون قراراتها متحيزة.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'أي قانون جزائري يحمي البيانات الشخصية؟', 'multiple_choice', 'القانون 18-07.', 2) RETURNING id INTO v_q2_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'القانون 18-07', 1) RETURNING id INTO v_q2o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'القانون 05-10', 2) RETURNING id INTO v_q2o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q2_id, 'القانون 90-11', 3) RETURNING id INTO v_q2o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q2_id, v_q2o1, 'القانون الجزائري 18-07 الصادر سنة 2018 يحمي البيانات الشخصية للأفراد.');
  INSERT INTO quiz_questions (quiz_id, question, question_type, explanation, position) VALUES (v_quiz_id, 'إذا أخطأت الآلة في قرار طبي، من المسؤول؟', 'multiple_choice', 'المسؤولية مشتركة وم topic معقد.', 3) RETURNING id INTO v_q3_id;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'مسؤولية مشتركة بين المصمم والطبيب والمؤسسة', 1) RETURNING id INTO v_q3o1;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'الآلة وحدها', 2) RETURNING id INTO v_q3o2;
  INSERT INTO quiz_options (question_id, option_text, position) VALUES (v_q3_id, 'المريض', 3) RETURNING id INTO v_q3o3;
  INSERT INTO quiz_answers (question_id, correct_option_id, explanation) VALUES (v_q3_id, v_q3o1, 'مسؤولية أخطاء الذكاء الاصطناعي معقدة ومشتركة: المصمم، المستخدم (الطبيب)، والمؤسسة. لا تزال قضية قانونية وأخلاقية مفتوحة.');
END $$;