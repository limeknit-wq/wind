import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { ASSOC_BRANCH_STATUS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: '_no', label: 'No', width: 40 },
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'regionName', label: '지역', width: 60 },
  { key: 'regionCode', label: '지역코드', width: 60 },
  { key: 'floorArea', label: '면적', width: 50 },
  { key: 'zipCode', label: '우편번호', width: 70 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'phoneNumber', label: '연락처', width: 100 },
  { key: 'managementGroup', label: '관리책임자', children: [
    { key: 'managementManager', label: '성명', width: 80 },
    { key: 'managerBirthDate', label: '생년월일', width: 80 },
  ]},
  { key: 'designerCount', label: '소속설계사수', width: 80, align: 'right' as const },
  { key: 'qualifiedCount', label: '유자격자수', width: 80, align: 'right' as const },
  { key: 'associationDeclarationDate', label: '신고일', width: 90 },
  { key: 'associationCloseDate', label: '폐점일', width: 90 },
  { key: 'associationBranchNumber', label: '지점코드', width: 80 },
  { key: 'associationBranchManagerName', label: '지점장', width: 80 },
  { key: 'associationBranchManagerMobile', label: '휴대폰', width: 110 },
  { key: 'tmYn', label: 'TM영업여부', width: 80 },
];

export default function AssocBranchStatus() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [registeredYn, setRegisteredYn] = useState('T');
  const [branchNameFilter, setBranchNameFilter] = useState('');

  const fetchData = () => {
    hrApi.getAssociationBranches({
      storeCode: getStoreCode(orgValues),
      associationRegisteredYn: registeredYn || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
    });
  };

  // 같은 본부명이 연속되면 생략
  const displayData = useMemo(() => {
    const filtered = data.filter(row => {
      if (branchNameFilter && !row.branchName?.includes(branchNameFilter)) return false;
      return true;
    });
    let prevHq = '';
    return filtered.map((row, idx) => {
      const hq = row.headquartersName || '';
      const newRow = { ...row, _no: idx + 1 };
      if (hq === prevHq) {
        newRow.headquartersName = '';
      }
      prevHq = hq;
      return newRow;
    });
  }, [data, branchNameFilter]);

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
          <SelectFilter label="협회등록여부" value={registeredYn} onChange={setRegisteredYn} options={ASSOC_BRANCH_STATUS_OPTIONS} width={100} />
          <TextFilter label="지점명" value={branchNameFilter} onChange={setBranchNameFilter} width={120} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={displayData} title="협회등록점포현황" totalCount={displayData.length} pageSize={9999} scrollable />
    </div>
  );
}
