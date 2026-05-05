import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 120 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'managerName', label: '담당자명', width: 80 },
  { key: 'password', label: '비밀번호', width: 100 },
  { key: 'previousPassword', label: '이전비밀번호', width: 100 },
  { key: 'useYn', label: '사용여부', width: 70 },
  { key: 'passwordChangeDate', label: '비번변경일', width: 150 },
  { key: 'lastModifier', label: '최종수정자', width: 80 },
];

export default function BuPassword() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [periodType, setPeriodType] = useState('');
  const [startMonth, setStartMonth] = useState('');
  const [endMonth, setEndMonth] = useState('');
  const [jobGroup, setJobGroup] = useState('');
  const [employmentStatus, setEmploymentStatus] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [formType, setFormType] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getBuPasswords({
        storeCode: getStoreCode(orgValues), page, size: 20,
        periodType: periodType || undefined,
        startMonth: startMonth ? startMonth.replace('-', '') : undefined,
        endMonth: endMonth ? endMonth.replace('-', '') : undefined,
        jobGroup: jobGroup || undefined,
        employmentStatus: employmentStatus || undefined,
        employeeCode: employeeCode || undefined,
        employeeName: employeeName || undefined,
        formType: formType || undefined,
      });
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="기간구분" value={periodType} onChange={setPeriodType} options={['- 전체 -', '변경일', '등록일']} width={80} />
          <MonthFilter label="시작년월" value={startMonth} onChange={setStartMonth} />
          <MonthFilter label="종료년월" value={endMonth} onChange={setEndMonth} />
          <SelectFilter label="직군" value={jobGroup} onChange={setJobGroup} options={['- 전체 -', 'FC', '사무직']} width={80} />
          <SelectFilter label="재직상태" value={employmentStatus} onChange={setEmploymentStatus} options={['- 전체 -', '재직', '퇴직']} width={80} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} width={100} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} width={100} />
          <SelectFilter label="형태" value={formType} onChange={setFormType} options={['- 전체 -', '개인', '공용']} width={80} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="사업단비번관리" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
