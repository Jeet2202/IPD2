import React from 'react';

/**
 * Ally brand mark — an "A" crossed by a hand-saw, drawn as a clean vector.
 * Same geometry as the Flutter app (oops/lib/widgets/ally_logo.dart).
 *
 * Defaults are tuned for a blue tile (white letter, soft-white blade).
 * Use <AllyMark onLight /> on white backgrounds.
 */
export function AllyMark({
  size = 24,
  onLight = false,
  animate = false,
  letter,
  blade,
  handle,
  cutout,
  className = '',
}) {
  const c = onLight
    ? { letter: 'var(--color-primary)', blade: 'var(--color-primary-border)', handle: 'var(--color-primary-deep)', cutout: '#fff' }
    : { letter: '#fff', blade: '#CFE0FF', handle: '#fff', cutout: '#2A6CEB' };
  const L = letter ?? c.letter, B = blade ?? c.blade, H = handle ?? c.handle, X = cutout ?? c.cutout;
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" className={className} aria-hidden="true">
      <path d="M12 94 41 10H59L88 94H69L50 36 31 94Z" fill={L} />
      <g className={animate ? 'ally-saw' : undefined}>
        <g fill={X} stroke={X} strokeWidth="4.2" strokeLinejoin="round">
          <polygon points="30,60 94,34 94,48 91.3,56.66 83.33,52.33 80.63,60.99 72.67,56.67 69.96,65.32 62,61 59.3,69.66 51.33,65.33 48.63,73.99 40.67,69.67 37.97,78.32 30,74" />
          <path d="M4 70.8 34 58.6 36 77 6 88.5ZM16 73.8a4 6.5 0 1 0 8 0a4 6.5 0 1 0-8 0Z" fillRule="evenodd" />
        </g>
        <polygon points="30,60 94,34 94,48 91.3,56.66 83.33,52.33 80.63,60.99 72.67,56.67 69.96,65.32 62,61 59.3,69.66 51.33,65.33 48.63,73.99 40.67,69.67 37.97,78.32 30,74" fill={B} stroke={B} strokeWidth="1.2" strokeLinejoin="round" />
        <path d="M4 70.8 34 58.6 36 77 6 88.5ZM16 73.8a4 6.5 0 1 0 8 0a4 6.5 0 1 0-8 0Z" fill={H} stroke={H} strokeWidth="1.2" strokeLinejoin="round" fillRule="evenodd" />
      </g>
    </svg>
  );
}

/** Rounded blue tile (app-icon style) with optional wordmark. */
export function AllyLogo({ size = 40, wordmark = false, subtitle, collapsed = false, className = '' }) {
  return (
    <div className={`flex items-center gap-3 min-w-0 ${className}`}>
      <div
        className="shrink-0 grid place-items-center bg-gradient-to-br from-primary-light to-primary-dark shadow-sm shadow-black/20"
        style={{ width: size, height: size, borderRadius: size * 0.26 }}
      >
        <AllyMark size={size * 0.68} />
      </div>
      {wordmark && !collapsed && (
        <div className="flex flex-col min-w-0 leading-none">
          <span className="text-[17px] font-bold tracking-tight text-n900">Ally</span>
          {subtitle && (
            <span className="text-[11px] font-medium text-n500 mt-1 truncate">{subtitle}</span>
          )}
        </div>
      )}
    </div>
  );
}

/** Branded loader: the saw glides back and forth across the "A". */
export function AllyLoader({ size = 44, label, className = '' }) {
  return (
    <div className={`flex flex-col items-center justify-center gap-3 ${className}`} role="status" aria-live="polite">
      <AllyMark size={size} onLight animate />
      {label ? <span className="text-xs font-medium text-n500">{label}</span> : <span className="sr-only">Loading…</span>}
    </div>
  );
}

export default AllyLogo;
