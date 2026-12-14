import React from 'react';

/** Shared chart styling so every graph in the admin looks like one system. */
export const CHART_CURSOR = { stroke: '#D4D4D4', strokeWidth: 1, fill: 'rgba(0,0,0,0.035)' };
export const CHART_COLORS = ['#0B5CFF', '#2FA8FF', '#222222', '#9B9B9B', '#6366F1', '#10B981'];

export default function ChartTooltip({ active, payload, label, formatter, labelFormatter }) {
  if (!active || !payload || payload.length === 0) return null;
  const head = labelFormatter ? labelFormatter(label, payload) : label;

  return (
    <div className="min-w-[140px] rounded-xl border border-n200 bg-white px-3 py-2.5 shadow-lift">
      {head !== undefined && head !== '' && (
        <p className="text-xs font-semibold text-n900 mb-1.5">{head}</p>
      )}
      <ul className="space-y-1">
        {payload.map((entry, i) => {
          let value = entry.value;
          let name = entry.name ?? entry.dataKey;
          if (formatter) {
            const out = formatter(entry.value, entry.name, entry, i, payload);
            if (Array.isArray(out)) {
              value = out[0];
              if (out[1]) name = out[1];
            } else if (out !== undefined) {
              value = out;
            }
          }
          const color = entry.color || entry.payload?.fill || entry.fill || '#0B5CFF';
          return (
            <li key={`${entry.dataKey}-${i}`} className="flex items-center justify-between gap-4 text-xs">
              <span className="flex items-center gap-1.5 text-n600">
                <span className="w-2 h-2 rounded-full shrink-0" style={{ backgroundColor: color }} />
                {name}
              </span>
              <span className="font-semibold text-n900 tabular-nums">
                {typeof value === 'number' ? value.toLocaleString() : value}
              </span>
            </li>
          );
        })}
      </ul>
    </div>
  );
}
