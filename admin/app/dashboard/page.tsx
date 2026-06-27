'use client';
import { useState, useEffect } from 'react';
import Link from 'next/link';
import api from '../../lib/api';
import {
  Users,
  Clock,
  CheckCircle2,
  FileText,
  CalendarDays,
  Tag,
  MapPin,
  ArrowUpRight,
  TrendingUp,
  Bot,
} from 'lucide-react';

type Stats = {
  totalUsers: number;
  totalPending: number;
  totalAiCollected: number;
  events: { total: number; pending: number; published: number };
  offers: { total: number; pending: number; published: number };
  directory: { total: number; pending: number; published: number };
};

export default function DashboardPage() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.get('/admin/stats')
      .then((res) => setStats(res.data))
      .catch(() => {})
      .finally(() => setLoading(false));
  }, []);

  if (loading) {
    return (
      <div className="space-y-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {[...Array(4)].map((_, i) => (
            <div key={i} className="bg-white rounded-xl h-28 animate-pulse border border-slate-100" />
          ))}
        </div>
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
          {[...Array(3)].map((_, i) => (
            <div key={i} className="bg-white rounded-xl h-52 animate-pulse border border-slate-100" />
          ))}
        </div>
      </div>
    );
  }

  if (!stats) {
    return (
      <div className="bg-white rounded-xl border border-red-100 py-16 text-center">
        <div className="text-red-400 text-sm">Không thể tải dữ liệu. Vui lòng thử lại.</div>
      </div>
    );
  }

  const totalPublished = stats.events.published + stats.offers.published + stats.directory.published;
  const totalContent = stats.events.total + stats.offers.total + stats.directory.total;

  return (
    <div className="space-y-6">
      {/* Greeting */}
      <div>
        <h1 className="text-xl font-bold text-slate-800">Tổng quan</h1>
        <p className="text-sm text-slate-500 mt-0.5">Thống kê nội dung và người dùng</p>
      </div>

      {/* Stat cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard
          label="Người dùng"
          value={stats.totalUsers}
          icon={Users}
          color="blue"
        />
        <StatCard
          label="Chờ duyệt"
          value={stats.totalPending}
          icon={Clock}
          color="amber"
          alert={stats.totalPending > 0}
        />
        <StatCard
          label="Đã xuất bản"
          value={totalPublished}
          icon={CheckCircle2}
          color="emerald"
        />
        <StatCard
          label="AI Thu thập"
          value={stats.totalAiCollected}
          icon={Bot}
          color="violet"
        />
      </div>

      {/* Content breakdown */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <ContentCard
          title="Sự kiện"
          icon={CalendarDays}
          href="/events"
          color="rose"
          total={stats.events.total}
          pending={stats.events.pending}
          published={stats.events.published}
        />
        <ContentCard
          title="Khuyến mãi"
          icon={Tag}
          href="/offers"
          color="violet"
          total={stats.offers.total}
          pending={stats.offers.pending}
          published={stats.offers.published}
        />
        <ContentCard
          title="Danh mục"
          icon={MapPin}
          href="/directory"
          color="cyan"
          total={stats.directory.total}
          pending={stats.directory.pending}
          published={stats.directory.published}
        />
      </div>
    </div>
  );
}

const colorMap = {
  blue:    { bg: 'bg-blue-50',    icon: 'text-blue-600',    badge: 'bg-blue-100' },
  amber:   { bg: 'bg-amber-50',   icon: 'text-amber-600',   badge: 'bg-amber-100' },
  emerald: { bg: 'bg-emerald-50', icon: 'text-emerald-600', badge: 'bg-emerald-100' },
  slate:   { bg: 'bg-slate-50',   icon: 'text-slate-600',   badge: 'bg-slate-100' },
  rose:    { bg: 'bg-rose-50',    icon: 'text-rose-600',    badge: 'bg-rose-100' },
  violet:  { bg: 'bg-violet-50',  icon: 'text-violet-600',  badge: 'bg-violet-100' },
  cyan:    { bg: 'bg-cyan-50',    icon: 'text-cyan-600',    badge: 'bg-cyan-100' },
};

function StatCard({
  label, value, icon: Icon, color, alert,
}: {
  label: string; value: number; icon: React.ComponentType<{ className?: string }>; color: keyof typeof colorMap; alert?: boolean;
}) {
  const c = colorMap[color];
  return (
    <div className={`bg-white rounded-xl border border-slate-100 p-5 ${alert ? 'ring-2 ring-amber-200' : ''}`}>
      <div className="flex items-center justify-between mb-3">
        <div className={`w-9 h-9 rounded-lg ${c.bg} flex items-center justify-center`}>
          <Icon className={`w-[18px] h-[18px] ${c.icon}`} />
        </div>
        {alert && (
          <span className="px-2 py-0.5 text-[10px] font-semibold bg-amber-100 text-amber-700 rounded-full">
            Cần xử lý
          </span>
        )}
      </div>
      <div className="text-2xl font-bold text-slate-800">{value.toLocaleString('vi-VN')}</div>
      <div className="text-xs text-slate-500 mt-0.5">{label}</div>
    </div>
  );
}

function ContentCard({
  title, icon: Icon, href, color, total, pending, published,
}: {
  title: string; icon: React.ComponentType<{ className?: string }>; href: string; color: keyof typeof colorMap; total: number; pending: number; published: number;
}) {
  const rejected = total - pending - published;
  const c = colorMap[color];
  const pct = total > 0 ? Math.round((published / total) * 100) : 0;

  return (
    <div className="bg-white rounded-xl border border-slate-100 p-5">
      <div className="flex items-center justify-between mb-5">
        <div className="flex items-center gap-3">
          <div className={`w-9 h-9 rounded-lg ${c.bg} flex items-center justify-center`}>
            <Icon className={`w-[18px] h-[18px] ${c.icon}`} />
          </div>
          <div>
            <h3 className="text-sm font-semibold text-slate-800">{title}</h3>
            <p className="text-xs text-slate-400">{total} mục</p>
          </div>
        </div>
        <Link
          href={href}
          className="flex items-center gap-1 text-xs font-medium text-slate-500 hover:text-slate-800 transition"
        >
          Quản lý
          <ArrowUpRight className="w-3 h-3" />
        </Link>
      </div>

      {/* Progress */}
      <div className="h-2 bg-slate-100 rounded-full overflow-hidden flex mb-4">
        {published > 0 && (
          <div className="bg-emerald-500 h-full transition-all" style={{ width: `${(published / Math.max(total, 1)) * 100}%` }} />
        )}
        {pending > 0 && (
          <div className="bg-amber-400 h-full transition-all" style={{ width: `${(pending / Math.max(total, 1)) * 100}%` }} />
        )}
        {rejected > 0 && (
          <div className="bg-slate-300 h-full transition-all" style={{ width: `${(rejected / Math.max(total, 1)) * 100}%` }} />
        )}
      </div>

      <div className="grid grid-cols-3 gap-2">
        <div className="text-center">
          <div className="text-sm font-bold text-emerald-600">{published}</div>
          <div className="text-[10px] text-slate-400">Xuất bản</div>
        </div>
        <div className="text-center">
          <div className="text-sm font-bold text-amber-600">{pending}</div>
          <div className="text-[10px] text-slate-400">Chờ duyệt</div>
        </div>
        <div className="text-center">
          <div className="text-sm font-bold text-slate-500">{rejected}</div>
          <div className="text-[10px] text-slate-400">Từ chối</div>
        </div>
      </div>
    </div>
  );
}
