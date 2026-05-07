
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: '_employeeInfo', label: '사원정보', children: [
    { key: 'businessUnitName', label: '사업단명', width: 100 },
    { key: 'divisionName', label: '본부명', width: 100 },
    { key: 'branchName', label: '지점명', width: 100 },
    { key: 'applicationEmployeeCode', label: '사원코드', width: 90 },
    { key: 'applicationEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: '_requestType', label: '신청구분', children: [
    { key: 'registryCopy', label: '등기부등본', width: 80, align: 'center' as const },
    { key: 'corporateSeal1', label: '법인인감1부', width: 80, align: 'center' as const },
    { key: 'corporateSeal2', label: '법인인감2부(1세트)', width: 100, align: 'center' as const },
    { key: 'totalCount', label: '계산', width: 50, align: 'center' as const },
  ]},
  { key: 'purpose', label: '용도', width: 100 },
  { key: 'recipient', label: '제출처', width: 100 },
  { key: 'amount', label: '금액', width: 80, align: 'right' as const },
  { key: 'remarks', label: '비고', width: 120 },
  { key: '_buApproval', label: '사업단승인', children: [
    { key: 'buStatus', label: '처리상태', width: 70 },
    { key: 'buDetail', label: '처리상세', width: 100 },
  ]},
  { key: '_hqApproval', label: '본사승인', children: [
    { key: 'hqStatus', label: '처리상태', width: 70 },
    { key: 'hqRegistryCopy', label: '등본', width: 50, align: 'center' as const },
    { key: 'hqSeal1', label: '대표1', width: 50, align: 'center' as const },
    { key: 'hqSeal2', label: '대표2', width: 50, align: 'center' as const },
    { key: 'hqDetail', label: '처리상세', width: 100 },
  ]},
];

export default function CorpDocsRequest() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [employeeCode, setEmployeeCode] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getCorpDocs({
        storeCode: getStoreCode(orgValues), page, size: 20,
        startDate: startDate.replace(/-/g, '') || undefined,
        endDate: endDate.replace(/-/g, '') || undefined,
        employeeCode: employeeCode || undefined,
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
          <DateRangeFilter label="신청일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <TextFilter label="사번" value={employeeCode} onChange={setEmployeeCode} placeholder="사번" />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="법인서류신청 리스트"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
