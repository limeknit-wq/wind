import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import { INSURER_SITES, faviconUrl, type InsurerSite } from '../../constants/insurerSites';

type Tab = 'life' | 'nonLife';

const TABS: { key: Tab; label: string }[] = [
  { key: 'nonLife', label: '손해보험사' },
  { key: 'life', label: '생명보험사' },
];

export default function PlannerConvenienceInsurerSites() {
  const navigate = useNavigate();
  const [tab, setTab] = useState<Tab>('nonLife');
  const list = INSURER_SITES[tab];

  return (
    <div className="fcis-page">
      <PlannerTopBar
        breadcrumb={[{ label: '편의 기능' }, { label: '보험사 사이트' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcis-content">
        <PlannerPageHeader
          title="보험사 사이트"
          subtitle="각 보험사의 전산(홈페이지)과 약관을 바로 확인하세요."
        />

        {/* 탭 — 생명보험 / 손해보험 */}
        <div className="fcdd-tabs fcis-tabs">
          {TABS.map((t) => (
            <button
              key={t.key}
              type="button"
              className={`fcdd-tab${tab === t.key ? ' active' : ''}`}
              onClick={() => setTab(t.key)}
            >
              {t.label}
            </button>
          ))}
        </div>

        {/* 보험사 그리드 */}
        <div className="fcis-grid">
          {list.map((ins) => (
            <InsurerCard key={ins.name} insurer={ins} />
          ))}
        </div>
      </div>
    </div>
  );
}

function InsurerCard({ insurer }: { insurer: InsurerSite }) {
  const [imgError, setImgError] = useState(false);
  const logoSrc = insurer.logo || faviconUrl(insurer.homepage);
  const termsUrl = insurer.terms || insurer.homepage;

  return (
    <div className="fcis-card">
      <div className="fcis-card-logo">
        {logoSrc && !imgError ? (
          <img
            src={logoSrc}
            alt={`${insurer.name} 로고`}
            onError={() => setImgError(true)}
            style={insurer.logoScale ? { maxHeight: `${Math.round(56 * insurer.logoScale)}px`, maxWidth: `${Math.round(90 * insurer.logoScale)}%` } : undefined}
          />
        ) : (
          <span className="fcis-card-logo-fallback">{insurer.name.slice(0, 2)}</span>
        )}
      </div>
      {/* 로고에 사명이 포함되므로 로고 있을 땐 이름 숨김. favicon 폴백/로고 실패 시에만 표시 */}
      {(!insurer.logo || imgError) && <div className="fcis-card-name">{insurer.name}</div>}
      {insurer.contact && (
        <ul className="fcis-card-info">
          <li><span>보험금 청구팩스</span><strong>{insurer.contact.claimFax || '-'}</strong></li>
          {insurer.contact.dentalFax && (
            <li><span>치아 청구팩스</span><strong>{insurer.contact.dentalFax}</strong></li>
          )}
          <li><span>고객센터</span><strong>{insurer.contact.center || '-'}</strong></li>
          <li><span>인콜 모니터링</span><strong>{insurer.contact.monitoring || '-'}</strong></li>
          <li><span>전산 헬프데스크</span><strong>{insurer.contact.helpdesk || '-'}</strong></li>
        </ul>
      )}
      <div className="fcis-card-actions">
        <a className="fcis-card-btn" href={insurer.homepage} target="_blank" rel="noopener noreferrer">
          보험회사 전산
        </a>
        <a className="fcis-card-btn" href={termsUrl} target="_blank" rel="noopener noreferrer">
          약관 확인
        </a>
      </div>
    </div>
  );
}
