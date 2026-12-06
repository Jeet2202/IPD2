import React, { useState, useMemo } from 'react';
import Avatar from '../../components/common/Avatar';
import {
  Search,
  Wallet,
  CheckCircle2,
  Clock,
  XCircle,
  AlertTriangle,
  Eye,
  X,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import { PAYOUTS_DATA } from '../../data/payouts';

const fmt = (v) => `₹${Number(v).toLocaleString('en-IN')}`;

export default function WorkerPayouts() {
  const [payouts, setPayouts] = useState(PAYOUTS_DATA);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [selectedPayout, setSelectedPayout] = useState(null);

  const filtered = useMemo(() => {
    return payouts.filter((p) => {
      const q = searchTerm.toLowerCase();
      const matchSearch = p.id.toLowerCase().includes(q) || p.workerName.toLowerCase().includes(q);
      const matchStatus = statusFilter === 'All' || p.status === statusFilter;
      return matchSearch && matchStatus;
    });
  }, [payouts, searchTerm, statusFilter]);

  return (
    <PageContainer title="Worker Payouts" subtitle="Monitor professional earnings and payout settlements.">
      <div className="space-y-6">
        {/* Summary Cards */}
        <div className="grid grid-cols-2 lg:grid-cols-5 gap-4">
          <StatCard title="Pending Payout" value={fmt(7650)} change="1 worker" changeType="warning" icon={Clock} iconBg="bg-warning-surface" iconColor="text-warning" />
          <StatCard title="Processing" value={fmt(7650)} change="1 active" changeType="positive" icon={Wallet} iconBg="bg-info-surface" iconColor="text-sky" />
          <StatCard title="Paid This Month" value={fmt(11520)} change="1 settled" changeType="positive" icon={CheckCircle2} iconBg="bg-success-surface" iconColor="text-success" />
          <StatCard title="Failed Payouts" value="1" change="Needs Action" changeType="danger" icon={XCircle} iconBg="bg-danger-surface" iconColor="text-danger" />
          <StatCard title="Eligible Workers" value="14" change="Upcoming" changeType="positive" icon={Wallet} iconBg="bg-primary-surface" iconColor="text-primary" />
        </div>

        {/* Search & Filters */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs flex flex-col lg:flex-row items-center justify-between gap-4">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
            <input type="text" value={searchTerm} onChange={(e) => setSearchTerm(e.target.value)} placeholder="Search worker, payout ID or job..." className="w-full pl-10 pr-4 py-2 bg-n50 border border-n200 rounded-xl text-xs text-n900 placeholder-n400 focus:outline-none focus:ring-2 focus:ring-primary/20" />
          </div>
          <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
            <span className="text-n500 font-semibold">Status:</span>
            <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer">
              <option value="All">All Statuses</option>
              <option value="Processing">Processing</option>
              <option value="Paid">Paid</option>
              <option value="Failed">Failed</option>
            </select>
          </div>
        </div>

        {/* Payouts Table */}
        {filtered.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Payout ID</th>
                    <th className="py-3.5 px-4">Worker</th>
                    <th className="py-3.5 px-4">Period</th>
                    <th className="py-3.5 px-4">Gross Earnings</th>
                    <th className="py-3.5 px-4">Platform Fee</th>
                    <th className="py-3.5 px-4">Adjustments</th>
                    <th className="py-3.5 px-4">Net Payout</th>
                    <th className="py-3.5 px-4">Method</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filtered.map((p) => (
                    <tr key={p.id} className={`transition-colors ${p.status === 'Failed' ? 'bg-danger-surface/40 hover:bg-danger-surface/80' : 'hover:bg-n50'}`}>
                      <td className="py-3.5 px-4 font-bold text-primary">{p.id}</td>
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-2">
                          <Avatar src={p.workerPhoto} name={p.workerName} className="w-7 h-7 rounded-lg object-cover ring-1 ring-n200" />
                          <div>
                            <p className="font-bold text-n900">{p.workerName}</p>
                            <p className="text-[11px] text-n500">{p.profession}</p>
                          </div>
                        </div>
                      </td>
                      <td className="py-3.5 px-4 text-n600">{p.period}</td>
                      <td className="py-3.5 px-4 font-bold">{fmt(p.grossEarnings)}</td>
                      <td className="py-3.5 px-4 text-n500">-{fmt(p.platformFee)}</td>
                      <td className="py-3.5 px-4 text-n500">{p.refundAdjustments > 0 ? `-${fmt(p.refundAdjustments)}` : '—'}</td>
                      <td className="py-3.5 px-4 font-bold text-success">{fmt(p.netPayout)}</td>
                      <td className="py-3.5 px-4 text-n600 text-[11px]">{p.payoutMethod}</td>
                      <td className="py-3.5 px-4">
                        <span className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${p.status === 'Paid' ? 'bg-success-surface text-success' : p.status === 'Failed' ? 'bg-danger-surface text-danger' : 'bg-info-surface text-sky'}`}>{p.status}</span>
                      </td>
                      <td className="py-3.5 px-4 text-right">
                        <button onClick={() => setSelectedPayout(p)} className="p-1.5 rounded-lg text-primary hover:bg-primary-surface font-bold text-xs flex items-center gap-1"><Eye className="w-4 h-4" /><span>Details</span></button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ) : (
          <EmptyState title="No payouts found" />
        )}
      </div>

      {/* Payout Details Modal */}
      {selectedPayout && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-lg w-full p-6 space-y-4 max-h-[90vh] overflow-y-auto">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">Payout Details ({selectedPayout.id})</h3>
              <button onClick={() => setSelectedPayout(null)} className="text-n400 hover:text-n900"><X className="w-5 h-5" /></button>
            </div>

            {/* Financial Summary */}
            <div className="grid grid-cols-2 gap-3 text-xs">
              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="text-n500 font-bold">Gross Earnings</p>
                <p className="text-lg font-bold text-n900">{fmt(selectedPayout.grossEarnings)}</p>
              </div>
              <div className="p-3 rounded-xl bg-success-surface border border-success-border">
                <p className="text-success font-bold">Net Payout</p>
                <p className="text-lg font-bold text-success">{fmt(selectedPayout.netPayout)}</p>
              </div>
            </div>

            {/* Breakdown */}
            <div className="p-3 rounded-xl bg-n50 border border-n200 space-y-1 text-xs">
              <div className="flex justify-between py-0.5"><span className="text-n500">Gross Earnings</span><span className="font-bold">{fmt(selectedPayout.grossEarnings)}</span></div>
              <div className="flex justify-between py-0.5"><span className="text-n500">Platform Fee</span><span className="font-bold text-danger">-{fmt(selectedPayout.platformFee)}</span></div>
              {selectedPayout.refundAdjustments > 0 && <div className="flex justify-between py-0.5"><span className="text-n500">Refund Adjustments</span><span className="font-bold text-danger">-{fmt(selectedPayout.refundAdjustments)}</span></div>}
              <div className="flex justify-between py-1 border-t border-n200 pt-1 font-bold"><span>Net Payout</span><span className="text-success">{fmt(selectedPayout.netPayout)}</span></div>
            </div>

            {/* Job References */}
            <div className="space-y-2 pt-2 border-t border-n100">
              <h4 className="text-xs font-bold text-n900">Job & Inspection References</h4>
              {selectedPayout.references.map((r, idx) => (
                <div key={idx} className="p-2.5 rounded-xl bg-n50 border border-n200 flex items-center justify-between text-[11px]">
                  <div>
                    <p className="font-bold text-n900">{r.referenceId} — {r.type}</p>
                    <p className="text-n500">{r.customer} • {r.date}</p>
                  </div>
                  <span className="font-bold text-primary">{fmt(r.workerEarning)}</span>
                </div>
              ))}
            </div>

            {/* Timeline */}
            <div className="space-y-2 pt-2 border-t border-n100">
              <h4 className="text-xs font-bold text-n900">Payout Timeline</h4>
              {selectedPayout.timeline.map((t, idx) => (
                <div key={idx} className="p-2 rounded-xl bg-n50 border border-n200 flex items-center justify-between text-[11px]">
                  <div className="flex items-center gap-2">
                    <div className="w-2 h-2 rounded-full bg-primary" />
                    <span className="font-bold text-n900">{t.event}</span>
                  </div>
                  <span className="text-n500">{t.time}</span>
                </div>
              ))}
            </div>

            {/* Failed Payout Reason */}
            {selectedPayout.failureReason && (
              <div className="p-3 rounded-xl bg-danger-surface border border-danger-border text-xs">
                <p className="font-bold text-danger">Failure Reason</p>
                <p className="font-bold text-danger mt-0.5">{selectedPayout.failureReason}</p>
              </div>
            )}
          </div>
        </div>
      )}
    </PageContainer>
  );
}
