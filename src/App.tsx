import { useEffect, useRef, useState } from 'react';
import type { ChangeEvent, FormEvent } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  Bell,
  BookOpen,
  CalendarDays,
  Check,
  ChevronLeft,
  CircleUserRound,
  Code2,
  FileText,
  HeartHandshake,
  Home,
  ImagePlus,
  Lightbulb,
  LogOut,
  Palette,
  Plus,
  Search,
  ShieldCheck,
  Sparkles,
  Target,
  Trophy,
  UserRound,
  UsersRound,
  X,
  Zap,
} from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { LessonView } from '@/components/LessonView';
import { AdminPanel } from '@/components/AdminPanel';
import { CertificatePanel } from '@/components/CertificatePanel';
import { ResetPasswordScreen } from '@/components/ResetPasswordScreen';
import { Award } from 'lucide-react';
import type { Lesson, LearningModule, LearningTrack, LessonProgress } from '@/types';

type Profile = { id: string; full_name: string; contact: string; avatar_path: string | null; avatar_url: string | null; interests: string[]; points: number; role: string | null; created_at: string };
type AuthMode = 'sign-in' | 'sign-up' | 'reset';
type View = 'home' | 'learning' | 'activities' | 'projects' | 'profile' | 'admin' | 'certificates';
type Project = { id: string; user_id: string; track_id: string | null; title: string; description: string; status: string; created_at: string; updated_at: string };

const iconMap: Record<string, typeof Code2> = { 'code-2': Code2, sparkles: Sparkles, target: Target, palette: Palette, lightbulb: Lightbulb, 'book-open': BookOpen, 'heart-handshake': HeartHandshake, 'users-round': UsersRound };
const formatDate = (value: string) => new Intl.DateTimeFormat('ar-DZ', { day: 'numeric', month: 'long', year: 'numeric' }).format(new Date(value));
const genericError = 'تعذر تحميل البيانات حالياً. تحقق من الاتصال وحاول مجدداً.';

