import React from 'react';
import { Link } from 'react-router-dom';
import { ArrowUpRight, ArrowDownRight, Minus } from 'lucide-react';

const TONE = {
  positive: { text: 'text-success-dark', Icon: ArrowUpRight },
  negative: { text: 'text-danger-dark', Icon: ArrowDownRight },
  warning: { text: 'text-warning-dark', Icon: Minus },
  neutral: { text: 'text-n500', Icon: Minus },
};

/**
 * One calm card holding several metrics separated by hairlines (Stripe / Linear
 * style) instead of a row of identical icon-tile cards.
 *
 * items: [{ label, value, delta?, tone?, note?, icon?, to? }]
 */
export default function KpiStrip({ items, size = 'lg' }) {
  const big = size === 'lg';
  return (
    <div className="bg-white rounded-xl border border-n200 shadow-soft overflow-hidden">
      <div
        className={`grid grid-cols-2 ${items.length >= 4 ? 'lg:grid-cols-4' : ''} divide-n200`}
      >
        {items.map((it, i) => {
          const tone = TONE[it.tone || 'neutral'];
          const Icon = it.icon;
          const Wrapper = it.to ? Link : 'div';
          return (
            <Wrapper
              key={it.label}
              {...(it.to ? { to: it.to } : {})}
              className={`group relative flex flex-col gap-2 ${big ? 'p-4 sm:p-6' : 'p-4 sm:p-5'} ${
                i % 2 === 1 ? 'border-l border-n200' : ''
              } ${i >= 2 ? 'border-t border-n200' : ''} ${
                i >= 1 ? 'lg:border-l lg:border-n200' : ''
              } lg:border-t-0 ${it.to ? 'hover:bg-n50 transition-colors' : ''}`}
            >
              <div className="flex items-center justify-between gap-2">
                <span className="text-[13px] font-medium text-n500 leading-snug">{it.label}</span>
                {Icon && <Icon className="w-4 h-4 text-n400 shrink-0" />}
              </div>
              <div
                className={`${big ? 'text-2xl sm:text-[28px]' : 'text-xl sm:text-2xl'} font-semibold tracking-tight text-n900 leading-none tabular-nums`}
              >
                {it.value}
              </div>
              {(it.delta || it.note) && (
                <div className="flex items-center gap-1.5 text-xs">
                  {it.delta && (
                    <span className={`inline-flex items-center gap-0.5 font-semibold whitespace-nowrap ${tone.text}`}>
                      <tone.Icon className="w-3.5 h-3.5" />
                      {it.delta}
                    </span>
                  )}
                  {it.note && <span className="text-n500 truncate">{it.note}</span>}
                </div>
              )}
            </Wrapper>
          );
        })}
      </div>
    </div>
  );
}
