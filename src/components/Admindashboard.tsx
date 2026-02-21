import React, { useState, useEffect } from 'react';
import { LogOut, Plus, Users, Calendar, Link as LinkIcon, Trash2, Pencil } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { supabase, Retreat } from '../lib/supabase';
import RetreatForm from './RetreatForm';
import ParticipantsList from './ParticipantsList';
import PendingApprovals from './PendingApprovals';
// LOGO: Substitua logo-mulheres.png em src/assets/ pelo arquivo da nova identidade visual
import logoMulheresDeFe from '../assets/logo-mulheres.png';

export default function AdminDashboard() {
  const { profile, signOut } = useAuth();
  const [retreats, setRetreats] = useState<Retreat[]>([]);
  const [selectedRetreat, setSelectedRetreat] = useState<Retreat | null>(null);
  const [editingRetreat, setEditingRetreat] = useState<Retreat | null>(null);
  const [retreatToDelete, setRetreatToDelete] = useState<Retreat | null>(null);
  const [isDeletingRetreat, setIsDeletingRetreat] = useState(false);
  const [showForm, setShowForm] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadRetreats();
  }, []);

  const loadRetreats = async () => {
    try {
      const { data, error } = await supabase
        .from('retreats')
        .select('*')
        .order('date', { ascending: false });

      if (error) throw error;
      setRetreats(data || []);
    } catch (error) {
      console.error('Error loading retreats:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleRetreatSaved = () => {
    setShowForm(false);
    setEditingRetreat(null);
    loadRetreats();
  };

  const copyShareLink = (shareLink: string) => {
    const fullUrl = `${window.location.origin}/inscricao/${shareLink}`;
    navigator.clipboard.writeText(fullUrl);
    alert('Link copiado para a área de transferência!');
  };

  const deleteRetreat = async () => {
    if (!retreatToDelete || isDeletingRetreat) return;
    setIsDeletingRetreat(true);
    try {
      const retreatId = retreatToDelete.id;
      const retreatName = retreatToDelete.name;

      const { error } = await supabase.from('retreats').delete().eq('id', retreatId);
      if (error) throw error;

      // Some RLS configurations can return no error even when no row is deleted.
      // Double-check existence to avoid "it disappeared then came back" behavior.
      const verifyResult = await supabase
        .from('retreats')
        .select('*')
        .eq('id', retreatId)
        .maybeSingle();

      if (verifyResult.error) throw verifyResult.error;
      if (verifyResult.data) {
        throw new Error(
          `Nao foi possivel apagar o retiro "${retreatName}". Verifique as politicas de permissao (RLS) para DELETE em retreats.`
        );
      }

      setRetreats((currentRetreats) => currentRetreats.filter((item) => item.id !== retreatId));
      setRetreatToDelete(null);
      alert('Retiro apagado com sucesso.');
    } catch (error) {
      console.error('Error deleting retreat:', error);
      const message =
        error && typeof error === 'object' && 'message' in error && typeof error.message === 'string'
          ? error.message
          : 'Erro ao apagar retiro. Tente novamente.';
      alert(message);
    } finally {
      setIsDeletingRetreat(false);
    }
  };

  const formatRetreatDate = (retreat: Retreat) => {
    const start = new Date(retreat.date).toLocaleDateString('pt-BR');
    const end = retreat.end_date ? new Date(retreat.end_date).toLocaleDateString('pt-BR') : null;
    return end && end !== start ? `${start} até ${end}` : start;
  };

  const formatUpdatedAt = (retreat: Retreat) => {
    const raw = retreat.updated_at ?? retreat.created_at;
    if (!raw) return '-';
    return new Date(raw).toLocaleString('pt-BR');
  };

  if (showForm) {
    return (
      <RetreatForm
        initialRetreat={editingRetreat}
        onSuccess={handleRetreatSaved}
        onCancel={() => {
          setShowForm(false);
          setEditingRetreat(null);
        }}
      />
    );
  }

  if (selectedRetreat) {
    return (
      <ParticipantsList
        retreat={selectedRetreat}
        onBack={() => setSelectedRetreat(null)}
      />
    );
  }

  return (
    <div className="app-bg min-h-screen">
      <div className="relative">
        <header className="form-container border-b-4 border-wine-600 shadow-lg">
          <div className="max-w-7xl mx-auto px-4 py-4 sm:px-6 lg:px-8">
            <div className="flex items-center justify-between">
              <div className="flex items-center space-x-3">
                <img
                  src={logoMulheresDeFe}
                  alt="Logo Mulheres de Fé"
                  className="h-12 w-auto object-contain"
                />
                <div>
                  <h1 className="text-2xl font-bold text-gray-800 tracking-wider" style={{ fontFamily: 'serif' }}>
                    RETIROS MULHERES DE FÉ
                  </h1>
                  <p className="text-wine-700 text-sm">Bem-vinda, {profile?.full_name}</p>
                </div>
              </div>
              <div className="flex items-center space-x-2">
                <button
                  onClick={signOut}
                  className="flex items-center space-x-2 bg-white hover:bg-cream-200 text-gray-800 px-4 py-2 rounded border-2 border-wine-600 transition-all"
                >
                  <LogOut className="w-4 h-4" />
                  <span>Sair</span>
                </button>
              </div>
            </div>
          </div>
        </header>

        <main className="max-w-7xl mx-auto px-4 py-8 sm:px-6 lg:px-8">
          <PendingApprovals />
          <div className="flex justify-between items-center mb-8">
            <h2 className="text-3xl font-bold text-gray-800" style={{ fontFamily: 'serif' }}>
              Retiros
            </h2>
            <button
              onClick={() => {
                setEditingRetreat(null);
                setShowForm(true);
              }}
              className="flex items-center space-x-2 bg-gradient-to-r from-wine-600 to-wine-700 text-white font-bold px-6 py-3 rounded border-2 border-wine-700 hover:from-wine-700 hover:to-wine-800 transition-all transform hover:scale-105 shadow-lg"
              style={{ fontFamily: 'serif' }}
            >
              <Plus className="w-5 h-5" />
              <span>NOVO RETIRO</span>
            </button>
          </div>

          {loading ? (
            <div className="text-center text-gray-700 py-12">Carregando...</div>
          ) : retreats.length === 0 ? (
            <div className="form-container border-2 border-wine-600/30 rounded-lg p-12 text-center">
              <Calendar className="w-16 h-16 text-wine-600 mx-auto mb-4" />
              <p className="text-gray-800 text-lg">Nenhum retiro cadastrado ainda.</p>
              <p className="text-gray-600 text-sm mt-2">Clique em "Novo Retiro" para começar.</p>
            </div>
          ) : (
            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
              {retreats.map((retreat) => (
                <div
                  key={retreat.id}
                  className="form-container border-2 border-wine-600/30 rounded-lg overflow-hidden shadow-lg hover:shadow-2xl transition-all transform hover:scale-105"
                >
                  <div className="bg-gradient-to-r from-wine-600 to-wine-700 p-4">
                    <h3 className="text-xl font-bold text-white" style={{ fontFamily: 'serif' }}>
                      {retreat.name}
                    </h3>
                  </div>
                  <div className="p-6 space-y-3 bg-white">
                    <div className="flex items-center text-gray-700">
                      <Calendar className="w-4 h-4 mr-2 text-wine-600" />
                      <span className="text-sm">
                        {formatRetreatDate(retreat)}
                      </span>
                    </div>
                    <div className="text-gray-600 text-sm">
                      <p className="font-semibold">📍 {retreat.location}</p>
                      <p className="text-xs text-gray-500 mt-1">{retreat.address}</p>
                      <p className="text-xs text-gray-500 mt-2">Última atualização: {formatUpdatedAt(retreat)}</p>
                    </div>
                    <div className="grid grid-cols-[42px_1fr_1fr_42px] gap-2 pt-4 border-t border-gray-200">
                      <button
                        onClick={() => {
                          setEditingRetreat(retreat);
                          setShowForm(true);
                        }}
                        className="h-11 flex items-center justify-center bg-cream-100 hover:bg-cream-200 text-gray-800 rounded border border-wine-600/50 transition-all"
                        title="Editar retiro"
                      >
                        <Pencil className="w-4 h-4 shrink-0" />
                      </button>
                      <button
                        onClick={() => copyShareLink(retreat.share_link)}
                        className="h-11 flex items-center justify-center gap-2 bg-cream-100 hover:bg-cream-200 text-gray-800 px-3 rounded border border-wine-600/50 transition-all text-sm"
                      >
                        <LinkIcon className="w-4 h-4 shrink-0" />
                        <span className="leading-none">Copiar Link</span>
                      </button>
                      <button
                        onClick={() => setSelectedRetreat(retreat)}
                        className="h-11 flex items-center justify-center gap-2 bg-wine-600 hover:bg-wine-700 text-white px-3 rounded border border-wine-700 transition-all text-sm font-bold"
                      >
                        <Users className="w-4 h-4 shrink-0" />
                        <span className="leading-none">Inscritas</span>
                      </button>
                      <button
                        onClick={() => setRetreatToDelete(retreat)}
                        className="h-11 flex items-center justify-center bg-red-800 hover:bg-red-700 text-red-100 rounded border border-red-700 transition-all"
                        title="Apagar retiro"
                      >
                        <Trash2 className="w-4 h-4 shrink-0" />
                      </button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </main>
      </div>

      {retreatToDelete && (
        <div className="fixed inset-0 z-50 bg-black/60 flex items-center justify-center p-4">
          <div className="w-full max-w-md form-container border-4 border-red-500 rounded-lg shadow-2xl p-6">
            <h3 className="text-xl font-bold text-gray-800 mb-3" style={{ fontFamily: 'serif' }}>
              Confirmar exclusão
            </h3>
            <p className="text-gray-700 mb-6">
              Tem certeza que deseja apagar o retiro <span className="font-bold">{retreatToDelete.name}</span>?
            </p>
            <p className="text-red-600 text-sm mb-6">Essa ação não pode ser desfeita.</p>

            <div className="flex gap-3">
              <button
                type="button"
                onClick={() => setRetreatToDelete(null)}
                disabled={isDeletingRetreat}
                className="flex-1 bg-gray-100 hover:bg-gray-200 text-gray-800 px-4 py-2 rounded border border-gray-300 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Cancelar
              </button>
              <button
                type="button"
                onClick={deleteRetreat}
                disabled={isDeletingRetreat}
                className="flex-1 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded border border-red-700 font-bold transition-all disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isDeletingRetreat ? 'Apagando...' : 'Apagar retiro'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