function App() {
  const [sessionLoading, setSessionLoading] = useState(true);
  const [session, setSession] = useState<Awaited<ReturnType<typeof supabase.auth.getSession>>['data']['session']>(null);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [view, setView] = useState<View>('home');
  const [showSplash, setShowSplash] = useState(true);
  const isResetRoute = window.location.pathname === '/reset-password';

  useEffect(() => {
    let mounted = true;
    const load = async (userId: string) => {
      const { data } = await supabase.from('profiles').select('*').eq('id', userId).maybeSingle();
      if (!data) return null;
      const next = data as Profile;
      if (!next.avatar_path) return { ...next, avatar_url: null };
      const { data: signed } = await supabase.storage.from('avatars').createSignedUrl(next.avatar_path, 3600);
      return { ...next, avatar_url: signed?.signedUrl ?? null };
    };
    supabase.auth.getSession().then(async ({ data }) => {
      if (!mounted) return;
      setSession(data.session);
      if (data.session) {
        await supabase.rpc('sync_user_role');
        setProfile(await load(data.session.user.id));
      }
      if (mounted) setSessionLoading(false);
    });
    const { data: listener } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      if (!mounted) return;
      setSession(nextSession);
      if (!nextSession) { setProfile(null); return; }
      void (async () => {
        await supabase.rpc('sync_user_role');
        const nextProfile = await load(nextSession.user.id);
        if (mounted) setProfile(nextProfile);
      })();
    });
    const timer = window.setTimeout(() => setShowSplash(false), 1200);
    return () => { mounted = false; listener.subscription.unsubscribe(); window.clearTimeout(timer); };
  }, []);

  if (isResetRoute) return <ResetPasswordScreen />;
  if (showSplash && (sessionLoading || session)) return <SplashScreen />;
  if (sessionLoading) return <SplashScreen />;
  if (!session) return <AuthScreen />;

  const navigate = (nextView: View) => setView(nextView);
  return <div className="app-shell" dir="rtl"><div className="app-glow app-glow-one" /><div className="app-glow app-glow-two" /><header className="topbar"><div className="brand-lockup" onClick={() => navigate('home')} role="button" tabIndex={0}><img src="/mb.png" alt="شعار مُبْتَكِر" className="brand-mark" /><div><strong>مُبْتَكِر</strong><span>فضاء الشباب بميلة</span></div></div><nav className="desktop-nav" aria-label="التنقل الرئيسي"><NavButton active={view === 'home'} onClick={() => navigate('home')} icon={Home}>الرئيسية</NavButton><NavButton active={view === 'learning'} onClick={() => navigate('learning')} icon={BookOpen}>مساراتي</NavButton><NavButton active={view === 'activities'} onClick={() => navigate('activities')} icon={CalendarDays}>الأنشطة</NavButton><NavButton active={view === 'projects'} onClick={() => navigate('projects')} icon={FileText}>مشاريعي</NavButton><NavButton active={view === 'profile'} onClick={() => navigate('profile')} icon={UserRound}>ملفي</NavButton>{(profile?.role === 'admin' || profile?.role === 'editor') && <NavButton active={view === 'admin'} onClick={() => navigate('admin')} icon={ShieldCheck}>الإدارة</NavButton>}</nav><div className="topbar-actions"><button className="icon-button notification-button" aria-label="الإشعارات"><Bell size={18} /><span /></button><button className="profile-mini" onClick={() => navigate('profile')}><span>{profile?.full_name?.charAt(0) || 'م'}</span><ChevronLeft size={15} /></button></div></header><main className="content-wrap">{view === 'home' && <HomeView profile={profile} onView={navigate} />}{view === 'learning' && <LearningView profile={profile} onPointsChanged={() => { const id = profile?.id; if (!id) return; supabase.from('profiles').select('points').eq('id', id).maybeSingle().then(({ data }) => { if (data) setProfile((prev) => prev ? { ...prev, points: (data as { points: number }).points } : prev); }); }} />}{view === 'activities' && <ActivitiesView />}{view === 'projects' && <ProjectsView profile={profile} />}{view === 'profile' && <ProfileView profile={profile} onProfileChange={setProfile} onLogout={async () => { await supabase.auth.signOut(); }} onView={navigate} />}{view === 'admin' && <AdminPanel profile={profile} />}{view === 'certificates' && <CertificatePanel profile={profile ? { id: profile.id, full_name: profile.full_name } : null} onBack={() => navigate('profile')} />}</main><nav className="mobile-nav" aria-label="تنقل الهاتف"><NavButton active={view === 'home'} onClick={() => navigate('home')} icon={Home}>الرئيسية</NavButton><NavButton active={view === 'learning'} onClick={() => navigate('learning')} icon={BookOpen}>مساراتي</NavButton><NavButton active={view === 'activities'} onClick={() => navigate('activities')} icon={CalendarDays}>الأنشطة</NavButton><NavButton active={view === 'projects'} onClick={() => navigate('projects')} icon={FileText}>مشاريعي</NavButton><NavButton active={view === 'profile'} onClick={() => navigate('profile')} icon={UserRound}>ملفي</NavButton>{(profile?.role === 'admin' || profile?.role === 'editor') && <NavButton active={view === 'admin'} onClick={() => navigate('admin')} icon={ShieldCheck}>الإدارة</NavButton>}</nav></div>;
}

function NavButton({ active, onClick, icon: Icon, children }: { active: boolean; onClick: () => void; icon: typeof Home; children: string }) { return <button className={active ? 'nav-link active' : 'nav-link'} onClick={onClick}><Icon size={17} />{children}</button>; }
function SplashScreen() {
  return (
    <div className="splash" dir="rtl" role="status" aria-label="جارٍ تحميل مُبْتَكِر">
      <div className="splash-glow" aria-hidden="true" />
      <div className="splash-main">
        <div className="splash-logo">
          <img src="/mb.png" alt="شعار تطبيق مُبْتَكِر" className="splash-logo-img" />
        </div>
        <h1 className="splash-brand-name">مُبْتَكِر</h1>
        <p className="splash-tagline">فضاء الشباب للتعلّم والإبداع</p>
      </div>
      <footer className="splash-footer">
        <div className="splash-loader" aria-hidden="true">
          <span className="splash-loader-bar" />
        </div>
        <div className="splash-club-credit"><img src="/logo.png" alt="شعار نادي المسار" /><span>من إعداد نادي المسار للعلوم والتكنولوجيا والسياحة</span></div>
        <p className="splash-sponsor">ديوان مؤسسات الشباب — <span>ولاية ميلة</span></p>
      </footer>
    </div>
  );
}

