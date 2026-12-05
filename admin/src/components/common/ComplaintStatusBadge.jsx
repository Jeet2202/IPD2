import React from 'react';

export default function ComplaintStatusBadge({ status }) {
  if (!status) return null;

  switch (status) {
    case 'Open':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-warning-surface text-warning text-[11px] font-semibold">
          <span className="w-1.5 h-1.5 rounded-full bg-warning " />
          Open
        </span>
      );
    case 'Under Review':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-primary-surface text-primary text-[11px] font-semibold border border-primary-border">
          <span className="w-1.5 h-1.5 rounded-full bg-primary" />
          Under Review
        </span>
      );
    case 'Waiting for Customer':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-purple-surface text-purple text-[11px] font-semibold">
          Waiting for Customer
        </span>
      );
    case 'Waiting for Worker':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-orange-surface text-orange-dark text-[11px] font-semibold">
          Waiting for Worker
        </span>
      );
    case 'Escalated':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-danger-surface text-danger-dark text-[11px] font-semibold ">
          Escalated
        </span>
      );
    case 'Resolved':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-success-surface text-success text-[11px] font-semibold">
          Resolved
        </span>
      );
    case 'Closed':
      return (
        <span className="inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full bg-n100 text-n500 text-[11px] font-semibold">
          Closed
        </span>
      );
    default:
      return (
        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full bg-n100 text-n600 text-[11px] font-semibold">
          {status}
        </span>
      );
  }
}
