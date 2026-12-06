import React, { useState } from 'react';
import {
  Home,
  Plus,
  Info,
  CheckCircle2,
  Edit2,
  Clock,
  IndianRupee,
  X,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import PricingNavTabs from '../../components/pricing/PricingNavTabs';
import ConfirmModal from '../../components/common/ConfirmModal';
import {
  GLOBAL_VISITING_CHARGE,
  VISITING_CHARGES_DATA,
} from '../../data/visitingCharges';

export default function VisitingCharges() {
  const [globalCharge, setGlobalCharge] = useState(GLOBAL_VISITING_CHARGE);
  const [charges, setCharges] = useState(VISITING_CHARGES_DATA);

  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingRule, setEditingRule] = useState(null);
  const [formData, setFormData] = useState({
    categoryName: 'Electrical',
    visitingCharge: 75,
    minAllowed: 50,
    maxAllowed: 100,
    estimatedDuration: '30 mins',
    status: 'Active',
  });
  const [errors, setErrors] = useState({});

  const handleOpenAdd = () => {
    setEditingRule(null);
    setFormData({
      categoryName: 'Painting',
      visitingCharge: 150,
      minAllowed: 100,
      maxAllowed: 250,
      estimatedDuration: '45 mins',
      status: 'Active',
    });
    setIsModalOpen(true);
  };

  const handleOpenEdit = (rule) => {
    setEditingRule(rule);
    setFormData({
      categoryName: rule.categoryName,
      visitingCharge: rule.visitingCharge,
      minAllowed: rule.minAllowed,
      maxAllowed: rule.maxAllowed,
      estimatedDuration: rule.estimatedDuration,
      status: rule.status,
    });
    setIsModalOpen(true);
  };

  const validate = () => {
    const errs = {};
    const charge = Number(formData.visitingCharge);
    const min = Number(formData.minAllowed);
    const max = Number(formData.maxAllowed);

    if (charge < min || charge > max) {
      errs.visitingCharge = `Visiting charge must be between Min (₹${min}) and Max (₹${max})`;
    }
    setErrors(errs);
    return Object.keys(errs).length === 0;
  };

  const handleSave = (e) => {
    e.preventDefault();
    if (validate()) {
      if (editingRule) {
        setCharges((prev) =>
          prev.map((c) =>
            c.id === editingRule.id ? { ...c, ...formData } : c
          )
        );
      } else {
        const newRule = {
          id: `VC-${Math.floor(100 + Math.random() * 900)}`,
          categoryId: `CAT-${Math.floor(100 + Math.random() * 900)}`,
          updatedAt: new Date().toISOString().split('T')[0],
          ...formData,
        };
        setCharges([...charges, newRule]);
      }
      setIsModalOpen(false);
    }
  };

  return (
    <PageContainer
      title="Inspection Visiting Charges"
      subtitle="Configure professional home-visit charges for inspection requests."
      action={
        <button
          onClick={handleOpenAdd}
          className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
        >
          <Plus className="w-4 h-4" />
          <span>Add Charge Rule</span>
        </button>
      }
    >
      <PricingNavTabs />

      <div className="space-y-6">
        {/* ── Explanatory Information Card ─────────────────────────── */}
        <div className="bg-primary-surface rounded-xl border border-primary-border p-4 flex items-start gap-3">
          <Info className="w-5 h-5 text-primary shrink-0 mt-0.5" />
          <div className="text-xs space-y-1">
            <p className="font-bold text-primary-deep">
              Inspection Visiting Charge Rules
            </p>
            <p className="text-primary-light leading-relaxed">
              Inspection visiting charges are collected for diagnosing the issue. Repair costs are finalized separately after inspection.
            </p>
          </div>
        </div>

        {/* ── Global Default Visiting Charge Card ───────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-xl bg-info-surface text-sky flex items-center justify-center font-bold">
              <Home className="w-7 h-7" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <h3 className="text-base font-bold text-n900">
                  Default Inspection Charge
                </h3>
                <span className="px-2.5 py-0.5 rounded-full bg-success-surface text-success text-[11px] font-bold">
                  Global Active
                </span>
              </div>
              <p className="text-xs text-n500 mt-0.5">
                {globalCharge.description}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-6 border-t md:border-t-0 md:border-l border-n100 pt-4 md:pt-0 md:pl-6">
            <div>
              <p className="text-[11px] font-bold text-n500">Current Charge</p>
              <p className="text-2xl font-bold text-primary mt-0.5">
                ₹{globalCharge.visitingCharge}
              </p>
            </div>
            <div>
              <p className="text-[11px] font-bold text-n500">Allowed Range</p>
              <p className="text-xs font-bold text-n900 mt-1">
                ₹{globalCharge.minAllowed} – ₹{globalCharge.maxAllowed}
              </p>
            </div>
          </div>
        </div>

        {/* ── Category-Specific Visiting Charges Table ───────────────── */}
        <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
          <div className="p-4 border-b border-n100 flex items-center justify-between">
            <h3 className="text-base font-bold text-n900">
              Category-Specific Visiting Charges
            </h3>
            <span className="text-xs font-semibold text-n500">
              Overrides global default charge
            </span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                  <th className="py-3.5 px-4">Category</th>
                  <th className="py-3.5 px-4">Visiting Charge</th>
                  <th className="py-3.5 px-4">Allowed Range</th>
                  <th className="py-3.5 px-4">Est. Visit Duration</th>
                  <th className="py-3.5 px-4">Last Updated</th>
                  <th className="py-3.5 px-4">Status</th>
                  <th className="py-3.5 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-n100 font-medium text-n900">
                {charges.map((rule) => (
                  <tr key={rule.id} className="hover:bg-n50 transition-colors">
                    <td className="py-3.5 px-4 font-bold text-n900">
                      {rule.categoryName}
                    </td>
                    <td className="py-3.5 px-4 font-bold text-primary text-sm">
                      ₹{rule.visitingCharge}
                    </td>
                    <td className="py-3.5 px-4 text-n500">
                      ₹{rule.minAllowed} – ₹{rule.maxAllowed}
                    </td>
                    <td className="py-3.5 px-4 font-semibold text-n600">
                      {rule.estimatedDuration}
                    </td>
                    <td className="py-3.5 px-4 text-n500">
                      {rule.updatedAt}
                    </td>
                    <td className="py-3.5 px-4">
                      <span className="px-2.5 py-0.5 rounded-full bg-success-surface text-success text-[11px] font-bold">
                        {rule.status}
                      </span>
                    </td>
                    <td className="py-3.5 px-4 text-right">
                      <button
                        onClick={() => handleOpenEdit(rule)}
                        className="px-3 py-1.5 bg-n50 hover:bg-n100 text-primary font-bold text-xs rounded-xl border border-n200 transition-colors inline-flex items-center gap-1"
                      >
                        <Edit2 className="w-3.5 h-3.5" />
                        <span>Edit Rule</span>
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Add / Edit Rule Modal */}
      {isModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-md w-full p-6 space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                {editingRule ? 'Edit Visiting Charge Rule' : 'Add Visiting Charge Rule'}
              </h3>
              <button
                onClick={() => setIsModalOpen(false)}
                className="text-n400 hover:text-n900"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleSave} className="space-y-4 text-xs">
              <div className="space-y-1">
                <label className="block font-bold text-n900">Category</label>
                <input
                  type="text"
                  value={formData.categoryName}
                  onChange={(e) => setFormData({ ...formData, categoryName: e.target.value })}
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold text-n900"
                />
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-primary">Visiting Charge (₹) *</label>
                <input
                  type="number"
                  value={formData.visitingCharge}
                  onChange={(e) =>
                    setFormData({ ...formData, visitingCharge: Number(e.target.value) })
                  }
                  className="w-full p-2.5 bg-primary-surface border border-primary-border rounded-xl font-bold text-primary"
                />
                {errors.visitingCharge && (
                  <p className="text-[11px] font-bold text-danger">{errors.visitingCharge}</p>
                )}
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Min Allowed (₹)</label>
                  <input
                    type="number"
                    value={formData.minAllowed}
                    onChange={(e) =>
                      setFormData({ ...formData, minAllowed: Number(e.target.value) })
                    }
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                  />
                </div>

                <div className="space-y-1">
                  <label className="block font-bold text-n900">Max Allowed (₹)</label>
                  <input
                    type="number"
                    value={formData.maxAllowed}
                    onChange={(e) =>
                      setFormData({ ...formData, maxAllowed: Number(e.target.value) })
                    }
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                  />
                </div>
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Est. Inspection Duration</label>
                <input
                  type="text"
                  value={formData.estimatedDuration}
                  onChange={(e) =>
                    setFormData({ ...formData, estimatedDuration: e.target.value })
                  }
                  placeholder="e.g. 30 mins"
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                />
              </div>

              <div className="flex items-center justify-end gap-3 pt-3 border-t border-n100">
                <button
                  type="button"
                  onClick={() => setIsModalOpen(false)}
                  className="px-4 py-2 font-bold text-n500 hover:bg-n100 rounded-xl"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="px-4 py-2 bg-primary text-white font-bold rounded-xl hover:bg-primary-dark"
                >
                  Save Charge Rule
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </PageContainer>
  );
}
