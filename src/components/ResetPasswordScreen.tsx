import { useEffect, useState } from 'react';
import { ArrowLeft, Eye, EyeOff, ShieldCheck } from 'lucide-react';
import { supabase } from '@/lib/supabase';

const resetRedirect = () => `${window.location.origin}/reset-password`;

export function ResetPasswordScreen() {
  const [ready, setReady] = useState(false);
  const [valid, setValid] = useState(false);
  const [email, setEmail] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmation, setShowConfirmation] = useState(false);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    let mounted = true;
    let recoveryEventReceived = false;
    const prepare = async () => {
      const code = new URLSearchParams(window.location.search).get('code');
      const hashParams = new URLSearchParams(window.location.hash.replace(/^#/, ''));
      const hasRecoveryPayload = Boolean(code) || hashParams.get('type') === 'recovery';
      let codeAccepted = false;
      if (code) {
        const { error: exchangeError } = await supabase.auth.exchangeCodeForSession(code);
        codeAccepted = !exchangeError;
        if (exchangeError) console.error('Password recovery code exchange failed', { code: exchangeError.code, message: exchangeError.message, status: exchangeError.status });
      }
      const { data, error: sessionError } = await supabase.auth.getSession();
      if (!mounted) return;
      if (sessionError) {
        console.error('Password recovery session check failed', { code: sessionError.code, message: sessionError.message, status: sessionError.status });
      }
      setEmail(data.session?.user.email ?? '');
      setValid(Boolean(data.session && (hasRecoveryPayload || codeAccepted || recoveryEventReceived)));
      setReady(true);
    };
    const { data: listener } = supabase.auth.onAuthStateChange((event, session) => {
      if (event !== 'PASSWORD_RECOVERY' || !mounted) return;
      recoveryEventReceived = true;
      setEmail(session?.user.email ?? '');
      setValid(Boolean(session));
      setReady(true);
    });
    void prepare();
    return () => { mounted = false; listener.subscription.unsubscribe(); };
  }, []);

  async function resendLink() {
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.includes('@')) {
      setError('أدخل بريدك الإلكتروني لإرسال رابط جديد.');
      return;
    }
    setBusy(true);
    setError('');
    setMessage('');
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(normalizedEmail, { redirectTo: resetRedirect() });
    setBusy(false);
    if (resetError) {
      console.error('Password recovery resend failed', { code: resetError.code, message: resetError.message, status: resetError.status });
      setError('تعذر إرسال الرابط الآن. حاول مجدداً.');
      return;
    }
    setMessage('تم إرسال رابط جديد إن كان الحساب مرتبطاً بهذا البريد.');
  }

  async function savePassword() {
    if (newPassword.length < 6) {
      setError('كلمة المرور يجب أن تحتوي على 6 أحرف على الأقل.');
      return;
    }
    if (newPassword !== confirmation) {
      setError('كلمتا المرور غير متطابقتين.');
      return;
    }
    setBusy(true);
    setError('');
    setMessage('');
    const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
    if (sessionError || !sessionData.session) {
      setBusy(false);
      setValid(false);
      setError('انتهت صلاحية رابط الاستعادة. اطلب رابطاً جديداً.');
      return;
    }
    const { error: updateError } = await supabase.auth.updateUser({ password: newPassword });
    if (updateError) {
      setBusy(false);
      console.error('Password update failed', { code: updateError.code, message: updateError.message, status: updateError.status });
      setError('تعذر حفظ كلمة المرور. قد يكون رابط الاستعادة منتهياً، اطلب رابطاً جديداً.');
      return;
    }
    await supabase.auth.signOut();
    setBusy(false);
    setMessage('تم تغيير كلمة المرور بنجاح. جارٍ نقلك إلى تسجيل الدخول.');
    window.history.replaceState({}, '', '/');
    window.setTimeout(() => window.location.assign('/'), 700);
  }

  return (
    <div className="auth-page reset-page" dir="rtl">
      <div className="auth-visual">
        <div className="visual-grid" />
        <div className="institution-pill"><span className="status-dot" /> ديوان مؤسسات الشباب — ولاية ميلة</div>
        <img src="/mb.png" alt="شعار مُبْتَكِر" />
        <p>حسابك أكثر أماناً،<br /><strong>ورحلتك مستمرة.</strong></p>
        <div className="visual-foot"><ShieldCheck size={17} /> استعادة آمنة لحسابك</div>
      </div>
      <main className="auth-panel reset-panel">
        <div className="auth-header">
          <span className="eyebrow">استعادة الوصول</span>
          <h1>إنشاء كلمة مرور جديدة</h1>
          <p>اختر كلمة مرور جديدة لحماية حسابك ومواصلة رحلتك في مُبْتَكِر.</p>
        </div>
        {!ready ? <div className="form-alert success">جارٍ التحقق من رابط الاستعادة...</div> : valid ? (
          <form className="auth-form" onSubmit={(event) => { event.preventDefault(); void savePassword(); }}>
            <label>كلمة المرور الجديدة
              <span className="password-field"><input value={newPassword} onChange={(event) => setNewPassword(event.target.value)} type={showPassword ? 'text' : 'password'} dir="ltr" autoComplete="new-password" placeholder="6 أحرف على الأقل" /><button type="button" aria-label={showPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور'} onClick={() => setShowPassword((current) => !current)}>{showPassword ? <EyeOff size={17} /> : <Eye size={17} />}</button></span>
            </label>
            <label>تأكيد كلمة المرور
              <span className="password-field"><input value={confirmation} onChange={(event) => setConfirmation(event.target.value)} type={showConfirmation ? 'text' : 'password'} dir="ltr" autoComplete="new-password" placeholder="أعد كتابة كلمة المرور" /><button type="button" aria-label={showConfirmation ? 'إخفاء التأكيد' : 'إظهار التأكيد'} onClick={() => setShowConfirmation((current) => !current)}>{showConfirmation ? <EyeOff size={17} /> : <Eye size={17} />}</button></span>
            </label>
            {error && <div className="form-alert error">{error}</div>}
            {message && <div className="form-alert success">{message}</div>}
            <button className="primary-button" disabled={busy}>{busy ? 'جارٍ الحفظ...' : 'حفظ كلمة المرور'}<ArrowLeft size={18} /></button>
          </form>
        ) : (
          <div className="reset-invalid-state">
            <div className="form-alert error">رابط الاستعادة غير صالح أو انتهت صلاحيته. اطلب رابطاً جديداً للمتابعة.</div>
            <label>البريد الإلكتروني<input value={email} onChange={(event) => setEmail(event.target.value)} type="email" dir="ltr" autoComplete="email" placeholder="name@example.com" /></label>
            {error && <div className="form-alert error">{error}</div>}
            {message && <div className="form-alert success">{message}</div>}
            <button className="primary-button" onClick={() => void resendLink()} disabled={busy}>{busy ? 'جارٍ الإرسال...' : 'إرسال رابط جديد'}<ArrowLeft size={18} /></button>
            <button className="text-button" onClick={() => window.location.assign('/')}>العودة إلى تسجيل الدخول</button>
          </div>
        )}
        <p className="privacy-note"><ShieldCheck size={14} /> لا تتغير بيانات حسابك أو صلاحياتك أثناء استعادة كلمة المرور.</p>
      </main>
    </div>
  );
}
