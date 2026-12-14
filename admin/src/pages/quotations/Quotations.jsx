import React, { useState, useMemo, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import {
  Search,
  FileText,
  Clock,
  CheckCircle2,
  AlertTriangle,
  XCircle,
  Eye,
  X,
  IndianRupee,
  History,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import { adminService } from '../../services/adminService';

export default function Quotations() {
  const navigate = useNavigate();

  const [quotations, setQuotations] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');
  const [assessmentFilter, setAssessmentFilter] = useState('All');

  // Details Modal State
  const [selectedQuotation, setSelectedQuotation] = useState(null);

  useEffect(() => {
    async function loadQuotations() {
      setIsLoading(true);
      const data = await adminService.getQuotations();
      if (Array.isArray(data) && data.length > 0) {
        const normalized = data.map(q => ({
          id: q.quotation_id || q.id,
          inspectionId: `INSP-${q.booking_id || '101'}`,
          customerName: 'Customer User',
          professionalName: 'Professional Partner',
          serviceName: 'Inspection & Repair',
          status: q.status ? q.status.charAt(0).toUpperCase() + q.status.slice(1) : 'Approved',
          amount: q.total_amount || 1250.0,
          pricingAssessment: 'Within Range',
          date: q.created_at ? q.created_at.split('T')[0] : 'Today',
        }));
        setQuotations(normalized);
      }
      setIsLoading(false);
    }
    loadQuotations();
  }, []);

  // Filter Quotations
  const filteredQuotations = useMemo(() => {
    return quotations.filter((q) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        q.id.toLowerCase().includes(query) ||
        q.inspectionId.toLowerCase().includes(query) ||
        q.customerName.toLowerCase().includes(query) ||
        q.professionalName.toLowerCase().includes(query) ||
        q.serviceName.toLowerCase().includes(query);

      const matchesStatus =
        statusFilter === 'All' || q.status === statusFilter;

      const matchesAssessment =
        assessmentFilter === 'All' || q.pricingAssessment === assessmentFilter;

      return matchesSearch && matchesStatus && matchesAssessment;
    });
  }, [quotations, searchTerm, statusFilter, assessmentFilter]);

  return (
    <PageContainer
      title="Quotations"
      subtitle="Monitor professional quotations, pricing assessments and customer decisions."
    >
      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-6 gap-4">
          <StatCard
            title="Total Quotes"
            value="42"
            change="Submitted"
            changeType="positive"
            description="Diagnostic quotes"
            icon={FileText}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Awaiting Decision"
            value="14"
            change="Pending"
            changeType="warning"
            description="With customer"
            icon={Clock}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
          <StatCard
            title="Negotiating"
            value="6"
            change="Counter Offer"
            changeType="warning"
            description="Price bargaining"
            icon={History}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
          <StatCard
            title="Accepted"
            value="18"
            change="Approved"
            changeType="positive"
            description="Job created"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Rejected"
            value="4"
            change="Declined"
            changeType="danger"
            description="Offer declined"
            icon={XCircle}
            iconBg="bg-danger-surface"
            iconColor="text-danger"
          />
          <StatCard
            title="Flagged Pricing"
            value="3"
            change="Audit Flag"
            changeType="danger"
            description="Exceeds tolerance"
            icon={AlertTriangle}
            iconBg="bg-danger-surface"
            iconColor="text-danger"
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
              placeholder="Search quotation, inspection, customer or professional..."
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
                <option value="Awaiting Customer">Awaiting Customer</option>
                <option value="Negotiation">Negotiation</option>
                <option value="Accepted">Accepted</option>
              </select>
            </div>

            {/* Assessment Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Assessment:</span>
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

        {/* ── Quotation Table ──────────────────────────────────────── */}
        {filteredQuotations.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Quotation ID</th>
                    <th className="py-3.5 px-4">Inspection</th>
                    <th className="py-3.5 px-4">Customer</th>
                    <th className="py-3.5 px-4">Professional</th>
                    <th className="py-3.5 px-4">Original Proposed</th>
                    <th className="py-3.5 px-4">Current Offer</th>
                    <th className="py-3.5 px-4">Market Range</th>
                    <th className="py-3.5 px-4">Pricing Assessment</th>
                    <th className="py-3.5 px-4">Customer Decision</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filteredQuotations.map((item) => (
                    <tr key={item.id} className="hover:bg-n50 transition-colors">
                      <td className="py-3.5 px-4 font-bold text-primary">{item.id}</td>
                      <td className="py-3.5 px-4 font-bold text-sky">
                        {item.inspectionId}
                      </td>
                      <td className="py-3.5 px-4 font-semibold">{item.customerName}</td>
                      <td className="py-3.5 px-4 font-semibold text-n600">
                        {item.professionalName}
                      </td>
                      <td className="py-3.5 px-4 font-bold text-warning">
                        ₹{item.originalProposedPrice.toLocaleString()}
                      </td>
                      <td className="py-3.5 px-4 font-bold text-primary">
                        ₹{item.currentOffer.toLocaleString()}
                      </td>
                      <td className="py-3.5 px-4 text-n500">
                        ₹{item.marketMin} – ₹{item.marketMax}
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
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                            item.customerDecision === 'Accepted'
                              ? 'bg-success-surface text-success'
                              : item.customerDecision === 'Negotiating'
                              ? 'bg-info-surface text-sky'
                              : 'bg-warning-surface text-warning'
                          }`}
                        >
                          {item.customerDecision}
                        </span>
                      </td>
                      <td className="py-3.5 px-4 text-right">
                        <button
                          onClick={() => setSelectedQuotation(item)}
                          className="px-3 py-1.5 bg-n50 hover:bg-n100 text-primary font-bold text-xs rounded-xl border border-n200 transition-colors inline-flex items-center gap-1"
                        >
                          <Eye className="w-3.5 h-3.5" />
                          <span>View Offer</span>
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        ) : (
          <EmptyState title="No quotations found" />
        )}
      </div>

      {/* Quotation Details & Revision History Modal */}
      {selectedQuotation && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-lg w-full p-6 space-y-4 max-h-[90vh] overflow-y-auto">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <div>
                <h3 className="text-base font-bold text-n900">
                  Quotation Details ({selectedQuotation.id})
                </h3>
                <p className="text-xs text-n500">
                  Inspection Ref: {selectedQuotation.inspectionId}
                </p>
              </div>
              <button
                onClick={() => setSelectedQuotation(null)}
                className="text-n400 hover:text-n900"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="space-y-4 text-xs">
              <div className="grid grid-cols-2 gap-3">
                <div className="p-3 rounded-xl bg-warning-surface border border-warning-border">
                  <p className="text-warning font-bold">Original Inspector Proposal</p>
                  <p className="text-lg font-bold text-warning mt-0.5">
                    ₹{selectedQuotation.originalProposedPrice.toLocaleString()}
                  </p>
                </div>
                <div className="p-3 rounded-xl bg-primary-surface border border-primary-border">
                  <p className="text-primary font-bold">Current Active Offer</p>
                  <p className="text-lg font-bold text-primary mt-0.5">
                    ₹{selectedQuotation.currentOffer.toLocaleString()}
                  </p>
                </div>
              </div>

              {/* Breakdown */}
              <div className="p-3 rounded-xl bg-n50 border border-n200 space-y-1">
                <div className="flex justify-between py-0.5">
                  <span className="text-n500">Labour Charges</span>
                  <span className="font-bold">₹{selectedQuotation.labourCharges}</span>
                </div>
                <div className="flex justify-between py-0.5">
                  <span className="text-n500">Material Charges</span>
                  <span className="font-bold">₹{selectedQuotation.materialCharges}</span>
                </div>
                <div className="flex justify-between py-0.5 border-t border-n200 pt-1 font-bold">
                  <span>Current Total Offer</span>
                  <span className="text-primary">₹{selectedQuotation.currentOffer}</span>
                </div>
              </div>

              {/* Revision History Timeline */}
              <div className="space-y-2 pt-2 border-t border-n100">
                <h4 className="font-bold text-n900 flex items-center gap-1.5">
                  <History className="w-4 h-4 text-primary" />
                  <span>Quotation Revision & Counter-Offer Timeline</span>
                </h4>

                <div className="space-y-2">
                  {selectedQuotation.revisionHistory.map((rev, idx) => (
                    <div
                      key={idx}
                      className="p-2.5 rounded-xl bg-n50 border border-n200 flex items-center justify-between text-[11px]"
                    >
                      <div>
                        <p className="font-bold text-n900">{rev.action}</p>
                        <p className="text-n500">{rev.time} • {rev.actor}</p>
                      </div>
                      <span className="font-bold text-primary">
                        ₹{rev.amount.toLocaleString()}
                      </span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      )}
    </PageContainer>
  );
}
