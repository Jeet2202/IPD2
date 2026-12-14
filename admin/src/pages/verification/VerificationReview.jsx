import React, { useState, useEffect } from 'react';
import Avatar from '../../components/common/Avatar';
import { useParams, useNavigate } from 'react-router-dom';
import {
  ArrowLeft,
  BadgeCheck,
  CheckCircle2,
  XCircle,
  AlertTriangle,
  FileText,
  User,
  Shield,
  ShieldCheck,
  AlertOctagon,
  RotateCcw,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatusBadge from '../../components/common/StatusBadge';
import ConfirmModal from '../../components/common/ConfirmModal';
import { adminService } from '../../services/adminService';
import { VERIFICATION_REQUESTS } from '../../data/verifications';
import { useToast } from '../../components/common/ToastContext';

export default function VerificationReview() {
  const { addToast } = useToast();
  const { id } = useParams();
  const navigate = useNavigate();

  const initialReq =
    VERIFICATION_REQUESTS.find((v) => v.id === id) || VERIFICATION_REQUESTS[0];

  const [request, setRequest] = useState(initialReq);
  const [selectedIssues, setSelectedIssues] = useState(initialReq.issuesFound || []);
  const [adminNote, setAdminNote] = useState('');
  const [rejectionReason, setRejectionReason] = useState('Invalid identity document');
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Modal State
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  useEffect(() => {
    async function loadDetail() {
      if (!id) return;
      const data = await adminService.getVerificationById(id);
      if (data) {
        const rawStatus = (data.status || '').toLowerCase();
        const displayStatus = (rawStatus === 'verified' || rawStatus === 'approved')
          ? 'Approved'
          : (rawStatus === 'rejected' ? 'Rejected' : 'Pending');

        const prof = (data.skills && data.skills.length > 0)
          ? data.skills.join(', ')
          : (data.verification_type ? data.verification_type.toUpperCase() : 'General Service');

        const firstDocUrl = data.submitted_documents
          ? (Object.values(data.submitted_documents)[0] || '')
          : '';

        setRequest(prev => ({
          ...prev,
          id: data.id || data.verification_id || id,
          workerId: data.worker_id || prev.workerId,
          workerName: data.worker_name || prev.workerName,
          phone: data.worker_phone || prev.phone,
          email: data.worker_email || prev.email,
          profession: prof,
          status: displayStatus,
          submittedDate: (data.submitted_at || data.created_at) ? (data.submitted_at || data.created_at).split('T')[0] : prev.submittedDate,
          documentsCount: data.document_ids?.length || Object.keys(data.submitted_documents || {}).length || 1,
          photo: firstDocUrl,
          submitted_documents: data.submitted_documents || {},
          metadata: data.metadata || {},
          notes: data.notes || '',
        }));
      }
    }
    loadDetail();
  }, [id]);

  // Handle document mark verified / issue toggle
  const handleMarkDoc = (docType, newStatus) => {
    setRequest((prev) => ({
      ...prev,
      kycDetails: {
        ...prev.kycDetails,
        [docType]: {
          ...prev.kycDetails[docType],
          status: newStatus,
        },
      },
    }));
  };

  const handleFinalDecision = async (decisionStatus) => {
    setIsSubmitting(true);
    try {
      const targetAction = decisionStatus === 'Approved' ? 'verified' : (decisionStatus === 'Rejected' ? 'rejected' : 'resubmission_required');
      const res = await adminService.reviewVerification(request.id, targetAction, adminNote);
      if (res) {
        setRequest((prev) => ({ ...prev, status: decisionStatus }));
        addToast({ title: 'Done', message: `Verification status updated to: ${decisionStatus}`, type: 'success' });
        navigate('/admin/verifications');
      } else {
        addToast({ title: 'Something went wrong', message: 'Failed to update verification status. Check backend connection.', type: 'error' });
      }
    } catch (e) {
      addToast({ title: 'Something went wrong', message: `Error updating verification: ${e.message}`, type: 'error' });
    } finally {
      setIsSubmitting(false);
    }
  };

  const toggleIssue = (issueText) => {
    if (selectedIssues.includes(issueText)) {
      setSelectedIssues(selectedIssues.filter((i) => i !== issueText));
    } else {
      setSelectedIssues([...selectedIssues, issueText]);
    }
  };

  return (
    <PageContainer>
      <div className="space-y-6">
        {/* ── Top Header Bar ────────────────────────────────────────── */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <button
            onClick={() => navigate('/admin/verifications')}
            className="inline-flex items-center gap-2 text-xs font-bold text-n500 hover:text-n900 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Verification Requests</span>
          </button>

          <div className="flex items-center gap-2">
            <span className="text-xs text-n500 font-bold">Verification ID:</span>
            <span className="px-3 py-1 rounded-xl bg-white border border-n200 text-xs font-mono font-bold text-n900 shadow-xs">
              {request.id}
            </span>
          </div>
        </div>

        {/* ── Worker Profile Header Banner ──────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <Avatar src={request.photo} name={request.workerName} className="w-16 h-16 sm:w-20 sm:h-20 rounded-xl object-cover ring-4 ring-n50 border border-n200" />
            <div className="space-y-1">
              <div className="flex items-center gap-2 flex-wrap">
                <h1 className="text-xl sm:text-2xl font-bold text-n900 tracking-tight">
                  {request.workerName}
                </h1>
                <span className="px-2.5 py-0.5 rounded-md bg-primary-surface text-primary text-xs font-bold">
                  {request.profession}
                </span>
                <StatusBadge status={request.status} type="verification" />
              </div>
              <p className="text-xs text-n500 font-semibold">
                Worker ID: <strong className="text-n900">{request.workerId}</strong> • Submitted {request.submittedDate}
              </p>
              <p className="text-xs text-n500">
                Documents Progress: <strong className="text-primary">{request.documentsCount}</strong>
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <span className="text-xs font-bold text-n500">Current Review Status:</span>
            <StatusBadge status={request.status} type="verification" />
          </div>
        </div>

        {/* ── Progress Stepper Indicator ────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs">
          <div className="flex items-center justify-between overflow-x-auto text-xs font-bold text-n500 min-w-max gap-4 px-2">
            <span className="text-primary flex items-center gap-1.5">
              <span className="w-5 h-5 rounded-full bg-primary text-white flex items-center justify-center text-[11px]">1</span>
              Personal Info
            </span>
            <span>→</span>
            <span className="text-primary flex items-center gap-1.5">
              <span className="w-5 h-5 rounded-full bg-primary text-white flex items-center justify-center text-[11px]">2</span>
              Aadhaar & PAN
            </span>
            <span>→</span>
            <span className="text-primary flex items-center gap-1.5">
              <span className="w-5 h-5 rounded-full bg-primary text-white flex items-center justify-center text-[11px]">3</span>
              Selfie Match
            </span>
            <span>→</span>
            <span className="text-primary flex items-center gap-1.5">
              <span className="w-5 h-5 rounded-full bg-primary text-white flex items-center justify-center text-[11px]">4</span>
              Skill Certificate
            </span>
            <span>→</span>
            <span className="text-n900 flex items-center gap-1.5">
              <span className="w-5 h-5 rounded-full bg-n900 text-white flex items-center justify-center text-[11px]">5</span>
              Final Decision
            </span>
          </div>
        </div>

        {/* ── Personal Info Card ────────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <div className="flex items-center justify-between border-b border-n100 pb-3">
            <div className="flex items-center gap-2">
              <User className="w-4 h-4 text-primary" />
              <h3 className="text-base font-bold text-n900">
                Personal Information Verification
              </h3>
            </div>
            {request.kycDetails.personalInfo.mismatch && (
              <span className="px-2.5 py-0.5 rounded-md bg-danger-surface text-danger text-xs font-bold flex items-center gap-1">
                <AlertTriangle className="w-3.5 h-3.5" />
                Information Mismatch
              </span>
            )}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4 text-xs">
            <div>
              <p className="text-n500 font-medium">Full Name</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.fullName}
              </p>
            </div>
            <div>
              <p className="text-n500 font-medium">Phone</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.phone}
              </p>
            </div>
            <div>
              <p className="text-n500 font-medium">Email</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.email}
              </p>
            </div>
            <div>
              <p className="text-n500 font-medium">Date of Birth</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.dob}
              </p>
            </div>
            <div>
              <p className="text-n500 font-medium">Gender</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.gender}
              </p>
            </div>
            <div>
              <p className="text-n500 font-medium">Address & PIN</p>
              <p className="font-bold text-n900 mt-0.5">
                {request.kycDetails.personalInfo.address}, {request.kycDetails.personalInfo.city} ({request.kycDetails.personalInfo.pincode})
              </p>
            </div>
          </div>
        </div>

        {/* ── Document Inspection Grid (Aadhaar, PAN) ────────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Aadhaar Section */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                Aadhaar Card Verification
              </h3>
              <StatusBadge
                status={request.kycDetails.aadhaar.status}
                type="verification"
              />
            </div>

            <div className="space-y-3 text-xs">
              <div className="p-3 rounded-xl bg-n50 border border-n200 space-y-1">
                <p className="text-n500">Masked Number:</p>
                <p className="font-mono font-bold text-sm text-n900">
                  {request.kycDetails.aadhaar.number}
                </p>
                <p className="text-n500">Name on Card: <strong className="text-n900">{request.kycDetails.aadhaar.nameOnDoc}</strong></p>
                <p className="text-n500">Address on Card: <strong className="text-n900">{request.kycDetails.aadhaar.addressOnDoc}</strong></p>
              </div>

              <div className="flex items-center gap-2 pt-2">
                <button
                  onClick={() => handleMarkDoc('aadhaar', 'Verified')}
                  className="flex-1 py-2 bg-success-surface hover:bg-success-border text-success text-xs font-bold rounded-xl border border-success-border transition-colors"
                >
                  Mark Verified
                </button>
                <button
                  onClick={() => handleMarkDoc('aadhaar', 'Rejected')}
                  className="flex-1 py-2 bg-danger-surface hover:bg-danger-border text-danger text-xs font-bold rounded-xl border border-danger-border transition-colors"
                >
                  Mark Issue
                </button>
              </div>
            </div>
          </div>

          {/* PAN Section */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                PAN Card Verification
              </h3>
              <StatusBadge
                status={request.kycDetails.pan.status}
                type="verification"
              />
            </div>

            <div className="space-y-3 text-xs">
              <div className="p-3 rounded-xl bg-n50 border border-n200 space-y-1">
                <p className="text-n500">PAN Number:</p>
                <p className="font-mono font-bold text-sm text-n900">
                  {request.kycDetails.pan.number}
                </p>
                <p className="text-n500">Name on Card: <strong className="text-n900">{request.kycDetails.pan.nameOnDoc}</strong></p>
                <p className="text-n500">Uploaded: <strong className="text-n900">{request.kycDetails.pan.uploadDate}</strong></p>
              </div>

              <div className="flex items-center gap-2 pt-2">
                <button
                  onClick={() => handleMarkDoc('pan', 'Verified')}
                  className="flex-1 py-2 bg-success-surface hover:bg-success-border text-success text-xs font-bold rounded-xl border border-success-border transition-colors"
                >
                  Mark Verified
                </button>
                <button
                  onClick={() => handleMarkDoc('pan', 'Rejected')}
                  className="flex-1 py-2 bg-danger-surface hover:bg-danger-border text-danger text-xs font-bold rounded-xl border border-danger-border transition-colors"
                >
                  Mark Issue
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* ── Selfie & Certificate Section ───────────────────────────── */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Selfie Match */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                Selfie & Live Identity Match
              </h3>
              <span className="px-2.5 py-0.5 rounded-md bg-success-surface text-success text-xs font-bold">
                {request.kycDetails.selfie.matchScore}
              </span>
            </div>

            <div className="flex items-center justify-around gap-4 py-2">
              <div className="text-center space-y-2">
                <Avatar src={request.photo} name={request.workerName} className="w-24 h-24 rounded-xl object-cover ring-2 ring-n200 mx-auto" />
                <p className="text-[11px] font-bold text-n500">Live Selfie</p>
              </div>
              <span className="text-xl font-bold text-primary">⇄</span>
              <div className="text-center space-y-2">
                <img src={request.photo || '/doc-placeholder.svg'} alt="Aadhaar Photo" className="w-24 h-24 rounded-xl object-cover ring-2 ring-n200 mx-auto grayscale" />
                <p className="text-[11px] font-bold text-n500">Aadhaar Photo</p>
              </div>
            </div>
          </div>

          {/* Skill Certificate & Police Check */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                Skill Certificate & Background Check
              </h3>
              <StatusBadge
                status={request.kycDetails.certificate.status}
                type="verification"
              />
            </div>

            <div className="space-y-2 text-xs">
              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="font-bold text-n900">
                  {request.kycDetails.certificate.title}
                </p>
                <p className="text-[11px] text-n500 mt-0.5">
                  Issued By: {request.kycDetails.certificate.issuedBy} • Valid: {request.kycDetails.certificate.expiryDate}
                </p>
              </div>

              <div className="p-3 rounded-xl bg-n50 border border-n200">
                <p className="font-bold text-n900">Police Clearance Report</p>
                <p className="text-[11px] text-n500 mt-0.5">
                  {request.kycDetails.policeVerification.notes}
                </p>
              </div>
            </div>
          </div>
        </div>

        {/* ── Issues Selection & Admin Notes ────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900">
            Audit Findings & Flagged Issues
          </h3>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 text-xs font-semibold text-n900">
            {[
              'Name mismatch',
              'DOB mismatch',
              'Address mismatch',
              'Document unclear',
              'Document expired',
              'Certificate invalid',
              'Missing document',
            ].map((issue) => (
              <label
                key={issue}
                className={`flex items-center gap-2 p-2.5 rounded-xl border cursor-pointer transition-colors ${
                  selectedIssues.includes(issue)
                    ? 'bg-danger-surface border-danger text-danger'
                    : 'bg-n50 border-n200 hover:bg-n100'
                }`}
              >
                <input
                  type="checkbox"
                  checked={selectedIssues.includes(issue)}
                  onChange={() => toggleIssue(issue)}
                  className="w-4 h-4 rounded text-danger"
                />
                <span>{issue}</span>
              </label>
            ))}
          </div>

          <textarea
            value={adminNote}
            onChange={(e) => setAdminNote(e.target.value)}
            rows={3}
            placeholder="Add specific administrative reviewer notes regarding document validity or resubmission instructions..."
            className="w-full p-3 bg-n50 border border-n200 rounded-xl text-xs text-n900 focus:outline-none focus:ring-2 focus:ring-primary/20"
          />
        </div>

        {/* ── Final Decision Actions Card ───────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <h3 className="text-base font-bold text-n900">
            Final Verification Decision
          </h3>

          <div className="flex flex-col sm:flex-row items-center gap-4">
            {/* Approve Button */}
            <button
              onClick={() =>
                setModalConfig({
                  isOpen: true,
                  title: `Approve Verification for ${request.workerName}?`,
                  message:
                    'This will mark the worker KYC as Verified and enable active partner job dispatches.',
                  confirmText: 'Approve Verification',
                  confirmVariant: 'primary',
                  onConfirm: () => handleFinalDecision('Approved'),
                })
              }
              className="w-full sm:w-auto px-6 py-3 bg-success hover:bg-success-dark text-white text-xs font-bold rounded-xl shadow-md transition-colors flex items-center justify-center gap-2"
            >
              <CheckCircle2 className="w-4 h-4" />
              <span>APPROVE VERIFICATION</span>
            </button>

            {/* Request Resubmission */}
            <button
              onClick={() =>
                setModalConfig({
                  isOpen: true,
                  title: `Request Document Resubmission?`,
                  message:
                    'Notify worker to re-upload flagged documents with corrected information.',
                  confirmText: 'Request Resubmission',
                  confirmVariant: 'warning',
                  onConfirm: () => handleFinalDecision('Resubmission Required'),
                })
              }
              className="w-full sm:w-auto px-6 py-3 bg-warning hover:bg-warning-dark text-white text-xs font-bold rounded-xl shadow-md transition-colors flex items-center justify-center gap-2"
            >
              <RotateCcw className="w-4 h-4" />
              <span>REQUEST RESUBMISSION</span>
            </button>

            {/* Reject Button */}
            <button
              onClick={() =>
                setModalConfig({
                  isOpen: true,
                  title: `Reject Worker Verification?`,
                  message:
                    'Rejecting verification will restrict the worker from completing onboarding.',
                  confirmText: 'Reject Verification',
                  confirmVariant: 'danger',
                  onConfirm: () => handleFinalDecision('Rejected'),
                })
              }
              className="w-full sm:w-auto px-6 py-3 bg-danger hover:bg-danger-dark text-white text-xs font-bold rounded-xl shadow-md transition-colors flex items-center justify-center gap-2"
            >
              <XCircle className="w-4 h-4" />
              <span>REJECT VERIFICATION</span>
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
