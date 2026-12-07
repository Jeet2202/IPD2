import React from 'react';
import { ChevronLeft, ChevronRight, X } from 'lucide-react';
import { AllyLogo } from '../brand/AllyLogo';
import { NAVIGATION_ITEMS } from '../../constants/navigation';
import SidebarItem from './SidebarItem';

export default function Sidebar({
  isCollapsed,
  onToggleCollapse,
  isMobileOpen,
  onCloseMobile,
}) {
  return (
    <>
      {/* Mobile Backdrop Overlay */}
      {isMobileOpen && (
        <div
          className="fixed inset-0 bg-n900/50 backdrop-blur-xs z-40 lg:hidden transition-opacity duration-300"
          onClick={onCloseMobile}
          aria-hidden="true"
        />
      )}

      {/* Sidebar Container */}
      <aside
        className={`fixed top-0 bottom-0 left-0 z-50 bg-white border-r border-n200 flex flex-col transition-all duration-300 ease-in-out ${
          isCollapsed ? 'w-20' : 'w-64'
        } ${
          isMobileOpen
            ? 'translate-x-0 w-64'
            : '-translate-x-full lg:translate-x-0'
        }`}
      >
        {/* Sidebar Header */}
        <div className="h-16 border-b border-n100 flex items-center justify-between px-4 shrink-0">
          <AllyLogo
            size={36}
            wordmark
            subtitle="Admin console"
            collapsed={isCollapsed && !isMobileOpen}
          />

          {/* Mobile Close Button */}
          <button
            onClick={onCloseMobile}
            className="p-1.5 rounded-lg text-n500 hover:text-n900 hover:bg-n100 lg:hidden"
            aria-label="Close sidebar"
          >
            <X className="w-5 h-5" />
          </button>

          {/* Desktop Collapse Button */}
          <button
            onClick={onToggleCollapse}
            className="hidden lg:flex p-1.5 rounded-lg text-n500 hover:text-n900 hover:bg-n100 transition-colors outline-none focus-visible:ring-2 focus-visible:ring-primary/30"
            aria-label={isCollapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          >
            {isCollapsed ? (
              <ChevronRight className="w-4 h-4" />
            ) : (
              <ChevronLeft className="w-4 h-4" />
            )}
          </button>
        </div>

        {/* Sidebar Navigation Items */}
        <div className="flex-1 overflow-y-auto px-3 py-4 space-y-6">
          {NAVIGATION_ITEMS.map((group, idx) => (
            <div key={idx} className="space-y-1">
              {(!isCollapsed || isMobileOpen) && (
                <h3 className="px-3 text-[11px] font-medium text-n400 mb-1.5 capitalize">
                  {group.section.toLowerCase()}
                </h3>
              )}
              {group.items.map((item) => (
                <SidebarItem
                  key={item.path}
                  item={item}
                  isCollapsed={isCollapsed && !isMobileOpen}
                  onItemClick={onCloseMobile}
                />
              ))}
            </div>
          ))}
        </div>

        {/* Sidebar Footer */}
        <div className="p-3 border-t border-n100 shrink-0">
          <div
            className={`flex items-center gap-3 p-2 rounded-xl bg-n50 border border-n200/60 ${
              isCollapsed && !isMobileOpen ? 'justify-center p-2' : ''
            }`}
          >
            <div className="w-2.5 h-2.5 rounded-full bg-success shrink-0" />
            {(!isCollapsed || isMobileOpen) && (
              <div className="flex flex-col truncate">
                <span className="text-[11px] font-bold text-n900">
                  System Live
                </span>
                <span className="text-[11px] text-n500">v1.0.0 Stable</span>
              </div>
            )}
          </div>
        </div>
      </aside>
    </>
  );
}
