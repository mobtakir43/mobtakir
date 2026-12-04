import { useEffect, useState } from 'react';
import { ArrowLeft, ArrowRight, BookOpen, Check, Target } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { QuizPanel } from '@/components/QuizPanel';
import type { Lesson, LearningTrack, LessonProgress } from '@/types';

type CompleteLessonRow = {
  lesson_id: string;
  completed: boolean;
  score: number | null;
  lesson_points_awarded: number;
  track_completed: boolean;
  track_points_awarded: number;
  certificate_id: string | null;
};

export function LessonView({ lesson, track, progress, onBack, onProgress, onPointsChanged }: {
  lesson: Lesson;
  track: LearningTrack;
  progress: LessonProgress[];
  onBack: () => void;
  onProgress: (progress: LessonProgress) => void;
  onPointsChanged: () => void;
}) {
  const current = progress.find((item) => item.lesson_id === lesson.id);
  const [quizPassed, setQuizPassed] = useState(current?.completed ?? false);
  const [quizAvailability, setQuizAvailability] = useState<'loading' | 'available' | 'none' | 'error'>('loading');
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const alreadyCompleted = Boolean(current?.completed);

  /* eslint-disable react-hooks/exhaustive-deps -- reset only when switching lessons, not on every progress update */
  useEffect(() => {
    setQuizPassed(current?.completed ?? false);
    setQuizAvailability('loading');
    setError('');
    setMessage('');
  }, [lesson.id]);
  /* eslint-enable react-hooks/exhaustive-deps */

  async function complete() {
    if (busy || alreadyCompleted) return;
    if (quizAvailability === 'loading') { setError('جارٍ التحقق من وجود اختبار الدرس. حاول مجدداً بعد لحظات.'); return; }
    if (quizAvailability === 'error') { setError('تعذر تحميل بيانات الاختبار. لم يتم اعتبار الدرس خالياً من الاختبار.'); return; }
    if (quizAvailability === 'available' && !quizPassed) { setError('أكمل اختبار الدرس واجتزّه أولًا لإتمام الدرس.'); return; }
    setBusy(true); setError(''); setMessage('');
    try {
      const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
      if (sessionError) throw sessionError;
      if (!sessionData.session) { setError('انتهت جلسة الدخول. سجّل الدخول مجدداً.'); return; }
      const { data, error: rpcError } = await supabase.rpc('complete_lesson', { p_lesson_id: lesson.id });
      if (rpcError) throw rpcError;
      const row = (data as CompleteLessonRow[] | null)?.[0];
      if (!row || !row.completed) throw new Error('Lesson completion returned no result');
      onProgress({ lesson_id: lesson.id, completed: true, score: row.score, completed_at: new Date().toISOString(), last_opened_at: new Date().toISOString() });
      const parts: string[] = ['تم حفظ إكمال الدرس بنجاح.'];
      if (row.lesson_points_awarded > 0) parts.push(`+${row.lesson_points_awarded} نقطة.`);
      if (row.track_completed) {
        parts.push('أكملت المسار بالكامل.');
        if (row.track_points_awarded > 0) parts.push(`+${row.track_points_awarded} نقطة مكافأة.`);
        if (row.certificate_id) parts.push('تم إصدار شهادة إتمام المسار.');
      }
      setMessage(parts.join(' '));
      if (row.lesson_points_awarded > 0 || row.track_points_awarded > 0) onPointsChanged();
    } catch (cause) {
      console.error('Lesson completion failed', cause);
      setError('تعذر حفظ إكمال الدرس حالياً. تحقق من الاتصال أو سجّل الدخول مجدداً ثم حاول.');
    } finally { setBusy(false); }
  }

  return (
    <div className="page-enter">
      <button className="back-link" onClick={onBack}><ArrowRight size={16} /> العودة إلى {track.title}</button>
      <article className="lesson-page">
        <div className="lesson-header">
          <span className="eyebrow">درس تأسيسي · {lesson.estimated_minutes} دقيقة</span>
          <h1>{lesson.title}</h1>
          <span className="lesson-level">المستوى: {lesson.level}</span>
        </div>
        <div className="lesson-body">
          <section>
            <h2>ماذا ستتعلم؟</h2>
            <ul className="objective-list">{lesson.objectives.map((item) => <li key={item}><Check size={15} />{item}</li>)}</ul>
            <h2>الشرح</h2>
            <p>{lesson.content}</p>
            <h2>مثال تطبيقي</h2>
            <p>{lesson.examples}</p>
            <h2>نشاط عملي</h2>
            <div className="activity-box"><Target size={20} /><p>{lesson.practical_activity}</p></div>
            <h2>أسئلة مراجعة</h2>
            <ol className="review-list">{lesson.review_questions.map((item) => <li key={item}>{item}</li>)}</ol>
            <QuizPanel lessonId={lesson.id} onPassed={(passed) => setQuizPassed(passed)} onAvailability={setQuizAvailability} />
          </section>
          <aside className="lesson-side">
            <div className="detail-card">
              <span className="eyebrow">حالتك</span>
              <strong className="lesson-state">{alreadyCompleted ? 'مكتمل' : quizPassed ? 'اجتزت الاختبار — أكمل الدرس' : 'لم يكتمل بعد'}</strong>
              <p>{alreadyCompleted ? 'إكمال هذا الدرس محفوظ في حسابك.' : quizAvailability === 'loading' ? 'جارٍ التحقق من الاختبار...' : quizAvailability === 'error' ? 'تعذر تحميل بيانات الاختبار.' : quizAvailability === 'none' || quizPassed ? 'اضغط زر الإكمال لتسجيل الدرس ومنح النقاط المستحقة.' : 'أكمل اختبار الدرس واجتزه أولًا لإتمام الدرس.'}</p>
              <button className="primary-button" onClick={complete} disabled={busy || alreadyCompleted || quizAvailability === 'loading' || quizAvailability === 'error'}>
                {busy ? 'جارٍ الحفظ...' : alreadyCompleted ? 'تم إكمال الدرس' : 'إنهاء الدرس وحفظ التقدم'}{alreadyCompleted ? <Check size={17} /> : <ArrowLeft size={17} />}
              </button>
              {error && <div className="form-alert error">{error}</div>}
              {message && <div className="form-alert success">{message}</div>}
            </div>
            {lesson.resources.length > 0 && (
              <div className="detail-card">
                <span className="eyebrow">موارد مساعدة</span>
                {lesson.resources.map((resource) => <p className="resource-item" key={resource}><BookOpen size={14} />{resource}</p>)}
              </div>
            )}
          </aside>
        </div>
      </article>
    </div>
  );
}
