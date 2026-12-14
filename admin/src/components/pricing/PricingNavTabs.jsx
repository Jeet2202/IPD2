import React from 'react';
import { NavLink } from 'react-router-dom';
import { IndianRupee, Home, TrendingUp, ShieldAlert } from 'lucide-react';

export default function PricingNavTabs() {
  const navTabs = [
    {
      name: 'Market Price Guide',
      path: '/admin/pricing',
      exact: true,
      icon: IndianRupee,
    },
    {
      name: 'Visiting Charges',
      path: '/admin/pricing/visiting-charges',
      icon: Home,
    },
    {
      name: 'Customer Price Options',
      path: '/admin/pricing/price-increase',
      icon: TrendingUp,
    },
    {
      name: 'Price Tolerance Rules',
      path: '/admin/pricing/tolerance',
      icon: ShieldAlert,
    },
  ];

  return (
    <div className="bg-white rounded-xl border border-n200 p-1.5 shadow-xs mb-6 overflow-x-auto">
      <div className="flex items-center gap-1.5 min-w-max">
        {navTabs.map((tab) => {
          const Icon = tab.icon;
          return (
            <NavLink
              key={tab.path}
              to={tab.path}
              end={tab.exact}
              className={({ isActive }) =>
                `flex items-center gap-2 px-4 py-2 rounded-xl text-xs font-bold transition-all duration-150 ${
                  isActive
                    ? 'bg-primary-surface text-primary font-semibold'
                    : 'text-n500 hover:text-n900 hover:bg-n50'
                }`
              }
            >
              <Icon className="w-4 h-4" />
              <span>{tab.name}</span>
            </NavLink>
          );
        })}
      </div>
    </div>
  );
}
