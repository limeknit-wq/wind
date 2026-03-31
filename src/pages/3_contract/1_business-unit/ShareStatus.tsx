import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter } from '../../../components/shared/FilterField';

const columns = [
  { key: 'divisionName', label: '사업단명', width: 100 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 120 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'shareEmployeeCode', label: '공유사원코드', width: 110 },
  { key: 'shareEmployeeName', label: '공유사원명', width: 100 },
  { key: 'shareType', label: '공유구분', width: 80 },
  { key: 'shareRate', label: '공유율', width: 70 },
  { key: 'remark', label: '비고', width: 200 },
];

const footerData: Record<string, any> = {
  divisionName: '합계',
  insuranceCompanyName: '',
  policyNumber: '',
  shareEmployeeCode: '',
  shareEmployeeName: '',
  shareType: '',
  shareRate: '',
  remark: '',
};

export default function ShareStatus() {
  const [organization, setOrganization] = useState('');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter
            label="조직"
            value={organization}
            onChange={setOrganization}
            options={[{ label: '전체', value: '' }]}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="쉐어(공유)현황"
      />
    </div>
  );
}
