import React from 'react';

export default function PageContainer({ title, subtitle, action, children }) {
  return (
    <div className="p-4 sm:p-6 lg:p-8 space-y-6 max-w-7xl mx-auto ally-rise">
      {/* Page Header */}
      {(title || subtitle || action) && (
        <div className="flex flex-col sm:flex-row sm:items-end sm:justify-between gap-4">
          <div className="min-w-0">
            {title && (
              <h2 className="text-2xl sm:text-[28px] font-semibold text-n900 tracking-tight leading-tight">
                {title}
              </h2>
            )}
            {subtitle && (
              <p className="text-sm text-n500 mt-1.5">{subtitle}</p>
            )}
          </div>
          {action && <div className="shrink-0">{action}</div>}
        </div>
      )}

      {/* Main Page Content Slot */}
      <div>{children}</div>
    </div>
  );
}
