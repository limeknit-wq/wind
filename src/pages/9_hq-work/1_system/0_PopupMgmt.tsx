import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import { SelectFilter, DateRangeFilter, TextFilter } from '../../../components/shared/FilterField';
import { systemApi } from '../../../api/9_system';
import { BUSINESS_UNIT_OPTIONS, POPUP_TYPE_OPTIONS, POPUP_CLOSE_TYPE_OPTIONS } from '../../../constants/options';

const listColumns = [
  { key: 'nseqno', label: 'NO' },
  { key: 'title', label: '제목' },
  { key: 'popupType', label: '상품' },
];

const buOptions = [
  '전체', '루트라이프', '루트다이렉트', '루트웰스', '우리나라', '인슈에셋',
  '금융프라자', '루트솔로몬', '메타리치', '루트밸류', '루트본사', '루트금융서비스',
  '루트인슈', '루트에프', '루트엔에스아이', '미래라이프',
];

const COMMUNITY_OPTIONS = [
  { label: '선택', value: '' },
  { label: '공지사항', value: '공지사항' },
  { label: '업무게시판', value: '업무게시판' },
  { label: '자유게시판', value: '자유게시판' },
  { label: '자료실', value: '자료실' },
  { label: '갤러리', value: '갤러리' },
];

export default function PopupMgmt() {
  const [selectedBu, setSelectedBu] = useState<string[]>([]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterBu, setFilterBu] = useState('');
  const [filterTitle, setFilterTitle] = useState('');
  const [filterUseYn, setFilterUseYn] = useState('');
  const [filterDateFrom, setFilterDateFrom] = useState('');
  const [filterDateTo, setFilterDateTo] = useState('');

  const fetchData = () => {
    systemApi.getPopups({
      businessUnit: filterBu,
      title: filterTitle,
      useYn: filterUseYn,
      dateFrom: filterDateFrom,
      dateTo: filterDateTo,
    }).then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };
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
          <SelectFilter label="사업단" value={filterBu} onChange={setFilterBu} options={BUSINESS_UNIT_OPTIONS} />
          <DateRangeFilter label="게시기간" onStartDateChange={(v) => setFilterDateFrom(v)} onEndDateChange={(v) => setFilterDateTo(v)} />
          <TextFilter label="제목" value={filterTitle} onChange={setFilterTitle} />
          <SelectFilter label="사용유무" value={filterUseYn} onChange={setFilterUseYn} options={[{ label: '-전체-', value: '' }, { label: '사용', value: 'Y' }, { label: '미사용', value: 'N' }]} />
        </FilterRow>
      </FilterArea>

      <div className="split-layout" style={{ marginTop: 8 }}>
        <div className="split-left" style={{ width: 400 }}>
          <DataTable columns={listColumns} data={data} title="팝업 목록" totalCount={totalCount} />
        </div>

        <div className="split-right">
          <FormTable
            title="상세정보"
            fields={[
              [{
                label: '사업단',
                value: (
                  <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 4 }}>
                    {buOptions.map(bu => (
                      <label key={bu} className="filter-radio">
                        <input
                          type="checkbox"
                          checked={bu === '전체' ? selectedBu.length === buOptions.length - 1 : selectedBu.includes(bu)}
                          onChange={() => handleBuToggle(bu)}
                        />
                        {bu}
                      </label>
                    ))}
                  </div>
                ),
                span: 3,
              }],
              [
                { label: '제목', value: <input type="text" className="filter-input" style={{ width: '100%' }} /> },
                { label: '게시순서', value: <input type="number" className="filter-input" style={{ width: 80 }} /> },
              ],
              [
                {
                  label: '게시기간',
                  value: (
                    <>
                      <input type="date" className="filter-date" />
                      <span className="filter-separator">~</span>
                      <input type="date" className="filter-date" />
                    </>
                  ),
                },
                { label: '사용유무', value: (
                  <select className="filter-select">
                    <option value="">선택</option>
                    <option value="Y">사용</option>
                    <option value="N">미사용</option>
                  </select>
                )},
              ],
              [
                { label: '팝업종류', value: (
                  <select className="filter-select">
                    {POPUP_TYPE_OPTIONS.map((opt) => (
                      <option key={opt.value} value={opt.value}>{opt.label}</option>
                    ))}
                  </select>
                )},
                { label: '닫기종류', value: (
                  <select className="filter-select">
                    {POPUP_CLOSE_TYPE_OPTIONS.map((opt) => (
                      <option key={opt.value} value={opt.value}>{opt.label}</option>
                    ))}
                  </select>
                )},
              ],
              [
                {
                  label: '크기(가로,세로)',
                  value: (
                    <>
                      <input type="text" className="filter-input" placeholder="가로" style={{ width: 80 }} />
                      <span>x</span>
                      <input type="text" className="filter-input" placeholder="세로" style={{ width: 80 }} />
                    </>
                  ),
                },
                { label: '연결게시물번호', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
              ],
              [
                { label: '연결커뮤니티', value: (
                  <select className="filter-select">
                    {COMMUNITY_OPTIONS.map((opt) => (
                      <option key={opt.value} value={opt.value}>{opt.label}</option>
                    ))}
                  </select>
                )},
              ],
            ]}
          />

          <div className="page-actions-center">
            <button type="button" className="btn btn-sm btn-primary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
            <button type="button" className="btn btn-sm btn-danger" onClick={handleDelete}>삭제</button>
          </div>
        </div>
      </div>
    </div>
  );
}