function AuthScreen() {
  const [mode, setMode] = useState<AuthMode>('sign-in'); const [fullName, setFullName] = useState(''); const [contact, setContact] = useState(''); const [password, setPassword] = useState(''); const [busy, setBusy] = useState(false); const [message, setMessage] = useState(''); const [error, setError] = useState('');
  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError('');
    setMessage('');
    const email = contact.trim().toLowerCase();
    if (!email.includes('@')) { setError('أدخل بريداً إلكترونياً صحيحاً.'); return; }
    if (mode === 'reset') {
      setBusy(true);
      const { error: resetError } = await supabase.auth.resetPasswordForEmail(email, { redirectTo: `${window.location.origin}/reset-password` });
      setBusy(false);
      if (resetError) {
        console.error('Password reset failed', { code: resetError.code, message: resetError.message, status: resetError.status });
        setError(resetError.message.includes('not found') ? 'لا يوجد حساب بهذا البريد الإلكتروني.' : 'تعذر إرسال رابط استعادة كلمة المرور. حاول مجدداً.');
        return;
      }
      setMessage('تم إرسال رابط استعادة كلمة المرور إلى بريدك الإلكتروني إن كان الحساب موجوداً.');
      return;
    }
    if (password.length < 6) { setError('كلمة المرور يجب أن تحتوي على 6 أحرف على الأقل.'); return; }
    if (mode === 'sign-up' && fullName.trim().length < 3) { setError('أدخل الاسم واللقب بشكل كامل.'); return; }
    setBusy(true);
    const result = mode === 'sign-up'
      ? await supabase.auth.signUp({ email, password, options: { data: { full_name: fullName.trim() } } })
      : await supabase.auth.signInWithPassword({ email, password });
    setBusy(false);
    if (result.error) {
      console.error('Authentication failed', { mode, email, code: result.error.code, message: result.error.message, status: result.error.status });
      if (result.error.message.toLowerCase().includes('already registered')) { setError('هذا البريد مسجل مسبقاً. استخدم تسجيل الدخول أو استعادة كلمة المرور.'); return; }
      if (result.error.message.toLowerCase().includes('email not confirmed')) { setError('تحقق من بريدك الإلكتروني قبل تسجيل الدخول.'); return; }
      setError(result.error.message.includes('Invalid login') ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.' : 'تعذر إتمام العملية الآن. تحقق من البيانات وحاول مجدداً.');
      return;
    }
    if (mode === 'sign-up' && !result.data.session) setMessage('تم إنشاء الحساب. تحقق من بريدك الإلكتروني ثم عد لتسجيل الدخول.');
  }
  return <div className="auth-page" dir="rtl"><div className="auth-visual"><div className="visual-grid" /><div className="institution-pill"><span className="status-dot" /> ديوان مؤسسات الشباب — ولاية ميلة</div><img src="/mb.png" alt="شعار مُبْتَكِر" /><div className="auth-club-credit"><img src="/logo.png" alt="شعار نادي المسار" /><span>من إعداد نادي المسار للعلوم والتكنولوجيا والسياحة</span></div><p>فكرة اليوم، مهارة الغد،<br /><strong>ومستقبل نصنعه معاً.</strong></p><div className="visual-foot"><ShieldCheck size={17} /> فضاء رقمي آمن للشباب</div></div><div className="auth-panel"><div className="auth-header"><span className="eyebrow">منصة الشباب والابتكار</span><h1>مرحباً بك في فضاء <em>مُبْتَكِر</em></h1><p>{mode === 'sign-in' ? 'سجّل دخولك لمتابعة رحلتك وتطوير مهاراتك.' : mode === 'sign-up' ? 'أنشئ حسابك وابدأ رحلة التعلم والإبداع.' : 'استعد الوصول إلى حسابك بأمان.'}</p></div><div className="auth-tabs"><button type="button" className={mode === 'sign-in' ? 'selected' : ''} onClick={() => setMode('sign-in')}>تسجيل الدخول</button><button type="button" className={mode === 'sign-up' ? 'selected' : ''} onClick={() => setMode('sign-up')}>حساب جديد</button></div><form onSubmit={submit} className="auth-form">{mode === 'sign-up' && <label>الاسم واللقب<input value={fullName} onChange={(event) => setFullName(event.target.value)} placeholder="مثال: يونس بن علي" autoComplete="name" /></label>}<label>البريد الإلكتروني<input value={contact} onChange={(event) => setContact(event.target.value)} placeholder="name@example.com" type="email" dir="ltr" autoComplete="email" /></label>{mode !== 'reset' && <label>كلمة المرور<input value={password} onChange={(event) => setPassword(event.target.value)} placeholder="6 أحرف على الأقل" type="password" dir="ltr" autoComplete={mode === 'sign-in' ? 'current-password' : 'new-password'} /></label>}{error && <div className="form-alert error">{error}</div>}{message && <div className="form-alert success">{message}</div>}<button className="primary-button" disabled={busy}>{busy ? 'جارٍ التحقق...' : mode === 'reset' ? 'إرسال رابط الاستعادة' : mode === 'sign-in' ? 'الدخول إلى فضاء مُبْتَكِر' : 'إنشاء حسابي'}<ArrowLeft size={18} /></button></form>{mode === 'sign-in' && <button type="button" className="text-button" onClick={() => { setError(''); setMessage(''); setMode('reset'); }}>نسيت كلمة المرور؟</button>}{mode === 'reset' && <button type="button" className="text-button" onClick={() => { setError(''); setMessage(''); setMode('sign-in'); }}>العودة إلى تسجيل الدخول</button>}<p className="privacy-note"><ShieldCheck size={14} /> بياناتك محمية ولا نستخدمها إلا لتقديم تجربة أفضل.</p></div></div>;
}

