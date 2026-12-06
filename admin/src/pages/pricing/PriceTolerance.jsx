import React, { useState } from 'react';
import {
  ShieldAlert,
  Plus,
  AlertTriangle,
  CheckCircle2,
  Edit2,
  X,
  HelpCircle,
  Cpu,
  Info,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import PricingNavTabs from '../../components/pricing/PricingNavTabs';
import {
  GLOBAL_TOLERANCE_RULE,
  TOLERANCE_RULES_DATA,
} from '../../data/toleranceRules';

export default function PriceTolerance() {
  const [globalRule, setGlobalRule] = useState(GLOBAL_TOLERANCE_RULE);
  const [rules, setRules] = useState(TOLERANCE_RULES_DATA);

  // Simulator Inputs
  const [simMin, setSimMin] = useState(1300);
  const [simRec, setSimRec] = useState(1400);
  const [simMax, setSimMax] = useState(1500);
  const [simProposed, setSimProposed] = useState(1550);
  const [simTolerance, setSimTolerance] = useState(100);

  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingRule, setEditingRule] = useState(null);
  const [formData, setFormData] = useState({
    categoryName: 'Electrical',
    toleranceType: 'Fixed Amount',
    toleranceValue: 100,
    aboveRangeAction: 'Flag for Review',
    status: 'Active',
  });

  // Calculate Assessment Simulation Result
  const getSimResult = () => {
    const diffFromMax = simProposed - simMax;
    if (simProposed < simMin) {
      return {
        status: 'BELOW MARKET',
        color: 'text-primary bg-primary-surface border-primary-border',
        message: 'Proposed price is below market minimum estimate.',
      };
    }
    if (simProposed <= simMax) {
      return {
        status: 'WITHIN MARKET RANGE',
        color: 'text-success bg-success-surface border-success-border',
        message: `Proposed price is within standard market range (₹${simMin} - ₹${simMax}).`,
      };
    }
    if (diffFromMax <= simTolerance) {
      return {
        status: 'WITHIN TOLERANCE',
        color: 'text-warning bg-warning-surface border-warning-border',
        message: `Proposed price is ₹${diffFromMax} above maximum, but within the allowed ₹${simTolerance} tolerance.`,
      };
    }
    const excess = diffFromMax - simTolerance;
    return {
      status: 'FLAGGED HIGH',
      color: 'text-danger bg-danger-surface border-danger-border',
      message: `FLAGGED: Proposed price is ₹${diffFromMax} above maximum market price, exceeding allowed tolerance by ₹${excess}.`,
      excess,
      diffFromMax,
    };
  };

  const simResult = getSimResult();

  const handleOpenAdd = () => {
    setEditingRule(null);
    setFormData({
      categoryName: 'Carpentry',
      toleranceType: 'Fixed Amount',
      toleranceValue: 150,
      aboveRangeAction: 'Flag for Review',
      status: 'Active',
    });
    setIsModalOpen(true);
  };

  const handleOpenEdit = (rule) => {
    setEditingRule(rule);
    setFormData({
      categoryName: rule.categoryName,
      toleranceType: rule.toleranceType,
      toleranceValue: rule.toleranceValue,
      aboveRangeAction: rule.aboveRangeAction,
      status: rule.status,
    });
    setIsModalOpen(true);
  };

  const handleSave = (e) => {
    e.preventDefault();
    if (editingRule) {
      setRules((prev) =>
        prev.map((r) => (r.id === editingRule.id ? { ...r, ...formData } : r))
      );
    } else {
      const newRule = {
        id: `TOL-${Math.floor(100 + Math.random() * 900)}`,
        categoryId: `CAT-${Math.floor(100 + Math.random() * 900)}`,
        autoAcceptRange: `≤ Max + ₹${formData.toleranceValue}`,
        updatedAt: new Date().toISOString().split('T')[0],
        ...formData,
      };
      setRules([...rules, newRule]);
    }
    setIsModalOpen(false);
  };

  return (
    <PageContainer
      title="Inspection Price Tolerance"
      subtitle="Configure acceptable quotation variance after professional inspections."
      action={
        <button
          onClick={handleOpenAdd}
          className="flex items-center gap-2 bg-primary hover:bg-primary-dark text-white px-4 py-2 rounded-xl shadow-xs text-xs font-bold transition-colors"
        >
          <Plus className="w-4 h-4" />
          <span>Add Tolerance Rule</span>
        </button>
      }
    >
      <PricingNavTabs />

      <div className="space-y-6">
        {/* ── Global Default Rule Card ──────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex flex-col md:flex-row items-start md:items-center justify-between gap-6">
          <div className="flex items-center gap-4">
            <div className="w-14 h-14 rounded-xl bg-warning-surface text-warning flex items-center justify-center font-bold">
              <ShieldAlert className="w-7 h-7" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <h3 className="text-base font-bold text-n900">
                  Default Tolerance Rule
                </h3>
                <span className="px-2.5 py-0.5 rounded-full bg-success-surface text-success text-[11px] font-bold">
                  Active
                </span>
              </div>
              <p className="text-xs text-n500 mt-0.5 max-w-xl">
                {globalRule.description}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-6 border-t md:border-t-0 md:border-l border-n100 pt-4 md:pt-0 md:pl-6">
            <div>
              <p className="text-[11px] font-bold text-n500">Tolerance Type</p>
              <p className="text-sm font-bold text-n900 mt-0.5">
                {globalRule.toleranceType}
              </p>
            </div>
            <div>
              <p className="text-[11px] font-bold text-n500">Value</p>
              <p className="text-2xl font-bold text-primary mt-0.5">
                ₹{globalRule.toleranceValue}
              </p>
            </div>
          </div>
        </div>

        {/* ── Price Assessment Simulator Tool Card ──────────────────── */}
        <div className="bg-white rounded-xl border border-primary/30 p-6 shadow-md space-y-4">
          <div className="flex items-center gap-3 border-b border-n100 pb-3">
            <div className="p-2 rounded-xl bg-primary-surface text-primary">
              <Cpu className="w-5 h-5" />
            </div>
            <div>
              <h3 className="text-base font-bold text-n900">
                Inspection Price Assessment Simulator
              </h3>
              <p className="text-xs text-n500">
                Test how the platform tolerance engine evaluates professional quotations
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-5 gap-3 text-xs">
            <div>
              <label className="block font-bold text-n500 mb-1">Market Min (₹)</label>
              <input
                type="number"
                value={simMin}
                onChange={(e) => setSimMin(Number(e.target.value))}
                className="w-full p-2 bg-n50 border border-n200 rounded-xl font-bold"
              />
            </div>
            <div>
              <label className="block font-bold text-primary mb-1">Market Rec (₹)</label>
              <input
                type="number"
                value={simRec}
                onChange={(e) => setSimRec(Number(e.target.value))}
                className="w-full p-2 bg-primary-surface border border-primary-border rounded-xl font-bold text-primary"
              />
            </div>
            <div>
              <label className="block font-bold text-n500 mb-1">Market Max (₹)</label>
              <input
                type="number"
                value={simMax}
                onChange={(e) => setSimMax(Number(e.target.value))}
                className="w-full p-2 bg-n50 border border-n200 rounded-xl font-bold"
              />
            </div>
            <div>
              <label className="block font-bold text-warning mb-1">Tolerance (₹)</label>
              <input
                type="number"
                value={simTolerance}
                onChange={(e) => setSimTolerance(Number(e.target.value))}
                className="w-full p-2 bg-warning-surface border border-warning-border rounded-xl font-bold text-warning"
              />
            </div>
            <div>
              <label className="block font-bold text-n900 mb-1">Worker Proposed (₹)</label>
              <input
                type="number"
                value={simProposed}
                onChange={(e) => setSimProposed(Number(e.target.value))}
                className="w-full p-2 bg-white border-2 border-primary rounded-xl font-bold text-sm text-n900"
              />
            </div>
          </div>

          {/* Preset Buttons for Quick Demo */}
          <div className="flex items-center gap-2 pt-1 text-xs">
            <span className="text-n500 font-bold">Quick Presets:</span>
            <button
              onClick={() => setSimProposed(1550)}
              className="px-2.5 py-1 rounded-lg bg-warning-surface text-warning font-bold hover:bg-warning-border"
            >
              Test Within Tolerance (₹1,550)
            </button>
            <button
              onClick={() => setSimProposed(2200)}
              className="px-2.5 py-1 rounded-lg bg-danger-surface text-danger font-bold hover:bg-danger-border"
            >
              Test Flagged High (₹2,200)
            </button>
          </div>

          {/* Assessment Result Box */}
          <div className={`p-4 rounded-xl border ${simResult.color} space-y-2`}>
            <div className="flex items-center justify-between">
              <span className="text-xs font-bold">
                Assessment Status: {simResult.status}
              </span>
              <span className="text-xs font-mono font-bold">
                Worker Proposed: ₹{simProposed.toLocaleString()}
              </span>
            </div>
            <p className="text-xs font-bold leading-relaxed">{simResult.message}</p>
          </div>
        </div>

        {/* ── Category-Specific Rules Table ─────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 shadow-xs overflow-hidden">
          <div className="p-4 border-b border-n100 flex items-center justify-between">
            <h3 className="text-base font-bold text-n900">
              Category-Specific Tolerance Rules
            </h3>
            <span className="text-xs font-semibold text-n500">
              Overrides global tolerance rule
            </span>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="bg-n50 border-b border-n200 text-n500 font-bold">
                  <th className="py-3.5 px-4">Category</th>
                  <th className="py-3.5 px-4">Tolerance Type</th>
                  <th className="py-3.5 px-4">Tolerance Value</th>
                  <th className="py-3.5 px-4">Auto-Accept Threshold</th>
                  <th className="py-3.5 px-4">Above Range Action</th>
                  <th className="py-3.5 px-4">Status</th>
                  <th className="py-3.5 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-n100 font-medium text-n900">
                {rules.map((rule) => (
                  <tr key={rule.id} className="hover:bg-n50 transition-colors">
                    <td className="py-3.5 px-4 font-bold text-n900">
                      {rule.categoryName}
                    </td>
                    <td className="py-3.5 px-4 font-semibold text-n600">
                      {rule.toleranceType}
                    </td>
                    <td className="py-3.5 px-4 font-bold text-primary">
                      {rule.toleranceType === 'Fixed Amount'
                        ? `₹${rule.toleranceValue}`
                        : `${rule.toleranceValue}%`}
                    </td>
                    <td className="py-3.5 px-4 text-n500 font-semibold">
                      {rule.autoAcceptRange}
                    </td>
                    <td className="py-3.5 px-4">
                      <span className="px-2 py-0.5 rounded-md bg-warning-surface text-warning font-bold text-[11px]">
                        {rule.aboveRangeAction}
                      </span>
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

        {/* ── Original Price Preservation Rule Banner ─────────────────── */}
        <div className="bg-n50 rounded-xl border border-n200 p-4 flex items-center gap-3">
          <Info className="w-5 h-5 text-primary shrink-0" />
          <p className="text-xs text-n600 font-medium">
            KaamSetu must preserve the professional's original proposed price even when the system flags or adjusts the final allowed price.
          </p>
        </div>
      </div>

      {/* Add / Edit Tolerance Rule Modal */}
      {isModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-n900/50 backdrop-blur-xs">
          <div className="bg-white rounded-xl border border-n200 shadow-lift max-w-md w-full p-6 space-y-4">
            <div className="flex items-center justify-between border-b border-n100 pb-3">
              <h3 className="text-base font-bold text-n900">
                {editingRule ? 'Edit Tolerance Rule' : 'Add Tolerance Rule'}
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
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                />
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-1">
                  <label className="block font-bold text-n900">Tolerance Type</label>
                  <select
                    value={formData.toleranceType}
                    onChange={(e) =>
                      setFormData({ ...formData, toleranceType: e.target.value })
                    }
                    className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                  >
                    <option value="Fixed Amount">Fixed Amount (₹)</option>
                    <option value="Percentage">Percentage (%)</option>
                  </select>
                </div>

                <div className="space-y-1">
                  <label className="block font-bold text-primary">Tolerance Value *</label>
                  <input
                    type="number"
                    value={formData.toleranceValue}
                    onChange={(e) =>
                      setFormData({ ...formData, toleranceValue: Number(e.target.value) })
                    }
                    className="w-full p-2.5 bg-primary-surface border border-primary-border rounded-xl font-bold text-primary"
                  />
                </div>
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Above Range Action</label>
                <select
                  value={formData.aboveRangeAction}
                  onChange={(e) =>
                    setFormData({ ...formData, aboveRangeAction: e.target.value })
                  }
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold"
                >
                  <option value="Flag for Review">Flag for Review</option>
                  <option value="Require Customer Confirmation">Require Customer Confirmation</option>
                  <option value="Cap to Platform Maximum">Cap to Platform Maximum</option>
                </select>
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
                  Save Tolerance Rule
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </PageContainer>
  );
}
