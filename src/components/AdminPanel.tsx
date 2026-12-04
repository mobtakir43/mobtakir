import { useEffect, useState } from 'react';
import type { FormEvent } from 'react';
import {
  BarChart3,
  BookOpen,
  Check,
  FileQuestion,
  FileText,
  Layers,
  ShieldCheck,
  X,
} from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { AdminDashboard } from '@/components/AdminDashboard';

type Profile = { id: string; full_name: string; contact: string; avatar_path: string | null; avatar_url: string | null; interests: string[]; points: number; role: string | null; created_at: string };
type Track = { id: string; slug: string; title: string; description: string; icon: string; color: string; level: string; status: string };
type Module = { id: string; track_id: string; title: string; position: number; status: string };
type Lesson = { id: string; module_id: string; title: string; slug: string; position: number; level: string; status: string; estimated_minutes: number };

type AdminTab = 'overview' | 'tracks' | 'modules' | 'lessons' | 'quizzes';

const genericError = 'تعذر تحميل البيانات حالياً. تحقق من الاتصال وحاول مجدداً.';

export function AdminPanel({ profile }: { profile: Profile | null }) {
  const [tab, setTab] = useState<AdminTab>(() => profile?.role === 'admin' ? 'overview' : 'tracks');
  const isStaff = profile?.role === 'admin' || profile?.role === 'editor';

  if (!isStaff) {
    return (
      <div className="page-enter">
        <div className="empty-state">
          <div className="empty-icon"><ShieldCheck size={29} /></div>
          <h3>هذه المساحة للمسؤولين فقط</h3>
          <p>لا تملك صلاحية الوصول إلى لوحة إدارة المحتوى.</p>
        </div>
      </div>
    );
  }

  return (
    <div className="page-enter">
      <section className="page-intro">
        <div className="intro-icon"><ShieldCheck size={23} /></div>
        <div>
          <span className="eyebrow">لوحة إدارة المحتوى</span>
          <h1>إدارة المحتوى التعليمي</h1>
          <p>أضف وعدّل المسارات والوحدات والدروس والاختبارات</p>
        </div>
      </section>

      <div className="admin-tabs">
        {profile?.role === 'admin' && <button className={tab === 'overview' ? 'admin-tab active' : 'admin-tab'} onClick={() => setTab('overview')}>
          <BarChart3 size={16} /> المستخدمون والإحصائيات
        </button>}
        <button className={tab === 'tracks' ? 'admin-tab active' : 'admin-tab'} onClick={() => setTab('tracks')}>
          <Layers size={16} /> المسارات
        </button>
        <button className={tab === 'modules' ? 'admin-tab active' : 'admin-tab'} onClick={() => setTab('modules')}>
          <BookOpen size={16} /> الوحدات
        </button>
        <button className={tab === 'lessons' ? 'admin-tab active' : 'admin-tab'} onClick={() => setTab('lessons')}>
          <FileText size={16} /> الدروس
        </button>
        <button className={tab === 'quizzes' ? 'admin-tab active' : 'admin-tab'} onClick={() => setTab('quizzes')}>
          <FileQuestion size={16} /> الاختبارات
        </button>
      </div>

      {tab === 'overview' && profile?.role === 'admin' && <AdminDashboard />}
      {tab === 'tracks' && <TracksManager />}
      {tab === 'modules' && <ModulesManager />}
      {tab === 'lessons' && <LessonsManager />}
      {tab === 'quizzes' && <QuizzesManager />}
    </div>
  );
}

