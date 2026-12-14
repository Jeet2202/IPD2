import React from 'react';

// Stripe-style status pill: soft surface + leading dot, one shape everywhere.
const TONES = {
  success: 'bg-success-surface text-success-dark',
  warning: 'bg-warning-surface text-warning-dark',
  danger: 'bg-danger-surface text-danger-dark',
  orange: 'bg-orange-surface text-orange-dark',
  primary: 'bg-primary-surface text-primary-dark',
  info: 'bg-info-surface text-info-dark',
  neutral: 'bg-n100 text-n600',
};
const DOTS = {
  success: 'bg-success',
  warning: 'bg-warning',
  danger: 'bg-danger',
  orange: 'bg-orange',
  primary: 'bg-primary',
  info: 'bg-sky',
  neutral: 'bg-n400',
};

const MAPS = {
  verification: {
    Verified: ['success'],
    Pending: ['warning'],
    Rejected: ['danger'],
  },
  availability: {
    Online: ['success'],
    Offline: ['neutral'],
  },
  account: {
    Active: ['primary'],
    Suspended: ['orange'],
    Blocked: ['danger'],
  },
  job: {
    'In Progress': ['primary'],
    Assigned: ['info'],
    Searching: ['warning'],
    Completed: ['success'],
    Success: ['success', 'Completed'],
    Cancelled: ['danger'],
  },
};
MAPS.customer = MAPS.account;
MAPS.booking = MAPS.job;

function Pill({ tone, children }) {
  return (
    <span
      className={`inline-flex items-center gap-1.5 px-2 py-0.5 rounded-md text-[11px] font-semibold leading-5 whitespace-nowrap ${TONES[tone]}`}
    >
      <span className={`w-1.5 h-1.5 rounded-full ${DOTS[tone]}`} />
      {children}
    </span>
  );
}

export default function StatusBadge({ status, type = 'default' }) {
  if (!status) return null;

  const map = MAPS[type];
  if (map) {
    const hit = map[status];
    if (hit) return <Pill tone={hit[0]}>{hit[1] || status}</Pill>;
    // Unknown value: job/booking show a neutral pill, other typed maps render nothing (as before)
    if (type === 'job' || type === 'booking') return <Pill tone="neutral">{status}</Pill>;
    return null;
  }

  return <Pill tone="neutral">{status}</Pill>;
}
