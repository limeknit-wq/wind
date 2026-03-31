import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import {
  OrgFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  SearchInput,
  CheckboxFilter,
} from '../../../components/shared/FilterField';

const SUB_TABS = ['보유계약'] as const;

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 90 },
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 100 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 90 },
  { key: 'insuranceCompany', label: '보험사명', width: 100 },
  { key: 'lifeNonLifeType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'contractorIdNumber', label: '계약자주민번호', width: 120 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'monthlyPremium', label: '월납화보험료', width: 100 },
  { key: 'premium', label: '보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'secondYearConverted', label: '2차년환산', width: 90 },
  { key: 'thirdYearConverted', label: '3차년환산', width: 90 },
  { key: 'adjustedConvertedAmount', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetail', label: '계약상세', width: 80 },
  { key: 'collectionStatus', label: '수납상태', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionEmployeeCode: '',
  collectionEmployeeName: '',
  recruitEmployeeCode: '',
  recruitEmployeeName: '',
  insuranceCompany: '',
  lifeNonLifeType: '',
  policyNumber: '',
  contractor: '',
  contractorIdNumber: '',
  insured: '',
  monthlyPremium: '0',
  premium: '0',
  convertedPremium: '0',
  secondYearConverted: '0',
  thirdYearConverted: '0',
  adjustedConvertedAmount: '0',
  contractStatus: '',
  contractDetail: '',
  collectionStatus: '',
};

// Simple placeholder tree node
interface OrgTreeNode {
  id: string;
  name: string;
  children?: OrgTreeNode[];
}

const orgTreeData: OrgTreeNode[] = [
  {
    id: 'root',
    name: '메가',
    children: [
      { id: 'hq1', name: '본사' },
      { id: 'bu1', name: '사업단1' },
      { id: 'bu2', name: '사업단2' },
    ],
  },
];

function OrgTreeItem({
  node,
  level,
  selectedId,
  onSelect,
}: {
  node: OrgTreeNode;
  level: number;
  selectedId: string;
  onSelect: (id: string) => void;
}) {
  const [expanded, setExpanded] = useState(level === 0);

  return (
    <div>
      <div
        style={{
          paddingLeft: level * 16 + 8,
          padding: '4px 8px 4px ' + (level * 16 + 8) + 'px',
          cursor: 'pointer',
          backgroundColor: selectedId === node.id ? '#e8f0fe' : 'transparent',
          fontSize: 13,
        }}
        onClick={() => {
          onSelect(node.id);
          if (node.children) setExpanded(!expanded);
        }}
      >
        {node.children && (
          <span style={{ marginRight: 4 }}>{expanded ? '▼' : '▶'}</span>
        )}
        {node.name}
      </div>
      {expanded &&
        node.children?.map((child) => (
          <OrgTreeItem
            key={child.id}
            node={child}
            level={level + 1}
            selectedId={selectedId}
            onSelect={onSelect}
          />
        ))}
    </div>
  );
}

export default function ContractStatusOrg() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [managementType, setManagementType] = useState('recruit');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [collectionStatus, setCollectionStatus] = useState('');
  const [employeeStatus, setEmployeeStatus] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [insuredName, setInsuredName] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [includeClosedDismissed, setIncludeClosedDismissed] = useState(false);
  const [selectedOrgId, setSelectedOrgId] = useState('root');

  const handleSearch = () => {
    // Search logic
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter />
          <RadioFilter
            label="관리구분"
            name="managementType"
            value={managementType}
            onChange={setManagementType}
            options={[
              { label: '모집사원', value: 'recruit' },
              { label: '수금사원', value: 'collection' },
            ]}
          />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee}
            onChange={setRecruitEmployee}
            placeholder="모집사원"
          />
          <span className="filter-label">수금사원</span>
          <SearchInput
            value={collectionEmployee}
            onChange={setCollectionEmployee}
            placeholder="수금사원"
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="보험사"
            name="insuranceType"
            value={insuranceType}
            onChange={setInsuranceType}
            options={[
              { label: '전체', value: 'all' },
              { label: '생보', value: 'life' },
              { label: '손보', value: 'nonlife' },
            ]}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompany}
            onChange={setInsuranceCompany}
            options={[{ label: '-전체-', value: '' }]}
          />
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons={false}
          />
        </FilterRow>
        <FilterRow>
          <RadioFilter
            label="계약구분"
            name="contractType"
            value={contractType}
            onChange={setContractType}
            options={[
              { label: '전체', value: 'all' },
              { label: '장기', value: 'longterm' },
              { label: '일반', value: 'general' },
            ]}
          />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={[{ label: '-전체-', value: '' }]}
          />
          <SelectFilter
            label="수금상태"
            value={collectionStatus}
            onChange={setCollectionStatus}
            options={[{ label: '-전체-', value: '' }]}
          />
          <SelectFilter
            label="수금사원 재적구분"
            value={employeeStatus}
            onChange={setEmployeeStatus}
            options={[{ label: '-전체-', value: '' }]}
          />
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="증권번호"
            value={policyNumber}
            onChange={setPolicyNumber}
          />
          <TextFilter
            label="계약자"
            value={contractorName}
            onChange={setContractorName}
          />
          <TextFilter
            label="피보험자"
            value={insuredName}
            onChange={setInsuredName}
          />
          <CheckboxFilter
            label=""
            text="폐쇄,해촉자 포함"
            checked={includeClosedDismissed}
            onChange={setIncludeClosedDismissed}
          />
        </FilterRow>
      </FilterArea>

      {/* Split layout: Org tree + Table */}
      <div style={{ display: 'flex', gap: 16, marginTop: 16 }}>
        {/* Left: Organization Tree */}
        <div
          style={{
            width: 220,
            minWidth: 220,
            border: '1px solid #ddd',
            borderRadius: 4,
            overflow: 'auto',
            maxHeight: 500,
          }}
        >
          <div
            style={{
              padding: '8px 12px',
              backgroundColor: '#f5f5f5',
              borderBottom: '1px solid #ddd',
              fontWeight: 600,
              fontSize: 13,
            }}
          >
            조직
          </div>
          <div style={{ padding: '4px 0' }}>
            {orgTreeData.map((node) => (
              <OrgTreeItem
                key={node.id}
                node={node}
                level={0}
                selectedId={selectedOrgId}
                onSelect={setSelectedOrgId}
              />
            ))}
          </div>
        </div>

        {/* Right: Table area */}
        <div style={{ flex: 1, minWidth: 0 }}>
          <div className="sub-tab-bar">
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

          <DataTable
            columns={columns}
            data={[]}
            footerData={footerData}
            totalCount={0}
            title="계약현황 본사(조직)"
          />
        </div>
      </div>
    </div>
  );
}
