import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import {
  Users,
  HardHat,
  ClipboardList,
  BadgeCheck,
  RotateCw,
  Calendar,
  AlertTriangle,
  ArrowRight,
  TrendingUp,
  Briefcase,
  SearchCheck,
  MessageSquareWarning,
  CheckCircle2,
} from 'lucide-react';
import {
  AreaChart,
  Area,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from 'recharts';
import ChartTooltip, { CHART_CURSOR } from '../../components/charts/ChartTooltip';

import PageContainer from '../../components/layout/PageContainer';
import KpiStrip from '../../components/cards/KpiStrip';
import StatusBadge from '../../components/common/StatusBadge';
import {
  DASHBOARD_STATS,
  WEEKLY_JOB_TRENDS,
  PLATFORM_ACTIVITY,
  PENDING_VERIFICATIONS_SUMMARY,
  RECENT_JOBS,
  ADMIN_ATTENTION_ITEMS,
} from '../../data/dashboardData';

export default function Dashboard() {
  const [dateRange, setDateRange] = useState('Last 7 Days');
  const [isRefreshing, setIsRefreshing] = useState(false);

  const handleRefresh = () => {
    setIsRefreshing(true);
    setTimeout(() => setIsRefreshing(false), 600);
  };

  return (
    <PageContainer
      title="Dashboard"
      subtitle="Monitor KaamSetu platform activity and operations."
      action={
        <div className="flex items-center gap-3">
          {/* Date Range Selector */}
          <div className="relative">
            <div className="flex items-center gap-2 bg-white px-3 py-2 rounded-xl border border-n200 shadow-xs text-xs font-semibold text-n900">
              <Calendar className="w-4 h-4 text-n500" />
              <select
                value={dateRange}
                onChange={(e) => setDateRange(e.target.value)}
                className="bg-transparent focus:outline-none cursor-pointer pr-1"
              >
                <option value="Today">Today</option>
                <option value="Last 7 Days">Last 7 Days</option>
                <option value="Last 30 Days">Last 30 Days</option>
                <option value="This Month">This Month</option>
              </select>
            </div>
          </div>

          {/* Refresh Button */}
          <button
            onClick={handleRefresh}
            className="p-2 bg-white hover:bg-n50 text-n500 hover:text-n900 rounded-xl border border-n200 shadow-xs transition-colors"
            title="Refresh Data"
            aria-label="Refresh Dashboard Data"
          >
            <RotateCw
              className={`w-4 h-4 ${isRefreshing ? 'animate-spin text-primary' : ''}`}
            />
          </button>
        </div>
      }
    >
      <div className="space-y-6">
        {/* ── Headline KPIs (one calm card, not four icon tiles) ─────── */}
        <KpiStrip
          items={[
            { label: 'Total customers', value: DASHBOARD_STATS.totalCustomers.toLocaleString(), delta: '12.5%', tone: 'positive', note: 'vs last month', icon: Users, to: '/admin/customers' },
            { label: 'Verified workers', value: DASHBOARD_STATS.verifiedWorkers.toLocaleString(), delta: '8.2%', tone: 'positive', note: 'vs last month', icon: HardHat, to: '/admin/workers' },
            { label: 'Active jobs', value: DASHBOARD_STATS.activeJobs.toLocaleString(), delta: '15.4%', tone: 'positive', note: 'vs last week', icon: ClipboardList, to: '/admin/jobs' },
            { label: 'Pending verifications', value: DASHBOARD_STATS.pendingVerifications.toLocaleString(), delta: 'Review', tone: 'warning', note: 'in queue', icon: BadgeCheck, to: '/admin/verifications' },
          ]}
        />

        {/* ── Today at a glance ──────────────────────────────────────── */}
        <KpiStrip
          size="sm"
          items={[
            { label: "Today's jobs", value: DASHBOARD_STATS.todaysJobs, icon: Briefcase },
            { label: 'Inspection requests', value: DASHBOARD_STATS.inspectionRequests, icon: SearchCheck },
            { label: 'Pending complaints', value: DASHBOARD_STATS.pendingComplaints, icon: MessageSquareWarning },
            { label: 'Completed today', value: DASHBOARD_STATS.completedJobsToday, icon: CheckCircle2 },
          ]}
        />

        {/* ── Charts Grid ───────────────────────────────────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Job Overview Chart (2 Columns) */}
          <div className="lg:col-span-2 bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-base font-bold text-n900">
                  Weekly Job Overview
                </h3>
                <p className="text-xs text-n500">
                  Normal Jobs vs Inspection Requests
                </p>
              </div>
              <div className="flex items-center gap-2 text-xs font-semibold">
                <span className="inline-flex items-center gap-1 text-primary">
                  <span className="w-2.5 h-2.5 rounded-full bg-primary" /> Normal
                </span>
                <span className="inline-flex items-center gap-1 text-sky ml-2">
                  <span className="w-2.5 h-2.5 rounded-full bg-sky" /> Inspection
                </span>
              </div>
            </div>

            <div className="h-72 w-full pt-2">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={WEEKLY_JOB_TRENDS} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
                  <defs>
                    <linearGradient id="colorNormal" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#0B5CFF" stopOpacity={0.14} />
                      <stop offset="95%" stopColor="#0B5CFF" stopOpacity={0} />
                    </linearGradient>
                    <linearGradient id="colorInspection" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="#2FA8FF" stopOpacity={0.14} />
                      <stop offset="95%" stopColor="#2FA8FF" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid vertical={false} stroke="#EFEFEF" />
                  <XAxis dataKey="day" stroke="#9B9B9B" fontSize={11} tickLine={false} axisLine={false} />
                  <YAxis stroke="#9B9B9B" fontSize={11} tickLine={false} axisLine={false} />
                  <Tooltip content={<ChartTooltip />} cursor={CHART_CURSOR}
                    />
                  <Area
                    type="monotone"
                    dataKey="normalJobs"
                    name="Normal Jobs"
                    stroke="#0B5CFF"
                    strokeWidth={2}
                    fillOpacity={1}
                    fill="url(#colorNormal)"
                  />
                  <Area
                    type="monotone"
                    dataKey="inspectionRequests"
                    name="Inspection Requests"
                    stroke="#2FA8FF"
                    strokeWidth={2}
                    fillOpacity={1}
                    fill="url(#colorInspection)"
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Platform Activity Bar Chart (1 Column) */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div>
              <h3 className="text-base font-bold text-n900">
                Platform Distribution
              </h3>
              <p className="text-xs text-n500">
                Breakdown by operational category
              </p>
            </div>

            <div className="h-72 w-full pt-2">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={PLATFORM_ACTIVITY} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
                  <CartesianGrid vertical={false} stroke="#EFEFEF" />
                  <XAxis dataKey="category" stroke="#9B9B9B" fontSize={10} tickLine={false} axisLine={false} />
                  <YAxis stroke="#9B9B9B" fontSize={11} tickLine={false} axisLine={false} />
                  <Tooltip content={<ChartTooltip />} cursor={CHART_CURSOR}
                    />
                  <Bar dataKey="count" fill="#0B5CFF" radius={[6, 6, 0, 0]} />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>

        {/* ── Tables & Attention Grid ───────────────────────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Pending Verifications (1 Column) */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-base font-bold text-n900">
                  Pending Verifications
                </h3>
                <p className="text-xs text-n500">Worker KYC queued for review</p>
              </div>
              <Link
                to="/admin/verification"
                className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
              >
                <span>View All</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            <div className="space-y-3">
              {PENDING_VERIFICATIONS_SUMMARY.map((item) => (
                <div
                  key={item.id}
                  className="flex items-center justify-between p-3 rounded-xl bg-n50 border border-n200"
                >
                  <div className="space-y-0.5">
                    <p className="text-xs font-bold text-n900">{item.worker}</p>
                    <p className="text-[11px] text-n500">
                      {item.profession} • {item.submitted}
                    </p>
                  </div>
                  <Link
                    to="/admin/verification"
                    className="px-3 py-1 bg-primary hover:bg-primary-dark text-white text-xs font-bold rounded-lg transition-colors shadow-xs"
                  >
                    Review
                  </Link>
                </div>
              ))}
            </div>
          </div>

          {/* Recent Jobs Table (2 Columns) */}
          <div className="lg:col-span-2 bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-base font-bold text-n900">Recent Jobs</h3>
                <p className="text-xs text-n500">Latest live platform transactions</p>
              </div>
              <Link
                to="/admin/jobs"
                className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
              >
                <span>View All Jobs</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="border-b border-n100 text-n400 font-bold">
                    <th className="pb-3 px-2">Job ID</th>
                    <th className="pb-3 px-2">Customer</th>
                    <th className="pb-3 px-2">Service</th>
                    <th className="pb-3 px-2">Type</th>
                    <th className="pb-3 px-2">Amount</th>
                    <th className="pb-3 px-2">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {RECENT_JOBS.map((job) => (
                    <tr key={job.id} className="hover:bg-n50 transition-colors">
                      <td className="py-3 px-2 font-bold text-primary">{job.id}</td>
                      <td className="py-3 px-2 font-semibold">{job.customer}</td>
                      <td className="py-3 px-2 text-n600">{job.service}</td>
                      <td className="py-3 px-2">
                        <span
                          className={`px-2 py-0.5 rounded-md text-[11px] font-bold ${
                            job.type === 'Inspection'
                              ? 'bg-info-surface text-sky'
                              : 'bg-n100 text-n600'
                          }`}
                        >
                          {job.type}
                        </span>
                      </td>
                      <td className="py-3 px-2 font-bold">{job.amount}</td>
                      <td className="py-3 px-2">
                        <StatusBadge status={job.status} type="job" />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* ── Alerts / Needs Attention Card ─────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <div className="flex items-center gap-2">
            <AlertTriangle className="w-5 h-5 text-warning" />
            <h3 className="text-base font-bold text-n900">Needs Attention</h3>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {ADMIN_ATTENTION_ITEMS.map((item) => (
              <div
                key={item.id}
                className="p-3.5 rounded-xl bg-n50 border border-n200 flex items-center justify-between hover:border-n300 transition-colors"
              >
                <div className="flex items-center gap-3">
                  <div
                    className={`w-2 h-2 rounded-full ${
                      item.type === 'danger'
                        ? 'bg-danger'
                        : item.type === 'warning'
                        ? 'bg-warning'
                        : 'bg-primary'
                    }`}
                  />
                  <span className="text-xs font-bold text-n900">{item.title}</span>
                </div>
                <Link
                  to={item.link}
                  className="text-xs font-bold text-primary hover:underline shrink-0 ml-2"
                >
                  View
                </Link>
              </div>
            ))}
          </div>
        </div>
      </div>
    </PageContainer>
  );
}
