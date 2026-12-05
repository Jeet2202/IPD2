import React, { useState, useMemo } from 'react';
import Avatar from '../../components/common/Avatar';
import { useNavigate, Link } from 'react-router-dom';
import {
  Search,
  Download,
  SearchCheck,
  Clock,
  CheckCircle2,
  AlertTriangle,
  Eye,
  FileText,
  Filter,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import { INSPECTIONS_DATA } from '../../data/inspections';
import { useToast } from '../../components/common/ToastContext';

export default function InspectionRequests() {
  const { addToast } = useToast();
  const navigate = useNavigate();

  const [inspections, setInspections] = useState(INSPECTIONS_DATA);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [assessmentFilter, setAssessmentFilter] = useState('All');

  // Filter Inspections
  const filteredInspections = useMemo(() => {
    return inspections.filter((item) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        item.id.toLowerCase().includes(query) ||
        item.customerName.toLowerCase().includes(query) ||
        item.professionalName.toLowerCase().includes(query) ||
        item.category.toLowerCase().includes(query);

      const matchesStatus =
        statusFilter === 'All' || item.status === statusFilter;

      const matchesAssessment =
        assessmentFilter === 'All' || item.pricingAssessment === assessmentFilter;

      return matchesSearch && matchesStatus && matchesAssessment;
    });
  }, [inspections, searchTerm, statusFilter, assessmentFilter]);

  return (
    <PageContainer
      title="Inspection Requests"
      subtitle="Monitor customer inspection requests from booking through diagnosis and quotation."
      action={
        <div className="flex items-center gap-3">
          <button
            onClick={() => addToast({ title: 'Notice', message: 'Exporting inspection requests log...', type: 'info' })}
            className="flex items-center gap-2 bg-white hover:bg-n50 text-n900 px-3.5 py-2 rounded-xl border border-n200 shadow-xs text-xs font-bold transition-colors"
          >
            <Download className="w-4 h-4 text-primary" />
            <span>Export Inspections</span>
          </button>
        </div>
      }
    >
      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-5 gap-4">
          <StatCard
            title="Total Inspections"
            value="38"
            change="Active Queue"
            changeType="positive"
            description="Platform diagnosis requests"
            icon={SearchCheck}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Awaiting Pro"
            value="4"
            change="Assigning"
            changeType="warning"
            description="Inspector matching"
            icon={Clock}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
          <StatCard
            title="In Progress"
            value="6"
            change="Site Visit"
            changeType="positive"
            description="Diagnosis ongoing"
            icon={Clock}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
          <StatCard
            title="Reports Submitted"
            value="12"
            change="Diagnosed"
            changeType="positive"
            description="Quotes ready"
            icon={FileText}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Awaiting Customer"
            value="8"
            change="Customer Decision"
            changeType="warning"
            description="Pending approval"
            icon={AlertTriangle}
            iconBg="bg-orange-surface"
            iconColor="text-orange"
          />
        </div>

        {/* ── Search & Filters Bar ──────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs flex flex-col lg:flex-row items-center justify-between gap-4">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
            <input
              type="text"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              placeholder="Search inspection ID, customer, professional or category..."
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
                <option value="Report Submitted">Report Submitted</option>
                <option value="Awaiting Customer Decision">Awaiting Decision</option>
                <option value="Converted to Job">Converted to Job</option>
              </select>
            </div>

            {/* Assessment Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Pricing Assessment:</span>
              <select
                value={assessmentFilter}
                onChange={(e) => setAssessmentFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Assessments</option>
                <option value="Within Market">Within Market</option>
                <option value="Within Tolerance">Within Tolerance</option>
                <option value="Flagged High">Flagged High</option>
              </select>
            </div>
          </div>
        </div>

        {/* ── Inspection Table ─────────────────────────────────────── */}
        {filteredInspections.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Inspection ID</th>
                    <th className="py-3.5 px-4">Customer</th>
                    <th className="py-3.5 px-4">Category</th>
                    <th className="py-3.5 px-4">Inspector</th>
                    <th className="py-3.5 px-4">Visiting Charge</th>
                    <th className="py-3.5 px-4">Scheduled</th>
                    <th className="py-3.5 px-4">Report</th>
                    <th className="py-3.5 px-4">Pricing Assessment</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filteredInspections.map((item) => (
                    <tr key={item.id} className="hover:bg-n50 transition-colors">
                      <td className="py-3.5 px-4 font-bold text-primary">{item.id}</td>
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-2">
                          <Avatar src={item.customerAvatar} name={item.customerName} className="w-7 h-7 rounded-lg object-cover ring-1 ring-n200" />
                          <span className="font-semibold text-n900">
                            {item.customerName}
                          </span>
                        </div>
                      </td>
                      <td className="py-3.5 px-4 text-n600">{item.category}</td>
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-2">
                          <Avatar src={item.professionalPhoto} name={item.professionalName} className="w-7 h-7 rounded-lg object-cover ring-1 ring-n200" />
                          <span className="font-semibold text-n900">
                            {item.professionalName}
                          </span>
                        </div>
                      </td>
                      <td className="py-3.5 px-4 font-bold">
                        ₹{item.visitingCharge}{' '}
                        <span className="text-[11px] text-success font-bold">
                          ({item.visitingChargePaymentStatus})
                        </span>
                      </td>
                      <td className="py-3.5 px-4 text-n500">{item.scheduledAt}</td>
                      <td className="py-3.5 px-4">
                        <span className="px-2 py-0.5 rounded-md bg-success-surface text-success text-[11px] font-bold">
                          {item.reportStatus}
                        </span>
                      </td>
                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-0.5 rounded-md text-[11px] font-bold ${
                            item.pricingAssessment === 'Within Market'
                              ? 'bg-success-surface text-success'
                              : item.pricingAssessment === 'Within Tolerance'
                              ? 'bg-warning-surface text-warning'
                              : 'bg-danger-surface text-danger'
                          }`}
                        >
                          {item.pricingAssessment}
                        </span>
                      </td>
                      <td className="py-3.5 px-4">
                        <StatusBadge status={item.status} type="job" />
                      </td>
                      <td className="py-3.5 px-4 text-right">
                        <div className="inline-flex items-center gap-1">
                          <button
                            onClick={() => navigate(`/admin/inspections/${item.id}`)}
                            className="p-1.5 rounded-lg text-primary hover:bg-primary-surface font-bold text-xs flex items-center gap-1"
                            title="View Inspection Details"
                          >
                            <Eye className="w-4 h-4" />
                            <span>Details</span>
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ) : (
          <EmptyState title="No inspection requests found" />
        )}
      </div>
    </PageContainer>
  );
}