function TracksManager() {
  const [tracks, setTracks] = useState<Track[]>([]);
  const [editingId, setEditingId] = useState('');
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [slug, setSlug] = useState('');
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    supabase.from('tracks').select('id, slug, title, description, icon, color, level, status').order('created_at').then(({ data, error: qErr }) => {
      if (qErr) setError(genericError);
      else setTracks((data || []) as Track[]);
    });
  }, []);

  async function save(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (title.trim().length < 3 || slug.trim().length < 3) { setError('أدخل عنواناً ومعرفاً واضحاً.'); return; }
    setBusy(true); setError(''); setMessage('');
    const cleanSlug = slug.trim().toLowerCase().replace(/[^a-z0-9-]/g, '-');
    const payload = { title: title.trim(), description: description.trim(), slug: cleanSlug, status: 'draft', icon: 'book-open', color: 'teal', level: 'مبتدئ', goals: [] };
    const query = editingId
      ? supabase.from('tracks').update(payload).eq('id', editingId).select().maybeSingle()
      : supabase.from('tracks').insert(payload).select().maybeSingle();
    const { data, error: sErr } = await query;
    setBusy(false);
    if (sErr || !data) { setError('تعذر حفظ المسار. قد يكون المعرف مستخدماً.'); return; }
    setTracks((cur) => editingId ? cur.map((t) => t.id === editingId ? { ...(data as Track) } : t) : [...cur, data as Track]);
    resetForm();
    setMessage('تم حفظ المسار كمسودة.');
  }

  function resetForm() { setEditingId(''); setTitle(''); setDescription(''); setSlug(''); }
  function startEdit(t: Track) { setEditingId(t.id); setTitle(t.title); setDescription(t.description); setSlug(t.slug); }

  async function togglePublish(t: Track) {
    const newStatus = t.status === 'published' ? 'draft' : 'published';
    const { error: uErr } = await supabase.from('tracks').update({ status: newStatus }).eq('id', t.id);
    if (uErr) { setError('تعذر تغيير حالة المسار.'); return; }
    setTracks((cur) => cur.map((tr) => tr.id === t.id ? { ...tr, status: newStatus } : tr));
  }

  return (
    <div className="admin-layout">
      <section className="detail-card admin-form">
        <div className="form-header">
          <h3>{editingId ? 'تعديل مسار' : 'إضافة مسار'}</h3>
          {editingId && <button className="close-button" onClick={resetForm}><X size={17} /></button>}
        </div>
        <form onSubmit={save}>
          <label>عنوان المسار<input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="مثال: التصميم الرقمي" /></label>
          <label>المعرف التقني<input value={slug} onChange={(e) => setSlug(e.target.value)} placeholder="digital-design" dir="ltr" /></label>
          <label>الوصف<textarea value={description} onChange={(e) => setDescription(e.target.value)} rows={3} placeholder="وصف مختصر" /></label>
          <button className="primary-button compact" disabled={busy}>{busy ? 'جارٍ الحفظ...' : 'حفظ كمسودة'}<Check size={16} /></button>
        </form>
        {error && <div className="form-alert error">{error}</div>}
        {message && <div className="form-alert success">{message}</div>}
      </section>
      <section>
        <div className="section-heading admin-heading"><div><span className="eyebrow">المحتوى الحالي</span><h2>المسارات</h2></div></div>
        <div className="admin-track-list">
          {tracks.map((t) => (
            <article className="admin-track-row" key={t.id}>
              <div>
                <span className="project-status">{t.status === 'published' ? 'منشور' : 'مسودة'}</span>
                <h3>{t.title}</h3>
                <p>{t.description}</p>
              </div>
              <div className="admin-row-actions">
                <button className="outline-button" onClick={() => startEdit(t)}>تعديل</button>
                <button className="outline-button" onClick={() => togglePublish(t)}>{t.status === 'published' ? 'إلغاء النشر' : 'نشر'}</button>
              </div>
            </article>
          ))}
        </div>
      </section>
    </div>
  );
}

