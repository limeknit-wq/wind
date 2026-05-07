import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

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

// ─── 상단 테이블: 보험사 신청 리스트 ───
const listColumns = [
  { key: 'scheduleMonth', label: '일정년월', width: 80 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 90 },
  { key: 'order', label: '차수', width: 50 },
  { key: 'acceptanceName', label: '접수명', width: 150 },
  { key: 'processingDate', label: '처리일자', width: 90 },
  {
    key: 'applicationPeriod', label: '신청기간', children: [
      { key: 'applicationStartDate', label: '시작일자', width: 90 },
      { key: 'applicationEndDate', label: '종료일자', width: 90 },
    ],
  },
  { key: 'remarks', label: '비고', width: 200 },
  { key: 'applicationCount', label: '신청', width: 60 },
  { key: 'buApprovalCount', label: '사업단승인', width: 80 },
  { key: 'buRejectionCount', label: '사업단반려', width: 80 },
  { key: 'totalReceptionCount', label: '총접수건', width: 70 },
];

// ─── 하단 테이블: 보험사 소속이동신청 리스트 ───
const detailColumns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  {
    key: 'employeeInfo', label: '신청사원정보', children: [
      { key: 'businessUnitName', label: '사업단', width: 80 },
      { key: 'headquartersName', label: '본부', width: 80 },
      { key: 'branchName', label: '지점', width: 80 },
      { key: 'employeeCode', label: '사원코드', width: 80 },
      { key: 'employeeName', label: '사원명', width: 80 },
      { key: 'residentNumber', label: '주민번호', width: 100 },
      { key: 'agentCode', label: '사용인코드', width: 90 },
    ],
  },
  {
    key: 'applicationOrder', label: '신청차수', children: [
      { key: 'insuranceCompanyCode', label: '보험사', width: 80 },
      { key: 'applicationSeq', label: '신청차수', width: 70 },
    ],
  },
  {
    key: 'changed', label: '변경후', children: [
      { key: 'changeSubBranchCode', label: '지점코드', width: 80 },
      { key: 'changeSubBranchName', label: '지점명', width: 100 },
    ],
  },
  {
    key: 'buProcessing', label: '사업단', children: [
      { key: 'buProcessingStatus', label: '처리상태', width: 80 },
      { key: 'buProcessingContent', label: '처리내용', width: 120 },
    ],
  },
  {
    key: 'hqProcessing', label: '본사', children: [
      { key: 'hqProcessingStatus', label: '처리상태', width: 80 },
      { key: 'hqProcessingContent', label: '처리내용', width: 120 },
    ],
  },
];

export default function Transfer() {
  // ─── 필터 상태 ───
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startMonth, setStartMonth] = useState('2022-01');
  const [endMonth, setEndMonth] = useState('2022-01');
  const [acceptanceName, setAcceptanceName] = useState('');
  const [activeQuick, setActiveQuick] = useState('');

  // ─── 상단 그리드 ───
  const [listData, setListData] = useState<any[]>([]);
  const [listTotalCount, setListTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>();

  // ─── 하단 그리드 ───
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);

  const handleQuick = (type: string) => {
    setActiveQuick(type);
    if (type === '전체') {
      setStartMonth('');
      setEndMonth('');
      return;
    }
    const offset = type === '당월' ? 0 : type === '전월' ? -1 : -2;
    const val = getQuickMonth(offset);
    setStartMonth(val);
    setEndMonth(val);
  };

  const fetchList = () => {
    hrApi.getInsuranceTransfers({
      storeCode: getStoreCode(orgValues),
      insuranceCompanyCode: insuranceCompany || undefined,
      startDate: startMonth ? startMonth.replace('-', '') : undefined,
      endDate: endMonth ? endMonth.replace('-', '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setListData(Array.isArray(items) ? items : []);
      setListTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setDetailData([]);
      setDetailTotalCount(0);
      setSelectedIndex(undefined);
    });
  };

  const handleRowClick = (row: any, index: number) => {
    setSelectedIndex(index);
    if (!row.serialNumber) {
      setDetailData([]);
      setDetailTotalCount(0);
      return;
    }
    hrApi.getInsuranceTransferDetail({
      applicationSerialNumber: row.serialNumber,
      storeCode: getStoreCode(orgValues),
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const arr = Array.isArray(items) ? items : [];
      setDetailData(arr.map((d: any, i: number) => ({ ...d, no: i + 1 })));
      setDetailTotalCount(result.totalElements ?? arr.length);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchList} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">사원</span>
          <input
            type="text"
            className="filter-input"
            style={{ width: 80 }}
            value={employeeCode}
            onChange={(e) => setEmployeeCode(e.target.value)}
          />
          <button type="button" className="filter-search-btn" onClick={() => {}}>
            <SearchIcon />
          </button>
          <button type="button" className="filter-search-btn" onClick={() => {}}>...</button>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} width={150} />
        </FilterRow>
        <FilterRow>
          <span className="filter-label">신청년월</span>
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
          <TextFilter label="신청접수명" value={acceptanceName} onChange={setAcceptanceName} width={150} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={listColumns}
        data={listData}
        title="보험사 신청 리스트"
        totalCount={listTotalCount}
        onRowClick={handleRowClick}
        selectedIndex={selectedIndex}
        scrollable
      />

      <DataTable
        columns={detailColumns}
        data={detailData}
        title="보험사 소속이동신청 리스트"
        totalCount={detailTotalCount}
        scrollable
      />
    </div>
  );
}
