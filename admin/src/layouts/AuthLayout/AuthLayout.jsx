import React from 'react';
import { Outlet } from 'react-router-dom';
import { AllyLogo } from '../../components/brand/AllyLogo';

export default function AuthLayout() {
  return (
    <div className="min-h-screen bg-n50 flex flex-col items-center justify-center p-4 antialiased">
      <div className="w-full max-w-md ally-rise">
        <div className="flex justify-center mb-8">
          <AllyLogo size={48} wordmark subtitle="Admin console" />
        </div>
        <Outlet />
      </div>
      <footer className="mt-8 text-center text-xs text-n400 font-medium">
        &copy; {new Date().getFullYear()} Ally. All rights reserved.
      </footer>
    </div>
  );
}
