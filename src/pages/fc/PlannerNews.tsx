import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader } from '../../components/fc';

const CATEGORIES = ['전체', '보험', '금융', '경제', '사회'] as const;
type Category = (typeof CATEGORIES)[number];

interface NewsItem {
  id: number;
  category: Exclude<Category, '전체'>;
  title: string;
  excerpt: string;
  source: string;
  date: string;
  thumbnail: string;
}

const NEWS: NewsItem[] = [
  {
    id: 1,
    category: '보험',
    title: '보험사 4월 신계약 실적 일제히 증가… 건강보험 중심으로 성장',
    excerpt: '주요 생명·손해보험사의 4월 신계약 매출이 전년 대비 두 자릿수 증가세를 보였다. 건강보험·상해보험 등 보장성 상품이 견인.',
    source: '한국경제',
    date: '2026-05-20',
    thumbnail: '/dashboard/news-1.jpg',
  },
  {
    id: 2,
    category: '금융',
    title: '한국은행 기준금리 동결, 시장 영향 분석',
    excerpt: '한은이 기준금리를 3.25%로 동결했다. 가계부채와 환율 변동성을 고려한 결정으로 풀이된다.',
    source: '연합뉴스',
    date: '2026-05-19',
    thumbnail: '/dashboard/news-2.jpg',
  },
  {
    id: 3,
    category: '보험',
    title: '실손보험 4세대 가입자 비율 처음으로 50% 돌파',
    excerpt: '도수치료·비급여 자기부담률 상향 등 4세대 실손이 출시된 지 5년 만에 전체 가입자의 절반을 넘었다.',
    source: '매일경제',
    date: '2026-05-18',
    thumbnail: '/dashboard/news-3.jpg',
  },
  {
    id: 4,
    category: '경제',
    title: '5월 소비자물가 상승률 2.1% — 안정세 진입',
    excerpt: '식료품·외식 물가 안정이 전체 상승률 둔화를 이끌었다. 한은 목표 물가 부근에 근접.',
    source: '서울경제',
    date: '2026-05-17',
    thumbnail: '/dashboard/news-4.jpg',
  },
  {
    id: 5,
    category: '사회',
    title: '고령층 1인가구 비중 사상 최대… 보장 공백 우려',
    excerpt: '통계청에 따르면 65세 이상 1인가구가 200만 명을 돌파했다. 의료비·간병비에 대한 보장 수요 증가.',
    source: '조선일보',
    date: '2026-05-16',
    thumbnail: '/dashboard/news-5.jpg',
  },
  {
    id: 6,
    category: '보험',
    title: '디지털 보험 가입 시장 급성장 — 모바일 채널 비중 40% 돌파',
    excerpt: 'MZ세대 중심으로 비대면 보험 가입이 확산되고 있다. 대면 채널은 컨설팅 중심으로 재편 중.',
    source: '아시아경제',
    date: '2026-05-15',
    thumbnail: '/dashboard/news-6.jpg',
  },
];

export default function PlannerNews() {
  const navigate = useNavigate();
  const [activeCat, setActiveCat] = useState<Category>('전체');

  const filtered = activeCat === '전체'
    ? NEWS
    : NEWS.filter((n) => n.category === activeCat);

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

        <div className="fcdd-tabs fcnews-tabs-wrap">
          {CATEGORIES.map((cat) => (
            <button
              key={cat}
              type="button"
              className={`fcdd-tab${activeCat === cat ? ' active' : ''}`}
              onClick={() => setActiveCat(cat)}
            >
              {cat}
            </button>
          ))}
        </div>

        <div className="fcnews-list">
          {filtered.map((item) => (
            <article key={item.id} className="fcnews-card">
              <div
                className="fcnews-thumb"
                style={{ backgroundImage: `url(${item.thumbnail})` }}
                aria-hidden="true"
              />
              <div className="fcnews-body">
                <div className="fcnews-meta">
                  <span className="fcnews-cat">{item.category}</span>
                  <span className="fcnews-source">{item.source}</span>
                  <span className="fcnews-date">{item.date}</span>
                </div>
                <h3 className="fcnews-title">{item.title}</h3>
                <p className="fcnews-excerpt">{item.excerpt}</p>
              </div>
            </article>
          ))}
        </div>
      </div>
    </div>
  );
}