function HomeView({ profile, onView }: { profile: Profile | null; onView: (view: View) => void }) { const displayName = profile?.full_name?.trim() || 'صديقي'; return <div className="page-enter"><section className="mobtakar-card"><div className="card-bg-layer" aria-hidden="true"><div className="card-bg-image" /><div className="card-bg-overlay" /></div><div className="card-left"><div className="logo-glow-wrapper"><img src="/mb.png" alt="شعار تطبيق مُبْتَكِر" className="mobtakar-logo" /></div></div><div className="card-right"><span className="card-eyebrow">مساحتك لصناعة الأثر</span><h1 className="greeting-title">مرحباً بك، <span className="user-name">{displayName}</span></h1><p className="subtitle-text">اكتشف مسارك، طوّر مهاراتك، واجعل فكرتك القادمة بداية لشيء كبير.</p><div className="action-buttons"><button className="btn btn-primary" onClick={() => onView('learning')}>ابدأ التعلم <ArrowLeft size={18} /></button><button className="btn btn-secondary" onClick={() => onView('projects')}>مشاريعي</button></div></div></section><div className="section-heading"><div><span className="eyebrow">لوحة رحلتك</span><h2>تعلم بخطوة واضحة</h2></div><button className="text-button" onClick={() => onView('learning')}>عرض مساراتي <ArrowLeft size={15} /></button></div><section className="stats-grid"><div className="stat-card"><div className="stat-icon green"><Zap size={19} /></div><span>النقاط المكتسبة</span><strong>{profile?.points ?? 0}</strong><small>تُحتسب مع الإنجازات القادمة</small></div><div className="stat-card"><div className="stat-icon gold"><Trophy size={19} /></div><span>الإنجازات</span><strong>—</strong><small>ستظهر عند إكمال الدروس</small></div><div className="stat-card"><div className="stat-icon blue"><BookOpen size={19} /></div><span>التعلم</span><strong>مسارات حقيقية</strong><small>محتوى تأسيسي قابل للتوسع</small></div></section><section className="notice-card"><div className="notice-icon"><Bell size={20} /></div><div><span>مساحتك التعليمية</span><h3>اختر مساراً وابدأ أول درس اليوم</h3><p>تقدمك يحفظ تلقائياً ويمكنك العودة من آخر درس وصلت إليه.</p></div><ArrowLeft size={19} /></section></div>; }

async function loadLearningData(userId: string) {
  const [tracksResult, modulesResult, lessonsResult, progressResult] = await Promise.all([
    supabase.from('tracks').select('id, slug, title, description, icon, color, level, prerequisites, goals, estimated_minutes, project_title').eq('status', 'published').order('created_at'),
    supabase.from('track_modules').select('id, track_id, title, position').eq('status', 'published').order('position'),
    supabase.from('lessons').select('id, module_id, title, objectives, content, examples, practical_activity, review_questions, resources, estimated_minutes, level, position').eq('status', 'published').order('position'),
    supabase.from('lesson_progress').select('lesson_id, completed, score, completed_at, last_opened_at').eq('user_id', userId),
  ]);
  if (tracksResult.error || modulesResult.error || lessonsResult.error || progressResult.error) throw new Error(genericError);
  const lessons = lessonsResult.data as Lesson[]; const modules = modulesResult.data as LearningModule[]; const byModule = new Map<string, Lesson[]>();
  lessons.forEach((lesson) => byModule.set(lesson.module_id, [...(byModule.get(lesson.module_id) || []), lesson]));
  const completeModules = modules.map((module) => ({ ...module, lessons: byModule.get(module.id) || [] })); const byTrack = new Map<string, LearningModule[]>();
  completeModules.forEach((module) => byTrack.set(module.track_id, [...(byTrack.get(module.track_id) || []), module]));
  const tracks = (tracksResult.data as Omit<LearningTrack, 'modules'>[]).map((track) => ({ ...track, modules: byTrack.get(track.id) || [] }));
  return { tracks, progress: progressResult.data as LessonProgress[] };
}

