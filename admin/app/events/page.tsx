'use client';
import { useState, useEffect, useCallback } from 'react';
import api from '../../lib/api';
import { Search, CheckCircle2, XCircle, Trash2, Bot } from 'lucide-react';

type Event = {
  id: string;
  title: string;
  titleVi?: string;
  startDate: string;
  endDate?: string;
  location?: string;
  status: string;
  source?: string;
  category?: { name: string };
};

const STATUS_LABELS: Record<string, string> = {
  ALL: 'Tất cả',
  PENDING: 'Chờ duyệt',
  PUBLISHED: 'Đã duyệt',
  REJECTED: 'Từ chối',
};

const STATUS_STYLES: Record<string, string> = {
  PENDING: 'bg-amber-50 text-amber-700 border-amber-200',
  PUBLISHED: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  REJECTED: 'bg-slate-100 text-slate-500 border-slate-200',
};

export default function EventsAdminPage() {
  const [events, setEvents] = useState<Event[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState('PENDING');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [total, setTotal] = useState(0);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const params: Record<string, unknown> = { page, limit: 20, status: statusFilter };
      if (search) params.search = search;
      const res = await api.get('/events', { params });
      setEvents(res.data.data ?? []);
      setTotalPages(res.data.totalPages ?? 1);
      setTotal(res.data.total ?? 0);
    } finally {
      setLoading(false);
    }
  }, [statusFilter, search, page]);

  useEffect(() => { load(); }, [load]);
  useEffect(() => { setPage(1); }, [statusFilter, search]);

  const updateStatus = async (id: string, status: string) => {
    await api.patch(`/events/${id}/status`, { status });
    load();
  };

  const deleteEvent = async (id: string, title: string) => {
    if (!confirm(`Xoá sự kiện "${title}"?`)) return;
    await api.delete(`/events/${id}`);
    load();
  };

  return (
    <div className="space-y-5">
      {/* Toolbar */}
      <div className="flex flex-col sm:flex-row gap-3 items-start sm:items-center justify-between">
        <div className="flex gap-1.5 flex-wrap bg-slate-100 p-1 rounded-lg">
          {Object.entries(STATUS_LABELS).map(([key, label]) => (
            <button
              key={key}
              onClick={() => setStatusFilter(key)}
              className={`px-3 py-1.5 rounded-md text-xs font-medium transition-all ${
                statusFilter === key
                  ? 'bg-white text-slate-800 shadow-sm'
                  : 'text-slate-500 hover:text-slate-700'
              }`}
            >
              {label}
            </button>
          ))}
        </div>
        <div className="relative w-full sm:w-64">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <input
            type="text"
            placeholder="Tìm kiếm..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-9 pr-4 py-2 rounded-lg border border-slate-200 bg-white text-sm focus:ring-2 focus:ring-rose-500 focus:border-transparent outline-none transition"
          />
        </div>
      </div>

      <p className="text-xs text-slate-400">{total} kết quả</p>

      {/* Table */}
      {loading ? (
        <div className="space-y-2">
          {[...Array(5)].map((_, i) => (
            <div key={i} className="bg-white rounded-lg h-14 animate-pulse border border-slate-100" />
          ))}
        </div>
      ) : events.length === 0 ? (
        <div className="bg-white rounded-xl border border-dashed border-slate-200 py-16 text-center">
          <p className="text-slate-400 text-sm">Không có sự kiện nào</p>
        </div>
      ) : (
        <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-100">
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Tiêu đề</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Ngày</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider hidden md:table-cell">Địa điểm</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Trạng thái</th>
                <th className="text-right px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Hành động</th>
              </tr>
            </thead>
            <tbody>
              {events.map((e) => (
                <tr key={e.id} className="border-t border-slate-50 hover:bg-slate-50/50 transition">
                  <td className="px-4 py-3 max-w-xs">
                    <div className="font-medium text-slate-800 truncate text-[13px] flex items-center gap-1.5">
                      {e.titleVi ?? e.title}
                      {e.source === 'ai-collector' && <Bot className="w-3.5 h-3.5 text-violet-400 flex-shrink-0" title="AI collected" />}
                    </div>
                    {e.category && <span className="text-[11px] text-slate-400">{e.category.name}</span>}
                  </td>
                  <td className="px-4 py-3 text-slate-500 text-[13px] whitespace-nowrap">
                    {new Date(e.startDate).toLocaleDateString('vi-VN')}
                  </td>
                  <td className="px-4 py-3 text-slate-400 text-[13px] truncate max-w-[180px] hidden md:table-cell">
                    {e.location ?? '—'}
                  </td>
                  <td className="px-4 py-3">
                    <span className={`inline-flex px-2 py-0.5 rounded border text-[11px] font-medium ${STATUS_STYLES[e.status] ?? 'bg-slate-50 text-slate-500 border-slate-200'}`}>
                      {STATUS_LABELS[e.status] ?? e.status}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex gap-1 justify-end">
                      {e.status !== 'PUBLISHED' && (
                        <button onClick={() => updateStatus(e.id, 'PUBLISHED')} title="Duyệt"
                          className="p-1.5 rounded-lg text-emerald-600 hover:bg-emerald-50 transition">
                          <CheckCircle2 className="w-4 h-4" />
                        </button>
                      )}
                      {e.status !== 'REJECTED' && (
                        <button onClick={() => updateStatus(e.id, 'REJECTED')} title="Từ chối"
                          className="p-1.5 rounded-lg text-slate-400 hover:bg-slate-100 transition">
                          <XCircle className="w-4 h-4" />
                        </button>
                      )}
                      <button onClick={() => deleteEvent(e.id, e.titleVi ?? e.title)} title="Xoá"
                        className="p-1.5 rounded-lg text-red-400 hover:bg-red-50 transition">
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Pagination */}
      {totalPages > 1 && (
        <div className="flex items-center justify-between">
          <p className="text-xs text-slate-400">Trang {page} / {totalPages}</p>
          <div className="flex gap-1.5">
            <button disabled={page <= 1} onClick={() => setPage((p) => p - 1)}
              className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 bg-white disabled:opacity-40 hover:bg-slate-50 transition">
              ← Trước
            </button>
            <button disabled={page >= totalPages} onClick={() => setPage((p) => p + 1)}
              className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 bg-white disabled:opacity-40 hover:bg-slate-50 transition">
              Sau →
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
