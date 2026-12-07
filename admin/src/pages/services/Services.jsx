import React, { useState, useMemo, useEffect } from 'react';
import {
  Search,
  Plus,
  Wrench,
  CheckCircle2,
  SearchCheck,
  Tag,
  Edit2,
  Trash2,
  X,
  IndianRupee,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import ConfirmModal from '../../components/common/ConfirmModal';
import { adminService } from '../../services/adminService';
import { SERVICE_CATEGORIES } from '../../data/serviceCategories';
import { useToast } from '../../components/common/ToastContext';

export default function Services() {
  const { addToast } = useToast();
  const [services, setServices] = useState([]);
  const [categories, setCategories] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('All');
  const [statusFilter, setStatusFilter] = useState('All');
  const [requestTypeFilter, setRequestTypeFilter] = useState('All');

  // Modal States
  const [isFormModalOpen, setIsFormModalOpen] = useState(false);
  const [editingService, setEditingService] = useState(null);
  const [formData, setFormData] = useState({
    name: '',
    categoryId: 'CAT-101',
    description: '',
    requestType: 'Normal', // Normal | Inspection | Both
    status: 'Active',
    estimatedDuration: '45 mins',
    basePrice: '',
    minPrice: '',
    maxPrice: '',
  });
  const [detailCategoryId, setDetailCategoryId] = useState(null);
  const [isLoadingDetail, setIsLoadingDetail] = useState(false);
  const [isSaving, setIsSaving] = useState(false);
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  useEffect(() => {
    async function loadData() {
      setIsLoading(true);
      const [svcData, catData] = await Promise.all([
        adminService.getServices(),
        adminService.getCategories(),
      ]);
      if (Array.isArray(svcData) && svcData.length > 0) {
        const normalized = svcData.map(s => ({
          id: s.service_id || s.id,
          name: s.name,
          categoryId: 'CAT-101',
          categoryName: s.category || 'General',
          requestType: 'Normal',
          basePrice: s.base_price ?? null,
          visitingCharge: 99.0,
          status: s.is_active ? 'Active' : 'Inactive',
          estimatedDuration: `${s.duration_minutes || 45} mins`,
          description: s.name + ' professional service provided by verified partners.',
        }));
        setServices(normalized);
      }
      if (Array.isArray(catData)) {
        setCategories(catData);
      }
      setIsLoading(false);
    }
    loadData();
  }, []);

  // Real categories from the backend when available; the bundled sample list otherwise.
  const liveCategories = useMemo(
    () =>
      categories
        .filter((c) => c && (c.category_id || c.id))
        .map((c) => ({ id: c.category_id || c.id, name: c.name, isActive: c.is_active !== false })),
    [categories]
  );
  const hasLiveCategories = liveCategories.length > 0;
  const categoryOptions = hasLiveCategories
    ? liveCategories
    : SERVICE_CATEGORIES.map((c) => ({ id: c.id, name: c.name, isActive: true }));

  // Filter Services
  const filteredServices = useMemo(() => {
    return services.filter((svc) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        svc.name.toLowerCase().includes(query) ||
        svc.categoryName.toLowerCase().includes(query) ||
        svc.description.toLowerCase().includes(query);

      const matchesCategory =
        categoryFilter === 'All' || svc.categoryId === categoryFilter;

      const matchesStatus =
        statusFilter === 'All' || svc.status === statusFilter;

      const matchesType =
        requestTypeFilter === 'All' || svc.requestType === requestTypeFilter;

      return matchesSearch && matchesCategory && matchesStatus && matchesType;
    });
  }, [services, searchTerm, categoryFilter, statusFilter, requestTypeFilter]);

  const handleOpenAdd = () => {
    setEditingService(null);
    setDetailCategoryId(null);
    const firstActive = categoryOptions.find((c) => c.isActive) || categoryOptions[0];
    setFormData({
      name: '',
      categoryId: firstActive ? firstActive.id : 'CAT-101',
      description: '',
      requestType: 'Normal',
      status: 'Active',
      estimatedDuration: '45 mins',
      basePrice: '',
      minPrice: '',
      maxPrice: '',
    });
    setIsFormModalOpen(true);
  };

  const handleOpenEdit = async (svc) => {
    setEditingService(svc);
    setDetailCategoryId(null);
    setFormData({
      name: svc.name,
      categoryId: svc.categoryId,
      description: '',
      requestType: svc.requestType,
      status: svc.status,
      estimatedDuration: svc.estimatedDuration,
      basePrice: '',
      minPrice: '',
      maxPrice: '',
    });
    setIsFormModalOpen(true);

    // Pull the real record so the form edits what is actually stored (incl. prices).
    setIsLoadingDetail(true);
    try {
      const d = await adminService.getServiceDetail(svc.id);
      setDetailCategoryId(d.category_id || null);
      setFormData((prev) => ({
        ...prev,
        name: d.title || prev.name,
        categoryId: d.category_id || prev.categoryId,
        description: d.description || '',
        estimatedDuration: d.estimated_duration_minutes
          ? `${d.estimated_duration_minutes} mins`
          : prev.estimatedDuration,
        status: d.is_active === false ? 'Inactive' : 'Active',
        basePrice: d.base_price ?? '',
        minPrice: d.minimum_price ?? '',
        maxPrice: d.maximum_price ?? '',
      }));
    } catch (err) {
      addToast({ title: 'Could not load service', message: err.message, type: 'error' });
    } finally {
      setIsLoadingDetail(false);
    }
  };

  const toNumber = (v) => (v === '' || v === null || v === undefined ? null : Number(v));

  // Same rule the backend applies on create: minimum <= base <= maximum.
  const priceProblem = (base, min, max) => {
    if ([base, min, max].some((v) => v !== null && (Number.isNaN(v) || v < 0))) return 'Prices must be 0 or more.';
    if (min !== null && max !== null && min > max) return 'Minimum price cannot be more than maximum price.';
    if (base !== null && min !== null && base < min) return 'Base price cannot be less than minimum price.';
    if (base !== null && max !== null && base > max) return 'Base price cannot be more than maximum price.';
    return null;
  };

  const handleSaveService = async (e) => {
    e.preventDefault();
    if (!formData.name.trim()) return;

    const catObj = categoryOptions.find((c) => c.id === formData.categoryId);
    const catName = catObj ? catObj.name : 'General';
    const basePrice = toNumber(formData.basePrice);
    const minPrice = toNumber(formData.minPrice);
    const maxPrice = toNumber(formData.maxPrice);
    const minutes = parseInt(formData.estimatedDuration, 10);
    const problem = priceProblem(basePrice, minPrice, maxPrice);
    if (problem) {
      addToast({ title: 'Check prices', message: problem, type: 'error' });
      return;
    }

    if (editingService) {
      const payload = {
        title: formData.name.trim(),
        is_active: formData.status === 'Active',
        ...(formData.description.trim() ? { description: formData.description.trim() } : {}),
        ...(basePrice !== null ? { base_price: basePrice } : {}),
        ...(minPrice !== null ? { minimum_price: minPrice } : {}),
        ...(maxPrice !== null ? { maximum_price: maxPrice } : {}),
        ...(minutes > 0 ? { estimated_duration_minutes: minutes } : {}),
        ...(hasLiveCategories && detailCategoryId && formData.categoryId !== detailCategoryId
          ? { category_id: formData.categoryId }
          : {}),
      };

      setIsSaving(true);
      try {
        await adminService.updateService(editingService.id, payload);
        setServices((prev) =>
          prev.map((s) =>
            s.id === editingService.id
              ? {
                  ...s,
                  name: payload.title,
                  status: formData.status,
                  estimatedDuration: formData.estimatedDuration,
                  ...(payload.category_id ? { categoryName: catName } : {}),
                }
              : s
          )
        );
        addToast({ title: 'Service saved', message: `${payload.title} was updated.`, type: 'success' });
        setIsFormModalOpen(false);
      } catch (err) {
        addToast({ title: 'Could not save service', message: err.message, type: 'error' });
      } finally {
        setIsSaving(false);
      }
      return;
    }

    // ── Create ──
    if (!hasLiveCategories) {
      addToast({ title: 'Backend not reachable', message: 'Categories could not be loaded, so the service cannot be saved right now.', type: 'error' });
      return;
    }
    if (catObj && !catObj.isActive) {
      addToast({ title: 'Inactive category', message: `Activate ${catObj.name} first, or pick another category.`, type: 'error' });
      return;
    }
    if (basePrice === null) {
      addToast({ title: 'Base price needed', message: 'Enter the base price for this service.', type: 'error' });
      return;
    }
    if (!(minutes > 0)) {
      addToast({ title: 'Duration needed', message: 'Enter the estimated duration in minutes, e.g. 45 mins.', type: 'error' });
      return;
    }

    const payload = {
      category_id: formData.categoryId,
      title: formData.name.trim(),
      ...(formData.description.trim() ? { description: formData.description.trim() } : {}),
      base_price: basePrice,
      ...(minPrice !== null ? { minimum_price: minPrice } : {}),
      ...(maxPrice !== null ? { maximum_price: maxPrice } : {}),
      estimated_duration_minutes: minutes,
      is_active: formData.status === 'Active',
    };

    setIsSaving(true);
    try {
      const created = await adminService.createService(payload);
      setServices((prev) => [
        ...prev,
        {
          id: created?.id || created?.service_id,
          name: created?.title || payload.title,
          categoryId: formData.categoryId,
          categoryName: catName,
          requestType: formData.requestType,
          basePrice: created?.base_price ?? basePrice,
          status: (created?.is_active ?? payload.is_active) ? 'Active' : 'Inactive',
          estimatedDuration: `${created?.estimated_duration_minutes || minutes} mins`,
          description: payload.description || '',
          workerCount: 0,
          jobCount: 0,
        },
      ]);
      addToast({ title: 'Service created', message: `${payload.title} was added to ${catName}.`, type: 'success' });
      setIsFormModalOpen(false);
    } catch (err) {
      addToast({ title: 'Could not create service', message: err.message, type: 'error' });
    } finally {
      setIsSaving(false);
    }
  };

  // Backend soft-deletes (is_active = false), so the row stays and shows as Inactive.
  const handleDeleteService = async (svcId) => {
    try {
      await adminService.deactivateService(svcId);
      setServices((prev) => prev.map((s) => (s.id === svcId ? { ...s, status: 'Inactive' } : s)));
      addToast({ title: 'Service deactivated', message: 'It is hidden from customers and can be re-activated from Edit.', type: 'success' });
    } catch (err) {
      addToast({ title: 'Could not deactivate service', message: err.message, type: 'error' });
    }
  };

  return (
    <PageContainer
      title="Services"
      subtitle="Manage service tasks available for customer requests and inspections."
      action={
        <button
          onClick={handleOpenAdd}
          className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
        >
          <Plus className="w-4 h-4" />
          <span>Add Service Task</span>
        </button>
      }
    >
      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard
            title="Total Services"
            value="93"
            change="Tasks"
            changeType="positive"
            description="Across all trades"
            icon={Wrench}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Active Tasks"
            value="88"
            change="Live"
            changeType="positive"
            description="Bookable online"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Normal Booking"
            value="72"
            change="Catalog Price"
            changeType="positive"
            description="Direct price tasks"
            icon={Tag}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
          <StatCard
            title="Inspection Enabled"
            value="38"
            change="Diagnosis"
            changeType="warning"
            description="Inspection requests"
            icon={SearchCheck}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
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
              placeholder="Search service tasks..."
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
                {SERVICE_CATEGORIES.map((cat) => (
                  <option key={cat.id} value={cat.id}>
                    {cat.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Request Type Filter */}
            <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
              <span className="text-n500 font-semibold">Workflow:</span>
              <select
                value={requestTypeFilter}
                onChange={(e) => setRequestTypeFilter(e.target.value)}
                className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
              >
                <option value="All">All Workflows</option>
                <option value="Normal">Normal Request</option>
                <option value="Inspection">Inspection Request</option>
                <option value="Both">Both Enabled</option>
              </select>
            </div>

            {/* Status Filter */}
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

        {/* ── Services Table ────────────────────────────────────────── */}
        {filteredServices.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Service Task</th>
                    <th className="py-3.5 px-4">Category</th>
                    <th className="py-3.5 px-4">Workflow Type</th>
                    <th className="py-3.5 px-4 text-center">Workers</th>
                    <th className="py-3.5 px-4 text-center">Jobs Done</th>
                    <th className="py-3.5 px-4">Market Price</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filteredServices.map((svc) => (
                    <tr key={svc.id} className="hover:bg-n50 transition-colors">
                      <td className="py-3.5 px-4">
                        <div>
                          <p className="font-bold text-n900">{svc.name}</p>
                          <p className="text-[11px] text-n500">
                            {svc.id} • {svc.estimatedDuration}
                          </p>
                        </div>
                      </td>

                      <td className="py-3.5 px-4 font-semibold text-n600">
                        {svc.categoryName}
                      </td>

                      {/* Request Type Badge */}
                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-1 rounded-md text-[11px] font-bold ${
                            svc.requestType === 'Normal'
                              ? 'bg-primary-surface text-primary'
                              : svc.requestType === 'Inspection'
                              ? 'bg-info-surface text-sky'
                              : 'bg-purple-surface text-purple'
                          }`}
                        >
                          {svc.requestType}
                        </span>
                      </td>

                      <td className="py-3.5 px-4 text-center font-bold">
                        {svc.workerCount}
                      </td>

                      <td className="py-3.5 px-4 text-center font-bold">
                        {svc.jobCount}
                      </td>

                      <td className="py-3.5 px-4">
                        <span className="inline-flex items-center gap-1 text-[11px] font-bold text-success">
                          <IndianRupee className="w-3 h-3" />
                          Configured
                        </span>
                      </td>

                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                            svc.status === 'Active'
                              ? 'bg-success-surface text-success'
                              : 'bg-n100 text-n500'
                          }`}
                        >
                          {svc.status}
                        </span>
                      </td>

                      <td className="py-3.5 px-4 text-right">
                        <div className="inline-flex items-center gap-2">
                          <button
                            onClick={() =>
                              addToast({ title: 'Notice', message: `Market Pricing configuration for ${svc.name} will be added in the next pricing module.`, type: 'info' })
                            }
                            className="px-2 py-1 bg-n50 hover:bg-n100 text-primary font-bold text-[11px] rounded-lg border border-n200"
                          >
                            Configure Price
                          </button>
                          <button
                            onClick={() => handleOpenEdit(svc)}
                            className="p-1.5 rounded-lg text-n600 hover:bg-n100"
                            title="Edit Service"
                          >
                            <Edit2 className="w-4 h-4" />
                          </button>
                          <button
                            onClick={() =>
                              setModalConfig({
                                isOpen: true,
                                title: `Deactivate ${svc.name}?`,
                                message:
                                  'It will be hidden from customer search. Existing bookings are not affected, and you can re-activate it from Edit.',
                                confirmText: 'Deactivate',
                                confirmVariant: 'danger',
                                onConfirm: () => handleDeleteService(svc.id),
                              })
                            }
                            className="p-1.5 rounded-lg text-danger hover:bg-danger-surface"
                            title="Delete Service"
                          >
                            <Trash2 className="w-4 h-4" />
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
          <EmptyState title="No service tasks found" />
        )}
      </div>

      {/* Add / Edit Service Modal */}
      {isFormModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-md w-full p-6 space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                {editingService ? 'Edit Service Task' : 'Add Service Task'}
              </h3>
              <button
                onClick={() => setIsFormModalOpen(false)}
                className="text-n400 hover:text-n900"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleSaveService} className="space-y-4 text-xs">
              <div className="space-y-1">
                <label className="block font-bold text-n900">Service Task Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  placeholder="e.g. Switch Replacement, Tap Leakage Fix"
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Category</label>
                  <select
                    value={formData.categoryId}
                    onChange={(e) => setFormData({ ...formData, categoryId: e.target.value })}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs font-bold focus:outline-none cursor-pointer"
                  >
                    {categoryOptions.map((cat) => (
                      <option key={cat.id} value={cat.id}>
                        {cat.name}{cat.isActive ? '' : ' (inactive)'}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="space-y-1">
                  <label className="block font-bold text-n900">Request Type Workflow</label>
                  <select
                    value={formData.requestType}
                    onChange={(e) => setFormData({ ...formData, requestType: e.target.value })}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs font-bold focus:outline-none cursor-pointer"
                  >
                    <option value="Normal">Normal Request</option>
                    <option value="Inspection">Inspection Request</option>
                    <option value="Both">Both Workflows</option>
                  </select>
                </div>
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Short Description</label>
                <textarea
                  rows={2}
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  placeholder="Brief summary of task scope..."
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Estimated Duration</label>
                  <input
                    type="text"
                    value={formData.estimatedDuration}
                    onChange={(e) => setFormData({ ...formData, estimatedDuration: e.target.value })}
                    placeholder="e.g. 45 mins"
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                  />
                </div>

                <div className="space-y-1">
                  <label className="block font-bold text-n900">Status</label>
                  <select
                    value={formData.status}
                    onChange={(e) => setFormData({ ...formData, status: e.target.value })}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs font-bold focus:outline-none cursor-pointer"
                  >
                    <option value="Active">Active</option>
                    <option value="Inactive">Inactive</option>
                  </select>
                </div>
              </div>

              <div className="space-y-1.5">
                <div className="grid grid-cols-3 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Base Price (₹){!editingService && ' *'}</label>
                  <input
                    type="number"
                    min="0"
                    step="1"
                    value={formData.basePrice}
                    disabled={isLoadingDetail}
                    onChange={(e) => setFormData({ ...formData, basePrice: e.target.value })}
                    placeholder={isLoadingDetail ? 'Loading…' : 'e.g. 299'}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs tabular-nums focus:outline-none focus:ring-2 focus:ring-primary/20 disabled:opacity-60"
                  />
                </div>
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Minimum (₹)</label>
                  <input
                    type="number"
                    min="0"
                    step="1"
                    value={formData.minPrice}
                    disabled={isLoadingDetail}
                    onChange={(e) => setFormData({ ...formData, minPrice: e.target.value })}
                    placeholder={isLoadingDetail ? 'Loading…' : 'e.g. 199'}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs tabular-nums focus:outline-none focus:ring-2 focus:ring-primary/20 disabled:opacity-60"
                  />
                </div>
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Maximum (₹)</label>
                  <input
                    type="number"
                    min="0"
                    step="1"
                    value={formData.maxPrice}
                    disabled={isLoadingDetail}
                    onChange={(e) => setFormData({ ...formData, maxPrice: e.target.value })}
                    placeholder={isLoadingDetail ? 'Loading…' : 'e.g. 499'}
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs tabular-nums focus:outline-none focus:ring-2 focus:ring-primary/20 disabled:opacity-60"
                  />
                </div>
                </div>
                <p className="text-[11px] text-n500">Minimum ≤ Base ≤ Maximum. Customers see the min–max range.</p>
              </div>

              <div className="flex items-center justify-end gap-3 pt-3 border-t border-n100">
                <button
                  type="button"
                  onClick={() => setIsFormModalOpen(false)}
                  className="px-4 py-2 font-bold text-n500 hover:bg-n100 rounded-xl"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={isSaving || isLoadingDetail}
                  className="px-4 py-2 bg-primary text-white font-bold rounded-xl hover:bg-primary-dark disabled:opacity-60"
                >
                  {isSaving ? 'Saving…' : 'Save Service'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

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