function LearningView({ profile, onPointsChanged }: { profile: Profile | null; onPointsChanged: () => void }) {
  const [tracks, setTracks] = useState<LearningTrack[]>([]); const [progress, setProgress] = useState<LessonProgress[]>([]); const [selected, setSelected] = useState<LearningTrack | null>(null); const [lesson, setLesson] = useState<Lesson | null>(null); const [query, setQuery] = useState(''); const [loading, setLoading] = useState(true); const [error, setError] = useState('');
  useEffect(() => { if (!profile) return; let active = true; setLoading(true); loadLearningData(profile.id).then((data) => { if (active) { setTracks(data.tracks); setProgress(data.progress); setError(''); } }).catch(() => { if (active) setError(genericError); }).finally(() => { if (active) setLoading(false); }); return () => { active = false; }; }, [profile]);
  const completedIds = new Set(progress.filter((item) => item.completed).map((item) => item.lesson_id)); const filtered = tracks.filter((track) => `${track.title} ${track.description}`.toLowerCase().includes(query.toLowerCase().trim()));
  if (lesson && selected && profile) return <LessonView lesson={lesson} track={selected} progress={progress} onBack={() => setLesson(null)} onProgress={(next) => setProgress((current) => [...current.filter((item) => item.lesson_id !== next.lesson_id), next])} onPointsChanged={onPointsChanged} />;
  if (selected) return <TrackDetail track={selected} progress={progress} onBack={() => setSelected(null)} onLesson={setLesson} />;
  return <div className="page-enter"><PageIntro icon={BookOpen} eyebrow="مساراتي التعليمية" title={`مرحباً ${profile?.full_name?.split(' ')[0] || 'بك'}`} description="اكتشف مهاراتك، تعلّم شيئاً جديداً، وحوّل أفكارك إلى إنجازات" /><div className="learning-toolbar"><div className="search-box"><Search size={17} /><input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="ابحث عن مسار أو درس..." /></div><div className="category-chips"><span className="chip active">كل المسارات</span><span className="chip">مبتدئ</span><span className="chip">قيد التعلم</span></div></div>{error && <div className="form-alert error">{error}</div>}{loading ? <LoadingState text="جارٍ تحميل المسارات من قاعدة البيانات..." /> : tracks.length === 0 ? <EmptyState icon={BookOpen} title="لا توجد مسارات منشورة بعد" text="ستظهر المسارات هنا بعد اعتمادها من الإدارة." /> : <><LearningSection title="المسارات المقترحة" eyebrow="ابدأ من هنا"><div className="learning-grid">{filtered.map((track) => <LearningCard key={track.id} track={track} completedIds={completedIds} onClick={() => setSelected(track)} />)}</div></LearningSection><LearningSection title="المسارات التي بدأت دراستها" eyebrow="تقدمك الحالي"><div className="learning-grid">{filtered.filter((track) => track.modules.some((module) => module.lessons.some((item) => completedIds.has(item.id)))).map((track) => <LearningCard key={track.id} track={track} completedIds={completedIds} onClick={() => setSelected(track)} />)}</div>{filtered.every((track) => !track.modules.some((module) => module.lessons.some((item) => completedIds.has(item.id)))) && <InlineEmpty text="لم تبدأ أي مسار بعد. اختر مساراً من الأعلى." />}</LearningSection></>}</div>;
}

function LearningSection({ title, eyebrow, children }: { title: string; eyebrow: string; children: React.ReactNode }) { return <section className="learning-section"><div className="section-heading"><div><span className="eyebrow">{eyebrow}</span><h2>{title}</h2></div></div>{children}</section>; }
function LearningCard({ track, completedIds, onClick }: { track: LearningTrack; completedIds: Set<string>; onClick: () => void }) { const Icon = iconMap[track.icon] || BookOpen; const lessons = track.modules.flatMap((module) => module.lessons); const completed = lessons.filter((lesson) => completedIds.has(lesson.id)).length; const percent = lessons.length ? Math.round((completed / lessons.length) * 100) : 0; return <button className={`learning-card ${track.color}`} onClick={onClick}><div className="learning-card-top"><div className="track-icon"><Icon size={21} /></div><span>{track.level}</span></div><h3>{track.title}</h3><p>{track.description}</p><div className="progress-meta"><span>{completed ? `${completed} من ${lessons.length} دروس مكتملة` : `${lessons.length} دروس متاحة`}</span><strong>{percent}%</strong></div><div className="progress-bar"><i style={{ width: `${percent}%` }} /></div><div className="card-footer"><span>{track.estimated_minutes ? `${Math.round(track.estimated_minutes / 60)} ساعات تقريباً` : 'مدة مرنة'}</span><ArrowLeft size={16} /></div></button>; }

