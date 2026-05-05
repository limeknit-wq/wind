import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, TextFilter, RadioFilter, DateRangeFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormDate } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import { EMPLOYEE_RANK_OPTIONS } from '../../../../constants/options';

const SUB_TABS = ['사용인코드', '보험사위촉이력', '경력사항', '자격사항'] as const;

const agentCodeColumns = [
  { key: 'insuranceCompanyCode', label: '보험사', width: 100 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function EmployeeInfoAdmin() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [rankCode, setRankCode] = useState('');
  const [employmentType, setEmploymentType] = useState('전체');
  const [searchType, setSearchType] = useState('사원명');
  const [searchValue, setSearchValue] = useState('');
  const [dateType, setDateType] = useState('입사일');
  const [dateFrom, setDateFrom] = useState('');
  const [dateTo, setDateTo] = useState('');
  const [closedOrgInclude, setClosedOrgInclude] = useState(false);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [selectedEmployee] = useState<any>(null);
  const orgTree = useOrgTree();

  const handleSearch = () => {
    hrApi.getEmployees({
      storeCode: getStoreCode(orgValues),
      rankCode: rankCode || undefined,
      employmentType: employmentType === '전체' ? undefined : employmentType,
      employeeName: searchType === '사원명' ? searchValue : undefined,
      employeeCode: searchType === '사원코드' ? searchValue : undefined,
      dateType: dateType === '퇴사일' ? 'resignation' : undefined,
      dateFrom: dateFrom ? dateFrom.replace(/-/g, '') : undefined,
      dateTo: dateTo ? dateTo.replace(/-/g, '') : undefined,
      closedOrgInclude: closedOrgInclude ? 'Y' : undefined,
      page: 0,
      size: 20,
    });
  };

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  const emp = selectedEmployee;

  const basicInfoFields = [
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={120} /> },
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={120} /> },
    ],
    [
      { label: '주민번호', value: <FormInput value={emp?.residentNo ?? ''} readOnly width={140} /> },
      { label: '직급', value: <FormSelect value={emp?.rankCode ?? ''} options={['FC', 'OM', 'SM', 'FM', 'TM']} width={80} /> },
    ],
    [
      { label: '입사일', value: <FormDate value={emp?.joinDate ?? ''} /> },
      { label: '재적구분', value: <FormSelect value={emp?.employmentType ?? '재직'} options={['재직', '퇴직']} width={80} /> },
    ],
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={200} />, span: 3 },
    ],
    [
      { label: '휴대폰', value: <FormInput value={emp?.mobile ?? ''} width={140} /> },
      { label: '이메일', value: <FormInput value={emp?.email ?? ''} width={200} /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="사원등급" value={rankCode} onChange={setRankCode} options={EMPLOYEE_RANK_OPTIONS} width={80} />
          <RadioFilter label="재적구분" value={employmentType} onChange={setEmploymentType} options={['전체', '재직', '퇴직']} />
          <SelectFilter label="검색구분" value={searchType} onChange={setSearchType} options={['사원명', '사원코드']} width={80} />
          <TextFilter label="" value={searchValue} onChange={setSearchValue} width={120} />
          <CheckboxFilter label="" checked={closedOrgInclude} onChange={setClosedOrgInclude} text="폐쇄조직포함" />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="조회일자구분" value={dateType} onChange={setDateType} options={[{label: '입사일', value: '입사일'}, {label: '퇴사일', value: '퇴사일'}]} width={100} />
          <DateRangeFilter label="조회기간" startDate={dateFrom} endDate={dateTo} onStartDateChange={setDateFrom} onEndDateChange={setDateTo} />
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
          <FormTable title="사원 기본정보" fields={basicInfoFields} />

          <div className="mt-2">
            <div className="sub-tabs">
              {SUB_TABS.map((tab) => (
                <button
                  key={tab}
                  type="button"
                  className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
                  onClick={() => setActiveSubTab(tab)}
                >
                  {tab}
                </button>
              ))}
            </div>
            <div className="page-actions mt-1">
              <button type="button" className="btn btn-primary">저장</button>
              <button type="button" className="btn btn-excel">엑셀</button>
            </div>
            <DataTable
              columns={agentCodeColumns}
              data={[]}
              totalCount={0}
            />
          </div>
        </div>
      </div>
    </div>
  );
}
