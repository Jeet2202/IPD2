import React, { useState, useMemo, useEffect } from 'react';
import Avatar from '../../components/common/Avatar';
import { useParams, useNavigate, Link } from 'react-router-dom';
import {
  ArrowLeft,
  MessageSquareWarning,
  User,
  HardHat,
  Tag,
  Clock,
  CheckCircle2,
  AlertTriangle,
  FileText,
  Lock,
  Send,
  Eye,
  ExternalLink,
  ShieldCheck,
  RotateCcw,
  AlertCircle,
  Maximize2,
  CheckSquare,
  Square,
  Star,
} from 'lucide-react';
import PageContainer from '../../components/layout/PageContainer';
import ComplaintStatusBadge from '../../components/common/ComplaintStatusBadge';
import PriorityBadge from '../../components/common/PriorityBadge';
import PersonRoleBadge from '../../components/common/PersonRoleBadge';
import Modal from '../../components/common/Modal';
import ConfirmModal from '../../components/common/ConfirmModal';
import EmptyState from '../../components/common/EmptyState';
import { useToast } from '../../components/common/ToastContext';
import { supportService } from '../../services/supportService';

export default function ComplaintDetails() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { addToast } = useToast();

  const [complaint, setComplaint] = useState(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function loadTicket() {
      if (!id) return;
      setIsLoading(true);
      const data = await supportService.getTicketDetails(id);
      setComplaint(data);
      setIsLoading(false);
    }
    loadTicket();
  }, [id]);

  // Active Communication Tab
  const [commTab, setCommTab] = useState('internal'); // customer | worker | internal

  // Communication message inputs
  const [newMessage, setNewMessage] = useState('');

  // Evidence Preview Modal State
  const [previewMedia, setPreviewMedia] = useState(null);

  // Investigation Checklist state
  const [checklist, setChecklist] = useState([
    { key: 'job', label: 'Review Job Details & Booking Notes', completed: true },
    { key: 'inspection', label: 'Check Initial Inspection Report', completed: true },
    { key: 'payment', label: 'Verify Payment & Escrow Amount', completed: true },
    { key: 'chat', label: 'Review Chat & Photo Evidence', completed: true },
    { key: 'customer', label: 'Contact Customer for Details', completed: false },
    { key: 'worker', label: 'Contact Worker for Explanation', completed: false },
  ]);

  // Resolution Modal State
  const [resolveModalOpen, setResolveModalOpen] = useState(false);
  const [resolutionType, setResolutionType] = useState('Refund Approved');
  const [resolutionNotes, setResolutionNotes] = useState('');

  // Reopen Modal State
  const [reopenModalOpen, setReopenModalOpen] = useState(false);

  const toggleChecklist = (key) => {
    setChecklist((prev) =>
      prev.map((item) =>
        item.key === key ? { ...item, completed: !item.completed } : item
      )
    );
  };

  const handleSendMessage = () => {
    if (!newMessage.trim()) return;

    if (commTab === 'internal') {
      const noteObj = {
        id: 'IN-' + Date.now(),
        adminName: 'Admin',
        note: newMessage.trim(),
        timestamp: 'Just now',
      };
      setComplaint((prev) => ({
        ...prev,
        internalNotes: [noteObj, ...(prev?.internalNotes || [])],
      }));
      addToast({
        title: 'Internal Note Added',
        message: 'Note saved securely. Visible to admins only.',
        type: 'success',
      });
    } else if (commTab === 'customer') {
      const msgText = newMessage.trim();
      const msgObj = {
        id: 'CC-' + Date.now(),
        sender: 'Admin',
        senderRole: 'Admin',
        message: msgText,
        timestamp: 'Just now',
      };

      setComplaint((prev) => ({
        ...prev,
        customerCommunication: [...prev.customerCommunication, msgObj],
      }));

      // Async send to backend support API
      supportService.sendAdminReply(complaint.id, msgText).catch((err) => {
        console.warn('Failed to sync message to backend:', err);
      });

      addToast({
        title: 'Message Sent to Customer',
        message: 'Message sent to customer live chat thread.',
        type: 'info',
      });
    } else if (commTab === 'worker') {
      const msgObj = {
        id: 'WC-' + Date.now(),
        sender: 'Suresh Mehta (Admin)',
        senderRole: 'Admin',
        message: newMessage.trim(),
        timestamp: 'Just now',
      };
      setComplaint((prev) => ({
        ...prev,
        workerCommunication: [...prev.workerCommunication, msgObj],
      }));
      addToast({
        title: 'Message Sent to Worker',
        message: 'Notification queued for professional.',
        type: 'info',
      });
    }

    setNewMessage('');
  };

  const handleConfirmResolve = async () => {
    if (!resolutionNotes.trim()) {
      addToast({
        title: 'Resolution Notes Required',
        message: 'Please explain the rationale in resolution notes before resolving.',
        type: 'error',
      });
      return;
    }

    const notesText = resolutionNotes.trim();

    // 1. Optimistic UI update
    setComplaint((prev) => ({
      ...prev,
      status: 'Resolved',
      resolutionType,
      resolutionNotes: notesText,
      resolvedAt: 'Just now',
      timeline: [
        {
          id: 'TL-' + Date.now(),
          event: `Complaint Resolved (${resolutionType})`,
          timestamp: 'Just now',
          actor: 'Admin',
        },
        ...(prev?.timeline || []),
      ],
    }));

    // 2. Persist status change to backend MongoDB
    try {
      await supportService.updateTicketStatus(complaint.id, {
        status: 'resolved',
      });

      // 3. Send automated resolution reply to customer live chat
      await supportService.sendAdminReply(
        complaint.id,
        `[Ticket Resolved] Resolution: ${resolutionType}. Note: ${notesText}`
      );
    } catch (e) {
      console.warn('Failed to sync resolution to backend:', e);
    }

    addToast({
      title: 'Complaint Resolved',
      message: `Complaint ${complaint.id} has been marked as resolved and synced live.`,
      type: 'success',
    });

    setResolveModalOpen(false);
  };

  const handleConfirmReopen = async () => {
    // 1. Optimistic UI update
    setComplaint((prev) => ({
      ...prev,
      status: 'Under Review',
      resolvedAt: null,
      timeline: [
        {
          id: 'TL-' + Date.now(),
          event: 'Complaint Reopened by Admin',
          timestamp: 'Just now',
          actor: 'Admin',
        },
        ...(prev?.timeline || []),
      ],
    }));

    // 2. Persist status change to backend MongoDB
    try {
      await supportService.updateTicketStatus(complaint.id, {
        status: 'open',
      });

      // 3. Send automated reopen note to live chat
      await supportService.sendAdminReply(
        complaint.id,
        '[Ticket Reopened] Admin has reopened this ticket for further investigation.'
      );
    } catch (e) {
      console.warn('Failed to sync reopen to backend:', e);
    }

    addToast({
      title: 'Complaint Reopened',
      message: `Complaint ${complaint.id} moved back to Under Review.`,
      type: 'info',
    });

    setReopenModalOpen(false);
  };

  if (isLoading) {
    return (
      <PageContainer title="Loading Ticket Details...">
        <div className="flex items-center justify-center p-12">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary"></div>
        </div>
      </PageContainer>
    );
  }

  if (!complaint) {
    return (
      <PageContainer title="Complaint Not Found">
        <EmptyState
          title="Support Ticket Not Found"
          description="The requested ticket ID does not exist in backend database."
          actionText="Back to Complaints"
          onAction={() => navigate('/admin/complaints')}
        />
      </PageContainer>
    );
  }

  return (
    <PageContainer
      title={
        <div className="flex items-center gap-3">
          <button
            onClick={() => navigate('/admin/complaints')}
            className="p-1.5 rounded-xl bg-white border border-n200 text-n500 hover:text-n900 hover:bg-n50 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
          </button>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="text-xl sm:text-2xl font-bold text-n900">
              {complaint.id}
            </span>
            <ComplaintStatusBadge status={complaint.status} />
            <PriorityBadge priority={complaint.priority} />
          </div>
        </div>
      }
      subtitle={`Created on ${complaint.createdAt} • Assigned to ${complaint.assignedAdmin || 'Unassigned'}`}
      action={
        <div className="flex items-center gap-2">
          {complaint.status === 'Resolved' ? (
            <button
              onClick={() => setReopenModalOpen(true)}
              className="flex items-center gap-1.5 px-4 py-2 text-xs font-bold text-warning bg-warning-surface hover:bg-warning-border border border-warning-border rounded-xl transition-colors"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              Reopen Complaint
            </button>
          ) : (
            <button
              onClick={() => setResolveModalOpen(true)}
              className="flex items-center gap-1.5 px-4 py-2 text-xs font-bold text-white bg-success hover:bg-success-dark rounded-xl shadow-sm transition-colors"
            >
              <CheckCircle2 className="w-3.5 h-3.5" />
              Resolve Complaint
            </button>
          )}
        </div>
      }
    >
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* LEFT & CENTER COLUMN (2 COLS) */}
        <div className="lg:col-span-2 space-y-6">
          {/* COMPLAINT SUMMARY CARD */}
          <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-4">
            <div className="flex items-start justify-between gap-4 border-b border-n100 pb-3">
              <div>
                <span className="text-[11px] font-bold text-n500">
                  Category / Issue Type
                </span>
                <h3 className="text-base font-bold text-n900">
                  {complaint.subject}
                </h3>
              </div>
              <span className="px-3 py-1 bg-n100 text-n700 text-xs font-bold rounded-lg">
                {complaint.type}
              </span>
            </div>

            <div className="space-y-2">
              <span className="text-xs font-bold text-n500">
                Detailed Description
              </span>
              <p className="text-xs text-n700 leading-relaxed bg-n50 p-4 rounded-xl border border-n200">
                {complaint.description}
              </p>
            </div>
          </div>

          {/* RAISED BY & AGAINST CARDS */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            {/* Raised By Card */}
            <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-3">
              <div className="flex items-center justify-between">
                <span className="text-[11px] font-bold text-n500">
                  Raised By
                </span>
                <PersonRoleBadge role={complaint.raisedByType} />
              </div>
              <div className="flex items-center gap-3">
                <Avatar src={complaint.raisedByAvatar} name={complaint.raisedByName} className="w-12 h-12 rounded-xl object-cover border border-n200" />
                <div>
                  <h4 className="text-sm font-bold text-n900">
                    {complaint.raisedByName}
                  </h4>
                  <p className="text-xs text-n500">
                    ID: {complaint.raisedById}
                  </p>
                  <p className="text-xs text-n500">
                    {complaint.raisedByPhone}
                  </p>
                </div>
              </div>
              <div className="pt-2 border-t border-n100 flex items-center justify-between">
                <span className="text-xs text-n500">
                  Rating: <strong className="text-n900"><Star className="inline w-3.5 h-3.5 fill-warning text-warning -mt-0.5" /> {complaint.raisedByRating}</strong>
                </span>
                {complaint.raisedByType === 'Customer' ? (
                  <Link
                    to={`/admin/customers/${complaint.raisedById}`}
                    className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
                  >
                    View Customer <ExternalLink className="w-3 h-3" />
                  </Link>
                ) : (
                  <Link
                    to={`/admin/workers/${complaint.raisedById}`}
                    className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
                  >
                    View Worker <ExternalLink className="w-3 h-3" />
                  </Link>
                )}
              </div>
            </div>

            {/* Against Card */}
            <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-3">
              <div className="flex items-center justify-between">
                <span className="text-[11px] font-bold text-n500">
                  Complaint Against
                </span>
                <PersonRoleBadge role={complaint.againstType} />
              </div>
              <div className="flex items-center gap-3">
                <Avatar src={complaint.againstAvatar} name={complaint.againstName} className="w-12 h-12 rounded-xl object-cover border border-n200" />
                <div>
                  <h4 className="text-sm font-bold text-n900">
                    {complaint.againstName}
                  </h4>
                  <p className="text-xs text-n500">
                    ID: {complaint.againstId}
                  </p>
                  <p className="text-xs text-n500">
                    {complaint.againstPhone}
                  </p>
                </div>
              </div>
              <div className="pt-2 border-t border-n100 flex items-center justify-between">
                <span className="text-xs text-n500">
                  Rating: <strong className="text-n900"><Star className="inline w-3.5 h-3.5 fill-warning text-warning -mt-0.5" /> {complaint.againstRating || 4.8}</strong>
                </span>
                {complaint.againstType === 'Customer' ? (
                  <Link
                    to={`/admin/customers/${complaint.againstId}`}
                    className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
                  >
                    View Customer <ExternalLink className="w-3 h-3" />
                  </Link>
                ) : (
                  <Link
                    to={`/admin/workers/${complaint.againstId}`}
                    className="text-xs font-bold text-primary hover:underline flex items-center gap-1"
                  >
                    View Worker <ExternalLink className="w-3 h-3" />
                  </Link>
                )}
              </div>
            </div>
          </div>

          {/* RELATED RECORD SUMMARY */}
          {complaint.referenceSummary && (
            <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-3">
              <div className="flex items-center justify-between">
                <span className="text-xs font-bold text-n500 flex items-center gap-1.5">
                  <Tag className="w-3.5 h-3.5 text-primary" />
                  Related Platform Record ({complaint.referenceType})
                </span>
                <span className="font-mono font-bold text-xs text-primary bg-primary-surface px-2.5 py-1 rounded-lg">
                  {complaint.referenceId}
                </span>
              </div>

              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 bg-n50 p-3.5 rounded-xl border border-n200 text-xs">
                <div>
                  <span className="text-n500 block text-[11px] font-bold">
                    Service / Subject
                  </span>
                  <span className="font-bold text-n900">
                    {complaint.referenceSummary.service || complaint.referenceSummary.professional || 'N/A'}
                  </span>
                </div>
                <div>
                  <span className="text-n500 block text-[11px] font-bold">
                    Amount / Charge
                  </span>
                  <span className="font-bold text-n900">
                    ₹{complaint.referenceSummary.amount || complaint.referenceSummary.visitingCharge || 0}
                  </span>
                </div>
                <div>
                  <span className="text-n500 block text-[11px] font-bold">
                    Date
                  </span>
                  <span className="font-semibold text-n700">
                    {complaint.referenceSummary.date || complaint.createdAt.split(' ')[0]}
                  </span>
                </div>
                <div>
                  <span className="text-n500 block text-[11px] font-bold">
                    Status
                  </span>
                  <span className="font-bold text-primary">
                    {complaint.referenceSummary.status || complaint.referenceSummary.reportStatus}
                  </span>
                </div>
              </div>

              <div className="flex justify-end">
                {complaint.referenceType === 'Job' && (
                  <Link
                    to={`/admin/jobs/${complaint.referenceId}`}
                    className="inline-flex items-center gap-1.5 text-xs font-bold text-primary hover:bg-primary-surface px-3 py-1.5 rounded-lg transition-colors"
                  >
                    Investigate Full Job Record <ExternalLink className="w-3.5 h-3.5" />
                  </Link>
                )}
                {complaint.referenceType === 'Inspection' && (
                  <Link
                    to={`/admin/inspections/${complaint.referenceId}`}
                    className="inline-flex items-center gap-1.5 text-xs font-bold text-primary hover:bg-primary-surface px-3 py-1.5 rounded-lg transition-colors"
                  >
                    Investigate Full Inspection <ExternalLink className="w-3.5 h-3.5" />
                  </Link>
                )}
                {complaint.referenceType === 'Refund' && (
                  <Link
                    to="/admin/refunds"
                    className="inline-flex items-center gap-1.5 text-xs font-bold text-primary hover:bg-primary-surface px-3 py-1.5 rounded-lg transition-colors"
                  >
                    Investigate Refunds Dashboard <ExternalLink className="w-3.5 h-3.5" />
                  </Link>
                )}
              </div>
            </div>
          )}

          {/* COMPLAINT EVIDENCE GALLERY */}
          <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-4">
            <h4 className="text-xs font-bold text-n500">
              Submitted Evidence & Attachments ({complaint.evidence.length})
            </h4>

            {complaint.evidence.length === 0 ? (
              <p className="text-xs text-n400 italic">
                No photo or document attachments submitted with this complaint.
              </p>
            ) : (
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                {complaint.evidence.map((item) => (
                  <div
                    key={item.id}
                    className="flex items-center justify-between p-3 bg-n50 border border-n200 rounded-xl group hover:border-primary transition-all"
                  >
                    <div className="flex items-center gap-3 overflow-hidden">
                      {item.type === 'Photo' ? (
                        <img
                          src={item.url}
                          alt={item.title}
                          className="w-10 h-10 rounded-lg object-cover border border-n200"
                        />
                      ) : (
                        <div className="w-10 h-10 rounded-lg bg-primary-surface text-primary flex items-center justify-center font-bold text-xs">
                          <FileText className="w-5 h-5" />
                        </div>
                      )}
                      <div className="truncate">
                        <h5 className="text-xs font-bold text-n900 truncate">
                          {item.title}
                        </h5>
                        <span className="text-[11px] text-n500">
                          {item.type} • {item.size}
                        </span>
                      </div>
                    </div>
                    {item.type === 'Photo' && (
                      <button
                        onClick={() => setPreviewMedia(item)}
                        className="p-1.5 text-n500 hover:text-primary hover:bg-primary-surface rounded-lg transition-colors"
                        title="Preview Evidence"
                      >
                        <Maximize2 className="w-4 h-4" />
                      </button>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* CONVERSATION & COMMUNICATION TABS */}
          <div className="bg-white rounded-xl border border-n200 shadow-2xs overflow-hidden space-y-4">
            {/* Tabs Bar */}
            <div className="flex border-b border-n200 bg-n50 p-2 gap-2">
              <button
                onClick={() => setCommTab('internal')}
                className={`flex-1 py-2 px-3 text-xs font-bold rounded-xl transition-all flex items-center justify-center gap-1.5 ${
                  commTab === 'internal'
                    ? 'bg-warning-surface text-warning-deep border border-warning-border shadow-2xs'
                    : 'text-n500 hover:text-n900'
                }`}
              >
                <Lock className="w-3.5 h-3.5 text-warning" />
                Internal Admin Notes ({complaint.internalNotes.length})
              </button>
              <button
                onClick={() => setCommTab('customer')}
                className={`flex-1 py-2 px-3 text-xs font-bold rounded-xl transition-all flex items-center justify-center gap-1.5 ${
                  commTab === 'customer'
                    ? 'bg-primary-surface text-primary font-semibold'
                    : 'text-n500 hover:text-n900'
                }`}
              >
                <User className="w-3.5 h-3.5" />
                Customer Chat ({complaint.customerCommunication.length})
              </button>
              <button
                onClick={() => setCommTab('worker')}
                className={`flex-1 py-2 px-3 text-xs font-bold rounded-xl transition-all flex items-center justify-center gap-1.5 ${
                  commTab === 'worker'
                    ? 'bg-primary-surface text-primary font-semibold'
                    : 'text-n500 hover:text-n900'
                }`}
              >
                <HardHat className="w-3.5 h-3.5" />
                Worker Chat ({complaint.workerCommunication.length})
              </button>
            </div>

            {/* Tab Content Box */}
            <div className="p-5 space-y-4">
              {/* INTERNAL NOTES WARNING BANNER */}
              {commTab === 'internal' && (
                <div className="p-3 rounded-xl bg-warning-surface border border-warning-border text-warning-deep text-xs font-semibold flex items-center gap-2">
                  <Lock className="w-4 h-4 shrink-0 text-warning" />
                  <span>
                    <strong>CONFIDENTIAL:</strong> Internal Admin Notes are strictly visible to admins only. Not shared with customer or professional.
                  </span>
                </div>
              )}

              {/* Message History List */}
              <div className="space-y-3 max-h-72 overflow-y-auto pr-1">
                {commTab === 'internal' && (
                  complaint.internalNotes.length === 0 ? (
                    <p className="text-xs text-n400 italic py-4 text-center">
                      No internal admin notes recorded yet.
                    </p>
                  ) : (
                    complaint.internalNotes.map((note) => (
                      <div
                        key={note.id}
                        className="p-3.5 bg-warning-surface border border-warning-border rounded-xl space-y-1"
                      >
                        <div className="flex items-center justify-between text-[11px]">
                          <span className="font-bold text-warning-deep">
                            {note.adminName}
                          </span>
                          <span className="text-warning-dark font-medium">
                            {note.timestamp}
                          </span>
                        </div>
                        <p className="text-xs text-warning-deep leading-relaxed">
                          {note.note}
                        </p>
                      </div>
                    ))
                  )
                )}

                {commTab === 'customer' && (
                  complaint.customerCommunication.length === 0 ? (
                    <p className="text-xs text-n400 italic py-4 text-center">
                      No customer chat transcript on file.
                    </p>
                  ) : (
                    complaint.customerCommunication.map((msg) => (
                      <div
                        key={msg.id}
                        className={`p-3.5 rounded-xl border space-y-1 max-w-[85%] ${
                          msg.senderRole === 'Admin'
                            ? 'ml-auto bg-primary-surface border-primary-border'
                            : 'bg-n50 border-n200'
                        }`}
                      >
                        <div className="flex items-center justify-between text-[11px] gap-2">
                          <span className="font-bold text-n900">
                            {msg.sender}
                          </span>
                          <span className="text-n500">{msg.timestamp}</span>
                        </div>
                        <p className="text-xs text-n700">{msg.message}</p>
                      </div>
                    ))
                  )
                )}

                {commTab === 'worker' && (
                  complaint.workerCommunication.length === 0 ? (
                    <p className="text-xs text-n400 italic py-4 text-center">
                      No worker communication transcript recorded.
                    </p>
                  ) : (
                    complaint.workerCommunication.map((msg) => (
                      <div
                        key={msg.id}
                        className={`p-3.5 rounded-xl border space-y-1 max-w-[85%] ${
                          msg.senderRole === 'Admin'
                            ? 'ml-auto bg-primary-surface border-primary-border'
                            : 'bg-n50 border-n200'
                        }`}
                      >
                        <div className="flex items-center justify-between text-[11px] gap-2">
                          <span className="font-bold text-n900">
                            {msg.sender}
                          </span>
                          <span className="text-n500">{msg.timestamp}</span>
                        </div>
                        <p className="text-xs text-n700">{msg.message}</p>
                      </div>
                    ))
                  )
                )}
              </div>

              {/* Message Composer Input */}
              <div className="flex items-center gap-2 pt-2 border-t border-n100">
                <input
                  type="text"
                  placeholder={
                    commTab === 'internal'
                      ? 'Add internal admin note...'
                      : commTab === 'customer'
                      ? 'Message customer Ananya...'
                      : 'Message worker Sunil...'
                  }
                  value={newMessage}
                  onChange={(e) => setNewMessage(e.target.value)}
                  onKeyDown={(e) => e.key === 'Enter' && handleSendMessage()}
                  className="flex-1 px-3.5 py-2.5 text-xs bg-n50 border border-n200 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
                <button
                  onClick={handleSendMessage}
                  className="px-4 py-2.5 bg-primary hover:bg-primary-dark text-white text-xs font-bold rounded-xl transition-colors flex items-center gap-1.5 shadow-sm shrink-0"
                >
                  <Send className="w-3.5 h-3.5" />
                  Post
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* RIGHT COLUMN (1 COL) — CHECKLIST & TIMELINE */}
        <div className="space-y-6">
          {/* ADMIN INVESTIGATION CHECKLIST */}
          <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-4">
            <div className="flex items-center justify-between">
              <h4 className="text-xs font-bold text-n500">
                Investigation Checklist
              </h4>
              <span className="text-xs font-bold text-primary bg-primary-surface px-2 py-0.5 rounded-full">
                {checklist.filter((i) => i.completed).length} / {checklist.length}
              </span>
            </div>

            <div className="space-y-2">
              {checklist.map((item) => (
                <button
                  key={item.key}
                  onClick={() => toggleChecklist(item.key)}
                  className={`w-full text-left p-3 rounded-xl border text-xs font-semibold transition-all flex items-center gap-2.5 ${
                    item.completed
                      ? 'bg-success-surface/40 border-success-border text-success-deep'
                      : 'bg-n50 border-n200 text-n600 hover:bg-n100'
                  }`}
                >
                  {item.completed ? (
                    <CheckSquare className="w-4 h-4 text-success shrink-0" />
                  ) : (
                    <Square className="w-4 h-4 text-n400 shrink-0" />
                  )}
                  <span className={item.completed ? 'line-through opacity-80' : ''}>
                    {item.label}
                  </span>
                </button>
              ))}
            </div>
          </div>

          {/* RESOLUTION STATUS / NOTES IF RESOLVED */}
          {complaint.resolutionType && (
            <div className="bg-success-surface/60 rounded-xl p-5 border border-success-border shadow-2xs space-y-3">
              <div className="flex items-center gap-2 text-success-dark">
                <CheckCircle2 className="w-5 h-5" />
                <h4 className="text-sm font-bold">
                  Resolution: {complaint.resolutionType}
                </h4>
              </div>
              <p className="text-xs text-success-deep bg-white p-3 rounded-xl border border-success-border leading-relaxed">
                {complaint.resolutionNotes}
              </p>
              <span className="text-[11px] font-bold text-success-dark block text-right">
                Resolved at {complaint.resolvedAt || 'Recent'}
              </span>
            </div>
          )}

          {/* CASE TIMELINE */}
          <div className="bg-white rounded-xl p-5 border border-n200 shadow-2xs space-y-4">
            <h4 className="text-xs font-bold text-n500">
              Audit Timeline
            </h4>

            <div className="relative pl-5 space-y-4 before:absolute before:left-2 before:top-2 before:bottom-2 before:w-0.5 before:bg-n200">
              {complaint.timeline.map((event) => (
                <div key={event.id} className="relative">
                  <span className="absolute -left-5 top-1 w-2.5 h-2.5 rounded-full bg-primary ring-4 ring-white" />
                  <div className="space-y-0.5">
                    <h5 className="text-xs font-bold text-n900">
                      {event.event}
                    </h5>
                    <div className="flex items-center gap-2 text-[11px] text-n500">
                      <span>{event.timestamp}</span>
                      <span>•</span>
                      <span className="font-semibold text-n700">
                        {event.actor}
                      </span>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* RESOLUTION MODAL */}
      <Modal
        isOpen={resolveModalOpen}
        onClose={() => setResolveModalOpen(false)}
        title={`Resolve Complaint ${complaint.id}`}
      >
        <div className="space-y-4 py-2">
          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Select Resolution Decision
            </label>
            <select
              value={resolutionType}
              onChange={(e) => setResolutionType(e.target.value)}
              className="w-full p-2.5 text-xs font-semibold bg-n50 border border-n200 rounded-xl"
            >
              <option value="No Action Required">No Action Required</option>
              <option value="Warning Issued">Warning Issued</option>
              <option value="Refund Approved">Refund Approved</option>
              <option value="Partial Refund">Partial Refund</option>
              <option value="Worker Penalty Placeholder">Worker Penalty Placeholder</option>
              <option value="Customer Warning">Customer Warning</option>
              <option value="Account Suspension">Account Suspension</option>
              <option value="Request More Information">Request More Information</option>
              <option value="Other">Other</option>
            </select>
          </div>

          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Resolution Notes & Justification <span className="text-danger-dark">*</span>
            </label>
            <textarea
              rows={4}
              placeholder="Explain final findings, financial adjustments, or warning directives..."
              value={resolutionNotes}
              onChange={(e) => setResolutionNotes(e.target.value)}
              className="w-full p-3 text-xs bg-n50 border border-n200 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/20"
            />
          </div>

          <div className="flex justify-end gap-2 pt-3 border-t border-n200">
            <button
              onClick={() => setResolveModalOpen(false)}
              className="px-4 py-2 text-xs font-bold text-n500 hover:text-n900 bg-n100 rounded-xl"
            >
              Cancel
            </button>
            <button
              onClick={handleConfirmResolve}
              className="px-4 py-2 text-xs font-bold text-white bg-success hover:bg-success-dark rounded-xl shadow-sm"
            >
              Confirm Resolution
            </button>
          </div>
        </div>
      </Modal>

      {/* REOPEN CONFIRM MODAL */}
      <ConfirmModal
        isOpen={reopenModalOpen}
        onClose={() => setReopenModalOpen(false)}
        onConfirm={handleConfirmReopen}
        title="Reopen Complaint?"
        message={`Are you sure you want to reopen complaint ${complaint.id}? Status will revert to Under Review.`}
        confirmText="Reopen Complaint"
        type="warning"
      />

      {/* MEDIA PREVIEW MODAL */}
      <Modal
        isOpen={!!previewMedia}
        onClose={() => setPreviewMedia(null)}
        title={previewMedia?.title || 'Evidence Preview'}
      >
        {previewMedia && (
          <div className="space-y-3 p-2">
            <img
              src={previewMedia.url}
              alt={previewMedia.title}
              className="w-full h-auto max-h-[70vh] object-contain rounded-xl border border-n200"
            />
            <div className="flex justify-between items-center text-xs text-n500">
              <span>{previewMedia.title}</span>
              <span>{previewMedia.size}</span>
            </div>
          </div>
        )}
      </Modal>
    </PageContainer>
  );
}
