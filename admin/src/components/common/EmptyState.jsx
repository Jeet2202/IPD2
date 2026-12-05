import React from 'react';
import { SearchX } from 'lucide-react';

export default function EmptyState({
  title = 'No results found',
  subtitle = 'Try changing your search or filters.',
  action,
}) {
  return (
    <div className="bg-white rounded-xl border border-n200 p-12 text-center space-y-4 my-4 shadow-xs">
      <div className="w-14 h-14 bg-n50 text-n400 rounded-xl flex items-center justify-center mx-auto border border-n200">
        <SearchX className="w-7 h-7" />
      </div>
      <div>
        <h4 className="text-base font-bold text-n900">{title}</h4>
        <p className="text-xs text-n500 mt-1 max-w-sm mx-auto">
          {subtitle}
        </p>
      </div>
      {action && <div className="pt-2">{action}</div>}
    </div>
  );
}