function TrackDetail({ track, progress, onBack, onLesson }: { track: LearningTrack; progress: LessonProgress[]; onBack: () => void; onLesson: (lesson: Lesson) => void }) { const completed = new Set(progress.filter((item) => item.completed).map((item) => item.lesson_id)); const lessons = track.modules.flatMap((module) => module.lessons); const percent = lessons.length ? Math.round((lessons.filter((item) => completed.has(item.id)).length / lessons.length) * 100) : 0; const Icon = iconMap[track.icon] || BookOpen; return <div className="page-enter"><button className="back-link" onClick={onBack}><ArrowRight size={16} /> العودة إلى مساراتي</button><section className={`track-detail-hero ${track.color}`}><div className="intro-icon"><Icon size={25} /></div><div><span className="eyebrow">{track.level} · مسار تعليمي</span><h1>{track.title}</h1><p>{track.description}</p></div><div className="detail-progress"><strong>{percent}%</strong><span>نسبة تقدمك</span><div className="progress-bar"><i style={{ width: `${percent}%` }} /></div></div></section><div className="detail-columns"><div><div className="section-heading"><div><span className="eyebrow">خطة المسار</span><h2>{lessons.length} دروس من المحتوى التأسيسي</h2></div></div><div className="module-list">{track.modules.map((module) => <div className="module-block" key={module.id}><div className="module-heading"><span>{module.position}</span><div><h3>{module.title}</h3><small>{module.lessons.length} درس</small></div></div>{module.lessons.map((item) => <button className="lesson-row" key={item.id} onClick={() => onLesson(item)}><span className={completed.has(item.id) ? 'lesson-status done' : 'lesson-status'}>{completed.has(item.id) ? <Check size={13} /> : item.position}</span><span><strong>{item.title}</strong><small>{item.estimated_minutes} دقيقة · {item.level}</small></span><ChevronLeft size={16} /></button>)}</div>)}</div></div><aside className="detail-aside"><div className="detail-card"><span className="eyebrow">عن المسار</span><p className="aside-copy">{track.prerequisites || 'لا توجد متطلبات سابقة.'}</p><div className="detail-row"><span>المستوى</span><strong>{track.level}</strong></div><div className="detail-row"><span>المدة التقديرية</span><strong>{track.estimated_minutes ? `${Math.round(track.estimated_minutes / 60)} ساعات` : 'مرنة'}</strong></div><div className="detail-row"><span>المشروع النهائي</span><strong>{track.project_title || 'يُحدد لاحقاً'}</strong></div></div><div className="detail-card goals-card"><span className="eyebrow">أهداف التعلم</span>{track.goals.map((goal) => <p key={goal}><Check size={14} />{goal}</p>)}</div></aside></div></div>; }

function ActivitiesView() { return <div className="page-enter"><PageIntro icon={CalendarDays} eyebrow="الأنشطة والورشات" title="شارك، تعلّم، واترك أثراً" description="هذه المساحة مخصصة للأنشطة والورشات المعتمدة من الديوان ومؤسساته." /><EmptyState icon={CalendarDays} title="لا توجد أنشطة منشورة بعد" text="ستظهر الأنشطة القادمة هنا فور اعتمادها من الجهة المنظمة." /></div>; }