function ModulesManager() {
  const [tracks, setTracks] = useState<Track[]>([]);
  const [modules, setModules] = useState<Module[]>([]);
  const [trackFilter, setTrackFilter] = useState('');
  const [title, setTitle] = useState('');
  const [position, setPosition] = useState('1');
  const [editingId, setEditingId] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  useEffect(() => {
    supabase.from('tracks').select('id, slug, title, status').order('title').then(({ data }) => setTracks((data || []) as Track[]));
  }, []);

  useEffect(() => {
    let q = supabase.from('track_modules').select('id, track_id, title, position, status').order('position');
    if (trackFilter) q = q.eq('track_id', trackFilter);
    q.then(({ data, error: qErr }) => {
      if (qErr) setError(genericError);
      else setModules((data || []) as Module[]);
    });
  }, [trackFilter]);

  const trackMap = new Map(tracks.map((t) => [t.id, t.title]));

  async function save(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!trackFilter || title.trim().length < 3) { setError('اختر مساراً وأدخل عنوان الوحدة.'); return; }
    setBusy(true); setError(''); setMessage('');
    const payload = { track_id: trackFilter, title: title.trim(), position: parseInt(position) || 1, status: 'published' };
    const query = editingId
      ? supabase.from('track_modules').update({ title: payload.title, position: payload.position }).eq('id', editingId).select().maybeSingle()
      : supabase.from('track_modules').insert(payload).select().maybeSingle();
    const { data, error: sErr } = await query;
    setBusy(false);
    if (sErr || !data) { setError('تعذر حفظ الوحدة.'); return; }
    setModules((cur) => editingId ? cur.map((m) => m.id === editingId ? { ...(data as Module) } : m) : [...cur, data as Module].sort((a, b) => a.position - b.position));
    setTitle(''); setPosition('1'); setEditingId('');
    setMessage('تم حفظ الوحدة.');
  }

  return (
    <div className="admin-layout">
      <section className="detail-card admin-form">
        <div className="form-header">
          <h3>{editingId ? 'تعديل وحدة' : 'إضافة وحدة'}</h3>
          {editingId && <button className="close-button" onClick={() => { setEditingId(''); setTitle(''); setPosition('1'); }}><X size={17} /></button>}
        </div>
        <form onSubmit={save}>
          <label>المسار
            <select value={trackFilter} onChange={(e) => setTrackFilter(e.target.value)}>
              <option value="">— اختر مساراً —</option>
              {tracks.map((t) => <option key={t.id} value={t.id}>{t.title}</option>)}
            </select>
          </label>
          <label>عنوان الوحدة<input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="مثال: مقدمة في التصميم" /></label>
          <label>الترتيب<input value={position} onChange={(e) => setPosition(e.target.value)} type="number" min="1" dir="ltr" /></label>
          <button className="primary-button compact" disabled={busy || !trackFilter}>{busy ? 'جارٍ الحفظ...' : 'حفظ'}<Check size={16} /></button>
        </form>
        {error && <div className="form-alert error">{error}</div>}
        {message && <div className="form-alert success">{message}</div>}
      </section>
      <section>
        <div className="section-heading admin-heading">
          <div><span className="eyebrow">الوحدات</span><h2>{trackFilter ? trackMap.get(trackFilter) || '' : 'كل الوحدات'}</h2></div>
        </div>
        <div className="admin-track-list">
          {modules.map((m) => (
            <article className="admin-track-row" key={m.id}>
              <div>
                <span className="project-status">{m.status === 'published' ? 'منشور' : 'مسودة'}</span>
                <h3>{m.position}. {m.title}</h3>
                <p>{trackMap.get(m.track_id) || ''}</p>
              </div>
              <button className="outline-button" onClick={() => { setEditingId(m.id); setTitle(m.title); setPosition(String(m.position)); }}>تعديل</button>
            </article>
          ))}
          {modules.length === 0 && <p className="inline-empty">لا توجد وحدات. اختر مساراً وأضف وحدة جديدة.</p>}
        </div>
      </section>
    </div>
  );
}

