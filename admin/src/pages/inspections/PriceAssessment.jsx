import React from 'react';
import { useParams, useNavigate, Link } from 'react-router-dom';
import {
  ArrowLeft,
  Cpu,
  IndianRupee,
  ShieldAlert,
  CheckCircle2,
  AlertTriangle,
  Info,
  HelpCircle,
  FileText,
  SearchCheck,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import { PRICE_ASSESSMENTS_DATA } from '../../data/priceAssessments';

export default function PriceAssessment() {
  const { id } = useParams();
  const navigate = useNavigate();

  const assessment =
    PRICE_ASSESSMENTS_DATA.find((a) => a.id === id || a.inspectionId === id) ||
    PRICE_ASSESSMENTS_DATA[0];

  return (
    <PageContainer>
      <div className="space-y-6">
        {/* ── Top Header Navigation Bar ────────────────────────────── */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <button
            onClick={() => navigate('/admin/inspections')}
            className="inline-flex items-center gap-2 text-xs font-bold text-n500 hover:text-n900 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Inspections</span>
          </button>

          <div className="flex items-center gap-2">
            <span className="text-xs text-n500 font-bold">Assessment ID:</span>
            <span className="text-xs font-bold text-primary bg-primary-surface px-2.5 py-1 rounded-md">
              {assessment.id}
            </span>
          </div>
        </div>

        {/* ── Main Assessment Header Banner ────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-xl bg-primary-surface text-primary flex items-center justify-center font-bold">
              <Cpu className="w-7 h-7" />
            </div>
            <div className="space-y-1">
              <div className="flex items-center gap-2 flex-wrap">
                <h1 className="text-xl sm:text-2xl font-bold text-n900 tracking-tight">
                  Price Assessment Audit
                </h1>
                <span
                  className={`px-3 py-0.5 rounded-full text-xs font-bold ${
                    assessment.assessment === 'Within Market'
                      ? 'bg-success-surface text-success'
                      : assessment.assessment === 'Within Tolerance'
                      ? 'bg-warning-surface text-warning'
                      : 'bg-danger-surface text-danger'
                  }`}
                >
                  {assessment.assessment}
                </span>
              </div>
              <p className="text-xs text-n500 font-semibold">
                Service Task: <strong className="text-n900">{assessment.serviceName}</strong> • Category: {assessment.category}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-6 border-t md:border-t-0 md:border-l border-n100 pt-4 md:pt-0 md:pl-6">
            <div>
              <p className="text-[11px] font-bold text-warning">Original Proposed</p>
              <p className="text-2xl font-bold text-warning mt-0.5">
                ₹{assessment.professionalProposedPrice.toLocaleString()}
              </p>
            </div>
            <div>
              <p className="text-[11px] font-bold text-n500">Market Max Limit</p>
              <p className="text-lg font-bold text-n900 mt-1">
                ₹{assessment.marketMaximum.toLocaleString()}
              </p>
            </div>
          </div>
        </div>

        {/* ── Assessment Overview Cards ─────────────────────────────── */}
        <div className="grid grid-cols-1 sm:grid-cols-4 gap-4 text-xs">
          <div className="bg-white p-4 rounded-xl border border-warning-surface shadow-xs">
            <p className="font-bold text-warning">1. Professional Proposed Price</p>
            <p className="text-xl font-bold text-warning mt-1">
              ₹{assessment.professionalProposedPrice.toLocaleString()}
            </p>
            <p className="text-[11px] text-n500 mt-0.5">Submitted by Inspector</p>
          </div>

          <div className="bg-white p-4 rounded-xl border border-n200 shadow-xs">
            <p className="font-bold text-n500">2. Market Price Guide Bounds</p>
            <p className="text-sm font-bold text-n900 mt-1">
              ₹{assessment.marketMinimum} – ₹{assessment.marketMaximum}
            </p>
            <p className="text-[11px] text-primary font-bold mt-0.5">
              Recommended: ₹{assessment.marketRecommended}
            </p>
          </div>

          <div className="bg-white p-4 rounded-xl border border-n200 shadow-xs">
            <p className="font-bold text-n500">3. Allowed Tolerance</p>
            <p className="text-sm font-bold text-primary mt-1">
              +₹{assessment.toleranceValue} ({assessment.toleranceType})
            </p>
            <p className="text-[11px] text-n500 mt-0.5">
              Tolerance Limit: ₹{assessment.toleranceLimit}
            </p>
          </div>

          <div className="bg-white p-4 rounded-xl border border-n200 shadow-xs">
            <p className="font-bold text-n500">4. System Recommendation</p>
            <p className="text-sm font-bold text-success mt-1">
              {assessment.systemRecommendation}
            </p>
            <p className="text-[11px] text-n500 mt-0.5">
              Suggested Price: ₹{assessment.systemSuggestedPrice}
            </p>
          </div>
        </div>

        {/* ── Price Range Visualization Scale Card ─────────────────── */}
        <div className="bg-white rounded-xl border border-primary/30 p-6 shadow-md space-y-4">
          <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
            Authoritative Price Range Visualization Scale
          </h3>

          <div className="p-6 rounded-xl bg-n50 border border-n200 space-y-6">
            <div className="flex items-center justify-between text-xs font-bold">
              <div className="text-center">
                <p className="text-n500">MINIMUM</p>
                <p className="text-sm text-n900">₹{assessment.marketMinimum}</p>
              </div>
              <div className="text-center">
                <p className="text-primary">RECOMMENDED</p>
                <p className="text-base text-primary">₹{assessment.marketRecommended}</p>
              </div>
              <div className="text-center">
                <p className="text-n900">MAXIMUM</p>
                <p className="text-sm text-n900">₹{assessment.marketMaximum}</p>
              </div>
              <div className="text-center">
                <p className="text-warning">TOLERANCE LIMIT</p>
                <p className="text-sm text-warning">₹{assessment.toleranceLimit}</p>
              </div>
            </div>

            <div className="w-full bg-n200 h-4 rounded-full relative">
              <div className="absolute inset-y-0 left-0 bg-primary w-full rounded-full" />
            </div>

            {/* Marker Indicator */}
            <div className="p-3 rounded-xl bg-white border border-n200 text-center space-y-0.5">
              <span className="text-xs font-bold text-warning">
                ▲ Inspector Proposed Price: ₹{assessment.professionalProposedPrice.toLocaleString()}
              </span>
              <p className="text-[11px] text-n500">
                {assessment.differenceFromMaximum > 0
                  ? `+₹${assessment.differenceFromMaximum} above maximum market limit`
                  : `₹${Math.abs(assessment.differenceFromMaximum)} below maximum market limit`}
              </p>
            </div>
          </div>
        </div>

        {/* ── Calculation & Audit Explanation Card ─────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
            Calculation Engine Breakdown
          </h3>

          <div className="p-4 rounded-xl bg-n50 border border-n200 space-y-2 text-xs">
            <p className="font-bold text-n900 leading-relaxed">
              "The professional's proposed price is ₹{assessment.professionalProposedPrice} compared to the market maximum of ₹{assessment.marketMaximum}. The allowed tolerance is ₹{assessment.toleranceValue}, resulting in assessment state: {assessment.assessment}."
            </p>
          </div>

          <div className="pt-2 flex items-center justify-between text-xs">
            <Link
              to={`/admin/inspections/${assessment.inspectionId}`}
              className="font-bold text-primary hover:underline"
            >
              View Inspection File ({assessment.inspectionId})
            </Link>
            <Link
              to="/admin/pricing"
              className="font-bold text-n500 hover:underline"
            >
              Configure Market Price Rules →
            </Link>
          </div>
        </div>
      </div>
    </PageContainer>
  );
}
