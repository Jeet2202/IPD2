import React from 'react';
import { User, HardHat, ShieldCheck } from 'lucide-react';

export default function PersonRoleBadge({ role }) {
  if (!role) return null;

  switch (role) {
    case 'Customer':
      return (
        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-primary-surface text-primary text-[11px] font-semibold border border-primary-border">
          <User className="w-3 h-3 text-primary" />
          Customer
        </span>
      );
    case 'Worker':
      return (
        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-warning-surface text-warning text-[11px] font-semibold">
          <HardHat className="w-3 h-3 text-warning" />
          Worker
        </span>
      );
    case 'Admin':
      return (
        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-purple-surface text-purple-dark text-[11px] font-semibold">
          <ShieldCheck className="w-3 h-3 text-purple-dark" />
          Admin
        </span>
      );
    default:
      return (
        <span className="inline-flex items-center px-2 py-0.5 rounded bg-n100 text-n500 text-[11px] font-semibold">
          {role}
        </span>
      );
  }
}
