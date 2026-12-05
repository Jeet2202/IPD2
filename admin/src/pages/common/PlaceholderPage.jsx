import React from 'react';
import { useLocation } from 'react-router-dom';
import { Construction } from 'lucide-react';
import PageContainer from '../../components/layout/PageContainer';

export default function PlaceholderPage() {
  const location = useLocation();
  const pathName = location.pathname.split('/').pop() || 'Module';
  const formattedTitle = pathName
    .replace(/-/g, ' ')
    .replace(/\b\w/g, (l) => l.toUpperCase());

  return (
    <PageContainer
      title={formattedTitle}
      subtitle={`KaamSetu Admin — ${formattedTitle} Management Module`}
    >
      <div className="bg-white rounded-xl border border-n200 p-12 text-center space-y-4 max-w-2xl mx-auto shadow-xs my-8">
        <div className="w-16 h-16 bg-primary-surface text-primary rounded-xl flex items-center justify-center mx-auto shadow-xs">
          <Construction className="w-8 h-8" />
        </div>
        <h3 className="text-xl font-bold text-n900">
          {formattedTitle} Module Shell
        </h3>
        <p className="text-xs text-n500 leading-relaxed">
          The layout and routing for <span className="font-bold text-n900">{formattedTitle}</span> is configured.
          The complete management interface for this module will be connected in subsequent steps.
        </p>
      </div>
    </PageContainer>
  );
}