function LessonsManager() {
  const [tracks, setTracks] = useState<Track[]>([]);
  const [modules, setModules] = useState<Module[]>([]);
  const [lessons, setLessons] = useState<Lesson[]>([]);
  const [trackFilter, setTrackFilter] = useState('');
  const [moduleFilter, setModuleFilter] = useState('');
  const [title, setTitle] = useState('');
  const [slug, setSlug] = useState('');
  const [position, setPosition] = useState('1');
  const [minutes, setMinutes] = useState('30');
  const [level, setLevel] = useState('مبتدئ');
  const [editingId, setEditingId] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  useEffect(() => {
    supabase.from('tracks').select('id, slug, title, status').order('title').then(({ data }) => setTracks((data || []) as Track[]));
  }, []);

  useEffect(() => {
    if (!trackFilter) { setModules([]); return; }
    supabase.from('track_modules').select('id, track_id, title, position, status').eq('track_id', trackFilter).order('position').then(({ data }) => setModules((data || []) as Module[]));
  }, [trackFilter]);

  useEffect(() => {
    if (!moduleFilter) { setLessons([]); return; }
    supabase.from('lessons').select('id, module_id, title, slug, position, level, status, estimated_minutes').eq('module_id', moduleFilter).order('position').then(({ data, error: qErr }) => {
      if (qErr) setError(genericError);
      else setLessons((data || []) as Lesson[]);
    });
  }, [moduleFilter]);

  async function save(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!moduleFilter || title.trim().length < 3) { setError('اختر وحدة وأدخل عنوان الدرس.'); return; }
    setBusy(true); setError(''); setMessage('');
    const cleanSlug = slug.trim().toLowerCase().replace(/[^a-z0-9-]/g, '-');
    const payload = { module_id: moduleFilter, title: title.trim(), slug: cleanSlug || `lesson-${Date.now()}`, position: parseInt(position) || 1, level, estimated_minutes: parseInt(minutes) || 30, status: 'published', objectives: [''], content: '', examples: '', practical_activity: '', review_questions: [''], resources: [] };
    const query = editingId
      ? supabase.from('lessons').update({ title: payload.title, position: payload.position, level: payload.level, estimated_minutes: payload.estimated_minutes }).eq('id', editingId).select().maybeSingle()
      : supabase.from('lessons').insert(payload).select().maybeSingle();
    const { data, error: sErr } = await query;
    setBusy(false);
    if (sErr || !data) { setError('تعذر حفظ الدرس.'); return; }
    setLessons((cur) => editingId ? cur.map((l) => l.id === editingId ? { ...(data as Lesson) } : l) : [...cur, data as Lesson].sort((a, b) => a.position - b.position));
    setTitle(''); setSlug(''); setPosition('1'); setEditingId('');
    setMessage('تم حفظ الدرس.');
  }

  return (
    <div className="admin-layout">
      <section className="detail-card admin-form">
        <div className="form-header">
          <h3>{editingId ? 'تعديل درس' : 'إضافة درس'}</h3>
          {editingId && <button className="close-button" onClick={() => { setEditingId(''); setTitle(''); setSlug(''); }}><X size={17} /></button>}
        </div>
        <form onSubmit={save}>
          <label>المسار
            <select value={trackFilter} onChange={(e) => { setTrackFilter(e.target.value); setModuleFilter(''); }}>
              <option value="">— اختر مساراً —</option>
              {tracks.map((t) => <option key={t.id} value={t.id}>{t.title}</option>)}
            </select>
          </label>
          <label>الوحدة
            <select value={moduleFilter} onChange={(e) => setModuleFilter(e.target.value)} disabled={!trackFilter}>
              <option value="">— اختر وحدة —</option>
              {modules.map((m) => <option key={m.id} value={m.id}>{m.position}. {m.title}</option>)}
            </select>
          </label>
          <label>عنوان الدرس<input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="مثال: مقدمة في HTML" /></label>
          <label>المعرف التقني<input value={slug} onChange={(e) => setSlug(e.target.value)} placeholder="intro-html" dir="ltr" /></label>
          <div className="form-row">
            <label>الترتيب<input value={position} onChange={(e) => setPosition(e.target.value)} type="number" min="1" dir="ltr" /></label>
            <label>المدة (دقيقة)<input value={minutes} onChange={(e) => setMinutes(e.target.value)} type="number" min="5" dir="ltr" /></label>
          </div>
          <label>المستوى
            <select value={level} onChange={(e) => setLevel(e.target.value)}>
              <option value="مبتدئ">مبتدئ</option>
              <option value="متوسط">متوسط</option>
              <option value="متقدم">متقدم</option>
            </select>
          </label>
          <button className="primary-button compact" disabled={busy || !moduleFilter}>{busy ? 'جارٍ الحفظ...' : 'حفظ'}<Check size={16} /></button>
        </form>
        {error && <div className="form-alert error">{error}</div>}
        {message && <div className="form-alert success">{message}</div>}
      </section>
      <section>
        <div className="section-heading admin-heading"><div><span className="eyebrow">الدروس</span><h2>{lessons.length} درس</h2></div></div>
        <div className="admin-track-list">
          {lessons.map((l) => (
            <article className="admin-track-row" key={l.id}>
              <div>
                <span className="project-status">{l.status === 'published' ? 'منشور' : 'مسودة'}</span>
                <h3>{l.position}. {l.title}</h3>
                <p>{l.estimated_minutes} دقيقة · {l.level}</p>
              </div>
              <button className="outline-button" onClick={() => { setEditingId(l.id); setTitle(l.title); setSlug(l.slug); setPosition(String(l.position)); setMinutes(String(l.estimated_minutes)); setLevel(l.level); }}>تعديل</button>
            </article>
          ))}
          {lessons.length === 0 && <p className="inline-empty">لا توجد دروس. اختر مساراً ووحدة ثم أضف درساً.</p>}
        </div>
      </section>
    </div>
  );
}

