import React, { useState } from 'react';
import {
  IndianRupee,
  TrendingUp,
  Wallet,
  RotateCcw,
  Edit,
  X,
  AlertTriangle,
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
  ResponsiveContainer,
  Legend,
} from 'recharts';
import ChartTooltip, { CHART_CURSOR } from '../../components/charts/ChartTooltip';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import {
  REVENUE_SUMMARY,
  REVENUE_TREND_CHART,
  REVENUE_BY_SOURCE,
  REVENUE_BY_CATEGORY,
  REVENUE_TRANSACTIONS,
} from '../../data/revenue';
import { COMMISSION_RULES } from '../../data/commissionRules';

const fmt = (v) => `₹${Number(v).toLocaleString('en-IN')}`;

export default function Revenue() {
  const [commissionRules, setCommissionRules] = useState(COMMISSION_RULES);
  const [editModal, setEditModal] = useState(null); // { scope, commissionType, commissionValue, effectiveFrom, status }
  const [editErrors, setEditErrors] = useState({});

  const openEditModal = (scope, initial = {}) => {
    setEditModal({
      scope,
      commissionType: initial.commissionType || 'Percentage',
      commissionValue: initial.commissionValue ?? '',
      effectiveFrom: initial.effectiveFrom || '2026-08-01',
      status: initial.status || 'Active',
      categoryId: initial.id || null,
    });
    setEditErrors({});
  };

  const validateAndSave = () => {
    const errors = {};
    const val = parseFloat(editModal.commissionValue);
    if (isNaN(val) || val < 0) errors.commissionValue = 'Value must be ≥ 0';
    if (editModal.commissionType === 'Percentage' && val > 100) errors.commissionValue = 'Percentage must be 0–100';
    if (Object.keys(errors).length > 0) { setEditErrors(errors); return; }
    // Frontend state only
    if (editModal.scope === 'Global') {
      setCommissionRules((prev) => ({
        ...prev,
        globalDefault: { ...prev.globalDefault, commissionType: editModal.commissionType, commissionValue: val },
      }));
    } else if (editModal.scope === 'Inspection Visit') {
      setCommissionRules((prev) => ({
        ...prev,
        inspectionVisitCommission: {
          ...prev.inspectionVisitCommission,
          platformShare: editModal.commissionType === 'Percentage' ? Math.round(prev.inspectionVisitCommission.visitingCharge * val / 100) : val,
          workerShare: editModal.commissionType === 'Percentage' ? prev.inspectionVisitCommission.visitingCharge - Math.round(prev.inspectionVisitCommission.visitingCharge * val / 100) : prev.inspectionVisitCommission.visitingCharge - val,
        },
      }));
    } else if (editModal.categoryId) {
      setCommissionRules((prev) => ({
        ...prev,
        categoryRules: prev.categoryRules.map((c) => c.id === editModal.categoryId ? { ...c, commissionType: editModal.commissionType, commissionValue: val, status: editModal.status } : c),
      }));
    }
    setEditModal(null);
  };

  return (
    <PageContainer title="Revenue & Commission" subtitle="Monitor platform earnings, service fees and professional commission.">
      <div className="space-y-6">
        {/* Primary Revenue Cards */}
        <div className="grid grid-cols-2 lg:grid-cols-5 gap-4">
          <StatCard title="Gross Transaction Value" value={fmt(REVENUE_SUMMARY.grossTransactionValue)} change="+18%" changeType="positive" icon={IndianRupee} iconBg="bg-primary-surface" iconColor="text-primary" />
          <StatCard title="Platform Revenue" value={fmt(REVENUE_SUMMARY.platformRevenue)} change="+12%" changeType="positive" icon={TrendingUp} iconBg="bg-success-surface" iconColor="text-success" />
          <StatCard title="Worker Earnings" value={fmt(REVENUE_SUMMARY.workerEarnings)} change="89.9% of GTV" changeType="positive" icon={Wallet} iconBg="bg-info-surface" iconColor="text-sky" />
          <StatCard title="Refunded Amount" value={fmt(REVENUE_SUMMARY.refundedAmount)} change="8 cases" changeType="danger" icon={RotateCcw} iconBg="bg-danger-surface" iconColor="text-danger" />
          <StatCard title="Net Platform Revenue" value={fmt(REVENUE_SUMMARY.netPlatformRevenue)} change="After refunds" changeType="positive" icon={TrendingUp} iconBg="bg-purple-surface" iconColor="text-purple" />
        </div>

        {/* Revenue Trend Chart */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs">
          <h3 className="text-base font-bold text-n900 mb-4">Revenue Trend (Last 7 Days)</h3>
          <ResponsiveContainer width="100%" height={280}>
            <AreaChart data={REVENUE_TREND_CHART}>
              <defs>
                <linearGradient id="fillGross" x1="0" y1="0" x2="0" y2="1"><stop offset="5%" stopColor="#0B5CFF" stopOpacity={0.1} /><stop offset="95%" stopColor="#0B5CFF" stopOpacity={0} /></linearGradient>
                <linearGradient id="fillRevenue" x1="0" y1="0" x2="0" y2="1"><stop offset="5%" stopColor="#16A34A" stopOpacity={0.15} /><stop offset="95%" stopColor="#16A34A" stopOpacity={0} /></linearGradient>
              </defs>
              <CartesianGrid vertical={false} stroke="#EFEFEF" />
              <XAxis dataKey="date" tick={{ fontSize: 11, fill: '#6A6A6A' }} />
              <YAxis tick={{ fontSize: 11, fill: '#6A6A6A' }} tickFormatter={(v) => `₹${(v / 1000).toFixed(0)}k`} />
              <Tooltip content={<ChartTooltip />} cursor={CHART_CURSOR} formatter={(v) => fmt(v)} />
              <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize: 11 }} />
              <Area type="monotone" dataKey="gross" name="Gross Transaction Value" stroke="#0B5CFF" fill="url(#fillGross)" strokeWidth={2} />
              <Area type="monotone" dataKey="platformRevenue" name="Platform Revenue" stroke="#16A34A" fill="url(#fillRevenue)" strokeWidth={2} />
              <Area type="monotone" dataKey="workerEarnings" name="Worker Earnings" stroke="#2FA8FF" fill="none" strokeWidth={1.5} strokeDasharray="4 4" />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Revenue By Source & By Category Grid */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* By Source */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <h3 className="text-base font-bold text-n900">Revenue by Source</h3>
            <div className="space-y-3">
              {REVENUE_BY_SOURCE.map((s) => (
                <div key={s.source} className="p-3 rounded-xl bg-n50 border border-n200 flex items-center justify-between text-xs">
                  <div>
                    <p className="font-bold text-n900">{s.source}</p>
                    <p className="text-[11px] text-n500">Gross: {fmt(s.gross)}</p>
                  </div>
                  <div className="text-right">
                    <p className="font-bold text-success">{fmt(s.platformShare)}</p>
                    <p className="text-[11px] text-n500">Worker: {fmt(s.workerShare)}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>

          {/* By Category */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs">
            <h3 className="text-base font-bold text-n900 mb-4">Revenue by Category</h3>
            <ResponsiveContainer width="100%" height={220}>
              <BarChart data={REVENUE_BY_CATEGORY} layout="vertical">
                <CartesianGrid vertical={false} stroke="#EFEFEF" />
                <XAxis type="number" tick={{ fontSize: 10, fill: '#6A6A6A' }} tickFormatter={(v) => `₹${(v / 1000).toFixed(0)}k`} />
                <YAxis type="category" dataKey="category" tick={{ fontSize: 10, fill: '#222222', fontWeight: 700 }} width={110} />
                <Tooltip content={<ChartTooltip />} cursor={CHART_CURSOR} formatter={(v) => fmt(v)} />
                <Bar dataKey="gross" name="Gross" fill="#0B5CFF" radius={[0, 4, 4, 0]} barSize={16} />
                <Bar dataKey="platformShare" name="Platform Share" fill="#16A34A" radius={[0, 4, 4, 0]} barSize={16} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Commission Configuration Preview */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-base font-bold text-n900">Platform Commission Configuration</h3>
              <p className="text-[11px] text-warning font-bold mt-0.5 flex items-center gap-1"><AlertTriangle className="w-3 h-3" /> Demo Configuration — Not final business policy</p>
            </div>
          </div>

          {/* Global Default Card */}
          <div className="p-4 rounded-xl bg-primary-surface border border-primary-border flex items-center justify-between">
            <div className="text-xs">
              <p className="font-bold text-primary">Default Commission</p>
              <p className="text-2xl font-bold text-n900 mt-1">{commissionRules.globalDefault.commissionValue}%</p>
              <p className="text-n500">{commissionRules.globalDefault.commissionType} — Effective from {commissionRules.globalDefault.effectiveFrom}</p>
            </div>
            <button onClick={() => openEditModal('Global', commissionRules.globalDefault)} className="p-2 bg-white rounded-xl text-primary hover:bg-primary-surface border border-primary-border"><Edit className="w-4 h-4" /></button>
          </div>

          {/* Category-Specific Rules */}
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                  <th className="py-3 px-4">Category</th>
                  <th className="py-3 px-4">Commission Type</th>
                  <th className="py-3 px-4">Value</th>
                  <th className="py-3 px-4">Status</th>
                  <th className="py-3 px-4">Last Updated</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-n100 font-medium text-n900">
                {commissionRules.categoryRules.map((c) => (
                  <tr key={c.id} className="hover:bg-n50">
                    <td className="py-3 px-4 font-bold">{c.category}</td>
                    <td className="py-3 px-4 text-n500">{c.commissionType}</td>
                    <td className="py-3 px-4 font-bold">{c.commissionType === 'Percentage' ? `${c.commissionValue}%` : fmt(c.commissionValue)}</td>
                    <td className="py-3 px-4"><span className="px-2 py-0.5 rounded-md text-[11px] font-bold bg-success-surface text-success">{c.status}</span></td>
                    <td className="py-3 px-4 text-n500">{c.updatedAt}</td>
                    <td className="py-3 px-4 text-right"><button onClick={() => openEditModal(c.category, c)} className="p-1.5 rounded-lg text-primary hover:bg-primary-surface"><Edit className="w-4 h-4" /></button></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Inspection Visiting Charge Commission */}
          <div className="p-4 rounded-xl bg-warning-surface border border-warning-border flex items-center justify-between">
            <div className="text-xs space-y-1">
              <p className="font-bold text-warning">Inspection Visiting Charge Commission</p>
              <p className="text-[11px] text-warning-deep flex items-center gap-1"><AlertTriangle className="w-3 h-3" /> Demo values</p>
              <div className="flex items-center gap-4 mt-1">
                <span className="font-bold text-n900">Visiting Charge: {fmt(commissionRules.inspectionVisitCommission.visitingCharge)}</span>
                <span className="font-bold text-success">Worker Share: {fmt(commissionRules.inspectionVisitCommission.workerShare)}</span>
                <span className="font-bold text-primary">Platform Share: {fmt(commissionRules.inspectionVisitCommission.platformShare)}</span>
              </div>
            </div>
            <button onClick={() => openEditModal('Inspection Visit', { commissionType: 'Fixed', commissionValue: commissionRules.inspectionVisitCommission.platformShare })} className="p-2 bg-white rounded-xl text-warning hover:bg-warning-surface border border-warning-border"><Edit className="w-4 h-4" /></button>
          </div>
        </div>

        {/* Revenue Transactions Table */}
        <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
          <div className="p-4 border-b border-n100">
            <h3 className="text-base font-bold text-n900">Revenue Transactions</h3>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs border-collapse">
              <thead>
                <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                  <th className="py-3 px-4">Date</th>
                  <th className="py-3 px-4">Reference</th>
                  <th className="py-3 px-4">Type</th>
                  <th className="py-3 px-4">Gross Amount</th>
                  <th className="py-3 px-4">Worker Share</th>
                  <th className="py-3 px-4">Platform Share</th>
                  <th className="py-3 px-4">Refund Adj.</th>
                  <th className="py-3 px-4">Net Revenue</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-n100 font-medium text-n900">
                {REVENUE_TRANSACTIONS.map((r, idx) => (
                  <tr key={idx} className="hover:bg-n50">
                    <td className="py-3 px-4 text-n500">{r.date}</td>
                    <td className="py-3 px-4 font-bold text-primary">{r.referenceId}</td>
                    <td className="py-3 px-4">
                      <span className={`px-2 py-0.5 rounded-md text-[11px] font-bold ${r.type === 'Normal Job' ? 'bg-primary-surface text-primary' : r.type === 'Inspection Visit' ? 'bg-info-surface text-sky' : 'bg-purple-surface text-purple'}`}>{r.type}</span>
                    </td>
                    <td className="py-3 px-4 font-bold">{fmt(r.grossAmount)}</td>
                    <td className="py-3 px-4 text-sky font-bold">{fmt(r.workerShare)}</td>
                    <td className="py-3 px-4 text-success font-bold">{fmt(r.platformShare)}</td>
                    <td className="py-3 px-4 text-danger font-bold">{r.refundAdjustment > 0 ? `-${fmt(r.refundAdjustment)}` : '—'}</td>
                    <td className="py-3 px-4 font-bold">{r.netRevenue >= 0 ? fmt(r.netRevenue) : <span className="text-danger">-{fmt(Math.abs(r.netRevenue))}</span>}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Commission Edit Modal */}
      {editModal && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-sm w-full p-6 space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">Edit Commission</h3>
              <button onClick={() => setEditModal(null)} className="text-n400 hover:text-n900"><X className="w-5 h-5" /></button>
            </div>

            <p className="text-[11px] text-warning font-bold flex items-center gap-1"><AlertTriangle className="w-3 h-3" /> Demo Configuration Only</p>

            <div className="space-y-3 text-xs">
              <div>
                <label className="font-bold text-n900">Scope</label>
                <p className="px-3 py-1.5 bg-n50 border border-n200 rounded-xl mt-1 font-semibold">{editModal.scope}</p>
              </div>
              <div>
                <label className="font-bold text-n900">Commission Type</label>
                <select value={editModal.commissionType} onChange={(e) => setEditModal({ ...editModal, commissionType: e.target.value })} className="w-full px-3 py-1.5 bg-n50 border border-n200 rounded-xl mt-1 font-semibold focus:outline-none focus:ring-2 focus:ring-primary/20">
                  <option value="Percentage">Percentage</option>
                  <option value="Fixed">Fixed Amount</option>
                </select>
              </div>
              <div>
                <label className="font-bold text-n900">Value {editModal.commissionType === 'Percentage' ? '(%)' : '(₹)'}</label>
                <input type="number" value={editModal.commissionValue} onChange={(e) => setEditModal({ ...editModal, commissionValue: e.target.value })} className={`w-full px-3 py-1.5 border rounded-xl mt-1 font-semibold focus:outline-none focus:ring-2 ${editErrors.commissionValue ? 'border-danger bg-danger-surface focus:ring-danger/20' : 'border-n200 bg-n50 focus:ring-primary/20'}`} />
                {editErrors.commissionValue && <p className="text-[11px] text-danger font-bold mt-0.5">{editErrors.commissionValue}</p>}
              </div>
              <div>
                <label className="font-bold text-n900">Effective From</label>
                <input type="date" value={editModal.effectiveFrom} onChange={(e) => setEditModal({ ...editModal, effectiveFrom: e.target.value })} className="w-full px-3 py-1.5 bg-n50 border border-n200 rounded-xl mt-1 font-semibold focus:outline-none focus:ring-2 focus:ring-primary/20" />
              </div>
              <div>
                <label className="font-bold text-n900">Status</label>
                <select value={editModal.status} onChange={(e) => setEditModal({ ...editModal, status: e.target.value })} className="w-full px-3 py-1.5 bg-n50 border border-n200 rounded-xl mt-1 font-semibold focus:outline-none focus:ring-2 focus:ring-primary/20">
                  <option value="Active">Active</option>
                  <option value="Inactive">Inactive</option>
                </select>
              </div>
            </div>

            <div className="flex items-center gap-3 pt-2">
              <button onClick={validateAndSave} className="flex-1 px-4 py-2 bg-primary text-white text-xs font-bold rounded-xl hover:bg-primary-dark">Save Configuration</button>
              <button onClick={() => setEditModal(null)} className="flex-1 px-4 py-2 bg-n50 border border-n200 text-xs font-bold rounded-xl hover:bg-n100">Cancel</button>
            </div>
          </div>
        </div>
      )}
    </PageContainer>
  );
}
