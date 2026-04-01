
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { RMS_GRADE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'accyymm', label: '사업단' },
  { key: 'cdBranch', label: '지점' },
  { key: 't01F01', label: '사원코드' },
  { key: 't01F02', label: '사원명' },
  { key: 't01F03', label: 'RMS등급' },
  { key: 't01F04', label: '점수' },
  { key: 't01F05', label: '평가일' },
];

export default function Result() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [rmsGrade, setRmsGrade] = useState('');

  const fetchData = () => {
    complianceApi.getRmsResults().then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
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
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter />
          <DateRangeFilter label="평가기간" />
          <SelectFilter label="RMS등급" options={RMS_GRADE_OPTIONS} value={rmsGrade} onChange={setRmsGrade} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="사원명" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="결과조회" totalCount={totalCount} />
    </div>
  );
}
