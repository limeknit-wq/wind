
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, DateRangeFilter, InsurerFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { complianceApi } from '../../../../api/7_compliance';

const columns = [
  { key: 'branchName', label: '지점' },
  { key: 'insuranceCompany', label: '보험사' },
  { key: 'incomeCommission', label: '수입수수료' },
  { key: 'paymentCommission', label: '지급수수료' },
  { key: 'difference', label: '차액' },
];

export default function BranchCommissionStatus() {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchData = (page = 0) => {
    complianceApi.getPeriodicReport(2, { storeCode: getStoreCode(orgValues), page, size: 20 }).then((res) => {
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => { fetchData(0); };
  const handlePageChange = (page: number) => { fetchData(page); };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="조회기간" />
          <InsurerFilter typeValue={insurerType} companyValue={insurerCode} onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="지점 보험사별수수료현황" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
