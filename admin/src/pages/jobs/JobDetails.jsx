import React, { useState } from 'react';
import Avatar from '../../components/common/Avatar';
import { useParams, useNavigate, Link } from 'react-router-dom';
import {
  ArrowLeft,
  Briefcase,
  User,
  HardHat,
  MapPin, Star,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatusBadge from '../../components/common/StatusBadge';
import ConfirmModal from '../../components/common/ConfirmModal';
import { JOBS_DATA } from '../../data/jobs';

export default function JobDetails() {
  const { id } = useParams();
  const navigate = useNavigate();

  const initialJob = JOBS_DATA.find((j) => j.id === id) || JOBS_DATA[0];
  const [job, setJob] = useState(initialJob);
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  const handleCancelJob = () => {
    setJob((prev) => ({ ...prev, status: 'Cancelled' }));
  };

  return (
    <PageContainer>
      <div className="space-y-6">
        {/* ── Top Header Navigation Bar ────────────────────────────── */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <button
            onClick={() => navigate('/admin/jobs')}
            className="inline-flex items-center gap-1.5 text-[13px] font-semibold text-n500 hover:text-n900 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Jobs</span>
          </button>

          <span className="text-xs text-n400 tabular">Jobs / {job.id}</span>
        </div>

        {/* ── Job Header Banner ────────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-xl bg-primary-surface text-primary flex items-center justify-center font-bold">
              <Briefcase className="w-7 h-7" />
            </div>
            <div className="space-y-1">
              <div className="flex items-center gap-2 flex-wrap">
                <h1 className="text-xl sm:text-2xl font-bold text-n900 tracking-tight">
                  {job.service}
                </h1>
                <StatusBadge status={job.status} type="job" />
                <span className="text-xs font-semibold text-n500 border border-n200 rounded-md px-2 py-0.5">
                  {job.type}
                </span>
              </div>
              <p className="text-xs text-n500 font-semibold">
                Job ID: <strong className="text-n900">{job.id}</strong> • Created {job.createdAt}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-6 border-t md:border-t-0 md:border-l border-n100 pt-4 md:pt-0 md:pl-6">
            <div>
              <p className="text-[11px] font-bold text-n500">Total Job Offer</p>
              <p className="text-2xl font-semibold text-n900 tabular mt-0.5">
                ₹{job.amount.toLocaleString('en-IN')}
              </p>
            </div>
            <div>
              <p className="text-[11px] font-bold text-n500">Payment Status</p>
              <p className="inline-flex items-center gap-1.5 text-sm font-semibold text-n900 mt-1">
                <span className={`w-1.5 h-1.5 rounded-full ${job.paymentStatus === 'Paid' ? 'bg-success' : 'bg-warning'}`} />
                {job.paymentStatus}
              </p>
            </div>
          </div>
        </div>

        {/* ── Overview Stat Cards ──────────────────────────────────── */}
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Scheduled At</p>
            <p className="text-sm font-semibold text-n900 mt-1">{job.scheduledAt}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Job Category</p>
            <p className="text-sm font-semibold text-n900 mt-1">{job.category}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Platform Fee</p>
            <p className="text-sm font-semibold text-n900 tabular mt-1">₹{job.platformFee}</p>
          </div>
          <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
            <p className="text-[11px] font-bold text-n500">Payment Method</p>
            <p className="text-sm font-semibold text-n900 mt-1">{job.paymentMethod}</p>
          </div>
        </div>

        {/* ── Customer & Worker Information Cards ───────────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Customer */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <div className="flex items-center gap-2">
                <User className="w-4 h-4 text-primary" />
                <h3 className="text-base font-bold text-n900">
                  Customer Information
                </h3>
              </div>
              <Link
                to={`/admin/customers/${job.customerId}`}
                className="text-xs font-bold text-primary hover:underline"
              >
                View Customer Profile
              </Link>
            </div>

            <div className="flex items-center gap-3">
              <Avatar src={job.customerAvatar} name={job.customerName} className="w-12 h-12 rounded-xl object-cover ring-1 ring-n200" />
              <div className="space-y-0.5 text-xs">
                <p className="font-bold text-n900 text-sm">{job.customerName}</p>
                <p className="text-n500">ID: {job.customerId} • {job.customerPhone}</p>
                <p className="text-n600 font-medium flex items-center gap-1 mt-1">
                  <MapPin className="w-3.5 h-3.5 text-primary" />
                  {job.customerAddress}
                </p>
              </div>
            </div>
          </div>

          {/* Worker */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <div className="flex items-center gap-2">
                <HardHat className="w-4 h-4 text-primary" />
                <h3 className="text-base font-bold text-n900">
                  Worker Information
                </h3>
              </div>
              <Link
                to={`/admin/workers/${job.workerId}`}
                className="text-xs font-bold text-primary hover:underline"
              >
                View Worker Profile
              </Link>
            </div>

            <div className="flex items-center gap-3">
              <Avatar src={job.workerPhoto} name={job.workerName} className="w-12 h-12 rounded-xl object-cover ring-1 ring-n200" />
              <div className="space-y-0.5 text-xs">
                <div className="flex items-center gap-2">
                  <p className="font-bold text-n900 text-sm">{job.workerName}</p>
                  {job.workerVerified && (
                    <span className="px-2 py-0.5 rounded-full bg-success-surface text-success text-[11px] font-bold">
                      Verified
                    </span>
                  )}
                </div>
                <p className="text-n500">
                  {job.workerProfession} • ID: {job.workerId} • {job.workerPhone}
                </p>
                <p className="text-n900 font-bold mt-1"><Star className="inline w-3.5 h-3.5 fill-warning text-warning -mt-0.5" /> {job.workerRating} / 5.0</p>
              </div>
            </div>
          </div>
        </div>

        {/* ── Pricing Breakdown Card (Normal vs Inspection-Converted) ── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
            Pricing Breakdown & Audit Trail
          </h3>

          {job.type === 'Normal' ? (
            <div className="grid grid-cols-1 sm:grid-cols-4 gap-4 text-xs">
              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="text-n500 font-bold">Base Market Catalog Price</p>
                <p className="text-lg font-bold text-n900 mt-1">₹{job.basePrice}</p>
              </div>
              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="text-n500 font-bold">Customer Selected Option</p>
                <p className="text-sm font-semibold text-n900 mt-1">{job.priceOption}</p>
              </div>
              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="text-n500 font-bold">Surge Amount</p>
                <p className="text-lg font-bold text-n900 mt-1">+₹{job.priceOptionSurge}</p>
              </div>
              <div className="p-3 rounded-xl bg-success-surface border border-success-border">
                <p className="text-success font-bold">Final Customer Job Offer</p>
                <p className="text-lg font-bold text-success mt-1">₹{job.amount}</p>
              </div>
            </div>
          ) : (
            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-4 gap-4 text-xs">
                <div className="p-3 rounded-xl bg-n50 border border-n200">
                  <p className="text-n500 font-bold">Original Proposed Price</p>
                  <p className="text-lg font-bold text-n900 mt-1">
                    ₹{job.originalProposedPrice}
                  </p>
                </div>
                <div className="p-3 rounded-xl bg-n50 border border-n200">
                  <p className="text-n500 font-bold">Market Price Guide Range</p>
                  <p className="text-xs font-bold text-n900 mt-1">
                    ₹{job.marketMinPrice} – ₹{job.marketMaxPrice}
                  </p>
                </div>
                <div className="p-3 rounded-xl bg-n50 border border-n200">
                  <p className="text-n500 font-bold">Pricing Assessment</p>
                  <p className="text-xs font-semibold text-n900 mt-1">
                    {job.pricingAssessment}
                  </p>
                </div>
                <div className="p-3 rounded-xl bg-success-surface border border-success-border">
                  <p className="text-success font-bold">Final Agreed Price</p>
                  <p className="text-lg font-bold text-success mt-1">
                    ₹{job.finalAgreedPrice}
                  </p>
                </div>
              </div>

              <div className="pt-2 flex items-center justify-between">
                <span className="text-xs text-n500 font-semibold">
                  Originated from inspection request: <strong>{job.inspectionId}</strong>
                </span>
                <Link
                  to={`/admin/inspections/${job.inspectionId}`}
                  className="px-3 py-1.5 bg-primary text-white text-xs font-bold rounded-xl shadow-xs"
                >
                  View Original Inspection File
                </Link>
              </div>
            </div>
          )}
        </div>

        {/* ── Job Timeline Step Tracker ────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900">Job Lifecycle Timeline</h3>

          <ol className="text-xs">
            {job.timeline.map((item, idx) => {
              const last = idx === job.timeline.length - 1;
              return (
                <li key={idx} className="relative flex gap-3 pb-5 last:pb-0">
                  {!last && <span className="absolute left-[4px] top-3 bottom-0 w-px bg-n200" />}
                  <span className={`relative mt-1 w-[9px] h-[9px] rounded-full shrink-0 ring-4 ring-white ${last ? 'bg-primary' : 'bg-n300'}`} />
                  <div className="flex flex-1 flex-col sm:flex-row sm:items-baseline sm:justify-between gap-0.5">
                    <span className={`font-semibold ${last ? 'text-n900' : 'text-n700'}`}>{item.event}</span>
                    <span className="text-n500 tabular">
                      {item.time} · {item.actor}
                    </span>
                  </div>
                </li>
              );
            })}
          </ol>
        </div>

        {/* ── Administrative Actions Card ───────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex items-center justify-between gap-4">
          <div>
            <h4 className="text-sm font-bold text-n900">Administrative Control</h4>
            <p className="text-xs text-n500">Intervene in job operations if necessary</p>
          </div>

          <div className="flex items-center gap-3">
            <button
              onClick={() =>
                setModalConfig({
                  isOpen: true,
                  title: `Cancel Job (${job.id})?`,
                  message: 'Cancelling this job will notify both customer and worker.',
                  confirmText: 'Cancel Job',
                  confirmVariant: 'danger',
                  onConfirm: handleCancelJob,
                })
              }
              className="px-4 py-2 bg-danger-surface hover:bg-danger-border text-danger text-xs font-bold rounded-xl border border-danger-border transition-colors"
            >
              Cancel Job
            </button>
          </div>
        </div>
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
