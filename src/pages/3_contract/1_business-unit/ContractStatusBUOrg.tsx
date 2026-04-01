import { useState, useEffect } from 'react';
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
import { contractApi } from '../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS, CONTRACT_STATUS_OPTIONS, COLLECTION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: 'NO', width: 50 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 100 },
  { key: 'collectionMethod', label: '수금사원명', width: 90 },
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 100 },
  { key: 'contractRegistrationCategory', label: '모집사원명', width: 90 },
  { key: 'partnerCompany', label: '보험사명', width: 100 },
  { key: 'contractType', label: '생손보구분', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'contractorResidentNumber', label: '계약자주민번호', width: 120 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'paidPremium', label: '월납화보험료', width: 100 },
  { key: 'Amount', label: '보험료', width: 100 },
  { key: 'convertedPremium', label: '환산보험료', width: 100 },
  { key: 'convertedPremium2', label: '2차년환산', width: 90 },
  { key: 'convertedPremium3', label: '3차년환산', width: 90 },
  { key: 'Rate', label: '조정환산액', width: 100 },
  { key: 'contractStatus', label: '계약상태', width: 80 },
  { key: 'contractDetailStatus', label: '계약상세', width: 80 },
  { key: 'collectionApplyDate', label: '수납상태', width: 80 },
];

const footerData: Record<string, any> = {
  no: '합계',
  collectionEmployeeCode: '',
  collectionMethod: '',
  recruitEmployeeCode: '',
  contractRegistrationCategory: '',
  partnerCompany: '',
  contractType: '',
  policyNumber: '',
  contractor: '',
  contractorResidentNumber: '',
  insured: '',
  paidPremium: '0',
  Amount: '0',
  convertedPremium: '0',
  convertedPremium2: '0',
  convertedPremium3: '0',
  Rate: '0',
  contractStatus: '',
  contractDetailStatus: '',
  collectionApplyDate: '',
};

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
      { id: 'bu1', name: '사업단1' },
      { id: 'bu2', name: '사업단2' },
      { id: 'bu3', name: '사업단3' },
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

export default function ContractStatusBUOrg() {
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [contractType, setContractType] = useState('all');
  const [contractStatus, setContractStatus] = useState('');
  const [collectionStatus, setCollectionStatus] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [insuredName, setInsuredName] = useState('');
  const [collectionEmployee, setCollectionEmployee] = useState('');
  const [recruitEmployee, setRecruitEmployee] = useState('');
  const [includeClosedDismissed, setIncludeClosedDismissed] = useState(false);
  const [selectedOrgId, setSelectedOrgId] = useState('root');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getContractsGa({
      partnerCompany: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractType: contractType !== 'all' ? contractType : undefined,
      contractStatus: contractStatus || undefined,
      collectionEmployeeCode: collectionEmployee || undefined,
      recruitEmployeeCode: recruitEmployee || undefined,
      policyNumber: policyNumber || undefined,
      contractor: contractorName || undefined,
      insured: insuredName || undefined,
    }).then((res) => {
      const content = res.data.content || res.data;
      setData(content.map((item: any, idx: number) => ({ ...item, no: idx + 1 })));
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
          <OrgFilter />
          <span className="filter-label">수금사원</span>
          <SearchInput
            value={collectionEmployee}
            onChange={setCollectionEmployee}
            placeholder="수금사원"
          />
          <span className="filter-label">모집사원</span>
          <SearchInput
            value={recruitEmployee}
            onChange={setRecruitEmployee}
            placeholder="모집사원"
          />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="계약일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            showQuickButtons={false}
          />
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
            options={ALL_INSURANCE_OPTIONS}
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
            options={CONTRACT_STATUS_OPTIONS}
          />
          <SelectFilter
            label="수납상태"
            value={collectionStatus}
            onChange={setCollectionStatus}
            options={COLLECTION_STATUS_OPTIONS}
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
          <DataTable
            columns={columns}
            data={data}
            footerData={footerData}
            totalCount={totalCount}
            title="계약현황 사업단(조직)"
          />
        </div>
      </div>
    </div>
  );
}
