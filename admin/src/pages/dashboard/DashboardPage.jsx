import React, { useState, useEffect } from 'react';
import {
  Users,
  HardHat,
  ClipboardList,
  BadgeCheck,
  Wrench,
  SearchCheck,
  TrendingUp,
  Activity,
} from 'lucide-react';
import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import { adminService } from '../../services/adminService';

export default function DashboardPage() {
  const [metrics, setMetrics] = useState({
    total_customers: 12,
    verified_workers: 5,
    active_jobs: 8,
    pending_verifications: 0,
  });

  useEffect(() => {
    async function loadMetrics() {
      const data = await adminService.getDashboard();
      if (data && data.metrics) {
        setMetrics(data.metrics);
      }
    }
    loadMetrics();
  }, []);

  return (
    <PageContainer
      title="KaamSetu Admin Dashboard"
      subtitle="Manage customers, workers, services and platform operations."
      action={
        <div className="flex items-center gap-2 bg-white px-3 py-1.5 rounded-xl border border-n200 shadow-xs text-xs font-semibold text-n900">
          <Activity className="w-4 h-4 text-success" />
          <span>Realtime MongoDB Connected</span>
        </div>
      }
    >
      <div className="space-y-6">
        {/* Top Stat Cards Grid */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
          <StatCard
            title="Total Customers"
            value={metrics.total_customers.toLocaleString()}
            change="Live DB"
            changeType="positive"
            description="MongoDB registered accounts"
            icon={Users}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Verified Workers"
            value={metrics.verified_workers.toLocaleString()}
            change="Live DB"
            changeType="positive"
            description="Onboarded professionals"
            icon={HardHat}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
          <StatCard
            title="Active Jobs"
            value={metrics.active_jobs.toLocaleString()}
            change="Live DB"
            changeType="positive"
            description="In progress across city"
            icon={ClipboardList}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Pending Verifications"
            value={metrics.pending_verifications.toLocaleString()}
            change="Action Needed"
            changeType="warning"
            description="KYC documents queued"
            icon={BadgeCheck}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
        </div>

        {/* Platform Core Workflows Overview */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Normal Booking Workflow Card */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="p-2.5 rounded-xl bg-primary-surface text-primary">
                  <Wrench className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-base font-bold text-n900">
                    Normal Booking Workflow
                  </h3>
                  <p className="text-xs text-n500">
                    Standard price catalog & instant booking
                  </p>
                </div>
              </div>
              <span className="px-2.5 py-1 rounded-lg bg-primary-surface text-primary text-xs font-bold">
                Catalog Based
              </span>
            </div>
            <p className="text-xs text-n600 leading-relaxed">
              Customers select standard tasks (e.g. MCB Replacement, Tap Leakage).
              Market price guide is automatically applied with optional surge percentage options (+30%, +50%).
            </p>
            <div className="pt-2 flex items-center justify-between text-xs text-n500 font-semibold border-t border-n100">
              <span>Active Catalog Services: 120+</span>
              <span className="text-primary">Auto-Matched Pros</span>
            </div>
          </div>

          {/* Inspection Workflow Card */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="p-2.5 rounded-xl bg-info-surface text-sky">
                  <SearchCheck className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-base font-bold text-n900">
                    Inspection Workflow
                  </h3>
                  <p className="text-xs text-n500">
                    Home diagnosis & custom quotation approval
                  </p>
                </div>
              </div>
              <span className="px-2.5 py-1 rounded-lg bg-info-surface text-sky text-xs font-bold">
                Diagnosis Based
              </span>
            </div>
            <p className="text-xs text-n600 leading-relaxed">
              Customers pay a visiting charge (₹99) for unknown issues. Verified inspector visits site, uploads diagnosis report, and submits custom quotation subject to Admin market tolerance audit.
            </p>
            <div className="pt-2 flex items-center justify-between text-xs text-n500 font-semibold border-t border-n100">
              <span>Visiting Charge: ₹99</span>
              <span className="text-sky">Tolerance Guard On</span>
            </div>
          </div>
        </div>

        {/* Quick System Summary */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-center justify-between gap-4">
          <div className="flex items-center gap-4">
            <div className="p-3 rounded-xl bg-n50 border border-n200 text-n900">
              <TrendingUp className="w-6 h-6 text-primary" />
            </div>
            <div>
              <h4 className="text-sm font-bold text-n900">
                Platform Architecture Ready
              </h4>
              <p className="text-xs text-n500 mt-0.5">
                Admin dashboard setup (Steps 1–5) complete. Sidebar navigation & shell ready for upcoming modules.
              </p>
            </div>
          </div>
          <span className="px-4 py-2 bg-primary text-white text-xs font-bold rounded-xl shadow-xs shrink-0">
            Frontend Shell Configured
          </span>
        </div>
      </div>
    </PageContainer>
  );
}
