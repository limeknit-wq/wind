import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter, DateRangeFilter, TextFilter } from '../../../components/shared/FilterField';

const listColumns = [
  { key: 'no', label: 'NO' },
  { key: 'title', label: '제목' },
  { key: 'product', label: '상품' },
];

const buOptions = [
  '전체', '메가라이프', '메가다이렉트', '메가웰스', '우리나라', '인슈에셋',
  '금융프라자', '메가솔로몬', '메타리치', '메가밸류', '메가본사', '메가금융서비스',
  '메가인슈', '메가에프', '메가엔에스아이', '미래라이프',
];

export default function PopupMgmt() {
  const [selectedBu, setSelectedBu] = useState<string[]>([]);

  const handleSearch = () => {};
  const handleSave = () => {};
  const handleDelete = () => {};
  const handleNew = () => {};

  const handleBuToggle = (bu: string) => {
    if (bu === '전체') {
      setSelectedBu(prev => prev.length === buOptions.length - 1 ? [] : buOptions.filter(b => b !== '전체'));
    } else {
      setSelectedBu(prev => prev.includes(bu) ? prev.filter(b => b !== bu) : [...prev, bu]);
    }
  };

  return (
    <div className="page-content">
      {/* 상단 필터 */}
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="사업단" options={[]} />
          <DateRangeFilter label="게시기간" />
          <TextFilter label="제목" />
          <SelectFilter label="사용유무" options={[{ label: '사용', value: 'Y' }, { label: '미사용', value: 'N' }]} />
        </FilterRow>
      </FilterArea>

      {/* 좌우 분할 레이아웃 */}
      <div style={{ display: 'flex', gap: '16px', marginTop: '8px' }}>
        {/* 왼쪽: 목록 테이블 */}
        <div style={{ flex: '0 0 400px' }}>
          <DataTable columns={listColumns} data={[]} title="팝업 목록" totalCount={0} />
        </div>

        {/* 오른쪽: 상세정보 */}
        <div style={{ flex: 1 }}>
          <div className="card">
            <div className="card-header">
              <h6 className="mb-0">상세정보</h6>
            </div>
            <div className="card-body">
              {/* 사업단 체크박스 그리드 */}
              <div className="mb-3">
                <label className="form-label fw-bold" style={{ fontSize: '13px' }}>사업단</label>
                <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: '4px' }}>
                  {buOptions.map(bu => (
                    <label key={bu} style={{ display: 'flex', alignItems: 'center', gap: '4px', fontSize: '12px' }}>
                      <input
                        type="checkbox"
                        checked={bu === '전체' ? selectedBu.length === buOptions.length - 1 : selectedBu.includes(bu)}
                        onChange={() => handleBuToggle(bu)}
                      />
                      {bu}
                    </label>
                  ))}
                </div>
              </div>

              {/* 상세 필드 */}
              <div style={{ display: 'grid', gridTemplateColumns: '120px 1fr', gap: '8px', alignItems: 'center' }}>
                <label className="form-label mb-0" style={{ fontSize: '13px' }}>제목</label>
                <input type="text" className="form-control form-control-sm" />

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>게시기간</label>
                <div style={{ display: 'flex', gap: '4px', alignItems: 'center' }}>
                  <input type="date" className="form-control form-control-sm" />
                  <span>~</span>
                  <input type="date" className="form-control form-control-sm" />
                </div>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>팝업종류</label>
                <select className="form-select form-select-sm"><option value="">선택</option></select>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>크기(가로,세로)</label>
                <div style={{ display: 'flex', gap: '4px', alignItems: 'center' }}>
                  <input type="text" className="form-control form-control-sm" placeholder="가로" />
                  <span>x</span>
                  <input type="text" className="form-control form-control-sm" placeholder="세로" />
                </div>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>게시순서</label>
                <input type="number" className="form-control form-control-sm" />

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>닫기종류</label>
                <select className="form-select form-select-sm"><option value="">선택</option></select>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>사용유무</label>
                <select className="form-select form-select-sm">
                  <option value="">선택</option>
                  <option value="Y">사용</option>
                  <option value="N">미사용</option>
                </select>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>연결커뮤니티</label>
                <select className="form-select form-select-sm"><option value="">선택</option></select>

                <label className="form-label mb-0" style={{ fontSize: '13px' }}>연결게시물번호</label>
                <input type="text" className="form-control form-control-sm" />
              </div>

              {/* 버튼 영역 */}
              <div style={{ display: 'flex', justifyContent: 'center', gap: '8px', marginTop: '16px' }}>
                <button type="button" className="btn btn-sm btn-primary" onClick={handleNew}>신규</button>
                <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
                <button type="button" className="btn btn-sm btn-danger" onClick={handleDelete}>삭제</button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
