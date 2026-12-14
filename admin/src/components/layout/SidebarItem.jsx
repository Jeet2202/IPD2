import React from 'react';
import { NavLink } from 'react-router-dom';

export default function SidebarItem({ item, isCollapsed, onItemClick }) {
  const Icon = item.icon;

  return (
    <NavLink
      to={item.path}
      onClick={onItemClick}
      className={({ isActive }) =>
        `group relative flex items-center gap-3 px-3 py-2.5 rounded-xl text-[13px] font-medium transition-colors duration-150 ${
          isActive
            ? 'bg-primary-surface text-primary font-semibold'
            : 'text-n600 hover:text-n900 hover:bg-n100'
        } ${isCollapsed ? 'justify-center px-2' : ''}`
      }
      title={isCollapsed ? item.name : undefined}
    >
      <Icon className={`w-[18px] h-[18px] shrink-0`} />
      {!isCollapsed && (
        <span className="truncate flex-1">{item.name}</span>
      )}
      {!isCollapsed && item.badge && (
        <span className="text-[8px] font-bold px-1.5 py-0.5 rounded-full bg-ai text-white shrink-0">
          {item.badge}
        </span>
      )}

      {/* Tooltip for collapsed desktop view */}
      {isCollapsed && (
        <div className="absolute left-full ml-3 px-2.5 py-1.5 bg-n900 text-white text-[11px] font-medium rounded-md opacity-0 group-hover:opacity-100 pointer-events-none transition-opacity duration-150 z-50 whitespace-nowrap shadow-md">
          {item.name}
        </div>
      )}
    </NavLink>
  );
}