function ProjectsView({ profile }: { profile: Profile | null }) { const [projects, setProjects] = useState<Project[]>([]); const [showForm, setShowForm] = useState(false); const [title, setTitle] = useState(''); const [description, setDescription] = useState(''); const [busy, setBusy] = useState(false); const [error, setError] = useState(''); useEffect(() => { if (!profile) return; supabase.from('projects').select('*').eq('user_id', profile.id).order('updated_at', { ascending: false }).then(({ data, error: queryError }) => { if (queryError) setError(genericError); else setProjects((data || []) as Project[]); }); }, [profile]); async function createProject(event: FormEvent<HTMLFormElement>) { event.preventDefault(); if (!profile || title.trim().length < 2) { setError('أدخل عنوان المشروع.'); return; } setBusy(true); setError(''); const { data, error: insertError } = await supabase.from('projects').insert({ title: title.trim(), description: description.trim() }).select().maybeSingle(); setBusy(false); if (insertError || !data) { setError('تعذر حفظ المشروع حالياً. حاول مجدداً.'); return; } setProjects((current) => [data as Project, ...current]); setTitle(''); setDescription(''); setShowForm(false); } return <div className="page-enter"><PageIntro icon={FileText} eyebrow="مشاريعي" title="حوّل ما تعلمته إلى مشروع" description="احفظ أفكارك كمسودات، وطوّرها تدريجياً قبل إرسالها للمراجعة." /><div className="projects-toolbar"><div><span className="eyebrow">مساحتك الخاصة</span><h2>مشاريعك المحفوظة</h2></div><button className="primary-button compact" onClick={() => setShowForm(true)}><Plus size={16} /> مشروع جديد</button></div>{error && <div className="form-alert error">{error}</div>}{showForm && <form className="project-form detail-card" onSubmit={createProject}><div className="form-header"><h3>إنشاء مشروع جديد</h3><button type="button" className="close-button" onClick={() => setShowForm(false)}><X size={17} /></button></div><label>عنوان المشروع<input value={title} onChange={(event) => setTitle(event.target.value)} placeholder="مثال: نادي القراءة الرقمي" /></label><label>وصف مختصر<textarea value={description} onChange={(event) => setDescription(event.target.value)} placeholder="ما الفكرة؟ وما الأثر الذي تريد تحقيقه؟" rows={4} /></label><button className="primary-button compact" disabled={busy}>{busy ? 'جارٍ الحفظ...' : 'حفظ كمسودة'}<Check size={16} /></button></form>}{projects.length === 0 && !showForm ? <EmptyState icon={FileText} title="لم تنشئ مشروعاً بعد" text="ابدأ بمسودة بسيطة لفكرة تريد تطويرها." /> : <div className="projects-grid">{projects.map((project) => <article className="project-card" key={project.id}><div className="project-card-icon"><Lightbulb size={21} /></div><span className="project-status">{project.status === 'draft' ? 'مسودة' : project.status}</span><h3>{project.title}</h3><p>{project.description || 'لم تضف وصفاً بعد.'}</p><small>آخر تعديل: {formatDate(project.updated_at)}</small></article>)}</div>}</div>; }


