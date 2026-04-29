import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 100 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 120 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'employeeCode', label: '공유사원코드', width: 110 },
  { key: 'employeeName', label: '공유사원명', width: 100 },
  { key: 'shareType', label: '공유구분', width: 80 },
  { key: 'shareRate', label: '공유율', width: 70 },
  { key: 'remarks', label: '비고', width: 200 },
];

const footerData: Record<string, any> = {
  businessUnitName: '합계',
  insuranceCompanyName: '',
  policyNumber: '',
  employeeCode: '',
  employeeName: '',
  shareType: '',
  shareRate: '',
  remarks: '',
};

export default function ShareStatus() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getShareStatus({
      storeCode: getStoreCode(orgValues),
      employeeCode: employeeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result.result ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <span className="filter-label">사원</span>
          <SearchInput
            value={employeeCode}
            onChange={setEmployeeCode}
            placeholder="사원코드"
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="쉐어(공유)현황"
      />
    </div>
  );
}
