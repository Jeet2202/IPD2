import React from 'react';
import { Link } from 'react-router-dom';
import {
  IndianRupee,
  TrendingUp,
  Wallet,
  RotateCcw,
  CheckCircle2,
  Clock,
  XCircle,
  AlertTriangle,
  ArrowRight,
} from 'lucide-react';
import {
  AreaChart,
  Area,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  Legend,
} from 'recharts';
import ChartTooltip, { CHART_CURSOR } from '../../components/charts/ChartTooltip';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import {
  PAYMENTS_SUMMARY,
  PAYMENT_VOLUME_CHART,
  PAYMENT_SOURCE_BREAKDOWN,
  RECENT_TRANSACTIONS_PREVIEW,
  PENDING_PAYOUTS_PREVIEW,
  ATTENTION_REQUIRED,
} from '../../data/payments';

const fmt = (v) => `₹${Number(v).toLocaleString('en-IN')}`;

export default function PaymentsDashboard() {
  return (
    <PageContainer
      title="Payments"
      subtitle="Monitor customer payments, worker payouts, refunds and platform revenue."
    >
      <div className="space-y-6">
        {/* ── Primary Financial Stat Cards ──────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard title="Total Payment Volume" value={fmt(PAYMENTS_SUMMARY.totalVolume)} change="+18.2%" changeType="positive" description="This month" icon={IndianRupee} iconBg="bg-primary-surface" iconColor="text-primary" />
          <StatCard title="Platform Revenue" value={fmt(PAYMENTS_SUMMARY.platformRevenue)} change="+12.5%" changeType="positive" description="Commission earned" icon={TrendingUp} iconBg="bg-success-surface" iconColor="text-success" />
          <StatCard title="Pending Payouts" value={fmt(PAYMENTS_SUMMARY.pendingPayouts)} change="14 workers" changeType="warning" description="Settlement queue" icon={Wallet} iconBg="bg-warning-surface" iconColor="text-warning" />
          <StatCard title="Refunds" value={fmt(PAYMENTS_SUMMARY.refunds)} change="8 cases" changeType="danger" description="Refunded this month" icon={RotateCcw} iconBg="bg-danger-surface" iconColor="text-danger" />
        </div>

        {/* ── Secondary Status Cards ───────────────────────────────── */}
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Successful Payments</p>
            <p className="text-xl font-bold text-success mt-1">{PAYMENTS_SUMMARY.successfulPayments}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Pending Payments</p>
            <p className="text-xl font-bold text-warning mt-1">{PAYMENTS_SUMMARY.pendingPayments}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Failed Payments</p>
            <p className="text-xl font-bold text-danger mt-1">{PAYMENTS_SUMMARY.failedPayments}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Refunded</p>
            <p className="text-xl font-bold text-sky mt-1">{PAYMENTS_SUMMARY.refundedPayments}</p>
          </div>
        </div>

        {/* ── Payment Volume Trend Chart ────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs">
          <h3 className="text-base font-bold text-n900 mb-4">Payment Volume Trend (Last 7 Days)</h3>
          <ResponsiveContainer width="100%" height={280}>
            <AreaChart data={PAYMENT_VOLUME_CHART}>
              <defs>
                <linearGradient id="fillCust" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#0B5CFF" stopOpacity={0.15} />
                  <stop offset="95%" stopColor="#0B5CFF" stopOpacity={0} />
                </linearGradient>
                <linearGradient id="fillPay" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#16A34A" stopOpacity={0.15} />
                  <stop offset="95%" stopColor="#16A34A" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid vertical={false} stroke="#EFEFEF" />
              <XAxis dataKey="date" tick={{ fontSize: 11, fill: '#6A6A6A' }} />
              <YAxis tick={{ fontSize: 11, fill: '#6A6A6A' }} tickFormatter={(v) => `₹${(v / 1000).toFixed(0)}k`} />
              <Tooltip content={<ChartTooltip />} cursor={CHART_CURSOR} formatter={(v) => fmt(v)} />
              <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize: 11 }} />
              <Area type="monotone" dataKey="customerPayments" name="Customer Payments" stroke="#0B5CFF" fill="url(#fillCust)" strokeWidth={2} />
              <Area type="monotone" dataKey="workerPayouts" name="Worker Payouts" stroke="#16A34A" fill="url(#fillPay)" strokeWidth={2} />
              <Area type="monotone" dataKey="refunds" name="Refunds" stroke="#EF4444" fill="none" strokeWidth={1.5} strokeDasharray="4 4" />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* ── Payment Source Breakdown ──────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900">Payment Source Breakdown</h3>
          <div className="space-y-3">
            {PAYMENT_SOURCE_BREAKDOWN.map((s) => (
              <div key={s.source} className="space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-n900">{s.source}</span>
                  <span className="font-bold text-primary">{fmt(s.amount)} ({s.percentage}%)</span>
                </div>
                <div className="w-full bg-n100 h-2.5 rounded-full overflow-hidden">
                  <div className="h-full bg-primary rounded-full" style={{ width: `${s.percentage}%` }} />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* ── Recent Transactions + Pending Payouts Grid ───────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Recent Transactions */}
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="p-4 border-b border-n100 flex items-center justify-between">
              <h3 className="text-base font-bold text-n900">Recent Transactions</h3>
              <Link to="/admin/transactions" className="text-xs font-bold text-primary hover:underline flex items-center gap-1">View All <ArrowRight className="w-3.5 h-3.5" /></Link>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <tbody className="divide-y divide-n100">
                  {RECENT_TRANSACTIONS_PREVIEW.map((t) => (
                    <tr key={t.id} className="hover:bg-n50">
                      <td className="py-3 px-4 font-bold text-primary">{t.id}</td>
                      <td className="py-3 px-4 font-semibold text-n900">{t.customerName}</td>
                      <td className="py-3 px-4 font-bold">{fmt(t.amount)}</td>
                      <td className="py-3 px-4">
                        <span className={`px-2 py-0.5 rounded-md text-[11px] font-bold ${t.status === 'Successful' ? 'bg-success-surface text-success' : 'bg-warning-surface text-warning'}`}>{t.status}</span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Pending Payouts */}
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="p-4 border-b border-n100 flex items-center justify-between">
              <h3 className="text-base font-bold text-n900">Pending Worker Payouts</h3>
              <Link to="/admin/payouts" className="text-xs font-bold text-primary hover:underline flex items-center gap-1">View All <ArrowRight className="w-3.5 h-3.5" /></Link>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <tbody className="divide-y divide-n100">
                  {PENDING_PAYOUTS_PREVIEW.map((p, idx) => (
                    <tr key={idx} className="hover:bg-n50">
                      <td className="py-3 px-4 font-bold text-n900">{p.workerName}</td>
                      <td className="py-3 px-4 font-bold text-primary">{fmt(p.amount)}</td>
                      <td className="py-3 px-4 text-n500">{p.jobs} jobs</td>
                      <td className="py-3 px-4">
                        <span className={`px-2 py-0.5 rounded-md text-[11px] font-bold ${p.status === 'Processing' ? 'bg-info-surface text-sky' : 'bg-warning-surface text-warning'}`}>{p.status}</span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* ── Attention Required Card ──────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs">
          <h3 className="text-base font-bold text-n900 mb-4">Attention Required</h3>
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-4 text-xs">
            <div className="p-3 rounded-xl bg-danger-surface border border-danger-border text-center">
              <p className="text-2xl font-bold text-danger">{ATTENTION_REQUIRED.failedPayments}</p>
              <p className="font-bold text-danger">Failed Payments</p>
            </div>
            <div className="p-3 rounded-xl bg-warning-surface border border-warning-border text-center">
              <p className="text-2xl font-bold text-warning">{ATTENTION_REQUIRED.refundPending}</p>
              <p className="font-bold text-warning">Refunds Pending</p>
            </div>
            <div className="p-3 rounded-xl bg-danger-surface border border-danger-border text-center">
              <p className="text-2xl font-bold text-danger">{ATTENTION_REQUIRED.payoutFailed}</p>
              <p className="font-bold text-danger">Payout Failed</p>
            </div>
            <div className="p-3 rounded-xl bg-orange-surface border border-orange-border text-center">
              <p className="text-2xl font-bold text-orange">{ATTENTION_REQUIRED.paymentDisputes}</p>
              <p className="font-bold text-orange">Payment Disputes</p>
            </div>
          </div>
        </div>
      </div>
    </PageContainer>
  );
}
