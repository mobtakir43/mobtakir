import { useEffect, useMemo, useState } from 'react';
import type { LucideIcon } from 'lucide-react';
import {
  Award,
  BarChart3,
  BookOpenCheck,
  ClipboardCheck,
  FileText,
  FolderKanban,
  RefreshCw,
  Search,
  ShieldCheck,
  Trophy,
  UserRound,
  UsersRound,
} from 'lucide-react';
import { supabase } from '@/lib/supabase';

type AdminUser = {
  id: string;
  full_name: string;
  contact: string;
  avatar_path: string | null;
  interests: string[];
  points: number;
  role: string;
  created_at: string;
};

type AdminStats = {
  total_users: number;
  members: number;
  editors: number;
  admins: number;
  total_points: number;
  completed_lessons: number;
  quiz_attempts: number;
  projects: number;
  certificates: number;
};

type AdminDashboardData = { users: AdminUser[]; stats: AdminStats };

const genericError = 'تعذر تحميل بيانات الإدارة حالياً. تحقق من الصلاحية والاتصال وحاول مجدداً.';
const dateFormatter = new Intl.DateTimeFormat('ar-DZ', { day: 'numeric', month: 'long', year: 'numeric' });
const statDefinitions: { key: keyof AdminStats; label: string; icon: LucideIcon; tone: string }[] = [
  { key: 'total_users', label: 'إجمالي المستخدمين', icon: UsersRound, tone: 'blue' },
  { key: 'members', label: 'الأعضاء', icon: UserRound, tone: 'green' },
  { key: 'total_points', label: 'مجموع النقاط', icon: Trophy, tone: 'gold' },
  { key: 'completed_lessons', label: 'الدروس المكتملة', icon: BookOpenCheck, tone: 'teal' },
  { key: 'quiz_attempts', label: 'محاولات الاختبارات', icon: ClipboardCheck, tone: 'orange' },
  { key: 'projects', label: 'المشاريع', icon: FolderKanban, tone: 'navy' },
  { key: 'certificates', label: 'الشهادات', icon: Award, tone: 'purple' },
  { key: 'admins', label: 'المشرفون', icon: ShieldCheck, tone: 'red' },
];

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null;
}

function isAdminUser(value: unknown): value is AdminUser {
  if (!isRecord(value)) return false;
  return typeof value.id === 'string'
    && typeof value.full_name === 'string'
    && typeof value.contact === 'string'
    && (value.avatar_path === null || typeof value.avatar_path === 'string')
    && Array.isArray(value.interests)
    && value.interests.every((interest) => typeof interest === 'string')
    && typeof value.points === 'number'
    && typeof value.role === 'string'
    && typeof value.created_at === 'string';
}

function parseDashboard(value: unknown): AdminDashboardData | null {
  if (!isRecord(value) || !Array.isArray(value.users) || !isRecord(value.stats) || !value.users.every(isAdminUser)) return null;
  const statKeys: (keyof AdminStats)[] = ['total_users', 'members', 'editors', 'admins', 'total_points', 'completed_lessons', 'quiz_attempts', 'projects', 'certificates'];
  const stats = value.stats as unknown as AdminStats;
  if (!statKeys.every((key) => typeof stats[key] === 'number')) return null;
  return { users: value.users, stats };
}

function roleLabel(role: string) {
  if (role === 'admin') return 'مشرف';
  if (role === 'editor') return 'محرر';
  return 'عضو';
}

function formatDate(value: string) {
  return dateFormatter.format(new Date(value));
}

function StatCard({ label, value, icon: Icon, tone }: { label: string; value: number; icon: LucideIcon; tone: string }) {
  return (
    <article className="admin-dashboard-stat">
      <div className={`admin-dashboard-stat-icon ${tone}`}><Icon size={18} /></div>
      <span>{label}</span>
      <strong>{value.toLocaleString('ar-DZ')}</strong>
    </article>
  );
}

