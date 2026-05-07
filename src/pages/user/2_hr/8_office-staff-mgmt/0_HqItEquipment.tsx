import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { RadioFilter, SelectFilter, MonthFilter } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

// ─── 월 유틸 ───
function formatMonth(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  return `${y}-${m}`;
}
function getQuickMonth(offset: number): string {
  const now = new Date();
  return formatMonth(new Date(now.getFullYear(), now.getMonth() + offset, 1));
}

// ─── 필터 옵션 ───
const CATEGORY_RADIO_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사', label: '본사' },
  { value: '보험사', label: '보험사' },
];

const CATEGORY_DETAIL_OPTIONS = [
  { value: '', label: '전체' },
  { value: '본사', label: '본사' },
  { value: 'ISR101', label: '교보생명' },
  { value: 'ISR103', label: '동양생명' },
  { value: 'ISR114', label: '라이나생명' },
  { value: 'ISR112', label: '메트라이프' },
  { value: 'ISR106', label: '미래에셋생명' },
  { value: 'ISR108', label: '삼성생명' },
  { value: 'ISR111', label: '(구)신한생명' },
  { value: 'ISR118', label: '신한라이프' },
  { value: 'ISR120', label: '처브라이프생명' },
  { value: 'ISR124', label: '카디프생명' },
  { value: 'ISR121', label: '푸르덴셜생명' },
  { value: 'ISR117', label: '푸본현대생명' },
  { value: 'ISR107', label: '한화생명' },
  { value: 'ISR125', label: '휴먼라이프' },
  { value: 'ISR104', label: '흥국생명' },
  { value: 'ISR110', label: 'ABL생명' },
  { value: 'ISR109', label: 'AIA생명' },
  { value: 'ISR102', label: 'DB생명' },
  { value: 'ISR113', label: 'iM라이프' },
  { value: 'ISR122', label: 'IBK연금' },
  { value: 'ISR119', label: 'KB라이프' },
  { value: 'ISR105', label: 'KDB생명' },
  { value: 'ISR116', label: 'NH생명' },
  { value: 'ISR126', label: '하나생명' },
  { value: 'ISR212', label: '농협손보' },
  { value: 'ISR209', label: '롯데손보' },
  { value: 'ISR205', label: '메리츠화재' },
  { value: 'ISR210', label: '삼성화재' },
  { value: 'ISR213', label: '라이나손보' },
  { value: 'ISR211', label: '하나손보' },
  { value: 'ISR206', label: '한화손보' },
  { value: 'ISR207', label: '현대해상' },
  { value: 'ISR208', label: '흥국화재' },
  { value: 'ISR204', label: 'AIG손보' },
  { value: 'ISR202', label: 'DB손보' },
  { value: 'ISR201', label: 'KB손보' },
  { value: 'ISR203', label: 'MG손보' },
];

const ITEM_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'A', label: 'PC' },
  { value: 'B', label: '모니터' },
  { value: 'C', label: '노트북' },
  { value: 'D', label: '서랍장' },
  { value: 'E', label: 'USB' },
  { value: 'F', label: '외장하드' },
  { value: 'G', label: '프린터' },
  { value: 'H', label: '스캐너' },
  { value: 'I', label: '회선' },
  { value: 'K', label: '제본기' },
];

const STATUS_OPTIONS = [
  { value: '', label: '전체' },
  { value: '사용중', label: '사용중' },
  { value: '미사용', label: '미사용' },
  { value: '분실', label: '분실' },
  { value: '폐기', label: '폐기' },
  { value: '기타', label: '기타' },
  { value: '신청중', label: '신청중' },
];

// ─── 항목코드→표시명 매핑 ───
const ITEM_MAP: Record<string, string> = {
  A: 'PC', B: '모니터', C: '노트북', D: '서랍장', E: 'USB',
  F: '외장하드', G: '프린터', H: '스캐너', I: '회선', K: '제본기',
};

