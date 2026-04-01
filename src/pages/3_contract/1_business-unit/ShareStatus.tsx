import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter } from '../../../components/shared/FilterField';
import { contractApi } from '../../../api/3_contract';

const columns = [
  { key: 'category', label: '사업단명', width: 100 },
  { key: 'partnerCompany', label: '보험사명', width: 120 },
  { key: 'policyNumber', label: '증권번호', width: 130 },
  { key: 'recruitEmployeeCode', label: '공유사원코드', width: 110 },
  { key: 'contractor', label: '공유사원명', width: 100 },
  { key: 'contractType', label: '공유구분', width: 80 },
  { key: 'Rate', label: '공유율', width: 70 },
  { key: 'remarks', label: '비고', width: 200 },
];

const footerData: Record<string, any> = {
  category: '합계',
  partnerCompany: '',
  policyNumber: '',
  recruitEmployeeCode: '',
  contractor: '',
  contractType: '',
  Rate: '',
  remarks: '',
};

export default function ShareStatus() {
  const [organization, setOrganization] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContractsGa({
      productCategory: organization || undefined,
    }).then((res) => {
      const content = res.data.content || res.data;
      setData(content);
      setTotalCount(res.data.totalElements ?? content.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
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
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="쉐어(공유)현황"
      />
    </div>
  );
}
