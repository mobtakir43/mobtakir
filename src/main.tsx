import { StrictMode, Component } from 'react';
import type { ErrorInfo, ReactNode } from 'react';
import { createRoot } from 'react-dom/client';
import App from './App.tsx';
import { isSupabaseConfigured } from '@/lib/supabase';
import './index.css';
import './learning-responsive.css';

class AppErrorBoundary extends Component<{ children: ReactNode }, { hasError: boolean }> {
  state = { hasError: false };

  static getDerivedStateFromError() {
    return { hasError: true };
  }

  componentDidCatch(error: Error, info: ErrorInfo) {
    console.error('[Mobtakir] واجهة غير متوقعة توقفت:', error, info.componentStack);
  }

  render() {
    if (this.state.hasError) {
      return (
        <div dir="rtl" style={{ minHeight: '100vh', display: 'grid', placeItems: 'center', background: '#f4f8f9', padding: '24px' }}>
          <div style={{ maxWidth: '420px', textAlign: 'center', background: 'white', padding: '32px', borderRadius: '16px', border: '1px solid #e1ebef' }}>
            <h1 style={{ fontSize: '18px', color: '#234b5f', marginBottom: '8px' }}>حدث خطأ غير متوقع</h1>
            <p style={{ fontSize: '13px', color: '#6e8795', lineHeight: 1.8 }}>تعذر عرض هذه الواجهة الآن. حدّث الصفحة وحاول مجدداً، وإن استمرت المشكلة فتواصل مع فريق الدعم.</p>
            <button onClick={() => window.location.reload()} style={{ marginTop: '16px', padding: '10px 22px', borderRadius: '9px', border: '0', background: '#0b8978', color: 'white', cursor: 'pointer', fontFamily: 'inherit' }}>إعادة تحميل الصفحة</button>
          </div>
        </div>
      );
    }
    return this.props.children;
  }
}

function ConfigErrorScreen() {
  console.error('[Mobtakir] متغيرات الاتصال بقاعدة البيانات غير موجودة في بيئة البناء: VITE_SUPABASE_URL و VITE_SUPABASE_ANON_KEY');
  return (
    <div dir="rtl" style={{ minHeight: '100vh', display: 'grid', placeItems: 'center', background: '#f4f8f9', padding: '24px' }}>
      <div style={{ maxWidth: '460px', textAlign: 'center', background: 'white', padding: '32px', borderRadius: '16px', border: '1px solid #e1ebef' }}>
        <h1 style={{ fontSize: '18px', color: '#234b5f', marginBottom: '8px' }}>إعدادات الخدمة غير مكتملة</h1>
        <p style={{ fontSize: '13px', color: '#6e8795', lineHeight: 1.8 }}>لم يتم ضبط إعدادات الاتصال بالخدمة على هذا النشر. إذا كنت مسؤول الموقع، فأضف متغيرَي البيئة اللازمين في إعدادات النشر ثم أعد البناء.</p>
      </div>
    </div>
  );
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <AppErrorBoundary>
      {isSupabaseConfigured ? <App /> : <ConfigErrorScreen />}
    </AppErrorBoundary>
  </StrictMode>
);
