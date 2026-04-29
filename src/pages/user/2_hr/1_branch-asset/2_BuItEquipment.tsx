import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '보험사', value: '보험사' },
  { label: '사무기기', value: '사무기기' },
  { label: '비품', value: '비품' },
];

const columns = [
  { key: 'insuranceCompany', label: '보험사', width: 80 },
  { key: 'categoryDetail', label: '구분상세', width: 100 },
  { key: 'categoryDetail2', label: '구분상세2', width: 80 },
  { key: 'item', label: '항목', width: 80 },
  { key: 'assetNumber', label: '자산번호', width: 100 },
  { key: 'purchaseYearMonth', label: '구입년월', width: 80 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'useGroup', label: '자산소속(사용자)', children: [
    { key: 'useHeadquartersName', label: '본부', width: 100 },
    { key: 'useBranchName', label: '지점', width: 100 },
    { key: 'useEmployeeCode', label: '사원코드', width: 90 },
    { key: 'useEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'managerGroup', label: '비품담당자', children: [
    { key: 'managerEmployeeCode', label: '사원코드', width: 90 },
    { key: 'managerEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: 'registerDate', label: '등록일자', width: 90 },
  { key: 'modifyDate', label: '수정일자', width: 90 },
  { key: 'requestGroup', label: '전산신청(기본주소)', children: [
    { key: 'requestManager', label: '요청담당자', width: 90 },
    { key: 'requestManagerPhone', label: '전화번호', width: 120 },
    { key: 'requestZipCode', label: '우편번호', width: 70 },
    { key: 'requestAddress', label: '주소', width: 200 },
    { key: 'requestAddressDetail', label: '상세주소', width: 200 },
  ]},
  { key: 'changedGroup', label: '변경주소', children: [
    { key: 'changedZipCode', label: '우편번호', width: 70 },
    { key: 'changedAddress', label: '주소', width: 200 },
    { key: 'changedAddressDetail', label: '상세주소', width: 200 },
  ]},
  { key: 'hqGroup', label: '본사', children: [
    { key: 'headquartersApprovalStatus', label: '승인여부', width: 80 },
    { key: 'headquartersApprovalDate', label: '승인일자', width: 90 },
  ]},
];

export default function BuItEquipment() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [assetNumberFilter, setAssetNumberFilter] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('');

  const fetchData = () => {
    hrApi.getEquipment({
      storeCode: getStoreCode(orgValues),
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
    });
  };

  const filteredData = useMemo(() => {
    return data.filter(row => {
      if (assetNumberFilter && !row.assetNumber?.includes(assetNumberFilter)) return false;
      if (categoryFilter && row.category !== categoryFilter) return false;
      return true;
    });
  }, [data, assetNumberFilter, categoryFilter]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="자산번호" value={assetNumberFilter} onChange={setAssetNumberFilter} width={120} />
          <SelectFilter label="구분" value={categoryFilter} onChange={setCategoryFilter} options={CATEGORY_OPTIONS} width={100} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={filteredData} title="사업단(전산,비품)관리" totalCount={filteredData.length} pageSize={9999} />
    </div>
  );
}
