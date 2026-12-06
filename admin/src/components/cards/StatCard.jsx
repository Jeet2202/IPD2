import React from 'react';
import { ArrowUpRight, ArrowDownRight, Minus } from 'lucide-react';

const TONE = {
  positive: { text: 'text-success-dark', Icon: ArrowUpRight },
  warning: { text: 'text-warning-dark', Icon: Minus },
  negative: { text: 'text-danger-dark', Icon: ArrowDownRight },
};

/**
 * Metric card. Props are unchanged (title, value, change, changeType, icon,
 * description) so every existing page picks up the new look automatically.
 * `iconBg` / `iconColor` are accepted but ignored — the old coloured icon tile
 * was the "template dashboard" tell; the icon is now a quiet glyph.
 */
export default function StatCard({
  title,
  value,
  change,
  changeType = 'positive',
  icon: Icon,
  description,
}) {
  const tone = TONE[changeType] || TONE.negative;
  return (
    <div className="bg-white rounded-xl border border-n200 p-4 sm:p-5 shadow-soft hover:shadow-lift hover:-translate-y-px transition-all duration-200 flex flex-col gap-3">
      <div className="flex items-center justify-between gap-3">
        <p className="text-[13px] font-medium text-n500 leading-snug">{title}</p>
        {Icon && <Icon className="w-4 h-4 text-n400 shrink-0" />}
      </div>

      <h3 className="text-2xl sm:text-[28px] font-semibold text-n900 tracking-tight leading-none tabular-nums">
        {value}
      </h3>

      {(change || description) && (
        <div className="flex flex-wrap items-center gap-x-1.5 gap-y-0.5 text-xs">
          {change && (
            <span className={`inline-flex items-center gap-0.5 font-semibold ${tone.text}`}>
              <tone.Icon className="w-3.5 h-3.5" />
              {change}
            </span>
          )}
          {description && <span className="text-n500">{description}</span>}
        </div>
      )}
    </div>
  );
}
