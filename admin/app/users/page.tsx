'use client';
import { useState, useEffect, useCallback } from 'react';
import api from '../../lib/api';
import { Search, ShieldCheck, ShieldOff, Trash2 } from 'lucide-react';

type User = {
  id: string;
  email: string;
  name?: string;
  role: string;
  createdAt: string;
};

const ROLE_STYLES: Record<string, string> = {
  ADMIN: 'bg-violet-50 text-violet-700 border-violet-200',
  USER: 'bg-blue-50 text-blue-600 border-blue-200',
};

export default function UsersAdminPage() {
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [roleFilter, setRoleFilter] = useState('ALL');
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [total, setTotal] = useState(0);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const params: Record<string, unknown> = { page, limit: 20 };
      if (roleFilter !== 'ALL') params.role = roleFilter;
      if (search) params.search = search;
      const res = await api.get('/admin/users', { params });
      setUsers(res.data.data ?? []);
      setTotalPages(res.data.totalPages ?? 1);
      setTotal(res.data.total ?? 0);
    } finally { setLoading(false); }
  }, [roleFilter, search, page]);

  useEffect(() => { load(); }, [load]);
  useEffect(() => { setPage(1); }, [roleFilter, search]);

  const toggleRole = async (user: User) => {
    const newRole = user.role === 'ADMIN' ? 'USER' : 'ADMIN';
    if (!confirm(`Đổi quyền ${user.email} thành ${newRole}?`)) return;
    await api.patch(`/admin/users/${user.id}/role`, { role: newRole });
    load();
  };

  const deleteUser = async (user: User) => {
    if (!confirm(`Xoá tài khoản "${user.email}"? Không thể hoàn tác.`)) return;
    await api.delete(`/admin/users/${user.id}`);
    load();
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-col sm:flex-row gap-3 items-start sm:items-center justify-between">
        <div className="flex gap-1.5 flex-wrap bg-slate-100 p-1 rounded-lg">
          {[
            { key: 'ALL', label: 'Tất cả' },
            { key: 'ADMIN', label: 'Admin' },
            { key: 'USER', label: 'User' },
          ].map(({ key, label }) => (
            <button key={key} onClick={() => setRoleFilter(key)}
              className={`px-3 py-1.5 rounded-md text-xs font-medium transition-all ${
                roleFilter === key ? 'bg-white text-slate-800 shadow-sm' : 'text-slate-500 hover:text-slate-700'
              }`}>{label}</button>
          ))}
        </div>
        <div className="relative w-full sm:w-64">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <input type="text" placeholder="Tìm theo tên hoặc email..." value={search} onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-9 pr-4 py-2 rounded-lg border border-slate-200 bg-white text-sm focus:ring-2 focus:ring-rose-500 focus:border-transparent outline-none transition" />
        </div>
      </div>

      <p className="text-xs text-slate-400">{total} người dùng</p>

      {loading ? (
        <div className="space-y-2">
          {[...Array(5)].map((_, i) => <div key={i} className="bg-white rounded-lg h-14 animate-pulse border border-slate-100" />)}
        </div>
      ) : users.length === 0 ? (
        <div className="bg-white rounded-xl border border-dashed border-slate-200 py-16 text-center">
          <p className="text-slate-400 text-sm">Không có người dùng nào</p>
        </div>
      ) : (
        <div className="bg-white rounded-xl border border-slate-200 overflow-hidden">
          <table className="w-full text-sm">
            <thead>
              <tr className="border-b border-slate-100">
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Người dùng</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Email</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider hidden md:table-cell">Ngày tạo</th>
                <th className="text-left px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Quyền</th>
                <th className="text-right px-4 py-3 text-[11px] font-semibold text-slate-400 uppercase tracking-wider">Hành động</th>
              </tr>
            </thead>
            <tbody>
              {users.map((u) => (
                <tr key={u.id} className="border-t border-slate-50 hover:bg-slate-50/50 transition">
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-2.5">
                      <div className="w-7 h-7 rounded-full bg-slate-100 flex items-center justify-center text-[11px] font-semibold text-slate-500">
                        {(u.name || u.email)[0].toUpperCase()}
                      </div>
                      <span className="font-medium text-slate-800 text-[13px]">{u.name || '—'}</span>
                    </div>
                  </td>
                  <td className="px-4 py-3 text-slate-500 text-[13px]">{u.email}</td>
                  <td className="px-4 py-3 text-slate-400 text-[13px] hidden md:table-cell">
                    {new Date(u.createdAt).toLocaleDateString('vi-VN')}
                  </td>
                  <td className="px-4 py-3">
                    <span className={`inline-flex px-2 py-0.5 rounded border text-[11px] font-medium ${ROLE_STYLES[u.role] ?? 'bg-slate-50 text-slate-500 border-slate-200'}`}>
                      {u.role}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex gap-1 justify-end">
                      <button onClick={() => toggleRole(u)} title={u.role === 'ADMIN' ? 'Hạ quyền' : 'Nâng Admin'}
                        className="p-1.5 rounded-lg text-violet-500 hover:bg-violet-50 transition">
                        {u.role === 'ADMIN' ? <ShieldOff className="w-4 h-4" /> : <ShieldCheck className="w-4 h-4" />}
                      </button>
                      <button onClick={() => deleteUser(u)} title="Xoá"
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

      {totalPages > 1 && (
        <div className="flex items-center justify-between">
          <p className="text-xs text-slate-400">Trang {page} / {totalPages}</p>
          <div className="flex gap-1.5">
            <button disabled={page <= 1} onClick={() => setPage((p) => p - 1)}
              className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 bg-white disabled:opacity-40 hover:bg-slate-50 transition">← Trước</button>
            <button disabled={page >= totalPages} onClick={() => setPage((p) => p + 1)}
              className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 bg-white disabled:opacity-40 hover:bg-slate-50 transition">Sau →</button>
          </div>
        </div>
      )}
    </div>
  );
}
