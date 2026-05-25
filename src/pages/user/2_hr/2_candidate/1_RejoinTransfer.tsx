import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, RadioFilter, SelectFilter, DateRangeFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const TRANSFER_DIRECTION_OPTIONS = [
  { label: '전입기준', value: 'in' },
  { label: '전출기준', value: 'out' },
];

const PROGRESS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신청', value: '신청' },
  { label: '사업단승인', value: '사업단승인' },
  { label: '본사승인', value: '본사승인' },
];

const columns = [
  { key: '_no', label: 'NO', width: 40 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'employeeCategory', label: '사원구분', width: 70 },
  { key: 'moveType', label: '이동구분', width: 70 },
  { key: 'collectionBU', label: '수금사업단', width: 100 },
  { key: 'progressStatus', label: '처리상태', width: 70 },
  { key: 'approvalDate', label: '승인일자', width: 90 },
  { key: 'g_applicant', label: '신청인정보(기존메가넷입력정보)', children: [
    { key: 'employeeCode', label: '사원코드', width: 80 },
    { key: 'employeeName', label: '사원명', width: 80 },
    { key: 'contractYn', label: '계약유무', width: 60 },
    { key: 'resignDate', label: '퇴사일', width: 90 },
  ]},
  { key: 'g_from', label: '전출소속', children: [
    { key: 'fromBUName', label: '사업단명', width: 100 },
    { key: 'fromHQName', label: '본부명', width: 80 },
    { key: 'fromBranchName', label: '지점명', width: 80 },
  ]},
  { key: 'g_to', label: '전입소속', children: [
    { key: 'toBUName', label: '사업단명', width: 100 },
    { key: 'toHQName', label: '본부명', width: 80 },
    { key: 'toBranchName', label: '지점명', width: 80 },
    { key: 'toCenterName', label: '센터명', width: 80 },
    { key: 'toTeamName', label: '팀명', width: 80 },
  ]},
  { key: 'attachmentFileName', label: '첨부파일명', width: 120 },
];

export default function RejoinTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [transferDirection, setTransferDirection] = useState('in');
  const [progressStatus, setProgressStatus] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [searchCode, setSearchCode] = useState('');
  const [searchName, setSearchName] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getTransfers({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      progressStatus: progressStatus || undefined,
      page,
      size: 100,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const numbered = (Array.isArray(items) ? items : []).map((item: any, i: number) => ({
        ...item,
        _no: page * 100 + i + 1,
      }));
      setData(numbered);
      setTotalCount(result.totalElements ?? numbered.length);
      setTotalPages(result.totalPages ?? 1);
      setCurrentPage(page);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={() => fetchData(0)} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="" value={transferDirection} onChange={setTransferDirection} options={TRANSFER_DIRECTION_OPTIONS} />
          <SelectFilter label="진행상태" value={progressStatus} onChange={setProgressStatus} options={PROGRESS_OPTIONS} width={100} />
          <SearchInput value={searchCode} onChange={setSearchCode} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter label="" value={searchName} onChange={setSearchName} width={100} placeholder="사원명" />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="재입사(전출입)신청내역서"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={(p) => fetchData(p)}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setSearchCode(emp.employeeCode);
          setSearchName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
