import React, { useState, useMemo } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import {
  Search,
  Plus,
  Download,
  Upload,
  IndianRupee,
  CheckCircle2,
  AlertTriangle,
  Clock,
  Edit2,
  Eye,
  Trash2,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import ConfirmModal from '../../components/common/ConfirmModal';
import PricingNavTabs from '../../components/pricing/PricingNavTabs';
import { MARKET_PRICES_DATA } from '../../data/marketPrices';
import { SERVICES_DATA } from '../../data/services';
import { useToast } from '../../components/common/ToastContext';

export default function MarketPriceGuide() {
  const { addToast } = useToast();
  const navigate = useNavigate();
  const [prices, setPrices] = useState(MARKET_PRICES_DATA);
  const [searchTerm, setSearchTerm] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');
  const [requestTypeFilter, setRequestTypeFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState('All');
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  // Filter Prices
  const filteredPrices = useMemo(() => {
    return prices.filter((item) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        item.serviceName.toLowerCase().includes(query) ||
        item.categoryName.toLowerCase().includes(query);

      const matchesCategory =
        categoryFilter === 'All' || item.categoryName === categoryFilter;

      const matchesRequestType =
        requestTypeFilter === 'All' || item.requestType === requestTypeFilter;

      const matchesStatus =
        statusFilter === 'All' || item.status === statusFilter;

      return (
        matchesSearch && matchesCategory && matchesRequestType && matchesStatus
      );
    });
  }, [prices, searchTerm, categoryFilter, requestTypeFilter, statusFilter]);

  const handleToggleStatus = (priceId) => {
    setPrices((prev) =>
      prev.map((p) =>
        p.id === priceId
          ? { ...p, status: p.status === 'Active' ? 'Inactive' : 'Active' }
          : p
      )
    );
  };

  return (
    <PageContainer
      title="Market Price Guide"
      subtitle="Configure standard market pricing used across normal bookings and inspection assessments."
      action={
        <div className="flex items-center gap-3">
          <button
            onClick={() => addToast({ title: 'Notice', message: 'Import CSV pricing sheet placeholder...', type: 'info' })}
            className="flex items-center gap-2 bg-white hover:bg-n50 text-n900 px-3.5 py-2 rounded-xl border border-n200 shadow-xs text-xs font-bold transition-colors"
          >
            <Upload className="w-4 h-4 text-n500" />
            <span>Import</span>
          </button>

          <button
            onClick={() => addToast({ title: 'Notice', message: 'Exporting active pricing catalog...', type: 'info' })}
            className="flex items-center gap-2 bg-white hover:bg-n50 text-n900 px-3.5 py-2 rounded-xl border border-n200 shadow-xs text-xs font-bold transition-colors"
          >
            <Download className="w-4 h-4 text-primary" />
            <span>Export</span>
          </button>

          <Link
            to="/admin/pricing/new"
            className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
          >
            <Plus className="w-4 h-4" />
            <span>Add Market Price</span>
          </Link>
        </div>
      }
    >
      {/* Pricing Sub-navigation Tabs */}
      <PricingNavTabs />

      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard
            title="Services With Pricing"
            value="88"
            change="Configured"
            changeType="positive"
            description="Active in guide"
            icon={IndianRupee}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Services Missing Pricing"
            value="5"
            change="Warning"
            changeType="warning"
            description="Needs pricing config"
            icon={AlertTriangle}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
          <StatCard
            title="Active Price Rules"
            value="88"
            change="Live"
            changeType="positive"
            description="Enforced on platform"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Updated This Month"
            value="14"
            change="Recent"
            changeType="positive"
            description="Catalog revisions"
            icon={Clock}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
        </div>

        {/* ── Search & Filter Controls ──────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs flex flex-col lg:flex-row items-center justify-between gap-4">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
            <input
              type="text"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              placeholder="Search service or category..."
              className="w-full pl-10 pr-4 py-2 bg-n50 border border-n200 rounded-xl text-xs text-n900 placeholder-n400 focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary"
            />
          </div>

          <div className="flex flex-wrap items-center gap-3 w-full lg:w-auto">
            {/* Category Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Category:</span>
              <select
                value={categoryFilter}
                onChange={(e) => setCategoryFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Categories</option>
                <option value="Electrical">Electrical</option>
                <option value="Plumbing">Plumbing</option>
                <option value="Carpentry">Carpentry</option>
                <option value="Painting">Painting</option>
                <option value="AC & Appliance Repair">AC & Appliance Repair</option>
              </select>
            </div>

            {/* Request Type */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Type:</span>
              <select
                value={requestTypeFilter}
                onChange={(e) => setRequestTypeFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Request Types</option>
                <option value="Normal">Normal Request</option>
                <option value="Inspection">Inspection Request</option>
                <option value="Both">Both Workflows</option>
              </select>
            </div>

            {/* Status */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Status:</span>
              <select
                value={statusFilter}
                onChange={(e) => setStatusFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Statuses</option>
                <option value="Active">Active</option>
                <option value="Inactive">Inactive</option>
              </select>
            </div>
          </div>
        </div>

        {/* ── Market Price Guide Table ──────────────────────────────── */}
        {filteredPrices.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Service Task</th>
                    <th className="py-3.5 px-4">Category</th>
                    <th className="py-3.5 px-4">Workflow Type</th>
                    <th className="py-3.5 px-4 text-center">Visual Price Range (Min ─ Rec ─ Max)</th>
                    <th className="py-3.5 px-4">Unit</th>
                    <th className="py-3.5 px-4">Updated</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filteredPrices.map((item) => (
                    <tr key={item.id} className="hover:bg-n50 transition-colors">
                      {/* Service Task */}
                      <td className="py-3.5 px-4">
                        <div>
                          <p className="font-bold text-n900">{item.serviceName}</p>
                          <p className="text-[11px] text-n500">{item.id}</p>
                        </div>
                      </td>

                      {/* Category */}
                      <td className="py-3.5 px-4 font-semibold text-n600">
                        {item.categoryName}
                      </td>

                      {/* Request Type */}
                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-1 rounded-md text-[11px] font-bold ${
                            item.requestType === 'Normal'
                              ? 'bg-primary-surface text-primary'
                              : item.requestType === 'Inspection'
                              ? 'bg-info-surface text-sky'
                              : 'bg-purple-surface text-purple'
                          }`}
                        >
                          {item.requestType}
                        </span>
                      </td>

                      {/* Visual Price Range Indicator */}
                      <td className="py-3.5 px-4">
                        <div className="flex flex-col items-center gap-1 min-w-[200px]">
                          <div className="flex items-center justify-between w-full text-[11px] font-bold">
                            <span className="text-n500">
                              Min: ₹{item.minimumPrice.toLocaleString()}
                            </span>
                            <span className="text-primary font-bold">
                              Rec: ₹{item.recommendedPrice.toLocaleString()}
                            </span>
                            <span className="text-n900">
                              Max: ₹{item.maximumPrice.toLocaleString()}
                            </span>
                          </div>
                          <div className="w-full bg-n100 h-2 rounded-full relative overflow-hidden">
                            <div className="absolute inset-y-0 left-0 bg-primary w-full rounded-full" />
                          </div>
                        </div>
                      </td>

                      {/* Price Basis Unit */}
                      <td className="py-3.5 px-4 font-semibold text-n500">
                        {item.priceUnit}
                      </td>

                      {/* Last Updated */}
                      <td className="py-3.5 px-4 text-n500">
                        {item.updatedAt}
                      </td>

                      {/* Status */}
                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                            item.status === 'Active'
                              ? 'bg-success-surface text-success'
                              : 'bg-n100 text-n500'
                          }`}
                        >
                          {item.status}
                        </span>
                      </td>

                      {/* Actions */}
                      <td className="py-3.5 px-4 text-right">
                        <div className="inline-flex items-center gap-1.5">
                          <Link
                            to={`/admin/pricing/${item.id}/edit`}
                            className="p-1.5 rounded-lg text-primary hover:bg-primary-surface font-bold text-xs flex items-center gap-1"
                            title="Edit Pricing"
                          >
                            <Edit2 className="w-3.5 h-3.5" />
                            <span>Edit</span>
                          </Link>

                          <button
                            onClick={() => handleToggleStatus(item.id)}
                            className="px-2 py-1 text-[11px] font-bold text-n500 hover:text-n900 bg-n100 hover:bg-n200 rounded-lg transition-colors"
                          >
                            {item.status === 'Active' ? 'Disable' : 'Enable'}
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
          <EmptyState title="No market pricing rules found" />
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
