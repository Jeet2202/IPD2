import React, { useState, useMemo, useEffect } from 'react';
import Avatar from '../../components/common/Avatar';
import { useNavigate } from 'react-router-dom';
import {
  Search,
  Download,
  Briefcase,
  CheckCircle2,
  Clock,
  XCircle,
  ChevronRight,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import { TableSkeleton } from '../../components/common/SkeletonLoader';
import ConfirmModal from '../../components/common/ConfirmModal';
import { adminService } from '../../services/adminService';
import { useToast } from '../../components/common/ToastContext';

export default function Jobs() {
  const { addToast } = useToast();
  const navigate = useNavigate();

  const [jobs, setJobs] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [activeTab, setActiveTab] = useState('All'); // All | Normal | Inspection-Converted
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [paymentFilter, setPaymentFilter] = useState('All');
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  useEffect(() => {
    async function loadJobs() {
      setIsLoading(true);
      const data = await adminService.getJobs();
      if (Array.isArray(data) && data.length > 0) {
        const normalized = data.map(j => ({
          id: j.booking_number || j.id,
          customerName: j.customer_name || 'Customer User',
          workerName: j.worker_name || 'Pending Assignment',
          service: j.service_title || 'Home Service',
          type: j.booking_type === 'inspection' ? 'Inspection-Converted' : 'Normal',
          status: j.status ? j.status.charAt(0).toUpperCase() + j.status.slice(1) : 'In Progress',
          amount: j.amount || 499.0,
          paymentStatus: j.status === 'completed' ? 'Paid' : 'Escrow Held',
          date: j.created_at ? j.created_at.split('T')[0] : 'Today',
        }));
        setJobs(normalized);
      }
      setIsLoading(false);
    }
    loadJobs();
  }, []);

  // Filter Jobs
  const filteredJobs = useMemo(() => {
    return jobs.filter((job) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        job.id.toLowerCase().includes(query) ||
        job.customerName.toLowerCase().includes(query) ||
        job.workerName.toLowerCase().includes(query) ||
        job.service.toLowerCase().includes(query);

      const matchesTab =
        activeTab === 'All' || job.type === activeTab;

      const matchesStatus =
        statusFilter === 'All' || job.status === statusFilter;

      const matchesPayment =
        paymentFilter === 'All' || job.paymentStatus === paymentFilter;

      return matchesSearch && matchesTab && matchesStatus && matchesPayment;
    });
  }, [jobs, activeTab, searchTerm, statusFilter, paymentFilter]);

  const handleCancelJob = (jobId) => {
    setJobs((prev) =>
      prev.map((j) => (j.id === jobId ? { ...j, status: 'Cancelled' } : j))
    );
  };

  return (
    <PageContainer
      title="Jobs"
      subtitle="Monitor active, scheduled and completed service jobs."
      action={
        <div className="flex items-center gap-3">
          <button
            onClick={() => addToast({ title: 'Notice', message: 'Exporting jobs log...', type: 'info' })}
            className="flex items-center gap-2 bg-white hover:bg-n50 text-n900 px-3.5 py-2 rounded-xl border border-n200 shadow-xs text-xs font-bold transition-colors"
          >
            <Download className="w-4 h-4 text-primary" />
            <span>Export Jobs</span>
          </button>
        </div>
      }
    >
      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-5 gap-4">
          <StatCard
            title="Total Jobs"
            value="486"
            change="+15.4%"
            changeType="positive"
            description="Live & completed"
            icon={Briefcase}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Active Jobs"
            value="342"
            change="Live Now"
            changeType="positive"
            description="In progress"
            icon={Clock}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Scheduled"
            value="84"
            change="Upcoming"
            changeType="positive"
            description="Future bookings"
            icon={Clock}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
          <StatCard
            title="Completed Today"
            value="94"
            change="+12.0%"
            changeType="positive"
            description="Done today"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Cancelled Jobs"
            value="12"
            change="2.4%"
            changeType="danger"
            description="Cancelled by user/pro"
            icon={XCircle}
            iconBg="bg-danger-surface"
            iconColor="text-danger"
          />
        </div>

        {/* ── Job Type Tabs ─────────────────────────────────────────── */}
        <div className="flex items-center gap-1 border-b border-n200 overflow-x-auto" role="tablist">
          {[
            { id: 'All', label: 'All jobs' },
            { id: 'Normal', label: 'Normal' },
            { id: 'Inspection-Converted', label: 'Inspection-converted' },
          ].map((tab) => {
            const count = tab.id === 'All' ? jobs.length : jobs.filter((j) => j.type === tab.id).length;
            const active = activeTab === tab.id;
            return (
              <button
                key={tab.id}
                role="tab"
                aria-selected={active}
                onClick={() => setActiveTab(tab.id)}
                className={`relative -mb-px flex items-center gap-2 px-3 py-2.5 text-[13px] font-semibold whitespace-nowrap border-b-2 transition-colors ${
                  active
                    ? 'border-primary text-n900'
                    : 'border-transparent text-n500 hover:text-n900'
                }`}
              >
                {tab.label}
                <span className={`tabular rounded-md px-1.5 py-px text-[11px] font-semibold ${active ? 'bg-primary-surface text-primary' : 'bg-n100 text-n500'}`}>
                  {count}
                </span>
              </button>
            );
          })}
        </div>

        {/* ── Search & Filters Bar ──────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs flex flex-col lg:flex-row items-center justify-between gap-4">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
            <input
              type="text"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              placeholder="Search job ID, customer, worker or service..."
              className="w-full pl-10 pr-4 py-2 bg-n50 border border-n200 rounded-xl text-xs text-n900 placeholder-n400 focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary"
            />
          </div>

          <div className="flex flex-wrap items-center gap-3 w-full lg:w-auto">
            {/* Status Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Status:</span>
              <select
                value={statusFilter}
                onChange={(e) => setStatusFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Statuses</option>
                <option value="Searching">Searching</option>
                <option value="Assigned">Assigned</option>
                <option value="Scheduled">Scheduled</option>
                <option value="In Progress">In Progress</option>
                <option value="Completed">Completed</option>
                <option value="Cancelled">Cancelled</option>
              </select>
            </div>

            {/* Payment Status Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Payment:</span>
              <select
                value={paymentFilter}
                onChange={(e) => setPaymentFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Payments</option>
                <option value="Paid">Paid</option>
                <option value="Pending">Pending</option>
                <option value="Refunded">Refunded</option>
              </select>
            </div>
          </div>
        </div>

        {/* ── Jobs Data Table ──────────────────────────────────────── */}
        {isLoading ? (
          <TableSkeleton rows={6} cols={8} />
        ) : filteredJobs.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="border-b border-n200">
                    <th className="py-3 px-4">Job ID</th>
                    <th className="py-3 px-4">Customer</th>
                    <th className="py-3 px-4">Service</th>
                    <th className="py-3 px-4">Worker</th>
                    <th className="py-3 px-4">Type</th>
                    <th className="py-3 px-4">Scheduled</th>
                    <th className="py-3 px-4 text-right">Amount</th>
                    <th className="py-3 px-4">Payment</th>
                    <th className="py-3 px-4">Job Status</th>
                    <th className="py-3 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 text-n900">
                  {filteredJobs.map((job) => (
                    <tr key={job.id} onClick={() => navigate(`/admin/jobs/${job.id}`)} className="hover:bg-n50 transition-colors cursor-pointer">
                      <td className="py-3 px-4 font-semibold text-n900 tabular">{job.id}</td>
                      <td className="py-3 px-4">
                        <div className="flex items-center gap-2">
                          <Avatar src={job.customerAvatar} name={job.customerName} className="w-7 h-7 rounded-full object-cover ring-1 ring-n200" />
                          <span className="font-semibold text-n900">
                            {job.customerName}
                          </span>
                        </div>
                      </td>
                      <td className="py-3 px-4 text-n600">{job.service}</td>
                      <td className="py-3 px-4">
                        <div className="flex items-center gap-2">
                          <Avatar src={job.workerPhoto} name={job.workerName} className="w-7 h-7 rounded-full object-cover ring-1 ring-n200" />
                          <span className="font-semibold text-n900">
                            {job.workerName}
                          </span>
                        </div>
                      </td>
                      <td className="py-3 px-4">
                        <span className="text-n600">
                          {job.type === 'Inspection-Converted' ? 'Inspection' : job.type}
                        </span>
                      </td>
                      <td className="py-3 px-4 text-n500 tabular whitespace-nowrap">{job.scheduledAt || '—'}</td>
                      <td className="py-3 px-4 font-semibold text-right tabular">₹{Number(job.amount).toLocaleString('en-IN')}</td>
                      <td className="py-3 px-4">
                        <span className="inline-flex items-center gap-1.5 text-[12px] font-medium text-n600">
                          <span className={`w-1.5 h-1.5 rounded-full ${job.paymentStatus === 'Paid' ? 'bg-success' : 'bg-warning'}`} />
                          {job.paymentStatus}
                        </span>
                      </td>
                      <td className="py-3 px-4">
                        <StatusBadge status={job.status} type="job" />
                      </td>
                      <td className="py-3 px-4 text-right">
                        <button
                          onClick={(e) => { e.stopPropagation(); navigate(`/admin/jobs/${job.id}`); }}
                          className="inline-flex items-center gap-0.5 px-2 py-1 rounded-lg text-n600 hover:text-primary hover:bg-primary-surface text-xs font-semibold transition-colors"
                          title="View Job Details"
                        >
                          Details
                          <ChevronRight className="w-4 h-4" />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ) : (
          <EmptyState title="No service jobs found" />
        )}
      </div>

      {/* Confirmation Modal */}
      <ConfirmModal
        isOpen={modalConfig.isOpen}
        title={modalConfig.title}
        message={modalConfig.message}
        confirmText={modalConfig.confirmText}
        confirmVariant={modalConfig.confirmVariant}
        onConfirm={modalConfig.onConfirm || (() => {})}
        onClose={() => setModalConfig({ isOpen: false })}
      />
    </PageContainer>
  );
}
