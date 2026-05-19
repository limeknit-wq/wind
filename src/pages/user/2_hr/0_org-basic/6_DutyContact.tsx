import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const SEARCH_FIELD_OPTIONS = [
  { label: '성명', value: 'name' },
  { label: '직통전화', value: 'phoneNumber' },
  { label: '네이트온', value: 'email' },
  { label: 'FAX', value: 'fax' },
];

const branchColumns = [
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점명', width: 100 },
  { key: 'positionDuty', label: '직책/담당업무', width: 120 },
  { key: 'name', label: '성명', width: 80 },
  { key: 'zipCode', label: '우편번호', width: 70 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'phoneNumber', label: '직통TEL', width: 110 },
  { key: 'fax', label: 'FAX', width: 110 },
  { key: 'email', label: '이메일(네이트온연락처)', width: 180 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'modifyDate', label: '최종수정일', width: 90 },
];

const buColumns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'department', label: '부서', width: 80 },
  { key: 'name', label: '성명', width: 80 },
  { key: 'positionDuty', label: '직급/직위', width: 100 },
  { key: 'mobile', label: 'HP', width: 110 },
  { key: 'phoneNumber', label: '직통TEL', width: 110 },
  { key: 'fax', label: 'FAX', width: 110 },
  { key: 'email', label: '이메일(네이트온연락처)', width: 180 },
  { key: 'dutyArea', label: '담당업무영역', children: [
    { key: 'accounting', label: '회계', width: 40 },
    { key: 'hr', label: '인사', width: 40 },
    { key: 'commission', label: '수수료', width: 50 },
    { key: 'contract', label: '계약', width: 40 },
    { key: 'complaint', label: '민원', width: 40 },
    { key: 'compliance', label: '준법', width: 40 },
    { key: 'guarantee', label: '보증', width: 40 },
  ]},
  { key: 'modifyDate', label: '수정일', width: 90 },
];

export default function DutyContact() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [searchField, setSearchField] = useState('name');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [branchNameFilter, setBranchNameFilter] = useState('');
  const [activeTab, setActiveTab] = useState<'branch' | 'bu'>('branch');

  const fetchData = () => {
    const storeCode = getStoreCode(orgValues);
    const apiCall = activeTab === 'bu'
      ? hrApi.getBusinessUnitContacts({ storeCode })
      : hrApi.getBranchContacts({ storeCode });

    apiCall.then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const mapped = (Array.isArray(items) ? items : []).map((row: any) => ({
        ...row,
        modifyDate: row.modifyDate
          ? (row.modifyDate.length === 8
              ? `${row.modifyDate.slice(0, 4)}-${row.modifyDate.slice(4, 6)}-${row.modifyDate.slice(6, 8)}`
              : row.modifyDate.slice(0, 10))
          : '',
      }));
      setData(mapped);
    });
  };

  const filteredData = useMemo(() => {
    return data.filter(row => {
      if (branchNameFilter && !row.branchName?.includes(branchNameFilter)) return false;
      if (searchKeyword && searchField) {
        const fieldValue = row[searchField] || '';
        if (!fieldValue.includes(searchKeyword)) return false;
      }
      return true;
    });
  }, [data, branchNameFilter, searchField, searchKeyword]);

  const handleTabChange = (tab: 'branch' | 'bu') => {
    setActiveTab(tab);
    setData([]);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="구분" value={searchField} onChange={setSearchField} options={SEARCH_FIELD_OPTIONS} width={100} />
          <TextFilter label="" value={searchKeyword} onChange={setSearchKeyword} width={140} />
          <TextFilter label="지점명" value={branchNameFilter} onChange={setBranchNameFilter} width={120} />
        </FilterRow>
      </FilterArea>
      <div className="sub-tabs">
        <button className={`sub-tab ${activeTab === 'branch' ? 'active' : ''}`} onClick={() => handleTabChange('branch')}>지점연락망</button>
        <button className={`sub-tab ${activeTab === 'bu' ? 'active' : ''}`} onClick={() => handleTabChange('bu')}>사업단연락망</button>
      </div>
      <DataTable
        columns={activeTab === 'branch' ? branchColumns : buColumns}
        data={filteredData}
        title={activeTab === 'branch' ? '지점연락망' : '사업단연락망'}
        totalCount={filteredData.length}
        pageSize={9999}
      />
    </div>
  );
}
