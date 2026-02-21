import React, { useState } from 'react';
import { Heart } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { isSupabaseConfigured } from '../lib/supabase';
// LOGO: Substitua logo-mulheres.png em src/assets/ pelo arquivo da nova identidade visual
import logoMulheresDeFe from '../assets/logo-mulheres.png';

export default function Auth() {
  const [isLogin, setIsLogin] = useState(true);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [fullName, setFullName] = useState('');
  const [error, setError] = useState('');
  const [successMessage, setSuccessMessage] = useState('');
  const [loading, setLoading] = useState(false);
  const { signIn, signUp } = useAuth();
  const env = (import.meta as ImportMeta & { env: Record<string, string | undefined> }).env;
  const logoSrc = logoMulheresDeFe;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setSuccessMessage('');
    setLoading(true);

    try {
      if (isLogin) {
        await signIn(email, password);
      } else {
        const result = await signUp(email, password, fullName);
        if (result.pendingApproval) {
          setSuccessMessage('Conta criada com sucesso. Aguarde aprovação do administrador para acessar o painel.');
          setIsLogin(true);
          setPassword('');
          return;
        }
      }
    } catch (err: unknown) {
      const message =
        err instanceof Error
          ? err.message
          : err && typeof err === 'object' && 'message' in err
            ? String((err as { message: unknown }).message)
            : '';
      const msgLower = message.toLowerCase();

      if (msgLower.includes('user already registered')) {
        setError('Este e-mail já possui conta. Clique em "Já tenho conta" e faça login.');
      } else if (msgLower.includes('invalid login credentials')) {
        setError('E-mail ou senha inválidos.');
      } else if (msgLower.includes('email not confirmed')) {
        setError('E-mail ainda não confirmado.');
      } else if (msgLower.includes('aguardando aprovação')) {
        setError(message);
      } else if (msgLower.includes('fetch') || msgLower.includes('network') || msgLower.includes('failed to fetch')) {
        setError('Erro de conexão. Verifique sua internet e tente novamente.');
      } else if (message) {
        setError(message);
      } else {
        setError('Erro ao autenticar. Tente novamente.');
      }
      console.error('Auth error:', err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="app-bg min-h-screen flex items-center justify-center p-4">
      <div className="relative max-w-[680px] w-full">
        <div className="form-container border-2 border-wine-600/30 rounded-2xl overflow-hidden">
          <div className="bg-gradient-to-r from-wine-600 to-wine-700 p-8 text-center relative border-b border-wine-700">
            <div className="absolute top-2 left-2">
              <Heart className="w-8 h-8 text-white" fill="currentColor" />
            </div>
            <div className="absolute top-2 right-2">
              <Heart className="w-8 h-8 text-white" fill="currentColor" />
            </div>
            <img
              src={logoSrc}
              alt="Logo Mulheres de Fé"
              className="h-28 w-auto object-contain mx-auto mb-3"
            />
            <h1 className="text-5xl md:text-6xl font-bold text-white tracking-wider leading-tight" style={{ fontFamily: 'serif' }}>
              RETIROS MULHERES DE FÉ
            </h1>
            <p className="text-white text-sm mt-2">Portal Administrativo</p>
          </div>

          <div className="p-8 md:p-10 bg-white">
            <form onSubmit={handleSubmit} className="space-y-5">
              {!isLogin && (
                <div>
                  <label className="block text-gray-800 text-sm font-bold mb-2" style={{ fontFamily: 'serif' }}>
                    Nome Completo
                  </label>
                  <input
                    type="text"
                    value={fullName}
                    onChange={(e) => setFullName(e.target.value)}
                    className="w-full px-4 py-3 bg-white border-2 border-gray-200 rounded-lg text-gray-800 focus:outline-none focus:border-wine-500 focus:ring-2 focus:ring-wine-500/30"
                    required
                  />
                </div>
              )}

              <div>
                <label className="block text-gray-800 text-sm font-bold mb-2" style={{ fontFamily: 'serif' }}>
                  Email
                </label>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="w-full px-4 py-3 bg-white border-2 border-gray-200 rounded-lg text-gray-800 focus:outline-none focus:border-wine-500 focus:ring-2 focus:ring-wine-500/30"
                  required
                />
              </div>

              <div>
                <label className="block text-gray-800 text-sm font-bold mb-2" style={{ fontFamily: 'serif' }}>
                  Senha
                </label>
                <input
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full px-4 py-3 bg-white border-2 border-gray-200 rounded-lg text-gray-800 focus:outline-none focus:border-wine-500 focus:ring-2 focus:ring-wine-500/30"
                  required
                />
              </div>

              {error && (
                <div className="bg-red-50 border-2 border-red-400 text-red-800 px-4 py-3 rounded">
                  {error}
                </div>
              )}
              {successMessage && (
                <div className="bg-green-50 border border-green-400 text-green-800 px-4 py-3 rounded">
                  {successMessage}
                </div>
              )}

              <button
                type="submit"
                disabled={loading}
                className="w-full bg-gradient-to-r from-wine-600 to-wine-700 text-white font-bold py-3.5 px-4 rounded-lg border border-wine-700 hover:from-wine-700 hover:to-wine-800 disabled:opacity-50 disabled:cursor-not-allowed transition-all transform hover:scale-[1.01] shadow-lg"
                style={{ fontFamily: 'serif' }}
              >
                {loading ? 'Aguarde...' : isLogin ? 'ENTRAR' : 'CRIAR CONTA'}
              </button>
            </form>

            <div className="mt-6 text-center">
              <button
                onClick={() => {
                  setIsLogin(!isLogin);
                  setError('');
                  setSuccessMessage('');
                }}
                className="text-wine-600 hover:text-wine-700 text-sm font-medium"
                style={{ fontFamily: 'serif' }}
              >
                {isLogin ? 'Criar nova conta' : 'Já tenho conta'}
              </button>
            </div>
            {!isSupabaseConfigured && (
              <div className="mt-4 rounded border border-wine-500/50 bg-wine-50 p-3 text-xs text-gray-800">
                <p className="font-semibold text-wine-700">Modo local ativo (sem Supabase)</p>
                <p>Email: admin@local.com</p>
                <p>Senha: 123456</p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
