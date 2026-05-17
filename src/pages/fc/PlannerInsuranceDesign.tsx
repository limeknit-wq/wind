import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar } from '../../components/fc';

const CUSTOMERS = ['이하나', '이하린', '이하영', '이하진'] as const;

export default function PlannerInsuranceDesign() {
  const navigate = useNavigate();
  const [search, setSearch] = useState('이하');
  const [selected, setSelected] = useState<string>('이하나');

  const filtered = CUSTOMERS.filter((c) =>
    search.trim() === '' || c.includes(search.trim()),
  );

  return (
    <div className="fcid-page">
      <PlannerTopBar
        breadcrumb={[
          { label: '보험 청구', onClick: () => navigate('/planner/claim') },
          { label: 'AI 보험 분석', onClick: () => navigate('/planner/claim/ai-analysis') },
          { label: '설계 진행' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      <div className="fcid-content">
        {/* ── 상단: 고객명 검색 + 인증 버튼 ── */}
        <div className="fcid-top-card">
          {/* 좌: 검색 */}
          <div className="fcid-search-section">
            <h2 className="fcid-search-title">고객명 검색</h2>
            <div className="fcid-search-area">
              <div className="fcid-search-bar">
                <span className="material-symbols-rounded fcid-search-icon">search</span>
                <input
                  className="fcid-search-input"
                  type="text"
                  placeholder="고객명을 입력하세요"
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                />
              </div>
              {filtered.length > 0 && (
                <div className="fcid-search-results">
                  {filtered.map((name) => (
                    <button
                      key={name}
                      type="button"
                      className={`fcid-search-item${selected === name ? ' is-active' : ''}`}
                      onClick={() => setSelected(name)}
                    >
                      {name}
                    </button>
                  ))}
                </div>
              )}
            </div>
          </div>

          {/* 우: 인증 버튼 */}
          <div className="fcid-auth-buttons">
            <button type="button" className="fcid-auth-card">
              <span className="fcid-auth-icon">
                <span className="material-symbols-rounded">upload_file</span>
              </span>
              <span className="fcid-auth-label">건강검진 파일 업로드</span>
            </button>
            <button type="button" className="fcid-auth-card">
              <span className="fcid-auth-icon">
                <span className="material-symbols-rounded">verified_user</span>
              </span>
              <span className="fcid-auth-label">국민건강공단 본인인증</span>
            </button>
          </div>
        </div>

        {/* ── 하단: PDF 미리보기 + 확인 방법 ── */}
        <div className="fcid-bottom-row">
          {/* 좌: PDF 미리보기 placeholder */}
          <div className="fcid-pdf-card">
            <span className="material-symbols-rounded fcid-pdf-icon">find_in_page</span>
            <h3 className="fcid-pdf-title">건강 보고서 미리보기</h3>
            <p className="fcid-pdf-desc">
              검색된 고객의 건강 검진 보고서를<br />
              미리 확인할 수 있습니다.
            </p>
          </div>

          {/* 우: 확인 방법 */}
          <div className="fcid-how-card">
            <h3 className="fcid-how-title">건강보고서 확인 방법</h3>
            <div className="fcid-how-list">
              <button type="button" className="fcid-how-item">
                <span className="fcid-how-item-icon">
                  <span className="material-symbols-rounded">cloud_download</span>
                </span>
                <div className="fcid-how-item-text">
                  <div className="fcid-how-item-title">보고서 다운로드</div>
                  <div className="fcid-how-item-desc">건강검진 보고서를 다운로드할 수 있습니다.</div>
                </div>
                <span className="fcid-how-item-arrow">
                  <span className="material-symbols-rounded">arrow_forward</span>
                </span>
              </button>
              <button type="button" className="fcid-how-item">
                <span className="fcid-how-item-icon">
                  <span className="material-symbols-rounded">picture_as_pdf</span>
                </span>
                <div className="fcid-how-item-text">
                  <div className="fcid-how-item-title">PDF 보기</div>
                  <div className="fcid-how-item-desc">건강검진 보고서를 PDF로 확인합니다.</div>
                </div>
                <span className="fcid-how-item-arrow">
                  <span className="material-symbols-rounded">arrow_forward</span>
                </span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
