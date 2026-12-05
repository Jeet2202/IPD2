import React, { createContext, useContext, useState, useCallback } from 'react';
import { CheckCircle2, AlertCircle, AlertTriangle, Info, X } from 'lucide-react';

const ToastContext = createContext(null);

export function ToastProvider({ children }) {
  const [toasts, setToasts] = useState([]);

  const addToast = useCallback(({ title, message, type = 'success', duration = 3500 }) => {
    const id = Date.now() + Math.random();
    setToasts((prev) => [...prev, { id, title, message, type }]);

    if (duration > 0) {
      setTimeout(() => {
        setToasts((prev) => prev.filter((t) => t.id !== id));
      }, duration);
    }
  }, []);

  const removeToast = useCallback((id) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const getToastIcon = (type) => {
    switch (type) {
      case 'success':
        return <CheckCircle2 className="w-5 h-5 text-success shrink-0" />;
      case 'error':
        return <AlertCircle className="w-5 h-5 text-danger-dark shrink-0" />;
      case 'warning':
        return <AlertTriangle className="w-5 h-5 text-warning shrink-0" />;
      case 'info':
      default:
        return <Info className="w-5 h-5 text-primary shrink-0" />;
    }
  };

  const getToastStyle = (type) => {
    switch (type) {
      case 'success':
        return 'bg-white border-success-border text-n900 shadow-sm';
      case 'error':
        return 'bg-white border-danger-border text-n900 shadow-sm';
      case 'warning':
        return 'bg-white border-warning-border text-n900 shadow-sm';
      case 'info':
      default:
        return 'bg-white border-primary-border text-n900 shadow-sm';
    }
  };

  return (
    <ToastContext.Provider value={{ addToast, removeToast }}>
      {children}
      {/* Fixed Toast Container */}
      <div className="fixed bottom-5 right-5 z-50 flex flex-col gap-2 max-w-sm w-full pointer-events-none px-4 sm:px-0">
        {toasts.map((toast) => (
          <div
            key={toast.id}
            className={`pointer-events-auto flex items-start justify-between gap-3 p-4 rounded-xl border transition-all duration-300 transform translate-y-0 animate-in slide-in-from-bottom-2 ${getToastStyle(
              toast.type
            )}`}
            role="alert"
          >
            <div className="flex items-start gap-3">
              {getToastIcon(toast.type)}
              <div className="space-y-0.5">
                {toast.title && (
                  <h5 className="text-xs font-bold leading-tight">{toast.title}</h5>
                )}
                {toast.message && (
                  <p className="text-[11px] text-n500 leading-relaxed">
                    {toast.message}
                  </p>
                )}
              </div>
            </div>

            <button
              onClick={() => removeToast(toast.id)}
              className="text-n400 hover:text-n900 p-0.5 rounded-lg transition-colors"
              aria-label="Close Toast Notification"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  const context = useContext(ToastContext);
  if (!context) {
    // Fallback if used outside provider
    return {
      addToast: ({ title, message }) => alert(`${title}: ${message}`),
      removeToast: () => {},
    };
  }
  return context;
}
