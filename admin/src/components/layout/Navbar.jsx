import React, { useState, useRef, useEffect } from 'react';
import { useLocation } from 'react-router-dom';
import {
  Menu,
  Bell,
  ChevronDown,
  User,
  Settings as SettingsIcon,
  LogOut,
  Shield,
} from 'lucide-react';
import { NAVIGATION_ITEMS } from '../../constants/navigation';
import AISearchBar from '../ai/AISearchBar';

export default function Navbar({ onOpenMobileSidebar }) {
  const location = useLocation();
  const [isProfileOpen, setIsProfileOpen] = useState(false);
  const dropdownRef = useRef(null);

  // Close profile dropdown on click outside
  useEffect(() => {
    function handleClickOutside(event) {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsProfileOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  // Compute page title dynamically from route
  const getPageTitle = () => {
    // Longest matching nav path wins, so detail pages (/admin/jobs/JOB-1) show "Jobs".
    let best = null;
    for (const group of NAVIGATION_ITEMS) {
      for (const item of group.items) {
        const hit = location.pathname === item.path || location.pathname.startsWith(item.path + '/');
        if (hit && (!best || item.path.length > best.path.length)) best = item;
      }
    }
    return best ? best.name : 'Dashboard';
  };

  return (
    <header className="h-16 bg-white/85 backdrop-blur-md border-b border-n200 sticky top-0 z-30 px-4 lg:px-8 flex items-center justify-between gap-4">
      {/* Left: Mobile Toggle & Page Title */}
      <div className="flex items-center gap-3">
        <button
          onClick={onOpenMobileSidebar}
          className="p-2 rounded-xl text-n500 hover:text-n900 hover:bg-n100 lg:hidden"
          aria-label="Open menu"
        >
          <Menu className="w-5 h-5" />
        </button>

        <div className="flex flex-col">
          <h1 className="text-base lg:text-lg font-semibold text-n900 tracking-tight">
            {getPageTitle()}
          </h1>
        </div>
      </div>

      {/* Center: AI-Powered Global Search Bar */}
      <div className="hidden md:flex flex-1 max-w-md mx-4">
        <AISearchBar />
      </div>

      {/* Right: Notifications & Profile */}
      <div className="flex items-center gap-3">
        {/* Notification Button */}
        <button
          className="relative p-2 rounded-xl text-n500 hover:text-n900 hover:bg-n100 transition-colors"
          aria-label="Notifications"
        >
          <Bell className="w-5 h-5" />
          <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-danger rounded-full ring-2 ring-white" />
        </button>

        <div className="h-6 w-px bg-n200 mx-1" />

        {/* Admin Profile Dropdown */}
        <div className="relative" ref={dropdownRef}>
          <button
            onClick={() => setIsProfileOpen(!isProfileOpen)}
            className="flex items-center gap-2.5 p-1.5 rounded-xl hover:bg-n100 transition-colors"
            aria-expanded={isProfileOpen}
            aria-haspopup="true"
          >
            <div className="w-8 h-8 rounded-lg bg-primary text-white flex items-center justify-center font-bold text-xs shadow-xs">
              A
            </div>
            <div className="hidden sm:flex flex-col text-left">
              <span className="text-xs font-bold text-n900 leading-none">
                Admin
              </span>
              <span className="text-[11px] font-semibold text-n500 mt-0.5">
                Super Admin
              </span>
            </div>
            <ChevronDown className="w-4 h-4 text-n500" />
          </button>

          {/* Profile Dropdown Menu */}
          {isProfileOpen && (
            <div className="absolute right-0 mt-2 w-56 bg-white rounded-xl border border-n200 shadow-lift py-2 z-50 animate-in fade-in slide-in-from-top-2 duration-150">
              <div className="px-4 py-2.5 border-b border-n100">
                <p className="text-xs font-bold text-n900">Admin Account</p>
                <p className="text-[11px] text-n500 mt-0.5">admin@kaamsetu.com</p>
                <div className="mt-2 inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-primary-surface text-primary text-[11px] font-bold">
                  <Shield className="w-3 h-3" />
                  Super Admin
                </div>
              </div>

              <div className="py-1">
                <button
                  onClick={() => setIsProfileOpen(false)}
                  className="w-full px-4 py-2 text-left text-xs text-n600 hover:text-n900 hover:bg-n50 flex items-center gap-2.5 font-medium transition-colors"
                >
                  <User className="w-4 h-4 text-n500" />
                  My Profile
                </button>
                <button
                  onClick={() => setIsProfileOpen(false)}
                  className="w-full px-4 py-2 text-left text-xs text-n600 hover:text-n900 hover:bg-n50 flex items-center gap-2.5 font-medium transition-colors"
                >
                  <SettingsIcon className="w-4 h-4 text-n500" />
                  Settings
                </button>
              </div>

              <div className="pt-1 border-t border-n100">
                <button
                  onClick={() => setIsProfileOpen(false)}
                  className="w-full px-4 py-2 text-left text-xs text-danger hover:bg-danger-surface flex items-center gap-2.5 font-semibold transition-colors"
                >
                  <LogOut className="w-4 h-4 text-danger" />
                  Logout
                </button>
              </div>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}
