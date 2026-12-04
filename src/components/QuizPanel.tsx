import { useEffect, useMemo, useState } from 'react';
import { Check, CircleAlert, LoaderCircle, RotateCcw, X } from 'lucide-react';
import { supabase } from '@/lib/supabase';

type QuizOption = { id: string; option_text: string; position: number };
type QuizQuestion = { id: string; question: string; position: number; explanation: string; options: QuizOption[] };
type Quiz = { id: string; title: string; description: string; passing_score: number; questions: QuizQuestion[] };

type ReviewItem = {
  question_id: string;
  question: string;
  explanation: string;
  correct_option_id: string;
  correct_option_text: string;
  chosen_option_id: string | null;
  is_correct: boolean;
};
type QuizAvailability = 'loading' | 'available' | 'none' | 'error';
type AttemptResult = {
  attempt_id: string;
  score: number;
  passed: boolean;
  passing_score: number;
  total_questions: number;
  correct_count: number;
  review: ReviewItem[];
};

function shuffle<T>(items: T[]): T[] {
  const next = [...items];
  for (let i = next.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [next[i], next[j]] = [next[j], next[i]];
  }
  return next;
}

const ARABIC_LABELS = ['أ', 'ب', 'ج', 'د', 'هـ'];

export function QuizPanel({ lessonId, onPassed, onAvailability }: { lessonId: string; onPassed?: (passed: boolean, score: number | null) => void; onAvailability?: (availability: QuizAvailability) => void }) {
  const [quiz, setQuiz] = useState<Quiz | null>(null);
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [result, setResult] = useState<AttemptResult | null>(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  // Shuffle key forces a fresh option order each attempt without refetching.
  const [shuffleKey, setShuffleKey] = useState(0);

  useEffect(() => {
    let active = true;
    async function loadQuiz() {
      onAvailability?.('loading');
      const { data: quizData, error: quizError } = await supabase
        .from('quizzes')
        .select('id, title, description, passing_score')
        .eq('lesson_id', lessonId)
        .eq('status', 'published')
        .maybeSingle();
      if (!active) return;
      if (quizError) { onAvailability?.('error'); setError('تعذر تحميل الاختبار حالياً.'); setLoading(false); return; }
      if (!quizData) { onAvailability?.('none'); setLoading(false); return; }
      const { data: questions, error: questionError } = await supabase
        .from('quiz_questions')
        .select('id, question, position, explanation')
        .eq('quiz_id', quizData.id)
        .order('position');
      if (questionError) { onAvailability?.('error'); setError('تعذر تحميل أسئلة الاختبار.'); setLoading(false); return; }
      const questionIds = (questions || []).map((q) => q.id);
      const optionsResult = questionIds.length
        ? await supabase.from('quiz_options').select('id, question_id, option_text, position').in('question_id', questionIds).order('position')
        : { data: [], error: null };
      if (optionsResult.error) { onAvailability?.('error'); setError('تعذر تحميل خيارات الإجابة.'); setLoading(false); return; }
      const grouped = (questions || []).map((q) => ({
        ...q,
        options: (optionsResult.data || []).filter((o) => o.question_id === q.id),
      }));
      setQuiz({ ...quizData, questions: grouped } as Quiz);
      onAvailability?.('available');

      // Restore prior pass state so a refresh does not hide an earlier success.
      const { data: priorAttempt } = await supabase
        .from('quiz_attempts')
        .select('score, passed, review')
        .eq('quiz_id', quizData.id)
        .order('completed_at', { ascending: false })
        .limit(1)
        .maybeSingle();
      if (active && priorAttempt && (priorAttempt as { passed?: boolean }).passed) {
        const prior = priorAttempt as { score: number; passed: boolean; review: ReviewItem[] };
        setResult({
          attempt_id: '',
          score: prior.score,
          passed: true,
          passing_score: quizData.passing_score,
          total_questions: grouped.length,
          correct_count: Math.round((prior.score / 100) * grouped.length),
          review: Array.isArray(prior.review) ? prior.review : [],
        });
        onPassed?.(true, prior.score);
      }
      if (active) setLoading(false);
    }
    void loadQuiz();
    return () => { active = false; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [lessonId]);

  // Stable shuffled order per question for the current attempt. Re-shuffles when shuffleKey changes.
  const shuffledQuestions = useMemo(() => {
    if (!quiz) return [];
    return quiz.questions.map((q) => ({ ...q, options: shuffle(q.options) }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [quiz, shuffleKey]);

  async function submit() {
    if (busy) return;
    if (!quiz || Object.keys(answers).length !== quiz.questions.length) {
      setError('أجب عن جميع الأسئلة قبل إرسال الاختبار.');
      return;
    }

    setBusy(true);
    setError('');

    try {
      const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
      if (sessionError) throw sessionError;
      if (!sessionData.session) {
        setError('انتهت جلسة الدخول. سجّل الدخول مجدداً ثم أرسل الاختبار.');
        return;
      }

      const payload = quiz.questions.map((q) => ({
        question_id: q.id,
        option_id: answers[q.id],
      }));
      const { data, error: submitError } = await supabase.rpc('submit_quiz_attempt', {
        p_quiz_id: quiz.id,
        p_answers: payload,
      });

      if (submitError) throw submitError;
      if (!Array.isArray(data) || !data[0]) {
        throw new Error('Quiz submission returned no result');
      }
      const outcome = data[0] as AttemptResult;
      setResult(outcome);
      onPassed?.(outcome.passed, outcome.score);
    } catch (submitError) {
      console.error('Quiz submission failed', submitError);
      setError('تعذر حفظ النتيجة حالياً. تحقق من الاتصال أو سجّل الدخول مجدداً ثم حاول.');
    } finally {
      setBusy(false);
    }
  }

  function retry() {
    setResult(null);
    setAnswers({});
    setShuffleKey((k) => k + 1);
    onPassed?.(false, null);
  }

  if (loading) return <div className="quiz-panel"><LoaderCircle className="spin" size={18} /> جارٍ تحميل الاختبار...</div>;
  if (error && !quiz) return <div className="quiz-panel quiz-error"><CircleAlert size={18} /> {error}</div>;
  if (!quiz) return null;

  if (result) {
    const correctCount = result.correct_count;
    const total = result.total_questions;
    return (
      <section className="quiz-panel">
        <div className="quiz-heading">
          <div>
            <span className="eyebrow">نتيجة الاختبار</span>
            <h2>{quiz.title}</h2>
          </div>
          <span className="quiz-count">{total} أسئلة</span>
        </div>
        <div className={result.passed ? 'quiz-result passed' : 'quiz-result'}>
          <div className="result-score">
            <strong>{result.score}%</strong>
            <span>
              {result.passed
                ? `أحسنت، اجتزت الاختبار (${correctCount} من ${total} إجابة صحيحة)`
                : `لم تجتز بعد — تحتاج ${result.passing_score}% على الأقل (${correctCount} من ${total} صحيحة)`}
            </span>
          </div>
          <div className="result-review">
            <h3>مراجعة الإجابات</h3>
            {result.review.map((item, idx) => {
              const chosenText = quiz.questions
                .find((q) => q.id === item.question_id)
                ?.options.find((o) => o.id === item.chosen_option_id)?.option_text;
              return (
                <div key={item.question_id} className={item.is_correct ? 'review-item correct' : 'review-item wrong'}>
                  <div className="review-head">
                    <span className="review-mark">{item.is_correct ? <Check size={15} /> : <X size={15} />}</span>
                    <strong>{idx + 1}. {item.question}</strong>
                  </div>
                  {!item.is_correct && (
                    <p className="review-chosen">
                      إجابتك: <span>{chosenText || 'لم تُجب'}</span>
                    </p>
                  )}
                  <p className="review-correct">
                    الإجابة الصحيحة: <span>{item.correct_option_text}</span>
                  </p>
                  {item.explanation && <p className="review-explain">{item.explanation}</p>}
                </div>
              );
            })}
          </div>
          <button className="outline-button" onClick={retry}>
            <RotateCcw size={16} /> إعادة المحاولة
          </button>
        </div>
      </section>
    );
  }

  return (
    <section className="quiz-panel">
      <div className="quiz-heading">
        <div>
          <span className="eyebrow">اختبار تفاعلي</span>
          <h2>{quiz.title}</h2>
          <p>{quiz.description}</p>
        </div>
        <span className="quiz-count">{quiz.questions.length} أسئلة</span>
      </div>
      <div className="quiz-questions">
        {shuffledQuestions.map((q, index) => (
          <fieldset key={q.id}>
            <legend>{index + 1}. {q.question}</legend>
            <div className="quiz-options">
              {q.options.map((option, optIdx) => (
                <label
                  className={answers[q.id] === option.id ? 'quiz-option selected' : 'quiz-option'}
                  key={option.id}
                >
                  <input
                    type="radio"
                    name={q.id}
                    value={option.id}
                    checked={answers[q.id] === option.id}
                    onChange={() => setAnswers((cur) => ({ ...cur, [q.id]: option.id }))}
                  />
                  <span className="quiz-option-label">{ARABIC_LABELS[optIdx] ?? String(optIdx + 1)}</span>
                  <span className="quiz-option-text">{option.option_text}</span>
                </label>
              ))}
            </div>
          </fieldset>
        ))}
      </div>
      {error && <div className="form-alert error">{error}</div>}
      <button className="primary-button compact" onClick={submit} disabled={busy}>
        {busy ? 'جارٍ تصحيح الإجابات...' : 'إرسال الاختبار وحفظ النتيجة'}
        <Check size={16} />
      </button>
    </section>
  );
}
