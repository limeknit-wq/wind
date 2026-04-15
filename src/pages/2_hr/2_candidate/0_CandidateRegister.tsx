import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, DateRangeFilter, TextFilter, RadioFilter } from '../../../components/shared/FilterField';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';
import { INSURANCE_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'candidateName', label: '후보자명', width: 70 },
  { key: 'residentNo', label: '주민번호', width: 110 },
  { key: 'contact', label: '연락처', width: 110 },
  { key: 'recommender', label: '추천자', width: 70 },
  { key: 'recommenderCode', label: '추천자코드', width: 80 },
  { key: 'branchName', label: '소속지점', width: 100 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'status', label: '진행상태', width: 70 },
  { key: 'educationStatus', label: '교육이수', width: 70 },
  { key: 'registrationStatus', label: '등록현황', width: 70 },
  { key: 'insuranceCompany', label: '보험사', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function CandidateRegister() {
  const [data] = useState<any[]>([]);
  const [totalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [statusType, setStatusType] = useState('전체');
  const [searchName, setSearchName] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const orgTree = useOrgTree();

  const handleSearch = () => {};

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사종류" value={insuranceType} onChange={setInsuranceType} options={INSURANCE_TYPE_OPTIONS} width={100} />
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={['- 전체 -']} width={120} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <RadioFilter label="상태" value={statusType} onChange={setStatusType} options={['전체', '진행중', '완료', '반려']} />
          <TextFilter label="후보자명" value={searchName} onChange={setSearchName} width={120} />
        </FilterRow>
      </FilterArea>
      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
          />
        </div>
        <div className="split-right">
          <DataTable columns={columns} data={data} title="후보자등록" totalCount={totalCount} />
        </div>
      </div>
    </div>
  );
}
