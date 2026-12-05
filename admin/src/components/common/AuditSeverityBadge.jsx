import React from 'react';

export default function AuditSeverityBadge({ severity }) {
  const getStyle = (s) => {
    switch (s?.toLowerCase()) {
      case 'critical':
        return 'bg-danger-surface text-danger-deep border-danger-border';
      case 'high':
        return 'bg-orange-surface text-orange-dark border-orange-border';
      case 'medium':
        return 'bg-warning-surface text-warning-deep border-warning-border';
      case 'low':
      default:
        return 'bg-n100 text-n600 border-n200';
    }
  };

  return (
    <span
      className={`inline-flex items-center px-2.5 py-0.5 rounded-md text-[11px] font-semibold border ${getStyle(
        severity
      )}`}
    >
      {severity}
    </span>
  );
}