export function AdminDashboard() {
  const [dashboard, setDashboard] = useState<AdminDashboardData | null>(null);
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  async function loadDashboard() {
    setLoading(true);
    setError('');
    const { data, error: queryError } = await supabase.rpc('get_admin_dashboard');
    const parsed = parseDashboard(data as unknown);
    if (queryError || !parsed) {
      console.error('Admin dashboard failed', queryError);
      setDashboard(null);
      setError(genericError);
    } else {
      setDashboard(parsed);
    }
    setLoading(false);
  }

  useEffect(() => {
    void loadDashboard();
  }, []);

  const filteredUsers = useMemo(() => {
    const normalizedQuery = query.trim().toLowerCase();
    if (!dashboard || !normalizedQuery) return dashboard?.users || [];
    return dashboard.users.filter((user) => `${user.full_name} ${user.contact} ${user.role} ${user.interests.join(' ')}`.toLowerCase().includes(normalizedQuery));
  }, [dashboard, query]);

  return (
    <div className="admin-dashboard">
      <div className="admin-dashboard-toolbar">
        <div>
          <span className="eyebrow">نظرة عامة</span>
          <h2>المستخدمون والإحصائيات</h2>
          <p>متابعة الحسابات ونشاط المنصة في مكان واحد.</p>
        </div>
        <button className="outline-button" onClick={() => void loadDashboard()} disabled={loading}>
          <RefreshCw size={15} className={loading ? 'spin' : ''} /> تحديث البيانات
        </button>
      </div>

      {error && <div className="form-alert error">{error}</div>}
      {loading && !dashboard ? <div className="empty-state loading-state"><div className="empty-icon"><BarChart3 size={29} /></div><h3>جارٍ تحميل بيانات الإدارة...</h3></div> : dashboard && <>
        <section className="admin-dashboard-stats" aria-label="إحصائيات المنصة">
          {statDefinitions.map(({ key, label, icon, tone }) => <StatCard key={key} label={label} value={dashboard.stats[key]} icon={icon} tone={tone} />)}
        </section>

        <section className="detail-card admin-users-panel">
          <div className="admin-users-toolbar">
            <div>
              <span className="eyebrow">الحسابات المسجلة</span>
              <h3>{filteredUsers.length} من {dashboard.users.length} مستخدم</h3>
            </div>
            <label className="admin-users-search">
              <Search size={16} />
              <input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="ابحث بالاسم أو البريد أو الصلاحية" />
            </label>
          </div>

          <div className="admin-users-note"><ShieldCheck size={15} /> كلمات المرور وبيانات الدخول السرية لا تظهر في لوحة الإدارة.</div>
          {filteredUsers.length === 0 ? <div className="inline-empty">لا يوجد مستخدم يطابق البحث.</div> : <div className="admin-users-table-wrap">
            <table className="admin-users-table">
              <thead><tr><th>المستخدم</th><th>بيانات التواصل</th><th>الصلاحية</th><th>النقاط</th><th>الاهتمامات</th><th>تاريخ الانضمام</th></tr></thead>
              <tbody>{filteredUsers.map((user) => <tr key={user.id}>
                <td><div className="admin-user-name"><span>{user.full_name.trim().charAt(0) || 'م'}</span><div><strong>{user.full_name}</strong><small dir="ltr">{user.id.slice(0, 8)}…</small></div></div></td>
                <td dir="ltr" className="admin-user-contact">{user.contact || '—'}</td>
                <td><span className={`admin-role-badge ${user.role}`}>{roleLabel(user.role)}</span></td>
                <td className="admin-user-points">{user.points.toLocaleString('ar-DZ')}</td>
                <td>{user.interests.length ? user.interests.join('، ') : 'لم يحدد بعد'}</td>
                <td>{formatDate(user.created_at)}</td>
              </tr>)}</tbody>
            </table>
          </div>}
        </section>
      </>}
    </div>
  );
}
