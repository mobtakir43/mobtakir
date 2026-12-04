import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import type { Lesson, LearningTrack, LessonProgress } from '@/types';

// ── Supabase mock (hoisted) ──────────────────────────────────────────────

const { mockSupabase } = vi.hoisted(() => ({
  mockSupabase: {
    auth: { getSession: vi.fn() },
    from: vi.fn(),
    rpc: vi.fn(),
  },
}));

vi.mock('@/lib/supabase', () => ({ supabase: mockSupabase }));

// ── Helpers ──────────────────────────────────────────────────────────────

const makeLesson = (overrides: Partial<Lesson> = {}): Lesson => ({
  id: 'lesson-1',
  module_id: 'mod-1',
  title: 'درس اختبار',
  objectives: ['هدف 1'],
  content: 'محتوى الدرس',
  examples: 'مثال',
  practical_activity: 'نشاط',
  review_questions: ['سؤال 1'],
  resources: [],
  estimated_minutes: 10,
  level: 'مبتدئ',
  position: 1,
  ...overrides,
});

const makeTrack = (): LearningTrack => ({
  id: 'track-1',
  slug: 'test-track',
  title: 'مسار تجريبي',
  description: 'وصف',
  icon: 'book-open',
  color: 'blue',
  level: 'مبتدئ',
  prerequisites: '',
  goals: [],
  estimated_minutes: 60,
  project_title: null,
  status: 'published',
  modules: [],
});

function mockQuizQuery(result: 'none' | 'available' | 'error') {
  const chain = {
    select: vi.fn().mockReturnThis(),
    eq: vi.fn().mockReturnThis(),
    order: vi.fn().mockReturnThis(),
    maybeSingle: vi.fn(),
    in: vi.fn().mockReturnThis(),
    limit: vi.fn().mockReturnThis(),
  };
  if (result === 'none') {
    chain.maybeSingle.mockResolvedValue({ data: null, error: null });
  } else if (result === 'error') {
    chain.maybeSingle.mockResolvedValue({ data: null, error: { message: 'network' } });
  } else {
    chain.maybeSingle
      .mockResolvedValueOnce({ data: { id: 'quiz-1', title: 'اختبار', description: 'وصف', passing_score: 60 }, error: null })
      .mockResolvedValueOnce({ data: null, error: null });
  }
  mockSupabase.from.mockReturnValue(chain);
  return chain;
}

function mockCompleteLesson(overrides: Partial<{
  lesson_id: string; completed: boolean; score: number | null;
  lesson_points_awarded: number; track_completed: boolean;
  track_points_awarded: number; certificate_id: string | null;
}> = {}) {
  mockSupabase.rpc.mockResolvedValue({
    data: [{
      lesson_id: 'lesson-1',
      completed: true,
      score: null,
      lesson_points_awarded: 10,
      track_completed: false,
      track_points_awarded: 0,
      certificate_id: null,
      ...overrides,
    }],
    error: null,
  });
}

const mockSession = { data: { session: { user: { id: 'user-1' } } }, error: null };

// We need to dynamically import LessonView AFTER vi.mock is set up.
let LessonViewComp: typeof import('@/components/LessonView').LessonView;
beforeEach(async () => {
  vi.clearAllMocks();
  mockSupabase.auth.getSession.mockResolvedValue(mockSession);
  const mod = await import('@/components/LessonView');
  LessonViewComp = mod.LessonView;
});

function renderLessonView(progress: LessonProgress[] = [], onProgress = vi.fn(), onPointsChanged = vi.fn()) {
  return render(
    <LessonViewComp
      lesson={makeLesson()}
      track={makeTrack()}
      progress={progress}
      onBack={vi.fn()}
      onProgress={onProgress}
      onPointsChanged={onPointsChanged}
    />,
  );
}

// ── Tests ────────────────────────────────────────────────────────────────

