
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, RadioFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

// 신청 탭 컬럼
const requestColumns = [
  { key: '_rowNum', label: 'NO', width: 40 },
  { key: 'registrationCategory', label: '등록구분', width: 60 },
  { key: 'usageDate', label: '사용일자', width: 85 },
  { key: 'businessUnitName', label: '사업단', width: 80, group: '사용자' },
  { key: 'headquartersName', label: '본부', width: 70, group: '사용자' },
  { key: 'branchName', label: '지점', width: 80, group: '사용자' },
  { key: 'employeeCode', label: '사원코드', width: 80, group: '사용자' },
  { key: 'employeeName', label: '사원명', width: 65, group: '사용자' },
  { key: 'submissionType', label: '제출처구분', width: 75, group: '사용처' },
  { key: 'documentNumber', label: '문서번호', width: 90, group: '사용처' },
  { key: 'category', label: '항목', width: 60, group: '사용처' },
  { key: 'submission', label: '제출처', width: 90, group: '사용처' },
  { key: 'submissionDetail', label: '제출처상세', width: 100, group: '사용처' },
  { key: 'processingStatus', label: '처리상태', width: 65, group: '승인' },
  { key: 'processingDetail', label: '처리상세', width: 100, group: '승인' },
];

// 승인 탭 컬럼
const approvalColumns = [
  { key: '_rowNum', label: 'NO', width: 40 },
  { key: 'registrationCategory', label: '등록구분', width: 60 },
  { key: 'usageDate', label: '사용일자', width: 85 },
  { key: 'businessUnitName', label: '사업단', width: 80, group: '사용자' },
  { key: 'headquartersName', label: '본부', width: 70, group: '사용자' },
  { key: 'branchName', label: '지사', width: 80, group: '사용자' },
  { key: 'employeeCode', label: '사원코드', width: 80, group: '사용자' },
  { key: 'employeeName', label: '사원명', width: 65, group: '사용자' },
  { key: 'submissionType', label: '제출처구분', width: 75, group: '사용처' },
  { key: 'documentNumber', label: '문서번호', width: 90, group: '사용처' },
  { key: 'category', label: '항목', width: 60, group: '사용처' },
  { key: 'submission', label: '제출처', width: 90, group: '사용처' },
  { key: 'submissionDetail', label: '제출처상세', width: 100, group: '사용처' },
  { key: 'processingStatus', label: '처리상태', width: 65, group: '승인' },
  { key: 'processingDetail', label: '처리상세', width: 100, group: '승인' },
  { key: 'approverCode', label: '사원코드', width: 80, group: '승인' },
  { key: 'approverName', label: '사원명', width: 65, group: '승인' },
];

const processingStatusOptions = [
  { value: '', label: '전체' },
  { value: '신청', label: '신청' },
  { value: '승인', label: '승인' },
];

export default function SealLedger() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('2000-01-01');
  const [endDate, setEndDate] = useState('9999-12-31');
  const [employeeSearch, setEmployeeSearch] = useState('');
  const [processingStatus, setProcessingStatus] = useState('');
  const [registrationCategory, setRegistrationCategory] = useState('본사');
  const [activeTab, setActiveTab] = useState<'request' | 'approval'>('request');

  const handleQuick = (type: string) => {
    const now = new Date();
    const fmt = (d: Date) => d.toISOString().slice(0, 10);
    if (type === '당일') {
      setStartDate(fmt(now));
      setEndDate(fmt(now));
    } else if (type === '당월') {
      setStartDate(`${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-01`);
      setEndDate(fmt(now));
    } else if (type === '전월') {
      const prev = new Date(now.getFullYear(), now.getMonth() - 1, 1);
      const last = new Date(now.getFullYear(), now.getMonth(), 0);
      setStartDate(fmt(prev));
      setEndDate(fmt(last));
    } else if (type === '전전월') {
      const pp = new Date(now.getFullYear(), now.getMonth() - 2, 1);
      const last = new Date(now.getFullYear(), now.getMonth() - 1, 0);
      setStartDate(fmt(pp));
      setEndDate(fmt(last));
    } else if (type === '전체') {
      setStartDate('2000-01-01');
      setEndDate('9999-12-31');
    }
  };

  const fetchData = async () => {
    try {
      const res = await hrApi.getSealLedger({
        storeCode: getStoreCode(orgValues),
        startDate: startDate.replace(/-/g, '') || undefined,
        endDate: endDate.replace(/-/g, '') || undefined,
        registrationCategory: registrationCategory || undefined,
        employeeCode: employeeSearch || undefined,
        processingStatus: processingStatus || undefined,
      });
      const result = res.data as any;
      const items = result.content ?? result;
      const list = Array.isArray(items) ? items : [];
      // _rowNum 추가
      const numbered = list.map((item: any, idx: number) => ({ ...item, _rowNum: idx + 1 }));
      setData(numbered);
      setTotalCount(result.totalElements ?? list.length);
    } catch (e) {
      console.error(e);
    }
  };

  const columns = activeTab === 'request' ? requestColumns : approvalColumns;

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="사용일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
          />
          <div className="quick-buttons" style={{ display: 'inline-flex', gap: 2, marginLeft: 4 }}>
            {['당일', '당월', '전월', '전전월', '전체'].map((btn) => (
              <button key={btn} type="button" className="btn-quick" onClick={() => handleQuick(btn)}>{btn}</button>
            ))}
          </div>
          <SearchInput value={employeeSearch} onChange={setEmployeeSearch} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <SelectFilter label="처리상태" value={processingStatus} onChange={setProcessingStatus} options={processingStatusOptions} width={80} />
          <RadioFilter
            label="등록구분"
            name="registrationCategory"
            value={registrationCategory}
            onChange={setRegistrationCategory}
            options={[
              { value: '본사', label: '본사' },
              { value: '사업단', label: '사업단' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      {/* 탭 */}
      <div style={{ display: 'flex', gap: 0, marginBottom: 0 }}>
        <button
          type="button"
          onClick={() => setActiveTab('request')}
          style={{
            padding: '5px 16px',
            border: '1px solid #aaa',
            borderBottom: activeTab === 'request' ? '1px solid #fff' : '1px solid #aaa',
            background: activeTab === 'request' ? '#fff' : '#e8e8e8',
            fontWeight: activeTab === 'request' ? 600 : 400,
            cursor: 'pointer',
            fontSize: 12,
            borderRadius: '3px 3px 0 0',
            marginBottom: -1,
            position: 'relative',
            zIndex: activeTab === 'request' ? 1 : 0,
          }}
        >
          신청
        </button>
        <button
          type="button"
          onClick={() => setActiveTab('approval')}
          style={{
            padding: '5px 16px',
            border: '1px solid #aaa',
            borderBottom: activeTab === 'approval' ? '1px solid #fff' : '1px solid #aaa',
            background: activeTab === 'approval' ? '#fff' : '#e8e8e8',
            fontWeight: activeTab === 'approval' ? 600 : 400,
            cursor: 'pointer',
            fontSize: 12,
            borderRadius: '3px 3px 0 0',
            marginBottom: -1,
            position: 'relative',
            zIndex: activeTab === 'approval' ? 1 : 0,
          }}
        >
          승인
        </button>
      </div>

      <DataTable
        columns={columns}
        data={data}
        title="사용인감대장"
        totalCount={totalCount}
        scrollable
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
