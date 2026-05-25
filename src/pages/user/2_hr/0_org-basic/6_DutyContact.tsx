import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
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
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'name', label: '성명', width: 80 },
  { key: 'employmentStatus', label: '재직구분', width: 70 },
  { key: 'mobile', label: 'H.P', width: 110 },
  { key: 'phoneNumber', label: '직통TEL', width: 110 },
  { key: 'fax', label: 'FAX', width: 110 },
  { key: 'email', label: '이메일(네이트온메신저)', width: 180 },
  { key: 'dutySelection', label: '직무선택(중복가능)', width: 120 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'modifyDate', label: '최종수정일', width: 90 },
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
        modifyDate: (() => {
          if (!row.modifyDate) return '';
          const d = row.modifyDate.replace(/[^0-9]/g, '').slice(0, 8);
          if (d.length === 8) return `${d.slice(0, 4)}-${d.slice(4, 6)}-${d.slice(6, 8)}`;
          return row.modifyDate.slice(0, 10);
        })(),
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
      <BasicTable
        columns={activeTab === 'branch' ? branchColumns : buColumns}
        data={filteredData}
        title={activeTab === 'branch' ? '지점연락망' : '사업단연락망'}
        totalCount={filteredData.length}
        pageSize={9999}
      />
    </div>
  );
}
