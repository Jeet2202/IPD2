import React, { useState } from 'react';
import {
  ShieldCheck,
  UserPlus,
  Users,
  CheckCircle2,
  XCircle,
  Shield,
  Lock,
  Mail,
  Building,
  Edit2,
  Trash2,
  Eye,
  Check,
  X,
} from 'lucide-react';

import PageContainer from '../../components/layout/PageContainer';
import StatCard from '../../components/cards/StatCard';
import RoleBadge from '../../components/common/RoleBadge';
import Modal from '../../components/common/Modal';
import { useToast } from '../../components/common/ToastContext';
import {
  ADMIN_SUMMARY,
  ADMIN_ROLES,
  ADMIN_DEPARTMENTS,
  ROLE_PERMISSIONS_MATRIX,
  ADMIN_USERS_LIST,
} from '../../data/admins';

export default function AdminUsers() {
  const { addToast } = useToast();
  const [adminsList, setAdminsList] = useState(ADMIN_USERS_LIST);
  const [selectedRoleTab, setSelectedRoleTab] = useState('Super Admin');
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [editingAdmin, setEditingAdmin] = useState(null);

  // New Admin Form state
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    role: 'Operations Admin',
    department: 'Operations & Field',
    status: 'Active',
  });

  const handleOpenAddModal = () => {
    setEditingAdmin(null);
    setFormData({
      name: '',
      email: '',
      role: 'Operations Admin',
      department: 'Operations & Field',
      status: 'Active',
    });
    setIsAddModalOpen(true);
  };

  const handleSaveAdmin = (e) => {
    e.preventDefault();
    if (!formData.name || !formData.email) {
      addToast({
        title: 'Validation Error',
        message: 'Name and Email address are required fields.',
        type: 'error',
      });
      return;
    }

    if (editingAdmin) {
      setAdminsList(
        adminsList.map((a) =>
          a.id === editingAdmin.id ? { ...a, ...formData } : a
        )
      );
      addToast({
        title: 'Account Updated',
        message: `Admin user profile for ${formData.name} updated successfully.`,
        type: 'success',
      });
      setEditingAdmin(null);
    } else {
      const newAdmin = {
        id: `ADM-${Math.floor(100 + Math.random() * 900)}`,
        ...formData,
        lastLogin: 'Just now',
        avatar: '',
      };
      setAdminsList([newAdmin, ...adminsList]);
      addToast({
        title: 'Admin Created',
        message: `New admin account created for ${formData.name}.`,
        type: 'success',
      });
    }
    setIsAddModalOpen(false);
  };

  const handleToggleStatus = (id) => {
    let updatedAdminName = '';
    let newStatus = '';
    setAdminsList(
      adminsList.map((a) => {
        if (a.id === id) {
          updatedAdminName = a.name;
          newStatus = a.status === 'Active' ? 'Suspended' : 'Active';
          return { ...a, status: newStatus };
        }
        return a;
      })
    );
    addToast({
      title: `Account ${newStatus}`,
      message: `${updatedAdminName} account status is now ${newStatus}.`,
      type: newStatus === 'Active' ? 'success' : 'warning',
    });
  };

  const selectedRolePermissions = ROLE_PERMISSIONS_MATRIX.find(
    (r) => r.role === selectedRoleTab
  );

  return (
    <PageContainer
      title="Admin Users & Roles"
      subtitle="Manage internal admin team accounts, roles and system permission matrix."
      action={
        <button
          onClick={handleOpenAddModal}
          className="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary-dark text-white text-xs font-bold rounded-xl transition-colors shadow-xs"
        >
          <UserPlus className="w-4 h-4" />
          <span>Add Admin User</span>
        </button>
      }
    >
      <div className="space-y-6">
        {/* ── SUMMARY CARDS ───────────────────────────────────────── */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard
            title="Total Admin Accounts"
            value={adminsList.length.toString()}
            description="Active platform operators"
            icon={ShieldCheck}
            iconBg="bg-primary-surface"
            iconColor="text-primary"
          />
          <StatCard
            title="Active Admins"
            value={adminsList.filter((a) => a.status === 'Active').length.toString()}
            change="Operational"
            changeType="positive"
            description="Granted system access"
            icon={CheckCircle2}
            iconBg="bg-success-surface"
            iconColor="text-success"
          />
          <StatCard
            title="Suspended Accounts"
            value={adminsList.filter((a) => a.status === 'Suspended').length.toString()}
            change="Access Revoked"
            changeType="negative"
            description="Temporarily disabled"
            icon={XCircle}
            iconBg="bg-danger-surface"
            iconColor="text-danger"
          />
          <StatCard
            title="Super Admins"
            value={adminsList.filter((a) => a.role === 'Super Admin').length.toString()}
            description="Full root authority"
            icon={Shield}
            iconBg="bg-warning-surface"
            iconColor="text-warning"
          />
        </div>

        {/* ── PERMISSIONS MATRIX PREVIEW ──────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-base font-bold text-n900">
                Role Permissions Matrix Preview
              </h3>
              <p className="text-xs text-n500">Visual access permissions per administrative role</p>
            </div>
          </div>

          {/* Role selector tabs */}
          <div className="flex items-center gap-2 overflow-x-auto pb-2 scrollbar-none">
            {ADMIN_ROLES.map((role) => (
              <button
                key={role}
                onClick={() => setSelectedRoleTab(role)}
                className={`px-3.5 py-1.5 rounded-xl text-xs font-bold whitespace-nowrap transition-all ${
                  selectedRoleTab === role
                    ? 'bg-primary-surface text-primary font-semibold'
                    : 'bg-n50 hover:bg-n100 text-n500 hover:text-n900 border border-n200'
                }`}
              >
                {role}
              </button>
            ))}
          </div>

          {/* Permission Items Table */}
          {selectedRolePermissions && (
            <div className="p-4 rounded-xl bg-n50 border border-n200 space-y-3">
              <div className="flex items-center justify-between">
                <div>
                  <h4 className="text-sm font-bold text-n900 flex items-center gap-2">
                    <RoleBadge role={selectedRolePermissions.role} />
                  </h4>
                  <p className="text-xs text-n500 mt-1">
                    {selectedRolePermissions.description}
                  </p>
                </div>
              </div>

              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-2 border-t border-n200">
                {Object.entries(selectedRolePermissions.permissions).map(
                  ([mod, allowed]) => (
                    <div
                      key={mod}
                      className={`p-2.5 rounded-lg border flex items-center justify-between ${
                        allowed
                          ? 'bg-success-surface/60 border-success-border text-success-deep'
                          : 'bg-n100 border-n200 text-n400'
                      }`}
                    >
                      <span className="text-xs font-bold capitalize">{mod}</span>
                      {allowed ? (
                        <span className="w-5 h-5 rounded-full bg-success text-white flex items-center justify-center shrink-0">
                          <Check className="w-3.5 h-3.5" />
                        </span>
                      ) : (
                        <span className="w-5 h-5 rounded-full bg-n300 text-n500 flex items-center justify-center shrink-0">
                          <X className="w-3.5 h-3.5" />
                        </span>
                      )}
                    </div>
                  )
                )}
              </div>
            </div>
          )}
        </div>

        {/* ── ADMIN USERS TABLE ───────────────────────────────────── */}
        <div className="bg-white rounded-xl border border-n200 p-6 shadow-xs space-y-4">
          <div className="flex items-center justify-between">
            <h3 className="text-base font-bold text-n900">
              Registered Admin Team ({adminsList.length})
            </h3>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs">
              <thead>
                <tr className="border-b border-n100 text-n400 font-bold">
                  <th className="pb-3 px-3">Admin User</th>
                  <th className="pb-3 px-3">Email Address</th>
                  <th className="pb-3 px-3">Role</th>
                  <th className="pb-3 px-3">Department</th>
                  <th className="pb-3 px-3">Status</th>
                  <th className="pb-3 px-3">Last Active Login</th>
                  <th className="pb-3 px-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-n100 font-medium text-n900">
                {adminsList.map((admin) => (
                  <tr key={admin.id} className="hover:bg-n50 transition-colors">
                    <td className="py-3 px-3 font-bold text-n900">
                      <div className="flex items-center gap-3">
                        <div className="w-8 h-8 rounded-full bg-primary text-white font-bold flex items-center justify-center text-xs shrink-0 shadow-xs">
                          {admin.name.charAt(0)}
                        </div>
                        <div>
                          <p className="font-bold text-n900">{admin.name}</p>
                          <p className="text-[11px] text-n500">{admin.id}</p>
                        </div>
                      </div>
                    </td>
                    <td className="py-3 px-3 text-n600">{admin.email}</td>
                    <td className="py-3 px-3">
                      <RoleBadge role={admin.role} />
                    </td>
                    <td className="py-3 px-3 text-n500">{admin.department}</td>
                    <td className="py-3 px-3">
                      <span
                        className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md text-[11px] font-bold ${
                          admin.status === 'Active'
                            ? 'bg-success-surface text-success-deep'
                            : 'bg-danger-surface text-danger-deep'
                        }`}
                      >
                        {admin.status === 'Active' ? 'Active' : 'Suspended'}
                      </span>
                    </td>
                    <td className="py-3 px-3 text-n500 whitespace-nowrap">{admin.lastLogin}</td>
                    <td className="py-3 px-3 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={() => {
                            setEditingAdmin(admin);
                            setFormData({
                              name: admin.name,
                              email: admin.email,
                              role: admin.role,
                              department: admin.department,
                              status: admin.status,
                            });
                            setIsAddModalOpen(true);
                          }}
                          className="p-1.5 rounded-lg bg-n50 hover:bg-n100 text-n500 hover:text-n900 transition-colors"
                          title="Edit Admin Account"
                        >
                          <Edit2 className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => handleToggleStatus(admin.id)}
                          className={`p-1.5 rounded-lg font-bold transition-colors text-[11px] ${
                            admin.status === 'Active'
                              ? 'bg-danger-surface text-danger hover:bg-danger-surface'
                              : 'bg-success-surface text-success-deep hover:bg-success-border'
                          }`}
                          title={admin.status === 'Active' ? 'Suspend' : 'Activate'}
                        >
                          {admin.status === 'Active' ? 'Suspend' : 'Activate'}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* ── ADD / EDIT ADMIN MODAL ────────────────────────────────── */}
      <Modal
        isOpen={isAddModalOpen}
        onClose={() => setIsAddModalOpen(false)}
        title={editingAdmin ? 'Edit Admin User' : 'Add New Admin User'}
        subtitle="Manage access level and department assignment"
        size="md"
      >
        <form onSubmit={handleSaveAdmin} className="space-y-4 text-xs">
          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Full Name <span className="text-danger">*</span>
            </label>
            <input
              type="text"
              required
              placeholder="e.g. Ramesh Kulkarni"
              value={formData.name}
              onChange={(e) => setFormData({ ...formData, name: e.target.value })}
              className="w-full px-3 py-2 rounded-xl border border-n200 text-xs focus:outline-none focus:border-primary"
            />
          </div>

          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Email Address <span className="text-danger">*</span>
            </label>
            <input
              type="email"
              required
              placeholder="ramesh.admin@kaamsetu.com"
              value={formData.email}
              onChange={(e) => setFormData({ ...formData, email: e.target.value })}
              className="w-full px-3 py-2 rounded-xl border border-n200 text-xs focus:outline-none focus:border-primary"
            />
          </div>

          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Assigned Role
            </label>
            <select
              value={formData.role}
              onChange={(e) => setFormData({ ...formData, role: e.target.value })}
              className="w-full px-3 py-2 rounded-xl border border-n200 text-xs focus:outline-none focus:border-primary bg-white"
            >
              {ADMIN_ROLES.map((r) => (
                <option key={r} value={r}>
                  {r}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Department
            </label>
            <select
              value={formData.department}
              onChange={(e) => setFormData({ ...formData, department: e.target.value })}
              className="w-full px-3 py-2 rounded-xl border border-n200 text-xs focus:outline-none focus:border-primary bg-white"
            >
              {ADMIN_DEPARTMENTS.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-xs font-bold text-n900 mb-1">
              Account Status
            </label>
            <select
              value={formData.status}
              onChange={(e) => setFormData({ ...formData, status: e.target.value })}
              className="w-full px-3 py-2 rounded-xl border border-n200 text-xs focus:outline-none focus:border-primary bg-white"
            >
              <option value="Active">Active</option>
              <option value="Suspended">Suspended</option>
            </select>
          </div>

          <div className="flex items-center justify-end gap-2 pt-3 border-t border-n100">
            <button
              type="button"
              onClick={() => setIsAddModalOpen(false)}
              className="px-4 py-2 bg-n100 hover:bg-n200 text-n600 font-bold rounded-xl text-xs transition-colors"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="px-4 py-2 bg-primary hover:bg-primary-dark text-white font-bold rounded-xl text-xs transition-colors"
            >
              {editingAdmin ? 'Save Changes' : 'Create Admin Account'}
            </button>
          </div>
        </form>
      </Modal>
    </PageContainer>
  );
}
