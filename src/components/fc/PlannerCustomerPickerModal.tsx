import { useEffect, useState } from 'react';
import FcModal from './FcModal';
import FcSelect from './FcSelect';
import { plannerApi } from '../../api/100_planner';
import type {
  PlannerCustomerListItem,
  PlannerCustomerProgressStatus,
} from '../../types';

/**
 * 본인 고객 1명 선택 모달. 영업궁합 카드 "변경" 버튼 등에서 재사용.
 *
 * - 검색(이름/전화) + 진행상태 필터 + 페이징
 * - 선택 시 onPick(customerId) 호출 후 자동으로 닫힘 (호출자가 close)
 */
const STATUS_OPTIONS: ('전체' | PlannerCustomerProgressStatus)[] =
  ['전체', '대기', '진행', '계약', '취소'];

export interface PlannerCustomerPickerModalProps {
  open: boolean;
  onClose: () => void;
  onPick: (customerId: number) => void;
  /** 헤더 위 안내 문구 (선택). */
  description?: string;
}

export default function PlannerCustomerPickerModal({
  open, onClose, onPick, description,
}: PlannerCustomerPickerModalProps) {
  const [keyword, setKeyword] = useState('');
  const [status, setStatus] = useState<'전체' | PlannerCustomerProgressStatus>('전체');
  const [page, setPage] = useState(0);
  const [items, setItems] = useState<PlannerCustomerListItem[]>([]);
  const [totalPages, setTotalPages] = useState(0);
  const [loading, setLoading] = useState(false);

  // 모달 열릴 때마다 입력 리셋
  useEffect(() => {
    if (open) {
      setKeyword('');
      setStatus('전체');
      setPage(0);
    }
  }, [open]);

  // 검색 조건 변경 시 page 0 로
  useEffect(() => { if (open) setPage(0); }, [keyword, status, open]);

  useEffect(() => {
    if (!open) return;
    setLoading(true);
    plannerApi.customer.getList({
      progressStatus: status,
      keyword: keyword.trim() || undefined,
      page,
      size: 10,
      sort: '최근 접촉일순',
    })
      .then((res) => {
        setItems(res.data.content);
        setTotalPages(res.data.totalPages ?? 0);
      })
      .catch(() => { setItems([]); setTotalPages(0); })
      .finally(() => setLoading(false));
  }, [open, status, keyword, page]);

  return (
    <FcModal open={open} onClose={onClose} title="고객 선택">
      {description && (
        <div className="fcpicker-desc">{description}</div>
      )}
      <div className="fcpicker-filters">
        <input
          type="text"
          className="fcpicker-search"
          value={keyword}
          onChange={(e) => setKeyword(e.target.value)}
          placeholder="이름 또는 전화번호 검색"
        />
        <FcSelect
          value={status}
          onChange={(v) => setStatus(v as typeof status)}
          options={[...STATUS_OPTIONS]}
          width={140}
        />
      </div>

      <div className="fcpicker-list">
        {loading && <div className="fcpicker-empty">불러오는 중...</div>}
        {!loading && items.length === 0 && (
          <div className="fcpicker-empty">검색 결과가 없습니다.</div>
        )}
        {!loading && items.map((c) => (
          <button
            key={c.id}
            type="button"
            className="fcpicker-item"
            onClick={() => { onPick(c.id); onClose(); }}
          >
            <div className="fcpicker-item-main">
              <span className="fcpicker-item-name">{c.name}</span>
              {c.phone && <span className="fcpicker-item-phone">{c.phone}</span>}
              <span className={`fcpicker-item-status fcpicker-item-status--${statusKey(c.progressStatus)}`}>
                {c.progressStatus}
              </span>
            </div>
            <div className="fcpicker-item-meta">
              {c.age != null && <span>{c.age}세</span>}
              {c.gender !== '모름' && <span>{c.gender}</span>}
              {c.region && <span>{c.region}</span>}
              {c.recentContactAt && <span>최근 {c.recentContactAt.slice(0, 10)}</span>}
            </div>
          </button>
        ))}
      </div>

      {/* 페이저는 totalPages<=1 이어도 같은 공간 차지(모달 높이 고정용) */}
      <div className="fcpicker-pager">
        {totalPages > 1 && (
          <>
            <button type="button" disabled={page === 0} onClick={() => setPage((p) => Math.max(0, p - 1))}>이전</button>
            <span className="fcpicker-pager-info">{page + 1} / {totalPages}</span>
            <button type="button" disabled={page >= totalPages - 1} onClick={() => setPage((p) => p + 1)}>다음</button>
          </>
        )}
      </div>
    </FcModal>
  );
}

function statusKey(s: PlannerCustomerProgressStatus): 'wait' | 'progress' | 'contract' | 'cancel' {
  switch (s) {
    case '대기': return 'wait';
    case '진행': return 'progress';
    case '계약': return 'contract';
    case '취소': return 'cancel';
  }
}
