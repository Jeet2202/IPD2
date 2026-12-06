import React, { useState } from 'react';
import { useParams, useNavigate, Link } from 'react-router-dom';
import {
  ArrowLeft,
  FileText,
  User,
  HardHat,
  Clock,
  CheckCircle2,
  AlertTriangle,
  IndianRupee,
  MapPin,
  Download,
  HelpCircle,
  Eye,
  ShieldCheck,
  Package, Star,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatusBadge from '../../components/common/StatusBadge';
import { INSPECTION_REPORTS_DATA } from '../../data/inspectionReports';
import { INSPECTIONS_DATA } from '../../data/inspections';
import { PRICE_ASSESSMENTS_DATA } from '../../data/priceAssessments';
import { useToast } from '../../components/common/ToastContext';

export default function InspectionReportDetails() {
  const { addToast } = useToast();
  const { id } = useParams();
  const navigate = useNavigate();

  const report =
    INSPECTION_REPORTS_DATA.find((r) => r.id === id || r.inspectionId === id) ||
    INSPECTION_REPORTS_DATA[0];

  const inspection =
    INSPECTIONS_DATA.find((i) => i.id === report.inspectionId) || INSPECTIONS_DATA[0];

  const assessment =
    PRICE_ASSESSMENTS_DATA.find((a) => a.reportId === report.id) || PRICE_ASSESSMENTS_DATA[0];

  const [adminNotes, setAdminNotes] = useState('');
  const [reportStatus, setReportStatus] = useState(report.status);

  return (
    <PageContainer>
      <div className="space-y-6">
        {/* ── Top Header Navigation Bar ────────────────────────────── */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <button
            onClick={() => navigate('/admin/inspection-reports')}
            className="inline-flex items-center gap-2 text-xs font-bold text-n500 hover:text-n900 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Inspection Reports</span>
          </button>

          <div className="flex items-center gap-3">
            <button
              onClick={() => addToast({ title: 'Notice', message: 'Downloading official diagnosis PDF...', type: 'info' })}
              className="flex items-center gap-2 bg-white hover:bg-n50 text-n900 px-3.5 py-2 rounded-xl border border-n200 shadow-xs text-xs font-bold transition-colors"
            >
              <Download className="w-4 h-4 text-primary" />
              <span>Download Report</span>
            </button>

            <Link
              to={`/admin/price-assessments/${assessment.id}`}
              className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
            >
              <Eye className="w-4 h-4" />
              <span>View Price Assessment</span>
            </Link>
          </div>
        </div>

        {/* ── Main Report Header Banner ────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-xl bg-primary-surface text-primary flex items-center justify-center font-bold">
              <FileText className="w-7 h-7" />
            </div>
            <div className="space-y-1">
              <div className="flex items-center gap-2 flex-wrap">
                <h1 className="text-xl sm:text-2xl font-bold text-n900 tracking-tight">
                  Detailed Inspection Report ({report.id})
                </h1>
                <span
                  className={`px-2.5 py-0.5 rounded-md text-xs font-bold ${
                    report.pricingAssessment === 'Within Market'
                      ? 'bg-success-surface text-success'
                      : report.pricingAssessment === 'Within Tolerance'
                      ? 'bg-warning-surface text-warning'
                      : 'bg-danger-surface text-danger'
                  }`}
                >
                  {report.pricingAssessment}
                </span>
              </div>
              <p className="text-xs text-n500 font-semibold">
                Inspection Ref: <strong className="text-n900">{report.inspectionId}</strong> • Submitted {report.submittedAt}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-6 border-t md:border-t-0 md:border-l border-n100 pt-4 md:pt-0 md:pl-6">
            <div>
              <p className="text-[11px] font-bold text-n500">Inspector Proposed Quote</p>
              <p className="text-2xl font-bold text-primary mt-0.5">
                ₹{report.proposedPrice.toLocaleString()}
              </p>
            </div>
            <div>
              <p className="text-[11px] font-bold text-n500">Report Status</p>
              <p className="text-xs font-bold text-success mt-1">
                {reportStatus}
              </p>
            </div>
          </div>
        </div>

        {/* ── Customer & Professional Information Cards ─────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Customer */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <div className="flex items-center gap-2">
                <User className="w-4 h-4 text-primary" />
                <h3 className="text-base font-bold text-n900">
                  Customer Profile
                </h3>
              </div>
              <Link
                to={`/admin/customers/${inspection.customerId}`}
                className="text-xs font-bold text-primary hover:underline"
              >
                View Details
              </Link>
            </div>

            <div className="space-y-1 text-xs">
              <p className="font-bold text-n900 text-sm">{report.customerName}</p>
              <p className="text-n500">ID: {inspection.customerId} • {inspection.customerPhone}</p>
              <p className="text-n600 font-medium mt-1">{inspection.customerAddress}</p>
            </div>
          </div>

          {/* Professional */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <div className="flex items-center gap-2">
                <HardHat className="w-4 h-4 text-primary" />
                <h3 className="text-base font-bold text-n900">
                  Inspector Profile
                </h3>
              </div>
              <Link
                to={`/admin/workers/${inspection.professionalId}`}
                className="text-xs font-bold text-primary hover:underline"
              >
                View Details
              </Link>
            </div>

            <div className="space-y-1 text-xs">
              <p className="font-bold text-n900 text-sm">{report.professionalName}</p>
              <p className="text-n500">
                {inspection.professionalProfession} • ID: {inspection.professionalId}
              </p>
              <p className="text-success font-bold mt-1">Verified Inspector · <Star className="inline w-3.5 h-3.5 fill-warning text-warning -mt-0.5" /> 4.8 rating</p>
            </div>
          </div>
        </div>

        {/* ── Diagnosis & Safety Risk Card ─────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
            On-Site Diagnosis & Safety Risk Assessment
          </h3>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
            <div className="p-4 rounded-xl bg-n50 border border-n200">
              <p className="text-n500 font-bold">Problem Found</p>
              <p className="text-sm font-bold text-n900 mt-1">{report.problemFound}</p>
            </div>
            <div className="p-4 rounded-xl bg-n50 border border-n200">
              <p className="text-n500 font-bold">Root Cause</p>
              <p className="text-xs font-bold text-n600 mt-1">{report.rootCause}</p>
            </div>
            <div className="p-4 rounded-xl bg-danger-surface border border-danger-border">
              <p className="text-danger font-bold">Severity Rating</p>
              <p className="text-sm font-bold text-danger mt-1">{report.severity} Severity</p>
            </div>
          </div>
        </div>

        {/* ── Recommended Work & Materials Required ───────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
            Recommended Repair Work & Required Materials
          </h3>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 text-xs">
            <div className="p-4 rounded-xl bg-n50 border border-n200 space-y-2">
              <p className="font-bold text-n500">Recommended Tasks:</p>
              <p className="font-bold text-n900">{report.recommendedWork}</p>
              <p className="text-n500">Est. Duration: {report.estimatedDuration}</p>
            </div>

            <div className="p-4 rounded-xl bg-n50 border border-n200 space-y-2">
              <p className="font-bold text-n500">Materials Breakdown:</p>
              <p className="font-bold text-n900">{report.materialsRequired}</p>
            </div>
          </div>
        </div>

        {/* ── Quotation & Market Comparison Summary Cards ───────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Inspector Proposed Quote */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                Inspector Proposed Quotation
              </h3>
              <span className="px-2.5 py-0.5 rounded-md bg-warning-surface text-warning text-xs font-bold">
                Preserved Original
              </span>
            </div>

            <div className="space-y-2 text-xs">
              <div className="flex justify-between py-1 border-b border-n100">
                <span className="text-n500">Proposed Total Repair Price</span>
                <span className="font-bold text-n900">
                  ₹{report.proposedPrice.toLocaleString()}
                </span>
              </div>
            </div>
          </div>

          {/* Market Price Assessment */}
          <div className="bg-white rounded-xl border border-primary/30 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                Market Price Assessment
              </h3>
              <Link
                to={`/admin/price-assessments/${assessment.id}`}
                className="text-xs font-bold text-primary hover:underline"
              >
                View Assessment Engine →
              </Link>
            </div>

            <div className="space-y-2 text-xs">
              <div className="flex justify-between py-1 border-b border-n100">
                <span className="text-n500">Market Range</span>
                <span className="font-bold text-n900">
                  ₹{report.marketMinPrice} – ₹{report.marketMaxPrice}
                </span>
              </div>
              <div className="flex justify-between py-1 border-b border-n100">
                <span className="text-n500">Allowed Tolerance</span>
                <span className="font-bold text-primary">+₹{report.toleranceAllowed}</span>
              </div>
              <div className="flex justify-between py-1 font-bold text-sm">
                <span className="text-n900">Result</span>
                <span className="text-success">{report.pricingAssessment}</span>
              </div>
            </div>
          </div>
        </div>

        {/* ── Admin Review Control ─────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900">Admin Review Control</h3>

          <div className="flex items-center gap-3">
            <button
              onClick={() => setReportStatus('Reviewed')}
              className="px-4 py-2 bg-success-surface hover:bg-success-border text-success text-xs font-bold rounded-xl border border-success-border transition-colors"
            >
              Mark Reviewed
            </button>
            <button
              onClick={() => setReportStatus('Needs Clarification')}
              className="px-4 py-2 bg-warning-surface hover:bg-warning-border text-warning text-xs font-bold rounded-xl border border-warning-border transition-colors"
            >
              Request Inspector Clarification
            </button>
          </div>
        </div>
      </div>
    </PageContainer>
  );
}