describe('LessonView completion logic', () => {
  it('completes a no-quiz lesson without requiring a quiz pass', async () => {
    mockQuizQuery('none');
    mockCompleteLesson();
    const onProgress = vi.fn();
    const onPointsChanged = vi.fn();

    renderLessonView([], onProgress, onPointsChanged);

    const completeBtn = await screen.findByRole('button', { name: /إنهاء الدرس وحفظ التقدم/ });
    expect(completeBtn).not.toBeDisabled();

    await userEvent.click(completeBtn);

    await waitFor(() => {
      expect(onProgress).toHaveBeenCalledWith(
        expect.objectContaining({ lesson_id: 'lesson-1', completed: true }),
      );
    });
    expect(onPointsChanged).toHaveBeenCalled();
    expect(mockSupabase.rpc).toHaveBeenCalledWith('complete_lesson', { p_lesson_id: 'lesson-1' });
  });

  it('blocks completion when quiz exists but has not been passed', async () => {
    mockQuizQuery('available');
    const onProgress = vi.fn();

    renderLessonView([], onProgress);

    const completeBtn = await screen.findByRole('button', { name: /إنهاء الدرس وحفظ التقدم/ });
    expect(completeBtn).not.toBeDisabled();

    await userEvent.click(completeBtn);

    await waitFor(() => {
      expect(screen.getByText(/أكمل اختبار الدرس واجتزّه أولًا/)).toBeInTheDocument();
    });
    expect(mockSupabase.rpc).not.toHaveBeenCalledWith('complete_lesson', expect.anything());
    expect(onProgress).not.toHaveBeenCalled();
  });

  it('completes a lesson when quiz exists and has been passed', async () => {
    // Quiz is available, and the prior attempt shows passed=true
    const chain = mockQuizQuery('available');
    // Override the second maybeSingle call (prior attempt) to return passed
    chain.maybeSingle.mockReset();
    chain.maybeSingle
      .mockResolvedValueOnce({ data: { id: 'quiz-1', title: 'اختبار', description: 'وصف', passing_score: 60 }, error: null })
      .mockResolvedValueOnce({ data: { score: 80, passed: true, review: [] }, error: null });
    mockCompleteLesson();
    const onProgress = vi.fn();
    const onPointsChanged = vi.fn();

    renderLessonView([], onProgress, onPointsChanged);

    // Wait for QuizPanel to process prior attempt and call onPassed(true)
    const completeBtn = await screen.findByRole('button', { name: /إنهاء الدرس وحفظ التقدم/ });
    await userEvent.click(completeBtn);

    await waitFor(() => {
      expect(onProgress).toHaveBeenCalledWith(
        expect.objectContaining({ lesson_id: 'lesson-1', completed: true }),
      );
    });
    expect(mockSupabase.rpc).toHaveBeenCalledWith('complete_lesson', { p_lesson_id: 'lesson-1' });
  });

  it('persists progress after completion with valid timestamp data', async () => {
    mockQuizQuery('none');
    mockCompleteLesson({ lesson_points_awarded: 10 });
    const onProgress = vi.fn();

    renderLessonView([], onProgress);

    const completeBtn = await screen.findByRole('button', { name: /إنهاء الدرس وحفظ التقدم/ });
    await userEvent.click(completeBtn);

    await waitFor(() => expect(onProgress).toHaveBeenCalledTimes(1));
    const call = onProgress.mock.calls[0][0] as LessonProgress;
    expect(call.lesson_id).toBe('lesson-1');
    expect(call.completed).toBe(true);
    expect(call.completed_at).not.toBeNull();
    expect(typeof call.completed_at).toBe('string');
    expect(new Date(call.completed_at!).getTime()).not.toBeNaN();
  });

  it('does not award duplicate points on repeated completion calls', async () => {
    mockQuizQuery('none');
    mockSupabase.rpc
      .mockResolvedValueOnce({
        data: [{
          lesson_id: 'lesson-1', completed: true, score: null,
          lesson_points_awarded: 10, track_completed: false,
          track_points_awarded: 0, certificate_id: null,
        }],
        error: null,
      })
      .mockResolvedValueOnce({
        data: [{
          lesson_id: 'lesson-1', completed: true, score: null,
          lesson_points_awarded: 0, track_completed: false,
          track_points_awarded: 0, certificate_id: null,
        }],
        error: null,
      });

    const onProgress = vi.fn();
    const onPointsChanged = vi.fn();

    const { rerender } = render(
      <LessonViewComp
        lesson={makeLesson()}
        track={makeTrack()}
        progress={[]}
        onBack={vi.fn()}
        onProgress={onProgress}
        onPointsChanged={onPointsChanged}
      />,
    );

    const completeBtn = await screen.findByRole('button', { name: /إنهاء الدرس وحفظ التقدم/ });
    await userEvent.click(completeBtn);

    await waitFor(() => expect(onPointsChanged).toHaveBeenCalledTimes(1));

    // After first completion, progress shows completed — button should be disabled
    rerender(
      <LessonViewComp
        lesson={makeLesson()}
        track={makeTrack()}
        progress={[{ lesson_id: 'lesson-1', completed: true, score: null, completed_at: new Date().toISOString(), last_opened_at: '' }]}
        onBack={vi.fn()}
        onProgress={onProgress}
        onPointsChanged={onPointsChanged}
      />,
    );

    const disabledBtn = screen.getByRole('button', { name: /تم إكمال الدرس/ });
    expect(disabledBtn).toBeDisabled();

    expect(onPointsChanged).toHaveBeenCalledTimes(1);
    expect(mockSupabase.rpc).toHaveBeenCalledTimes(1);
  });
});
