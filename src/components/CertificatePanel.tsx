import { useEffect, useState } from 'react';
import {
  Award,
  Check,
  ChevronLeft,
  CircleAlert,
  Download,
  LoaderCircle,
  Lock,
  ShieldCheck,
} from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { downloadCertificatePDF, type CertificateData } from '@/lib/certificatePdf';

type Certificate = {
  id: string;
  certificate_number: string;
  recipient_name_snapshot: string;
  track_title_snapshot: string;
  issued_at: string;
  verification_token: string;
  completion_metadata: {
    lessons_total: number;
    lessons_completed: number;
    quizzes_total: number;
    quizzes_passed: number;
  };
};

type TrackCompletion = {
  trackId: string;
  trackTitle: string;
  trackSlug: string;
  totalLessons: number;
  completedLessons: number;
  totalQuizzes: number;
  passedQuizzes: number;
  isComplete: boolean;
  missingLessons: string[];
  missingQuizzes: string[];
};

export function CertificatePanel({ profile, onBack }: { profile: { id: string; full_name: string } | null; onBack: () => void }) {
  const [certificates, setCertificates] = useState<Certificate[]>([]);
  const [completions, setCompletions] = useState<TrackCompletion[]>([]);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [logoDataUrl, setLogoDataUrl] = useState('');

  useEffect(() => {
    if (!profile) return;
    const userId = profile.id;
    let active = true;
    async function load() {
      // Load logo as data URL for PDF embedding
      try {
        const res = await fetch('/mb.png');
        const blob = await res.blob();
        const reader = new FileReader();
        reader.onload = () => { if (active) setLogoDataUrl(reader.result as string); };
        reader.readAsDataURL(blob);
      } catch { /* logo will be skipped in PDF */ }

      // Load existing certificates
      const { data: certs, error: certError } = await supabase
        .from('certificates')
        .select('id, certificate_number, recipient_name_snapshot, track_title_snapshot, issued_at, verification_token, completion_metadata')
        .eq('user_id', userId)
        .order('issued_at', { ascending: false });

      if (certError) { if (active) { setError('تعذر تحميل الشهادات.'); setLoading(false); } return; }
      if (active) setCertificates((certs || []) as Certificate[]);

      // Load track completion status
      const { data: tracks } = await supabase
        .from('tracks')
        .select('id, title, slug, status')
        .eq('status', 'published')
        .order('title');

      if (!tracks || !active) { setLoading(false); return; }

      const { data: modules } = await supabase
        .from('track_modules')
        .select('id, track_id')
        .eq('status', 'published');

      const { data: lessons } = await supabase
        .from('lessons')
        .select('id, module_id, title, status')
        .eq('status', 'published');

      const { data: progress } = await supabase
        .from('lesson_progress')
        .select('lesson_id, completed')
        .eq('user_id', userId)
        .eq('completed', true);

      const { data: quizzes } = await supabase
        .from('quizzes')
        .select('id, lesson_id, title, status')
        .eq('status', 'published');

      const { data: attempts } = await supabase
        .from('quiz_attempts')
        .select('quiz_id, passed')
        .eq('user_id', userId)
        .eq('passed', true);

      const completedLessonIds = new Set((progress || []).map((p: { lesson_id: string }) => p.lesson_id));
      const passedQuizIds = new Set((attempts || []).map((a: { quiz_id: string }) => a.quiz_id));

      const comps: TrackCompletion[] = (tracks || []).map((track: { id: string; title: string; slug: string }) => {
        const trackModuleIds = (modules || []).filter((m: { track_id: string }) => m.track_id === track.id).map((m: { id: string }) => m.id);
        const trackLessons = (lessons || []).filter((l: { module_id: string }) => trackModuleIds.includes(l.module_id));
        const trackQuizIds = (quizzes || []).filter((q: { lesson_id: string }) => trackLessons.some((l: { id: string }) => l.id === q.lesson_id)).map((q: { id: string; title: string }) => q.id);
        const missingLessons = trackLessons.filter((l: { id: string; title: string }) => !completedLessonIds.has(l.id)).map((l: { title: string }) => l.title);
        const missingQuizzes = (quizzes || []).filter((q: { id: string; title: string; lesson_id: string }) => trackLessons.some((l: { id: string }) => l.id === q.lesson_id) && !passedQuizIds.has(q.id)).map((q: { title: string }) => q.title);

        return {
          trackId: track.id,
          trackTitle: track.title,
          trackSlug: track.slug,
          totalLessons: trackLessons.length,
          completedLessons: trackLessons.length - missingLessons.length,
          totalQuizzes: trackQuizIds.length,
          passedQuizzes: trackQuizIds.length - missingQuizzes.length,
          isComplete: trackLessons.length > 0 && missingLessons.length === 0 && missingQuizzes.length === 0,
          missingLessons,
          missingQuizzes,
        };
      });

      if (active) { setCompletions(comps); setLoading(false); }
    }
    void load();
    return () => { active = false; };
  }, [profile]);

  async function issueCertificate(trackId: string, trackTitle: string) {
    setBusy(true); setError(''); setMessage('');
    const { data, error: rpcError } = await supabase.rpc('issue_certificate', { p_track_id: trackId });
    setBusy(false);
    if (rpcError) {
      const msg = rpcError.message || '';
      if (msg.includes('Incomplete lessons')) {
        setError('لم تكتمل جميع الدروس بعد. أكمل الدروس الناقصة ثم حاول مجدداً.');
      } else if (msg.includes('Unpassed quizzes')) {
        setError('لم تجتز جميع الاختبارات بعد. اجتز الاختبارات المطلوبة ثم حاول مجدداً.');
      } else {
        setError('تعذر إصدار الشهادة حالياً. تحقق من إتمام المتطلبات وحاول مجدداً.');
      }
      return;
    }
    if (data && data[0]) {
      setMessage(`تم إصدار شهادة إتمام مسار «${trackTitle}» بنجاح.`);
      // Reload certificates
      if (profile) {
        const { data: certs } = await supabase
          .from('certificates')
          .select('id, certificate_number, recipient_name_snapshot, track_title_snapshot, issued_at, verification_token, completion_metadata')
          .eq('user_id', profile.id)
          .order('issued_at', { ascending: false });
        setCertificates((certs || []) as Certificate[]);
      }
    }
  }

  async function downloadCert(cert: Certificate) {
    setBusy(true); setError('');
    try {
      const certData: CertificateData = {
        certificateNumber: cert.certificate_number,
        recipientName: cert.recipient_name_snapshot,
        trackTitle: cert.track_title_snapshot,
        issuedAt: cert.issued_at,
        verificationToken: cert.verification_token,
        completionMetadata: cert.completion_metadata,
      };
      await downloadCertificatePDF(certData, logoDataUrl);
      setMessage('تم تحميل ملف الشهادة بنجاح.');
    } catch {
      setError('تعذر إنشاء ملف الشهادة. حاول مجدداً.');
    }
    setBusy(false);
  }

  if (loading) return <div className="page-enter"><div className="empty-state loading-state"><div className="empty-icon"><LoaderCircle className="spin" size={29} /></div><h3>جارٍ تحميل الشهادات...</h3></div></div>;

  return (
    <div className="page-enter">
      <button className="back-link" onClick={onBack}><ChevronLeft size={16} /> العودة إلى ملفي</button>

      <section className="page-intro">
        <div className="intro-icon"><Award size={23} /></div>
        <div>
          <span className="eyebrow">شهاداتي</span>
          <h1>شهادات إتمام المسارات</h1>
          <p>احصل على شهادة إتمام لكل مسار تعليمي تكمل جميع متطلباته</p>
        </div>
      </section>

      {error && <div className="form-alert error">{error}</div>}
      {message && <div className="form-alert success">{message}</div>}

      {certificates.length > 0 && (
        <div className="cert-section">
          <div className="section-heading"><div><span className="eyebrow">شهادات صادرة</span><h2>شهاداتي المحفوظة</h2></div></div>
          <div className="cert-list">
            {certificates.map((cert) => (
              <article className="cert-card" key={cert.id}>
                <div className="cert-card-icon"><Award size={21} /></div>
                <div className="cert-card-body">
                  <span className="project-status">شهادة صادرة</span>
                  <h3>{cert.track_title_snapshot}</h3>
                  <p className="cert-recipient">{cert.recipient_name_snapshot}</p>
                  <div className="cert-meta">
                    <span>رقم: {cert.certificate_number}</span>
                    <span>التاريخ: {new Date(cert.issued_at).toLocaleDateString('ar-DZ')}</span>
                  </div>
                </div>
                <div className="cert-card-actions">
                  <button className="primary-button compact" onClick={() => downloadCert(cert)} disabled={busy}>
                    <Download size={15} /> تحميل PDF
                  </button>
                </div>
              </article>
            ))}
          </div>
        </div>
      )}

      <div className="cert-section">
        <div className="section-heading"><div><span className="eyebrow">المسارات المتاحة</span><h2>تقدّم الإتمام</h2></div></div>
        <div className="cert-track-list">
          {completions.map((comp) => {
            const hasCert = certificates.some((c) => c.track_title_snapshot === comp.trackTitle);
            return (
              <article className={`cert-track-card ${comp.isComplete ? 'ready' : ''}`} key={comp.trackId}>
                <div className="cert-track-header">
                  <div className="cert-track-title">
                    <h3>{comp.trackTitle}</h3>
                    {hasCert && <span className="cert-badge-issued"><ShieldCheck size={13} /> شهادة صادرة</span>}
                  </div>
                  {comp.isComplete ? (
                    <Check size={20} className="cert-check-icon" />
                  ) : (
                    <Lock size={18} className="cert-lock-icon" />
                  )}
                </div>

                <div className="cert-progress-row">
                  <div className="cert-progress-item">
                    <span>الدروس</span>
                    <strong>{comp.completedLessons} / {comp.totalLessons}</strong>
                    <div className="progress-bar"><i style={{ width: `${comp.totalLessons ? (comp.completedLessons / comp.totalLessons) * 100 : 0}%` }} /></div>
                  </div>
                  <div className="cert-progress-item">
                    <span>الاختبارات</span>
                    <strong>{comp.passedQuizzes} / {comp.totalQuizzes}</strong>
                    <div className="progress-bar"><i style={{ width: `${comp.totalQuizzes ? (comp.passedQuizzes / comp.totalQuizzes) * 100 : 0}%` }} /></div>
                  </div>
                </div>

                {!comp.isComplete && (comp.missingLessons.length > 0 || comp.missingQuizzes.length > 0) && (
                  <div className="cert-missing">
                    {comp.missingLessons.length > 0 && (
                      <p><CircleAlert size={13} /> دروس ناقصة: {comp.missingLessons.slice(0, 3).join('، ')}{comp.missingLessons.length > 3 ? '...' : ''}</p>
                    )}
                    {comp.missingQuizzes.length > 0 && (
                      <p><CircleAlert size={13} /> اختبارات لم تُجتز: {comp.missingQuizzes.slice(0, 3).join('، ')}{comp.missingQuizzes.length > 3 ? '...' : ''}</p>
                    )}
                  </div>
                )}

                {comp.isComplete && !hasCert && (
                  <button className="primary-button compact cert-issue-btn" onClick={() => issueCertificate(comp.trackId, comp.trackTitle)} disabled={busy}>
                    <Award size={16} /> {busy ? 'جارٍ الإصدار...' : 'إصدار الشهادة'}
                  </button>
                )}
                {comp.isComplete && hasCert && (
                  <p className="cert-issued-note"><Check size={14} /> تم إصدار شهادة هذا المسار</p>
                )}
              </article>
            );
          })}
        </div>
      </div>
    </div>
  );
}
