import React from 'react';
import { Navigate, useLocation } from 'react-router-dom';

/**
 * ProtectedRoute — Route Guard for KaamSetu Admin Web Panel.
 *
 * Prevents unauthenticated access to /admin/* routes: a login token
 * (`admin_auth_token`, set by the admin login page) is required in every
 * environment. The backend independently enforces the ADMIN role on each API.
 */
export default function ProtectedRoute({ children, requireAuth = true }) {
  const location = useLocation();

  const isAuthenticated = Boolean(localStorage.getItem('admin_auth_token'));

  if (requireAuth && !isAuthenticated) {
    return <Navigate to="/admin/login" state={{ from: location }} replace />;
  }

  return children;
}
