import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { TextFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '산재', value: '산재' },
  { label: '비산재', value: '비산재' },
];

const PROGRESS_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '신청' },
  { label: '처리중', value: '처리중' },
  { label: '완료', value: '완료' },
];

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'category', label: '산재구분', width: 80 },
  { key: 'applicationCategory', label: '신청구분', width: 80 },
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'progressStatus', label: '진행상태', width: 80 },
  { key: 'dateValue', label: '입직/이직일자', width: 100 },
  { key: 'businessUnitApprovalEmployeeCode', label: '사업단승인사원', width: 110 },
  { key: 'businessUnitProcessDate', label: '사업단처리일자', width: 110 },
  { key: 'headOfficeApprovalEmployeeCode', label: '본사승인사원', width: 100 },
  { key: 'headOfficeProcessDate', label: '본사처리일자', width: 100 },
  { key: 'processing', label: '처리대상월', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function InsuranceManagement() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [category, setCategory] = useState('');
  const [progressStatus, setProgressStatus] = useState('');

  const fetchData = () => {
    hrApi.getInsuranceManagement({
      employeeCode: employeeCode || undefined,
      category: category || undefined,
      progressStatus: progressStatus || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(items.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
          <SelectFilter label="산재구분" value={category} onChange={setCategory} options={CATEGORY_OPTIONS} />
          <SelectFilter label="진행상태" value={progressStatus} onChange={setProgressStatus} options={PROGRESS_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="4대보험관리" totalCount={totalCount} />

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
