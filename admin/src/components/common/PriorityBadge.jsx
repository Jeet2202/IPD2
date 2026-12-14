import React from 'react';
import { AlertCircle, AlertTriangle } from 'lucide-react';

export default function PriorityBadge({ priority }) {
  if (!priority) return null;

  switch (priority) {
    case 'Urgent':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-danger-surface text-danger-deep text-[11px] font-semibold ring-2 ring-danger/20">
          <AlertCircle className="w-3.5 h-3.5 text-danger-dark" />
          Urgent
        </span>
      );
    case 'High':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-orange-surface text-orange-dark text-[11px] font-semibold">
          <AlertTriangle className="w-3.5 h-3.5 text-orange" />
          High
        </span>
      );
    case 'Medium':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-warning-surface text-warning-dark text-[11px] font-semibold">
          Medium
        </span>
      );
    case 'Low':
      return (
        <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-n100 text-n600 text-[11px] font-semibold">
          Low
        </span>
      );
    default:
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full bg-n100 text-n600 text-[11px] font-semibold">
          {priority}
        </span>
      );
  }
}
