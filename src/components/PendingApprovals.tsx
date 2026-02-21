import React, { useState, useEffect } from 'react';
import { ShieldCheck, UserPlus } from 'lucide-react';
import { supabase, Profile } from '../lib/supabase';

export default function PendingApprovals() {
  const [pending, setPending] = useState<Profile[]>([]);
  const [loading, setLoading] = useState(true);
  const [approving, setApproving] = useState<string | null>(null);

  useEffect(() => {
    loadPending();
  }, []);

  const loadPending = async () => {
    try {
      const { data, error } = await supabase
        .from('profiles')
        .select('id, email, full_name, created_at')
        .eq('approval_status', 'pending')
        .eq('role', 'participant')
        .order('created_at', { ascending: false });

      if (error) throw error;
      setPending(data || []);
    } catch (err) {
      console.error('Error loading pending approvals:', err);
      setPending([]);
    } finally {
      setLoading(false);
    }
  };

  const approveUser = async (userId: string) => {
    setApproving(userId);
    try {
      const { error } = await supabase
        .from('profiles')
        .update({
          role: 'admin',
          approval_status: 'approved',
          approved_at: new Date().toISOString(),
        })
        .eq('id', userId);

      if (error) throw error;
      setPending((prev) => prev.filter((p) => p.id !== userId));
      alert('Conta aprovada com sucesso!');
    } catch (err) {
      console.error('Error approving user:', err);
      const msg = err && typeof err === 'object' && 'message' in err ? String((err as { message: string }).message) : 'Erro ao aprovar';
      alert(msg);
    } finally {
      setApproving(null);
    }
  };

  if (loading) {
    return (
      <div className="form-container border-2 border-wine-600/30 rounded-lg p-6">
        <p className="text-gray-600">Carregando...</p>
      </div>
    );
  }

  if (pending.length === 0) {
    return null;
  }

  return (
    <div className="form-container border-2 border-amber-500/50 rounded-lg p-6 mb-8">
      <h3 className="text-lg font-bold text-gray-800 mb-4 flex items-center gap-2" style={{ fontFamily: 'serif' }}>
        <UserPlus className="w-5 h-5 text-amber-600" />
        Contas aguardando aprovação ({pending.length})
      </h3>
      <ul className="space-y-3">
        {pending.map((p) => (
          <li
            key={p.id}
            className="flex items-center justify-between gap-4 py-2 px-3 bg-cream-100 rounded border border-amber-500/30"
          >
            <div>
              <p className="font-semibold text-gray-800">{p.full_name || 'Sem nome'}</p>
              <p className="text-sm text-gray-600">{p.email}</p>
            </div>
            <button
              type="button"
              onClick={() => approveUser(p.id)}
              disabled={approving === p.id}
              className="flex items-center gap-2 bg-green-600 hover:bg-green-700 text-white px-4 py-2 rounded font-bold transition-all disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <ShieldCheck className="w-4 h-4" />
              {approving === p.id ? 'Aprovando...' : 'Aprovar'}
            </button>
          </li>
        ))}
      </ul>
    </div>
  );
}
