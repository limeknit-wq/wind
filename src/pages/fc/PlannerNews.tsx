import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';
import { plannerApi } from '../../api/100_planner';
import type { PlannerNewsListItem } from '../../types';

function formatDate(iso: string | null): string {
  if (!iso) return '';
  return iso.slice(0, 10).replace(/-/g, '.');
}

export default function PlannerNews() {
  const navigate = useNavigate();
  const [items, setItems] = useState<PlannerNewsListItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    setIsLoading(true);
    plannerApi.news.getList({ page: 0, size: 20 })
      .then((res) => {
        if (cancelled) return;
        setItems(res.data.content);
        setError(null);
      })
      .catch((err) => {
        if (cancelled) return;
        setError(err?.message ?? '뉴스를 불러오지 못했습니다.');
      })
      .finally(() => {
        if (cancelled) return;
        setIsLoading(false);
      });
    return () => { cancelled = true; };
  }, []);

  return (
    <div className="fcn-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '주요 소식 & 공지사항', onClick: () => navigate('/planner/notice') },
          { label: '뉴스' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcn-content">
        <PlannerPageHeader
          title="뉴스"
          subtitle="보험·금융 관련 주요 뉴스를 모아 확인하세요."
        />

        <div className="fcnews-list">
          {isLoading && <div className="fcnews-empty">불러오는 중...</div>}
          {!isLoading && error && <div className="fcnews-empty">{error}</div>}
          {!isLoading && !error && items.length === 0 && (
            <div className="fcnews-empty">표시할 뉴스가 없습니다.</div>
          )}
          {!isLoading && !error && items.map((item) => (
            <article
              key={item.id}
              className="fcnews-card"
              onClick={() => {
                if (item.externalUrl) {
                  window.open(item.externalUrl, '_blank', 'noopener,noreferrer');
                }
              }}
              style={item.externalUrl ? { cursor: 'pointer' } : undefined}
            >
              <div className="fcnews-body">
                <div className="fcnews-meta">
                  <span className="fcnews-cat">{item.keyword}</span>
                  {item.source && <span className="fcnews-source">{item.source}</span>}
                  <span className="fcnews-date">{formatDate(item.publishedAt ?? item.registeredAt)}</span>
                </div>
                <h3 className="fcnews-title">{item.title}</h3>
              </div>
            </article>
          ))}
        </div>
      </div>
    </div>
  );
}