function ProfileView({ profile, onProfileChange, onLogout, onView }:  { profile: Profile | null; onProfileChange: (profile: Profile | null) => void; onLogout: () => Promise<void>; onView: (view: View) => void }) { const [editing, setEditing] = useState(false); const [name, setName] = useState(profile?.full_name || ''); const [busy, setBusy] = useState(false); const [message, setMessage] = useState(''); const [error, setError] = useState(''); const fileInputRef = useRef<HTMLInputElement>(null); async function saveProfile(event: FormEvent<HTMLFormElement>) { event.preventDefault(); if (!profile || name.trim().length < 3) return; setBusy(true); setError(''); const { data, error: updateError } = await supabase.from('profiles').update({ full_name: name.trim(), updated_at: new Date().toISOString() }).eq('id', profile.id).select().maybeSingle(); setBusy(false); if (updateError || !data) { setError('تعذر حفظ الاسم حالياً. حاول مجدداً.'); return; } onProfileChange({ ...profile, ...(data as Profile) }); setEditing(false); setMessage('تم حفظ بياناتك بنجاح.'); } async function changeAvatar(event: ChangeEvent<HTMLInputElement>) { const file = event.target.files?.[0]; event.target.value = ''; if (!profile || !file) return; if (!['image/jpeg', 'image/png', 'image/webp', 'image/heic'].includes(file.type)) { setError('اختر صورة بصيغة JPG أو PNG أو WebP أو HEIC.'); return; } if (file.size > 5 * 1024 * 1024) { setError('حجم الصورة يجب ألا يتجاوز 5 ميغابايت.'); return; } setBusy(true); setError(''); const extension = file.name.split('.').pop()?.toLowerCase() || 'jpg'; const path = `${profile.id}/${crypto.randomUUID()}.${extension}`; const { error: uploadError } = await supabase.storage.from('avatars').upload(path, file, { contentType: file.type, upsert: false }); if (uploadError) { setBusy(false); setError('تعذر رفع الصورة. تحقق من الاتصال وحاول مجدداً.'); return; } const { error: profileError } = await supabase.from('profiles').update({ avatar_path: path, updated_at: new Date().toISOString() }).eq('id', profile.id); if (profileError) { await supabase.storage.from('avatars').remove([path]); setBusy(false); setError('تعذر حفظ الصورة في الملف الشخصي.'); return; } if (profile.avatar_path) await supabase.storage.from('avatars').remove([profile.avatar_path]); const { data: signedImage } = await supabase.storage.from('avatars').createSignedUrl(path, 3600); setBusy(false); setMessage('تم تحديث الصورة الشخصية.'); onProfileChange({ ...profile, avatar_path: path, avatar_url: signedImage?.signedUrl ?? null }); } async function deleteAvatar() { if (!profile?.avatar_path) return; setBusy(true); setError(''); const { error: profileError } = await supabase.from('profiles').update({ avatar_path: null, updated_at: new Date().toISOString() }).eq('id', profile.id); if (profileError) { setBusy(false); setError('تعذر حذف الصورة حالياً. حاول مجدداً.'); return; } await supabase.storage.from('avatars').remove([profile.avatar_path]); setBusy(false); setMessage('تمت إعادة الصورة الافتراضية.'); onProfileChange({ ...profile, avatar_path: null, avatar_url: null }); } return <div className="page-enter"><PageIntro icon={CircleUserRound} eyebrow="ملفي الشخصي" title="مساحتك الخاصة" description="راجع بياناتك وتابع تطور رحلتك في مُبْتَكِر." /><section className="profile-layout"><div className="profile-card"><div className="profile-cover"><div className="profile-avatar">{profile?.avatar_url ? <img src={profile.avatar_url} alt="الصورة الشخصية" /> : profile?.full_name?.charAt(0) || 'م'}</div><button className="avatar-action" aria-label="تغيير الصورة" onClick={() => fileInputRef.current?.click()} disabled={busy}><ImagePlus size={16} /></button><input ref={fileInputRef} className="visually-hidden" type="file" accept="image/jpeg,image/png,image/webp,image/heic" onChange={changeAvatar} /></div><div className="profile-info"><h2>{profile?.full_name || 'مستخدم مُبْتَكِر'}</h2><p>{profile?.contact || ''}</p><span className="member-badge"><Check size={13} /> حساب نشط</span><div className="profile-actions">{editing ? <form className="profile-edit" onSubmit={saveProfile}><label>الاسم واللقب<input value={name} onChange={(event) => setName(event.target.value)} /></label><div className="inline-actions"><button className="primary-button compact" disabled={busy}>{busy ? 'جارٍ الحفظ...' : 'حفظ التغييرات'}</button><button type="button" className="ghost-button dark" onClick={() => setEditing(false)}>إلغاء</button></div></form> : <button className="outline-button" onClick={() => { setName(profile?.full_name || ''); setEditing(true); }}>تعديل الملف الشخصي</button>}{profile?.avatar_path && <button className="remove-avatar" onClick={deleteAvatar} disabled={busy}>حذف الصورة</button>}</div>{error && <div className="form-alert error">{error}</div>}{message && <div className="form-alert success">{message}</div>}</div></div><div className="profile-side"><div className="detail-card"><span className="eyebrow">بيانات الحساب</span><div className="detail-row"><span>تاريخ الانضمام</span><strong>{profile ? formatDate(profile.created_at) : '—'}</strong></div><div className="detail-row"><span>النقاط</span><strong className="gold-text">{profile?.points ?? 0} نقطة</strong></div><div className="detail-row"><span>الاهتمامات</span><strong>{profile?.interests?.length ? profile.interests.join('، ') : 'لم تحدد بعد'}</strong></div></div><button className="logout-button" onClick={onLogout}><LogOut size={17} /> تسجيل الخروج</button><button className="outline-button cert-link-btn" onClick={() => onView('certificates')}><Award size={16} /> شهاداتي</button></div></section></div>; }

function PageIntro({ icon: Icon, eyebrow, title, description }: { icon: typeof BookOpen; eyebrow: string; title: string; description: string }) { return <section className="page-intro"><div className="intro-icon"><Icon size={23} /></div><div><span className="eyebrow">{eyebrow}</span><h1>{title}</h1><p>{description}</p></div></section>; }
function LoadingState({ text }: { text: string }) { return <div className="empty-state loading-state"><div className="empty-icon"><BookOpen size={29} /></div><h3>{text}</h3></div>; }
function EmptyState({ icon: Icon, title, text }: { icon: typeof BookOpen; title: string; text: string }) { return <div className="empty-state"><div className="empty-icon"><Icon size={29} /></div><h3>{title}</h3><p>{text}</p></div>; }
function InlineEmpty({ text }: { text: string }) { return <div className="inline-empty">{text}</div>; }

export default App;
