import React, { useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, IndianRupee, Save, Calendar, HelpCircle, CheckCircle2 } from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import { MARKET_PRICES_DATA } from '../../data/marketPrices';
import { SERVICES_DATA } from '../../data/services';
import { SERVICE_CATEGORIES } from '../../data/serviceCategories';
import { useToast } from '../../components/common/ToastContext';

export default function MarketPriceForm() {
  const { addToast } = useToast();
  const { id } = useParams();
  const navigate = useNavigate();
  const isEditMode = Boolean(id);

  const existingPrice = isEditMode
    ? MARKET_PRICES_DATA.find((p) => p.id === id) || MARKET_PRICES_DATA[0]
    : null;

  const [formData, setFormData] = useState({
    serviceId: existingPrice?.serviceId || 'SVC-501',
    serviceName: existingPrice?.serviceName || 'Switch & Socket Replacement',
    categoryId: existingPrice?.categoryId || 'CAT-101',
    categoryName: existingPrice?.categoryName || 'Electrical',
    requestType: existingPrice?.requestType || 'Normal',
    minimumPrice: existingPrice?.minimumPrice || 300,
    recommendedPrice: existingPrice?.recommendedPrice || 400,
    maximumPrice: existingPrice?.maximumPrice || 500,
    priceUnit: existingPrice?.priceUnit || 'Per Job',
    notes: existingPrice?.notes || 'Standard residential rate.',
    status: existingPrice?.status || 'Active',
    effectiveFrom: existingPrice?.effectiveFrom || '2026-08-01',
  });

  const [errors, setErrors] = useState({});

  const validate = () => {
    const errs = {};
    const min = Number(formData.minimumPrice);
    const rec = Number(formData.recommendedPrice);
    const max = Number(formData.maximumPrice);

    if (min <= 0) errs.minimumPrice = 'Minimum price must be greater than ₹0';
    if (rec < min) errs.recommendedPrice = 'Recommended price must be ≥ Minimum price';
    if (max < rec) errs.maximumPrice = 'Maximum price must be ≥ Recommended price';

    setErrors(errs);
    return Object.keys(errs).length === 0;
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (validate()) {
      addToast({ title: 'Done', message: `Market Price Rule ${isEditMode ? 'updated' : 'created'} successfully!`, type: 'success' });
      navigate('/admin/pricing');
    }
  };

  return (
    <PageContainer>
      <div className="space-y-6 max-w-4xl mx-auto">
        {/* ── Top Header Navigation Bar ────────────────────────────── */}
        <div className="flex items-center justify-between">
          <button
            onClick={() => navigate('/admin/pricing')}
            className="inline-flex items-center gap-2 text-xs font-bold text-n500 hover:text-n900 transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Back to Market Price Guide</span>
          </button>

          <span className="text-xs font-semibold text-n500">
            {formData.categoryName} → <strong className="text-n900">{formData.serviceName}</strong>
          </span>
        </div>

        {/* ── Main Form Header ─────────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-12 h-12 rounded-xl bg-primary-surface text-primary flex items-center justify-center font-bold">
              <IndianRupee className="w-6 h-6" />
            </div>
            <div>
              <h1 className="text-xl font-bold text-n900 tracking-tight">
                {isEditMode ? 'Edit Market Price Rule' : 'Add New Market Price Rule'}
              </h1>
              <p className="text-xs text-n500 font-medium">
                Configure standard price boundaries for customer and worker matching
              </p>
            </div>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="space-y-6">
          {/* ── Service Selection Card ──────────────────────────────── */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
              Service Task Identification
            </h3>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
              <div className="space-y-1">
                <label className="block font-bold text-n900">Category</label>
                <select
                  value={formData.categoryId}
                  onChange={(e) => {
                    const catObj = SERVICE_CATEGORIES.find((c) => c.id === e.target.value);
                    setFormData({
                      ...formData,
                      categoryId: e.target.value,
                      categoryName: catObj ? catObj.name : '',
                    });
                  }}
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold focus:outline-none cursor-pointer"
                >
                  {SERVICE_CATEGORIES.map((cat) => (
                    <option key={cat.id} value={cat.id}>
                      {cat.name}
                    </option>
                  ))}
                </select>
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Service Task</label>
                <select
                  value={formData.serviceId}
                  onChange={(e) => {
                    const svcObj = SERVICES_DATA.find((s) => s.id === e.target.value);
                    setFormData({
                      ...formData,
                      serviceId: e.target.value,
                      serviceName: svcObj ? svcObj.name : '',
                      requestType: svcObj ? svcObj.requestType : 'Normal',
                    });
                  }}
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold focus:outline-none cursor-pointer"
                >
                  {SERVICES_DATA.map((svc) => (
                    <option key={svc.id} value={svc.id}>
                      {svc.name}
                    </option>
                  ))}
                </select>
              </div>
            </div>
          </div>

          {/* ── Pricing Configuration Card ──────────────────────────── */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <h3 className="text-base font-bold text-n900 border-b border-n100 pb-3">
              Market Price Boundaries (₹)
            </h3>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
              {/* Minimum Price */}
              <div className="space-y-1">
                <label className="block font-bold text-n900">
                  Minimum Market Price (₹) *
                </label>
                <input
                  type="number"
                  value={formData.minimumPrice}
                  onChange={(e) =>
                    setFormData({ ...formData, minimumPrice: Number(e.target.value) })
                  }
                  className={`w-full p-2.5 bg-n50 border rounded-xl font-bold text-n900 focus:outline-none ${
                    errors.minimumPrice ? 'border-danger' : 'border-n200'
                  }`}
                />
                {errors.minimumPrice && (
                  <p className="text-[11px] font-bold text-danger">{errors.minimumPrice}</p>
                )}
              </div>

              {/* Recommended Price */}
              <div className="space-y-1">
                <label className="block font-bold text-primary">
                  Recommended Market Price (₹) *
                </label>
                <input
                  type="number"
                  value={formData.recommendedPrice}
                  onChange={(e) =>
                    setFormData({ ...formData, recommendedPrice: Number(e.target.value) })
                  }
                  className={`w-full p-2.5 bg-primary-surface border rounded-xl font-bold text-primary focus:outline-none ${
                    errors.recommendedPrice ? 'border-danger' : 'border-primary-border'
                  }`}
                />
                {errors.recommendedPrice && (
                  <p className="text-[11px] font-bold text-danger">{errors.recommendedPrice}</p>
                )}
              </div>

              {/* Maximum Price */}
              <div className="space-y-1">
                <label className="block font-bold text-n900">
                  Maximum Market Price (₹) *
                </label>
                <input
                  type="number"
                  value={formData.maximumPrice}
                  onChange={(e) =>
                    setFormData({ ...formData, maximumPrice: Number(e.target.value) })
                  }
                  className={`w-full p-2.5 bg-n50 border rounded-xl font-bold text-n900 focus:outline-none ${
                    errors.maximumPrice ? 'border-danger' : 'border-n200'
                  }`}
                />
                {errors.maximumPrice && (
                  <p className="text-[11px] font-bold text-danger">{errors.maximumPrice}</p>
                )}
              </div>
            </div>

            {/* Price Basis Unit */}
            <div className="pt-2 grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
              <div className="space-y-1">
                <label className="block font-bold text-n900">Price Unit Basis</label>
                <select
                  value={formData.priceUnit}
                  onChange={(e) => setFormData({ ...formData, priceUnit: e.target.value })}
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold focus:outline-none cursor-pointer"
                >
                  <option value="Per Job">Per Job</option>
                  <option value="Per Visit">Per Visit</option>
                  <option value="Per Hour">Per Hour</option>
                  <option value="Per Unit">Per Unit</option>
                  <option value="Per Sq. Ft.">Per Sq. Ft.</option>
                  <option value="Per Day">Per Day</option>
                </select>
              </div>

              <div className="space-y-1">
                <label className="block font-bold text-n900">Effective From Date</label>
                <input
                  type="date"
                  value={formData.effectiveFrom}
                  onChange={(e) => setFormData({ ...formData, effectiveFrom: e.target.value })}
                  className="w-full p-2.5 bg-n50 border border-n200 rounded-xl font-bold focus:outline-none"
                />
              </div>
            </div>
          </div>

          {/* ── Live Price Range Visual Preview Card ─────────────────── */}
          <div className="bg-white rounded-xl border border-primary/30 p-6 shadow-md space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold text-n900">
                Live Price Range Visual Preview
              </h3>
              <span className="px-2.5 py-0.5 rounded-md bg-primary-surface text-primary text-xs font-bold">
                {formData.priceUnit}
              </span>
            </div>

            <div className="p-4 rounded-xl bg-n50 border border-n200 space-y-4">
              <div className="flex items-center justify-between text-xs font-bold">
                <div className="text-center">
                  <p className="text-n500">MINIMUM</p>
                  <p className="text-lg text-n900">₹{formData.minimumPrice || 0}</p>
                </div>
                <div className="text-center">
                  <p className="text-primary">RECOMMENDED</p>
                  <p className="text-2xl text-primary font-bold">
                    ₹{formData.recommendedPrice || 0}
                  </p>
                </div>
                <div className="text-center">
                  <p className="text-n900">MAXIMUM</p>
                  <p className="text-lg text-n900">₹{formData.maximumPrice || 0}</p>
                </div>
              </div>

              <div className="w-full bg-n200 h-3 rounded-full relative overflow-hidden">
                <div className="absolute inset-y-0 left-0 bg-primary w-full rounded-full" />
              </div>
            </div>
          </div>

          {/* ── Internal Notes & Save Buttons ────────────────────────── */}
          <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
            <div className="space-y-1">
              <label className="block text-xs font-bold text-n900">
                Internal Pricing Guidance Notes
              </label>
              <textarea
                rows={3}
                value={formData.notes}
                onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
                placeholder="Notes regarding material inclusions, standard residential assumptions..."
                className="w-full p-3 bg-n50 border border-n200 rounded-xl text-xs text-n900 focus:outline-none focus:ring-2 focus:ring-primary/20"
              />
            </div>

            <div className="flex items-center justify-end gap-3 pt-3 border-t border-n100">
              <button
                type="button"
                onClick={() => navigate('/admin/pricing')}
                className="px-5 py-2.5 text-xs font-bold text-n500 hover:bg-n100 rounded-xl transition-colors"
              >
                Cancel
              </button>
              <button
                type="submit"
                className="px-6 py-2.5 bg-primary hover:bg-primary-dark text-white text-xs font-bold rounded-xl shadow-xs transition-colors flex items-center gap-2"
              >
                <Save className="w-4 h-4" />
                <span>Save & Activate Rule</span>
              </button>
            </div>
          </div>
        </form>
      </div>
    </PageContainer>
  );
}
