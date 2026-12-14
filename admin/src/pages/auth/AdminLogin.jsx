import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Mail, Lock, Eye, EyeOff, ShieldCheck, ArrowRight } from 'lucide-react';
import { useToast } from '../../components/common/ToastContext';

export default function AdminLogin() {
  const { addToast } = useToast();
  const navigate = useNavigate();
  const [email, setEmail] = useState('admin@kaamsetu.com');
  const [password, setPassword] = useState('admin123');
  const [showPassword, setShowPassword] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [errors, setErrors] = useState({});
  const [isLoading, setIsLoading] = useState(false);

  const validate = () => {
    const errs = {};
    if (!email.trim()) {
      errs.email = 'Email address is required';
    } else if (!/\S+@\S+\.\S+/.test(email)) {
      errs.email = 'Please enter a valid email address';
    }
    if (!password) {
      errs.password = 'Password is required';
    }
    setErrors(errs);
    return Object.keys(errs).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!validate()) return;

    setIsLoading(true);
    setErrors({});

    try {
      const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
      const res = await fetch(`${API_BASE_URL}/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: email.trim().toLowerCase(),
          password,
          role: 'admin',
        }),
      });

      const json = await res.json();

      if (!res.ok) {
        const msg = json?.detail || json?.message || 'Invalid credentials. Please try again.';
        setErrors({ server: msg });
        return;
      }

      // Backend: { success: true, data: { user, tokens: { access_token, refresh_token } } }
      const accessToken = json?.data?.tokens?.access_token;
      const user = json?.data?.user;

      if (!accessToken) {
        setErrors({ server: 'Unexpected server response. Please try again.' });
        return;
      }

      localStorage.setItem('admin_auth_token', accessToken);
      if (json?.data?.tokens?.refresh_token) {
        localStorage.setItem('admin_refresh_token', json.data.tokens.refresh_token);
      }
      if (user?.id) localStorage.setItem('admin_user_id', user.id);
      if (user?.full_name) localStorage.setItem('admin_user_name', user.full_name);

      navigate('/admin/dashboard');
    } catch (err) {
      setErrors({ server: 'Network error. Please check your connection and try again.' });
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="space-y-6">
      {/* Brand Header */}
      <div className="text-center space-y-2">
        <h1 className="text-[26px] font-semibold text-n900 tracking-tight">
          Welcome back
        </h1>
        <p className="text-sm text-n500">
          Sign in to manage platform operations
        </p>
      </div>

      {/* Main Login Card */}
      <div className="bg-white rounded-xl border border-n200 p-6 sm:p-8 shadow-lift space-y-6">
        <form onSubmit={handleSubmit} className="space-y-4">
          {/* Email Input */}
          <div className="space-y-1">
            <label className="block text-xs font-bold text-n900">
              Email Address
            </label>
            <div className="relative">
              <Mail className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="admin@kaamsetu.com"
                className={`w-full pl-10 pr-4 py-2.5 bg-n50 border rounded-xl text-xs text-n900 font-medium placeholder-n400 focus:outline-none focus:ring-2 transition-all ${
                  errors.email
                    ? 'border-danger focus:ring-danger/20'
                    : 'border-n200 focus:ring-primary/20 focus:border-primary'
                }`}
              />
            </div>
            {errors.email && (
              <p className="text-[11px] font-bold text-danger mt-1">
                {errors.email}
              </p>
            )}
          </div>

          {/* Password Input */}
          <div className="space-y-1">
            <label className="block text-xs font-bold text-n900">
              Password
            </label>
            <div className="relative">
              <Lock className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
              <input
                type={showPassword ? 'text' : 'password'}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="••••••••"
                className={`w-full pl-10 pr-10 py-2.5 bg-n50 border rounded-xl text-xs text-n900 font-medium placeholder-n400 focus:outline-none focus:ring-2 transition-all ${
                  errors.password
                    ? 'border-danger focus:ring-danger/20'
                    : 'border-n200 focus:ring-primary/20 focus:border-primary'
                }`}
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-3.5 top-1/2 -translate-y-1/2 text-n400 hover:text-n900"
                aria-label={showPassword ? 'Hide password' : 'Show password'}
              >
                {showPassword ? (
                  <EyeOff className="w-4 h-4" />
                ) : (
                  <Eye className="w-4 h-4" />
                )}
              </button>
            </div>
            {errors.password && (
              <p className="text-[11px] font-bold text-danger mt-1">
                {errors.password}
              </p>
            )}
          </div>

          {/* Remember & Forgot Options */}
          <div className="flex items-center justify-between text-xs pt-1">
            <label className="flex items-center gap-2 cursor-pointer">
              <input
                type="checkbox"
                checked={rememberMe}
                onChange={(e) => setRememberMe(e.target.checked)}
                className="w-4 h-4 rounded border-n200 text-primary focus:ring-primary/20"
              />
              <span className="font-semibold text-n500">Remember Me</span>
            </label>
            <a
              href="#forgot"
              onClick={(e) => {
                e.preventDefault();
                addToast({ title: 'Notice', message: 'Contact system administrator for password resets.', type: 'info' });
              }}
              className="font-bold text-primary hover:underline"
            >
              Forgot Password?
            </a>
          </div>

          {/* Server Error Banner */}
          {errors.server && (
            <div className="p-3 rounded-xl bg-danger-surface border border-danger-border text-danger-dark text-[11px] font-semibold">
              {errors.server}
            </div>
          )}

          {/* Submit Button */}
          <button
            type="submit"
            disabled={isLoading}
            className="w-full py-3 bg-primary hover:bg-primary-dark disabled:opacity-60 disabled:cursor-not-allowed text-white font-bold text-xs rounded-xl shadow-sm transition-all flex items-center justify-center gap-2"
          >
            {isLoading ? (
              <>
                <span className="inline-block w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
                <span>Signing in...</span>
              </>
            ) : (
              <>
                <span>Sign In to Admin Panel</span>
                <ArrowRight className="w-4 h-4" />
              </>
            )}
          </button>
        </form>

        {/* Security Info Badge */}
        <div className="p-3 bg-primary-surface rounded-xl border border-primary-border flex items-center gap-3">
          <ShieldCheck className="w-5 h-5 text-primary shrink-0" />
          <div className="text-[11px]">
            <p className="font-bold text-primary-deep">Secure Admin Access</p>
            <p className="text-primary-light">Authorized personnel only</p>
          </div>
        </div>
      </div>
    </div>
  );
}
