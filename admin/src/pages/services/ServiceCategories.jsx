import React, { useState, useMemo, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Search,
  Plus,
  Layers,
  CheckCircle2,
  XCircle,
  Wrench,
  Edit2,
  Trash2,
  Eye,
  X,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import StatusBadge from '../../components/common/StatusBadge';
import EmptyState from '../../components/common/EmptyState';
import ConfirmModal from '../../components/common/ConfirmModal';
import { SERVICE_CATEGORIES } from '../../data/serviceCategories';
import { adminService } from '../../services/adminService';
import { useToast } from '../../components/common/ToastContext';

export default function ServiceCategories() {
  const navigate = useNavigate();
  const { addToast } = useToast();

  const [categories, setCategories] = useState(SERVICE_CATEGORIES);
  // True once real categories are loaded from the backend; only then are edits saved there.
  const [isLive, setIsLive] = useState(false);
  const [isSaving, setIsSaving] = useState(false);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const data = await adminService.getCategories();
      if (cancelled || !Array.isArray(data) || data.length === 0) return;
      setCategories(
        data.map((c) => ({
          id: c.category_id || c.id,
          name: c.name,
          slug: c.slug,
          description: c.description || '',
          displayOrder: null,
          etaMinutes: c.eta_minutes ?? null,
          status: c.is_active === false ? 'Inactive' : 'Active',
          servicesCount: null,
          workersCount: null,
          jobsCount: null,
        }))
      );
      setIsLive(true);
    })();
    return () => {
      cancelled = true;
    };
  }, []);
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState('All');

  // Modal States
  const [isFormModalOpen, setIsFormModalOpen] = useState(false);
  const [editingCategory, setEditingCategory] = useState(null);
  const [formData, setFormData] = useState({
    name: '',
    description: '',
    displayOrder: 1,
    etaMinutes: '',
    status: 'Active',
  });
  const [modalConfig, setModalConfig] = useState({ isOpen: false });

  // Filter Categories
  const filteredCategories = useMemo(() => {
    return categories.filter((cat) => {
      const query = searchTerm.toLowerCase();
      const matchesSearch =
        cat.name.toLowerCase().includes(query) ||
        cat.description.toLowerCase().includes(query);

      const matchesStatus =
        statusFilter === 'All' || cat.status === statusFilter;

      return matchesSearch && matchesStatus;
    });
  }, [categories, searchTerm, statusFilter]);

  const handleOpenAdd = () => {
    setEditingCategory(null);
    setFormData({
      name: '',
      description: '',
      displayOrder: categories.length + 1,
      etaMinutes: '',
      status: 'Active',
    });
    setIsFormModalOpen(true);
  };

  const handleOpenEdit = (cat) => {
    setEditingCategory(cat);
    setFormData({
      name: cat.name,
      description: cat.description,
      displayOrder: cat.displayOrder ?? '',
      etaMinutes: cat.etaMinutes ?? '',
      status: cat.status,
    });
    setIsFormModalOpen(true);
  };

  const handleSaveCategory = async (e) => {
    e.preventDefault();
    if (!formData.name.trim()) return;

    if (editingCategory) {
      if (isLive) {
        const payload = {
          name: formData.name.trim(),
          description: formData.description.trim() || null,
          is_active: formData.status === 'Active',
          ...(Number(formData.etaMinutes) > 0 ? { eta_minutes: Number(formData.etaMinutes) } : {}),
          ...(typeof editingCategory.displayOrder === 'number' ? { display_order: formData.displayOrder } : {}),
        };
        setIsSaving(true);
        try {
          await adminService.updateCategory(editingCategory.id, payload);
          addToast({ title: 'Category saved', message: `${payload.name} was updated.`, type: 'success' });
        } catch (err) {
          addToast({ title: 'Could not save category', message: err.message, type: 'error' });
          return;
        } finally {
          setIsSaving(false);
        }
      }
      setCategories((prev) =>
        prev.map((c) =>
          c.id === editingCategory.id ? { ...c, ...formData } : c
        )
      );
    } else if (isLive) {
      const payload = {
        name: formData.name.trim(),
        ...(formData.description.trim() ? { description: formData.description.trim() } : {}),
        display_order: Math.max(0, Number(formData.displayOrder) || 0),
        ...(Number(formData.etaMinutes) > 0 ? { eta_minutes: Number(formData.etaMinutes) } : {}),
        is_active: formData.status === 'Active',
      };
      setIsSaving(true);
      try {
        const created = await adminService.createCategory(payload);
        setCategories((prev) => [
          ...prev,
          {
            id: created?.id || created?.category_id,
            name: created?.name || payload.name,
            slug: created?.slug,
            description: created?.description || payload.description || '',
            displayOrder: created?.display_order ?? payload.display_order,
            status: (created?.is_active ?? payload.is_active) ? 'Active' : 'Inactive',
            servicesCount: null,
            workersCount: null,
            jobsCount: null,
          },
        ]);
        addToast({ title: 'Category created', message: `${payload.name} was added.`, type: 'success' });
      } catch (err) {
        addToast({ title: 'Could not create category', message: err.message, type: 'error' });
        return;
      } finally {
        setIsSaving(false);
      }
    } else {
      const newCat = {
        id: `CAT-${Math.floor(100 + Math.random() * 900)}`,
        iconName: 'Wrench',
        servicesCount: 0,
        workersCount: 0,
        jobsCount: 0,
        ...formData,
      };
      setCategories([...categories, newCat]);
    }
    setIsFormModalOpen(false);
  };

  // Backend soft-deletes (is_active = false); keep the row and show it as Inactive.
  const handleDeleteCategory = async (catId) => {
    if (!isLive) {
      setCategories((prev) => prev.filter((c) => c.id !== catId));
      return;
    }
    try {
      await adminService.deactivateCategory(catId);
      setCategories((prev) => prev.map((c) => (c.id === catId ? { ...c, status: 'Inactive' } : c)));
      addToast({ title: 'Category deactivated', message: 'It is hidden from the app and can be re-activated from Edit.', type: 'success' });
    } catch (err) {
      addToast({ title: 'Could not deactivate category', message: err.message, type: 'error' });
    }
  };

  const handleToggleStatus = (catId) => {
    setCategories((prev) =>
      prev.map((c) =>
        c.id === catId
          ? { ...c, status: c.status === 'Active' ? 'Inactive' : 'Active' }
          : c
      )
    );
  };

  return (
    <PageContainer
      title="Service Categories"
      subtitle="Manage the service categories available across KaamSetu."
      action={
        <button
          onClick={handleOpenAdd}
          className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
        >
          <Plus className="w-4 h-4" />
          <span>Add Category</span>
        </button>
      }
    >
      <div className="space-y-6">
        {/* ── Summary Cards ────────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard
            title="Total Categories"
            value={categories.length.toString()}
            change="Platform Core"
            changeType="positive"
            description="Active & inactive"
            icon={Layers}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Active Categories"
            value={categories.filter((c) => c.status === 'Active').length.toString()}
            change="Live"
            changeType="positive"
            description="Customer visible"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Inactive Categories"
            value={categories.filter((c) => c.status === 'Inactive').length.toString()}
            change="Disabled"
            changeType="warning"
            description="Hidden from app"
            icon={XCircle}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
          <StatCard
            title="Total Services"
            value="93"
            change="Tasks"
            changeType="positive"
            description="Across categories"
            icon={Wrench}
            iconBg="bg-info-surface"
            iconColor="text-sky"
          />
        </div>

        {/* ── Search & Filter Controls ──────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-4 shadow-xs flex flex-col md:flex-row items-center justify-between gap-4">
          <div className="relative w-full md:w-80">
            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-n400" />
            <input
              type="text"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              placeholder="Search categories..."
              className="w-full pl-10 pr-4 py-2 bg-n50 border border-n200 rounded-xl text-xs text-n900 placeholder-n400 focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary"
            />
          </div>

          <div className="flex items-center gap-2 bg-n50 border border-n200 px-3 py-1.5 rounded-xl text-xs">
            <span className="text-n500 font-semibold">Status:</span>
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="bg-transparent font-bold text-n900 focus:outline-none cursor-pointer"
            >
              <option value="All">All Categories</option>
              <option value="Active">Active Only</option>
              <option value="Inactive">Inactive Only</option>
            </select>
          </div>
        </div>

        {/* ── Categories Table ─────────────────────────────────────── */}
        {filteredCategories.length > 0 ? (
          <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
            <div className="overflow-x-auto">
              <table className="w-full text-left border-collapse text-xs">
                <thead>
                  <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                    <th className="py-3.5 px-4">Order</th>
                    <th className="py-3.5 px-4">Category</th>
                    <th className="py-3.5 px-4">Description</th>
                    <th className="py-3.5 px-4 text-center">Services</th>
                    <th className="py-3.5 px-4 text-center">Workers</th>
                    <th className="py-3.5 px-4 text-center">Jobs</th>
                    <th className="py-3.5 px-4">Status</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-n100 font-medium text-n900">
                  {filteredCategories.map((cat) => (
                    <tr key={cat.id} className="hover:bg-n50 transition-colors">
                      <td className="py-3.5 px-4 font-bold text-n500">
                        {cat.displayOrder != null ? `#${cat.displayOrder}` : '—'}
                      </td>
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 rounded-lg bg-primary-surface text-primary flex items-center justify-center font-bold">
                            <Wrench className="w-4 h-4" />
                          </div>
                          <div>
                            <p className="font-bold text-n900">{cat.name}</p>
                            <p className="text-[11px] text-n500">{cat.id}</p>
                          </div>
                        </div>
                      </td>
                      <td className="py-3.5 px-4 text-n600 max-w-xs truncate">
                        {cat.description}
                      </td>
                      <td className="py-3.5 px-4 text-center">
                        <span className="px-2.5 py-1 rounded-lg bg-primary-surface text-primary font-bold">
                          {cat.servicesCount != null ? `${cat.servicesCount} Tasks` : '—'}
                        </span>
                      </td>
                      <td className="py-3.5 px-4 text-center font-bold">
                        {cat.workersCount ?? '—'}
                      </td>
                      <td className="py-3.5 px-4 text-center font-bold">
                        {cat.jobsCount != null ? cat.jobsCount.toLocaleString() : '—'}
                      </td>
                      <td className="py-3.5 px-4">
                        <span
                          className={`px-2.5 py-0.5 rounded-full text-[11px] font-bold ${
                            cat.status === 'Active'
                              ? 'bg-success-surface text-success'
                              : 'bg-n100 text-n500'
                          }`}
                        >
                          {cat.status}
                        </span>
                      </td>
                      <td className="py-3.5 px-4 text-right">
                        <div className="inline-flex items-center gap-2">
                          <button
                            onClick={() => navigate('/admin/services')}
                            className="p-1.5 rounded-lg text-primary hover:bg-primary-surface"
                            title="View Services"
                          >
                            <Eye className="w-4 h-4" />
                          </button>
                          <button
                            onClick={() => handleOpenEdit(cat)}
                            className="p-1.5 rounded-lg text-n600 hover:bg-n100"
                            title="Edit Category"
                          >
                            <Edit2 className="w-4 h-4" />
                          </button>
                          <button
                            onClick={() =>
                              setModalConfig({
                                isOpen: true,
                                title: isLive ? `Deactivate ${cat.name}?` : `Delete ${cat.name} Category?`,
                                message: isLive
                                  ? 'It will be hidden from the app. Services and past bookings stay as they are, and you can re-activate it from Edit.'
                                  : 'Deleting a category may affect associated service tasks and worker listings.',
                                confirmText: isLive ? 'Deactivate' : 'Delete Category',
                                confirmVariant: 'danger',
                                onConfirm: () => handleDeleteCategory(cat.id),
                              })
                            }
                            className="p-1.5 rounded-lg text-danger hover:bg-danger-surface"
                            title="Delete Category"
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
          <EmptyState title="No categories found" />
        )}
      </div>

      {/* Add / Edit Category Modal */}
      {isFormModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-md w-full p-6 space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                {editingCategory ? 'Edit Category' : 'Add Service Category'}
              </h3>
              <button
                onClick={() => setIsFormModalOpen(false)}
                className="text-n400 hover:text-n900"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleSaveCategory} className="space-y-4 text-xs">
              <div className="space-y-1">
                <label className="block font-bold text-n900">Category Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  placeholder="e.g. Electrical, Plumbing"
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Description</label>
                <textarea
                  rows={3}
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  placeholder="Short description of services under this category..."
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Display Order</label>
                  <input
                    type="number"
                    value={formData.displayOrder}
                    onChange={(e) =>
                      setFormData({ ...formData, displayOrder: parseInt(e.target.value) || 1 })
                    }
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

              <div className="space-y-1">
                <label className="block font-bold text-n900">Typical arrival time (minutes)</label>
                <input
                  type="number"
                  min="1"
                  max="1440"
                  value={formData.etaMinutes}
                  onChange={(e) => setFormData({ ...formData, etaMinutes: e.target.value })}
                  placeholder="Optional, e.g. 45. Shown on the customer app when set."
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl text-xs focus:outline-none focus:ring-2 focus:ring-primary/20"
                />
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
                  disabled={isSaving}
                  className="px-4 py-2 bg-primary text-white font-bold rounded-xl hover:bg-primary-dark disabled:opacity-60"
                >
                  {isSaving ? 'Saving…' : 'Save Category'}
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
