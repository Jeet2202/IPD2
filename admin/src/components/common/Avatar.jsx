import React, { useState } from 'react';

/**
 * Person avatar. Shows the user's real uploaded photo when there is one; falls
 * back to calm tinted initials when there is none, when the image fails to
 * load, or when the URL is just a stock/placeholder photo (we never show a
 * stranger's face next to a real name). Size/shape come from className
 * (e.g. "w-9 h-9 rounded-xl").
 */
const STOCK = /(unsplash\.com|pravatar\.cc|picsum\.photos|ui-avatars\.com|placeholder|randomuser\.me)/i;

const TONES = [
  'bg-primary-surface text-primary-dark',
  'bg-n100 text-n700',
  'bg-success-surface text-success-dark',
  'bg-orange-surface text-orange-dark',
  'bg-info-surface text-info-dark',
  'bg-ai-surface text-purple-dark',
];

function hash(str) {
  let h = 0;
  for (let i = 0; i < str.length; i++) h = (h * 31 + str.charCodeAt(i)) | 0;
  return Math.abs(h);
}

function initials(name) {
  const parts = String(name || '?')
    .replace(/[^\p{L}\p{N}\s]/gu, ' ')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return '?';
  const first = parts[0][0];
  const last = parts.length > 1 ? parts[parts.length - 1][0] : '';
  return (first + last).toUpperCase();
}

function textSize(className) {
  const m = /\bw-(\d+(?:\.\d+)?)\b/.exec(className);
  const w = m ? parseFloat(m[1]) : 9;
  if (w <= 7) return 'text-[10px]';
  if (w <= 9) return 'text-xs';
  if (w <= 12) return 'text-sm';
  if (w <= 16) return 'text-lg';
  return 'text-2xl';
}

export default function Avatar({ src, name = '', className = 'w-9 h-9 rounded-xl', title }) {
  const [failed, setFailed] = useState(false);
  const usable = typeof src === 'string' && src.trim() !== '' && !STOCK.test(src) && !failed;

  if (usable) {
    return (
      <img
        src={src}
        alt={name || 'User'}
        title={title ?? name}
        loading="lazy"
        onError={() => setFailed(true)}
        className={`shrink-0 object-cover ${className}`}
      />
    );
  }

  const tone = TONES[hash(String(name)) % TONES.length];
  const shape = className.replace(/\b(object-cover|grayscale|ring-\S+|border\S*)\b/g, '').trim();
  return (
    <span
      role="img"
      aria-label={name || 'User'}
      title={title ?? name}
      className={`shrink-0 inline-grid place-items-center font-semibold tracking-tight select-none ${tone} ${textSize(className)} ${shape}`}
    >
      {initials(name)}
    </span>
  );
}
