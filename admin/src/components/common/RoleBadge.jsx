import React from 'react';

export default function RoleBadge({ role }) {
  const getRoleStyle = (r) => {
    switch (r) {
      case 'Super Admin':
        return 'bg-danger-surface text-danger-deep border-danger-border';
      case 'Operations Admin':
        return 'bg-primary-surface text-primary-deep border-primary-border';
      case 'Verification Admin':
        return 'bg-warning-surface text-warning-deep border-warning-border';
      case 'Finance Admin':
        return 'bg-success-surface text-success-deep border-success-border';
      case 'Support Admin':
        return 'bg-purple-surface text-purple-dark border-purple-border';
      case 'Analytics Admin':
        return 'bg-info-surface text-info-dark border-info-border';
      default:
        return 'bg-n100 text-n600 border-n200';
    }
  };

  return (
    <span
      className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold border ${getRoleStyle(
        role
      )}`}
    >
      {role}
    </span>
  );
}
