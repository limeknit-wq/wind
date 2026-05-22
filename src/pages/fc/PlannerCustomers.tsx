import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  CalendarIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  SearchIcon,
  TrashIcon,
} from '../../components/shared/icons';
import { PlannerTopBar, PlannerPageHeader, FcModal, FcSelect } from '../../components/fc';
import { CUSTOMERS, type Customer } from './_customersData';
import downloadIconUrl from '../../assets/download.svg';
import uploadIconUrl from '../../assets/upload.svg';
import starIconUrl from '../../assets/star.svg';

const STATUS_TABS = ['전체', '대기', '진행', '계약', '취소'] as const;
type StatusTab = (typeof STATUS_TABS)[number];

const DB_TYPE_FILTERS = ['DB 유형 전체', '지문적성 DB', '환급금 DB', '차금차금 DB'] as const;
const SORT_OPTIONS = ['이름순', '최근 접촉일순', '등록일순'] as const;

const TOTAL_COUNT = 1248;

const DB_TYPE_OPTIONS = ['지문적성 DB', '온라인', '암보험', '운전자보험', '종신보험'] as const;
const PROGRESS_OPTIONS = ['접수', '진행', '완료', '취소'] as const;
const DETAIL_STATUS_OPTIONS = ['상담 예정', '계약 완료', '보류'] as const;

/* ── Customer Register Modal ── */
function CustomerRegisterModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const [dbType, setDbType] = useState<string>(DB_TYPE_OPTIONS[0]);
  const [progress, setProgress] = useState<string>(PROGRESS_OPTIONS[0]);
  const [detailStatus, setDetailStatus] = useState<string>(DETAIL_STATUS_OPTIONS[0]);
  return (
    <FcModal
      open={open}
      onClose={onClose}
      title="신규 고객 등록"
      footer={
        <>
          <button type="button" className="fcc-reg-cancel" onClick={onClose}>취소</button>
          <button type="button" className="fcc-reg-submit">등록</button>
        </>
      }
    >
      {/* 기본 정보 */}
      <div className="fcc-reg-section">
        <div className="fcc-reg-section-title">기본 정보</div>
        <div className="fcc-reg-grid">
          <div className="fcc-reg-field">
            <label className="fcc-reg-label">이름</label>
            <input className="fcc-reg-input" type="text" placeholder="고객명을 입력해주세요" />
          </div>
          <div className="fcc-reg-field">
            <label className="fcc-reg-label">휴대전화</label>
            <input className="fcc-reg-input" type="tel" placeholder="전화번호를 입력해주세요" />
          </div>
          <div className="fcc-reg-field">
            <label className="fcc-reg-label">주소</label>
            <input className="fcc-reg-input" type="text" placeholder="도로명 주소를 입력해주세요" />
          </div>
          <div className="fcc-reg-field">
            <label className="fcc-reg-label">상세 주소</label>
            <input className="fcc-reg-input" type="text" placeholder="상세 주소를 입력해주세요" />
          </div>
        </div>
      </div>

      {/* 관리 및 일정 */}
      <div className="fcc-reg-section">
        <div className="fcc-reg-section-title">관리 및 일정</div>
        <div className="fcc-reg-manage">
          <div className="fcc-reg-manage-row">
            <label className="fcc-reg-manage-label">DB 유형</label>
            <FcSelect
              className="fcc-reg-select-wrap"
              value={dbType}
              onChange={setDbType}
              options={[...DB_TYPE_OPTIONS]}
            />
          </div>
          <div className="fcc-reg-manage-row">
            <label className="fcc-reg-manage-label">진행상태</label>
            <FcSelect
              className="fcc-reg-select-wrap"
              value={progress}
              onChange={setProgress}
              options={[...PROGRESS_OPTIONS]}
            />
            <label className="fcc-reg-manage-label">세부 상태</label>
            <FcSelect
              className="fcc-reg-select-wrap"
              value={detailStatus}
              onChange={setDetailStatus}
              options={[...DETAIL_STATUS_OPTIONS]}
            />
          </div>
          <div className="fcc-reg-manage-row">
            <label className="fcc-reg-manage-label">상담 예정일</label>
            <div className="fcc-reg-datetime">
              <input className="fcc-reg-input" type="text" defaultValue="2026-04-29 오전 10 : 30 (수요일)" />
              <span className="fcc-reg-datetime-icon"><CalendarIcon size={18} /></span>
            </div>
          </div>
        </div>

        <div className="fcc-reg-note">
          <label className="fcc-reg-label">상담노트</label>
          <textarea className="fcc-reg-textarea" placeholder="노트를 입력하세요" rows={4} />
        </div>
      </div>
    </FcModal>
  );
}


