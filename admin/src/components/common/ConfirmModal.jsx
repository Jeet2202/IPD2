import React from 'react';
import { AlertTriangle, X } from 'lucide-react';

export default function ConfirmModal({
  isOpen,
  title,
  message,
  confirmText = 'Confirm',
  confirmVariant = 'danger', // danger | warning | primary
  onConfirm,
  onClose,
}) {
  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs transition-opacity duration-200">
      <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-md w-full p-6 space-y-5 animate-in fade-in zoom-in-95 duration-150">
        <div className="flex items-start justify-between">
          <div className="flex items-center gap-3">
            <div
              className={`p-3 rounded-xl ${
                confirmVariant === 'danger'
                  ? 'bg-danger-surface text-danger'
                  : confirmVariant === 'warning'
                  ? 'bg-warning-surface text-warning'
                  : 'bg-primary-surface text-primary'
              }`}
            >
              <AlertTriangle className="w-6 h-6" />
            </div>
            <div>
              <h3 className="text-base font-bold text-n900">{title}</h3>
              <p className="text-xs text-n500 mt-0.5">{message}</p>
            </div>
          </div>

          <button
            onClick={onClose}
            className="text-n400 hover:text-n900 p-1 rounded-lg hover:bg-n100"
            aria-label="Close"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <div className="flex items-center justify-end gap-3 pt-3 border-t border-n100">
          <button
            onClick={onClose}
            className="px-4 py-2 text-xs font-bold text-n500 hover:text-n900 bg-n100 hover:bg-n200 rounded-xl transition-colors"
          >
            Cancel
          </button>
          <button
            onClick={() => {
              onConfirm();
              onClose();
            }}
            className={`px-4 py-2 text-xs font-bold text-white rounded-xl shadow-xs transition-colors ${
              confirmVariant === 'danger'
                ? 'bg-danger hover:bg-danger-dark'
                : confirmVariant === 'warning'
                ? 'bg-warning hover:bg-warning-dark'
                : 'bg-primary hover:bg-primary-dark'
            }`}
          >
            {confirmText}
          </button>
        </div>
      </div>
    </div>
  );
}
