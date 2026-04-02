
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { complianceApi } from '../../../api/7_compliance';
import { SANCTION_INSTITUTION_OPTIONS, SANCTION_TYPE_OPTIONS, SANCTION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'colUnnamed', label: '기관명' },
  { key: 'sanctionCategory', label: '제재종류' },
  { key: 'relatedEmployeeCode', label: '대상자' },
  { key: 'Classification', label: '제재사유' },
  { key: 'receptionDate', label: '제재일' },
  { key: 'sanctionDetailType', label: '해제일' },
  { key: 'remarks', label: '상태' },
];

export default function InstitutionSanction() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [institution, setInstitution] = useState('');
  const [sanctionType, setSanctionType] = useState('');
  const [sanctionStatus, setSanctionStatus] = useState('');

  const fetchData = () => {
    complianceApi.getSanctions({
      sanctionCategory: sanctionType || undefined,
    }).then((res) => {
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
          <DateRangeFilter label="제재기간" />
          <SelectFilter label="기관명" options={SANCTION_INSTITUTION_OPTIONS} value={institution} onChange={setInstitution} />
          <SelectFilter label="제재종류" options={SANCTION_TYPE_OPTIONS} value={sanctionType} onChange={setSanctionType} />
          <SelectFilter label="상태" options={SANCTION_STATUS_OPTIONS} value={sanctionStatus} onChange={setSanctionStatus} />
        </FilterRow>
        <FilterRow>
          <SearchInput placeholder="대상자" />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="기관제재등록관리" totalCount={totalCount} />
    </div>
  );
}