/* ── Main Component ── */
export default function PlannerCustomers() {
  const navigate = useNavigate();
  const [activeStatusTab, setActiveStatusTab] = useState<StatusTab>('전체');
  const [searchValue, setSearchValue] = useState('');
  const [dbTypeFilter, setDbTypeFilter] = useState<string>(DB_TYPE_FILTERS[0]);
  const [sortOption, setSortOption] = useState<string>(SORT_OPTIONS[0]);
  const [currentPage, setCurrentPage] = useState(1);
  const totalPages = 12;

  const displayedPages = [1, 2, 3, null, totalPages] as (number | null)[];

  const [registerOpen, setRegisterOpen] = useState(false);

  const openDetail = (customer: Customer) => {
    navigate(`/planner/customers/${customer.id}`);
  };

  return (
    <div className="fcc-page">
      <CustomerRegisterModal open={registerOpen} onClose={() => setRegisterOpen(false)} />

      {/* ── Chatbot FAB ── */}
      <button className="fcc-chatbot-fab" aria-label="챗봇 열기">
        <img src="/customers/robot.png" alt="chatbot" />
      </button>

      {/* ── Top Header ── */}
      <PlannerTopBar
        breadcrumb={[
          { label: '고객 관리' },
        ]}
        cartCount={2}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />

      {/* ── Content ── */}
      <div className="fcc-content">
        {/* Page header */}
        <PlannerPageHeader
          title="고객 관리"
          subtitle="모든 고객의 계약 현황과 생애주기 이벤트를 한 곳에서 조회하고 관리하세요."
          rightAction={
            <>
              <button type="button" className="fcc-excel-btn fcc-excel-btn--download">
                <img src={downloadIconUrl} alt="" className="fcc-excel-btn-icon" />
                엑셀 다운로드
              </button>
              <button type="button" className="fcc-excel-btn fcc-excel-btn--upload">
                <img src={uploadIconUrl} alt="" className="fcc-excel-btn-icon" />
                엑셀 업로드
              </button>
              <button className="fcc-register-btn" onClick={() => setRegisterOpen(true)}>
                <span className="fcc-register-btn-plus">+</span>
                고객 등록
              </button>
            </>
          }
        />

        {/* ── Status tabs ── */}
        <div className="fcdd-tabs fcc-status-tabs">
          {STATUS_TABS.map((t) => (
            <button
              key={t}
              type="button"
              className={`fcdd-tab${activeStatusTab === t ? ' active' : ''}`}
              onClick={() => setActiveStatusTab(t)}
            >
              {t}
              {t === '전체' && <span className="fcdd-tab-badge">128</span>}
            </button>
          ))}
          <div className="fcc-status-tabs-end">
            <span className="fcc-today-call fcc-today-call--call">
              <img src={starIconUrl} alt="" className="fcc-today-call-icon" />
              <span className="fcc-today-call-label">AI 추천</span>
            </span>
            <span className="fcc-ai-hint">응답률·동선·이벤트 기반</span>
            <span className="fcc-today-call fcc-today-call--schedule">
              <span className="fcc-today-call-label">일정</span>
            </span>
            <span className="fcc-ai-hint">자동 관리 일정 도래</span>
          </div>
        </div>

        {/* ── Filter row ── */}
        <div className="fcc-filter-row">
          <div className="fcc-filter-search-wrap">
            <span className="fcc-filter-search-icon"><SearchIcon /></span>
            <input
              type="text"
              className="fcc-filter-search-input"
              placeholder="고객명, 전화번호 검색..."
              value={searchValue}
              onChange={(e) => setSearchValue(e.target.value)}
            />
          </div>
          <FcSelect
            className="fcc-filter-select"
            value={dbTypeFilter}
            onChange={setDbTypeFilter}
            options={[...DB_TYPE_FILTERS]}
          />
          <FcSelect
            className="fcc-filter-select"
            value={sortOption}
            onChange={setSortOption}
            options={[...SORT_OPTIONS]}
          />
        </div>

        {/* ── Table ── */}
        <div className="fcc-table-wrap">
          <div className="fcc-table-scroll">
          <table className="fcc-table">
            <colgroup>
              <col style={{ width: '8%' }} />
              <col style={{ width: '11%' }} />
              <col style={{ width: '11%' }} />
              <col style={{ width: '8%' }} />
              <col style={{ width: '18%' }} />
              <col style={{ width: '8%' }} />
              <col style={{ width: '7%' }} />
              <col style={{ width: '7%' }} />
              <col style={{ width: '12%' }} />
              <col style={{ width: '6%' }} />
              <col style={{ width: '4%' }} />
            </colgroup>
            <thead>
              <tr>
                <th className="fcc-th">고객명</th>
                <th className="fcc-th">태그</th>
                <th className="fcc-th">등록일</th>
                <th className="fcc-th">연락처</th>
                <th className="fcc-th">주소</th>
                <th className="fcc-th">DB 유형</th>
                <th className="fcc-th">상태</th>
                <th className="fcc-th">오늘 연락</th>
                <th className="fcc-th">최근 접촉일</th>
                <th className="fcc-th">담당자</th>
                <th className="fcc-th">관리</th>
              </tr>
            </thead>
            <tbody>
              {CUSTOMERS.map((customer) => (
                <tr
                  key={customer.id}
                  className="fcc-tr"
                  onClick={() => openDetail(customer)}
                >
                  <td className="fcc-td fcc-td--name">
                    <div className="fcc-name-main">{customer.name}</div>
                    <div className="fcc-name-sub">{customer.age}세, {customer.gender}</div>
                  </td>
                  <td className="fcc-td">
                    <div className="fcc-tags">
                      {customer.tags.slice(0, 2).map((t) => (
                        <span key={t} className="fcc-tag">#{t}</span>
                      ))}
                      {customer.tags.length > 2 && (
                        <span className="fcc-tag">+{customer.tags.length - 2}</span>
                      )}
                    </div>
                  </td>
                  <td className="fcc-td fcc-td--mono">{customer.registeredAt}</td>
                  <td className="fcc-td fcc-td--mono">{customer.phone}</td>
                  <td className="fcc-td fcc-td--address" title={customer.address}>
                    {customer.address}
                  </td>
                  <td className="fcc-td fcc-td--dbtype">{customer.dbType}</td>
                  <td className="fcc-td">
                    <span className={`fcc-status-badge fcc-status-badge--${
                      customer.status === '대기' ? 'wait'
                      : customer.status === '진행' ? 'progress'
                      : customer.status === '계약' ? 'contract'
                      : 'cancel'
                    }`}>{customer.status}</span>
                  </td>
                  <td className="fcc-td">
                    {customer.todayContact === '-' ? (
                      <span className="fcc-today-call-empty">-</span>
                    ) : (
                      <span className={`fcc-today-call fcc-today-call--${
                        customer.todayContact === '일정' ? 'schedule' : 'call'
                      }`}>
                        {customer.todayContact !== '일정' && (
                          <img src={starIconUrl} alt="" className="fcc-today-call-icon" />
                        )}
                        <span className="fcc-today-call-label">{customer.todayContact}</span>
                      </span>
                    )}
                  </td>
                  <td className="fcc-td fcc-td--mono">{customer.consultDate}</td>
                  <td className="fcc-td">{customer.manager}</td>
                  <td className="fcc-td fcc-td--center">
                    <div className="fcc-row-actions" onClick={(e) => e.stopPropagation()}>
                      <button className="fcc-delete-btn" type="button" aria-label="삭제">
                        <TrashIcon size={18} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          </div>

          {/* Table footer */}
          <div className="fcc-table-footer">
            <span className="fcc-total-label">
              전체 <strong>{TOTAL_COUNT.toLocaleString()}명</strong>의 고객 중{' '}
              <strong>1 - {CUSTOMERS.length}명</strong> 표시
            </span>
            <div className="fcc-pagination">
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                disabled={currentPage === 1}
              >
                <ChevronLeftIcon />
              </button>
              {displayedPages.map((page, idx) =>
                page === null ? (
                  <span key={`ellipsis-${idx}`} className="fcc-page-ellipsis">
                    ...
                  </span>
                ) : (
                  <button
                    key={page}
                    className={`fcc-page-btn${currentPage === page ? ' fcc-page-btn--active' : ''}`}
                    onClick={() => setCurrentPage(page)}
                  >
                    {page}
                  </button>
                )
              )}
              <button
                className="fcc-page-btn fcc-page-btn--nav"
                onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                disabled={currentPage === totalPages}
              >
                <ChevronRightIcon />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