function QuizzesManager() {
  const [tracks, setTracks] = useState<Track[]>([]);
  const [modules, setModules] = useState<Module[]>([]);
  const [lessons, setLessons] = useState<Lesson[]>([]);
  const [quizzes, setQuizzes] = useState<{ id: string; title: string; description: string; passing_score: number; status: string; lesson_id: string }[]>([]);
  const [trackFilter, setTrackFilter] = useState('');
  const [moduleFilter, setModuleFilter] = useState('');
  const [lessonFilter, setLessonFilter] = useState('');
  const [quizTitle, setQuizTitle] = useState('');
  const [quizDesc, setQuizDesc] = useState('');
  const [passScore, setPassScore] = useState('70');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  useEffect(() => {
    supabase.from('tracks').select('id, slug, title, status').order('title').then(({ data }) => setTracks((data || []) as Track[]));
  }, []);

  useEffect(() => {
    if (!trackFilter) { setModules([]); setLessons([]); return; }
    supabase.from('track_modules').select('id, track_id, title, position, status').eq('track_id', trackFilter).order('position').then(({ data }) => setModules((data || []) as Module[]));
  }, [trackFilter]);

  useEffect(() => {
    if (!moduleFilter) { setLessons([]); return; }
    supabase.from('lessons').select('id, module_id, title, slug, position, level, status, estimated_minutes').eq('module_id', moduleFilter).order('position').then(({ data }) => setLessons((data || []) as Lesson[]));
  }, [moduleFilter]);

  useEffect(() => {
    if (!lessonFilter) { setQuizzes([]); return; }
    supabase.from('quizzes').select('id, title, description, passing_score, status, lesson_id').eq('lesson_id', lessonFilter).order('created_at').then(({ data }) => setQuizzes((data || []) as typeof quizzes));
  }, [lessonFilter]);

  const lessonMap = new Map(lessons.map((l) => [l.id, l.title]));

  async function save(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!lessonFilter || quizTitle.trim().length < 3) { setError('اختر درساً وأدخل عنوان الاختبار.'); return; }
    setBusy(true); setError(''); setMessage('');
    const payload = { lesson_id: lessonFilter, title: quizTitle.trim(), description: quizDesc.trim(), passing_score: parseInt(passScore) || 70, allow_retry: true, status: 'published' };
    const { data, error: sErr } = await supabase.from('quizzes').insert(payload).select().maybeSingle();
    setBusy(false);
    if (sErr || !data) { setError('تعذر حفظ الاختبار.'); return; }
    setQuizzes((cur) => [...cur, data as typeof quizzes[0]]);
    setQuizTitle(''); setQuizDesc('');
    setMessage('تم إنشاء الاختبار. يمكن إضافة الأسئلة من قاعدة البيانات.');
  }

  async function togglePublish(q: typeof quizzes[0]) {
    const newStatus = q.status === 'published' ? 'draft' : 'published';
    const { error: uErr } = await supabase.from('quizzes').update({ status: newStatus }).eq('id', q.id);
    if (uErr) { setError('تعذر تغيير الحالة.'); return; }
    setQuizzes((cur) => cur.map((qq) => qq.id === q.id ? { ...qq, status: newStatus } : qq));
  }

  return (
    <div className="admin-layout">
      <section className="detail-card admin-form">
        <div className="form-header"><h3>إضافة اختبار</h3></div>
        <form onSubmit={save}>
          <label>المسار
            <select value={trackFilter} onChange={(e) => { setTrackFilter(e.target.value); setModuleFilter(''); setLessonFilter(''); }}>
              <option value="">— اختر مساراً —</option>
              {tracks.map((t) => <option key={t.id} value={t.id}>{t.title}</option>)}
            </select>
          </label>
          <label>الوحدة
            <select value={moduleFilter} onChange={(e) => { setModuleFilter(e.target.value); setLessonFilter(''); }} disabled={!trackFilter}>
              <option value="">— اختر وحدة —</option>
              {modules.map((m) => <option key={m.id} value={m.id}>{m.position}. {m.title}</option>)}
            </select>
          </label>
          <label>الدرس
            <select value={lessonFilter} onChange={(e) => setLessonFilter(e.target.value)} disabled={!moduleFilter}>
              <option value="">— اختر درساً —</option>
              {lessons.map((l) => <option key={l.id} value={l.id}>{l.position}. {l.title}</option>)}
            </select>
          </label>
          <label>عنوان الاختبار<input value={quizTitle} onChange={(e) => setQuizTitle(e.target.value)} placeholder="مثال: اختبار HTML" /></label>
          <label>الوصف<input value={quizDesc} onChange={(e) => setQuizDesc(e.target.value)} placeholder="وصف مختصر" /></label>
          <label>نسبة النجاح<input value={passScore} onChange={(e) => setPassScore(e.target.value)} type="number" min="1" max="100" dir="ltr" /></label>
          <button className="primary-button compact" disabled={busy || !lessonFilter}>{busy ? 'جارٍ الحفظ...' : 'إنشاء اختبار'}<Check size={16} /></button>
        </form>
        {error && <div className="form-alert error">{error}</div>}
        {message && <div className="form-alert success">{message}</div>}
      </section>
      <section>
        <div className="section-heading admin-heading"><div><span className="eyebrow">الاختبارات</span><h2>{quizzes.length} اختبار</h2></div></div>
        <div className="admin-track-list">
          {quizzes.map((q) => (
            <article className="admin-track-row" key={q.id}>
              <div>
                <span className="project-status">{q.status === 'published' ? 'منشور' : 'مسودة'}</span>
                <h3>{q.title}</h3>
                <p>{lessonMap.get(q.lesson_id) || ''} · نسبة النجاح: {q.passing_score}%</p>
              </div>
              <button className="outline-button" onClick={() => togglePublish(q)}>{q.status === 'published' ? 'إلغاء النشر' : 'نشر'}</button>
            </article>
          ))}
          {quizzes.length === 0 && <p className="inline-empty">لا توجد اختبارات. اختر درساً وأنشئ اختباراً.</p>}
        </div>
      </section>
    </div>
  );
}
