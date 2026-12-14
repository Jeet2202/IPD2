import React from 'react';
import { AlertOctagon, RefreshCw, ShieldAlert, WifiOff } from 'lucide-react';

export default function ErrorState({
  title = 'Failed to load data',
  message = 'An unexpected error occurred while fetching information. Please try again.',
  type = 'generic',
  onRetry,
}) {
  const getIcon = () => {
    switch (type) {
      case 'network':
        return <WifiOff className="w-8 h-8 text-danger" />;
      case 'permission':
        return <ShieldAlert className="w-8 h-8 text-warning" />;
      case 'generic':
      default:
        return <AlertOctagon className="w-8 h-8 text-danger" />;
    }
  };

  return (
    <div className="bg-white rounded-xl border border-danger-surface p-10 text-center space-y-4 shadow-xs my-4">
      <div className="w-14 h-14 bg-danger-surface rounded-xl flex items-center justify-center mx-auto border border-danger-border/40">
        {getIcon()}
      </div>

      <div className="max-w-md mx-auto space-y-1">
        <h4 className="text-base font-bold text-n900">{title}</h4>
        <p className="text-xs text-n500 leading-relaxed">{message}</p>
      </div>

      {onRetry && (
        <div className="pt-2">
          <button
            onClick={onRetry}
            className="inline-flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary-dark text-white text-xs font-bold rounded-xl transition-colors shadow-xs"
          >
            <RefreshCw className="w-3.5 h-3.5" />
            <span>Try Again</span>
          </button>
        </div>
      )}
    </div>
  );
}
