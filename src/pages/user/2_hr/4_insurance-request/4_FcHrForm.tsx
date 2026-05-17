import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, DateRangeFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FC_HR_FORM_TYPE_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'category', label: '구분', width: 80 },
  { key: 'formName', label: '양식명', width: 250 },
  { key: 'description', label: '설명', width: 200 },
  { key: 'registrationDate', label: '등록일', width: 90 },
  { key: 'modifiedDate', label: '수정일', width: 90 },
  { key: 'download', label: '다운로드', width: 80 },
];

export default function FcHrForm() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [category, setCategory] = useState('');
  const [searchValue, setSearchValue] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [hqStatus, setHqStatus] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);
  const [employeeName, setEmployeeName] = useState('');
  const [dateType, setDateType] = useState('신청일');

  const handleSearch = () => {
    hrApi.getAppointments({
      storeCode: getStoreCode(orgValues),
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    }).catch(console.error);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="구분" value={category} onChange={setCategory} options={FC_HR_FORM_TYPE_OPTIONS} width={80} />
          <RadioFilter label="조회일자구분" value={dateType} onChange={setDateType} options={['신청일', '처리일']} />
          <DateRangeFilter label="조회기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="본사진행상태" value={hqStatus} onChange={setHqStatus} options={['- 전체 -', '진행중', '완료', '반려']} width={100} />
        </FilterRow>
        <FilterRow>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원코드" onSearch={() => setEmployeeDialogOpen(true)} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="사원명" onSearch={() => setEmployeeDialogOpen(true)} />
          <TextFilter label="양식명" value={searchValue} onChange={setSearchValue} width={200} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC인사양식" totalCount={totalCount} />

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