// ─── 테이블 컬럼 ───
const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'category', label: '구분', width: 55 },
  { key: 'categoryDetail', label: '구분상세', width: 60 },
  { key: 'categoryDetail2', label: '구분상세2', width: 65 },
  { key: 'itemName', label: '항목', width: 60 },
  { key: 'assetNumber', label: '자산번호', width: 160 },
  { key: 'purchaseMonth', label: '구입년월', width: 65 },
  { key: 'department', label: '부서', width: 70 },
  { key: 'useEmployeeCode', label: '사원코드', width: 70 },
  { key: 'useEmployeeName', label: '사원명', width: 60 },
  { key: 'status', label: '상태', width: 55 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'managerEmployeeCode', label: '사원코드', width: 70 },
  { key: 'managerEmployeeName', label: '사원명', width: 60 },
  { key: 'registerDate', label: '등록일자', width: 80 },
  { key: 'modifyDate', label: '수정일자', width: 80 },
];

export default function HqItEquipment() {
  // ─── 필터 상태 ───
  const [category, setCategory] = useState('');
  const [categoryDetail, setCategoryDetail] = useState('본사');
  const [item, setItem] = useState('');
  const [startMonth, setStartMonth] = useState('2001-01');
  const [endMonth, setEndMonth] = useState(getQuickMonth(0));
  const [activeQuick, setActiveQuick] = useState('');
  const [status, setStatus] = useState('');

  // ─── 데이터 ───
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const handleQuick = (type: string) => {
    setActiveQuick(type);
    if (type === '전체') {
      setStartMonth('');
      setEndMonth('');
      return;
    }
    const now = new Date();
    const endVal = getQuickMonth(0);
    let startVal = '';
    if (type === '당월') startVal = endVal;
    else if (type === '전월') startVal = getQuickMonth(-1);
    else if (type === '전전월') startVal = getQuickMonth(-2);
    setStartMonth(startVal);
    setEndMonth(endVal);
  };

  const fetchData = async () => {
    try {
      const res = await hrApi.getHqEquipment({
        category: category || undefined,
        categoryDetail: categoryDetail || undefined,
        item: item || undefined,
        startDate: startMonth ? startMonth.replace('-', '') : undefined,
        endDate: endMonth ? endMonth.replace('-', '') : undefined,
        status: status || undefined,
      });
      const result = res.data as any;
      const list = result.content ?? result;
      const arr = Array.isArray(list) ? list : [];
      setData(arr.map((d: any, i: number) => ({
        ...d,
        no: i + 1,
        itemName: ITEM_MAP[d.item] || d.item || '',
        purchaseMonth: d.purchaseMonth ? `${d.purchaseMonth.substring(0, 4)}-${d.purchaseMonth.substring(4)}` : '',
      })));
      setTotalCount(result.totalElements ?? arr.length);
    } catch (e) {
      console.error(e);
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <RadioFilter label="구분" name="category" value={category} onChange={setCategory} options={CATEGORY_RADIO_OPTIONS} />
          <SelectFilter label="구분상세" value={categoryDetail} onChange={setCategoryDetail} options={CATEGORY_DETAIL_OPTIONS} width={120} />
          <SelectFilter label="항목" value={item} onChange={setItem} options={ITEM_OPTIONS} width={100} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">구입년월</span>
          <input
            type="month"
            className="filter-date"
            value={startMonth}
            max="9999-12"
            onChange={(e) => { setActiveQuick(''); setStartMonth(e.target.value); }}
          />
          <span className="filter-separator">~</span>
          <input
            type="month"
            className="filter-date"
            value={endMonth}
            max="9999-12"
            onChange={(e) => { setActiveQuick(''); setEndMonth(e.target.value); }}
          />
          <div className="filter-quick-btns">
            {['당월', '전월', '전전월', '전체'].map((btn) => (
              <button
                key={btn}
                type="button"
                className={`filter-quick-btn${activeQuick === btn ? ' active' : ''}`}
                onClick={() => handleQuick(btn)}
              >
                {btn}
              </button>
            ))}
          </div>
          <SelectFilter label="상태" value={status} onChange={setStatus} options={STATUS_OPTIONS} width={90} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="본사(전산,비품)관리"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
