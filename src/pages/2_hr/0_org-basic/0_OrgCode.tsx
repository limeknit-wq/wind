import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import FormTable from '../../../components/shared/FormTable';
import DataTable from '../../../components/shared/DataTable';
import OrgTree from '../../../components/shared/OrgTree';
import { SearchIcon } from '../../../components/shared/icons';
import { OrgFilter, TextFilter, CheckboxFilter , getStoreCode } from '../../../components/shared/FilterField';
import { hrApi } from '../../../api/2_hr';
import { useOrgTree } from '../../../store/orgStore';
import type { OrgTreeNode } from '../../../store/orgStore';

const SUB_TABS = ['지점코드', '정보변경이력', '조직변경이력', '조직대표이력'] as const;

const branchCodeColumns = [
  { key: 'companyCode', label: '보험사', width: 100 },
  { key: 'subBranchCode', label: '지점코드', width: 80 },
  { key: 'storeName', label: '관리지점명', width: 120 },
  { key: 'storeName2', label: '보험사지점명', width: 120 },
  { key: 'RegistrationSubBranchCodeName', label: '지점장', width: 80 },
  { key: 'phoneNumber', label: '지점장연락처', width: 110 },
  { key: 'management', label: '총무', width: 80 },
  { key: 'faxNumber', label: '지점전화', width: 110 },
  { key: 'mobile', label: 'FAX', width: 110 },
  { key: 'agentNumber', label: '아이디', width: 100 },
  { key: 'SubBranchCodeNumber', label: '패스워드', width: 100 },
  { key: 'DeclarationName', label: '연증번호', width: 100 },
  { key: 'om', label: '설계매니저', width: 100 },
];

export default function OrgCode() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const orgTree = useOrgTree();

  const fetchData = () => {
    hrApi.getOrganizations({ storeCode: getStoreCode(orgValues) }).then((res) => {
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

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  const assocInfoFields = [
    [
      { label: '협회등록유무', value: <select className="filter-select"><option></option><option>등록</option><option>미등록</option></select> },
      { label: '협회등록지점장', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
      { label: '지점장휴대폰', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
    ],
    [
      { label: '협회번호', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
      { label: '협회지점명', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
    ],
    [
      { label: '협회등록일', value: <input type="date" className="filter-date" /> },
      { label: '협회폐점일', value: <input type="date" className="filter-date" /> },
      { label: '지역', value: <select className="filter-select"><option>- 선택 -</option></select> },
    ],
    [
      { label: '전화번호', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
      { label: '팩스번호', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
      { label: '면적 ㎡', value: <input type="text" className="filter-input" style={{ width: 120 }} /> },
    ],
    [
      { label: '주소', value: <div className="flex-row"><input type="text" className="filter-input" style={{ width: 80 }} /><button type="button" className="btn btn-sm"><SearchIcon /></button><input type="text" className="filter-input" style={{ width: 300 }} /></div>, span: 3 },
    ],
    [
      { label: '비고', value: <input type="text" className="filter-input" style={{ width: '100%' }} />, span: 3 },
    ],
  ];

  const raw = selectedOrg?.raw;
  const orgInfoFields = [
    [
      { label: '조직분류', value: <select className="filter-select"><option>전체</option></select> },
      {
        label: '조직명',
        value: (
          <>
            <input type="text" className="filter-input" style={{ width: 120 }} defaultValue={raw?.storeName || ''} readOnly />
            <span className="ml-1">{raw?.storeCode || ''}</span>
          </>
        ),
      },
    ],
    [
      {
        label: '상위점포',
        value: <input type="text" className="filter-input" style={{ width: '100%' }} value={raw?.directStoreCode || ''} readOnly />,
        span: 3,
      },
    ],
    [
      { label: '개설일자', value: <input type="date" className="filter-date" defaultValue={raw?.openDate || '2000-01-01'} /> },
      { label: '폐설일자', value: <input type="date" className="filter-date" defaultValue="9999-12-31" /> },
    ],
    [
      { label: '사용여부', value: <select className="filter-select" defaultValue={raw?.useYn || ''}><option value="Y">예</option><option value="N">아니오</option></select> },
      { label: '개편사유', value: <input type="text" className="filter-input" style={{ width: 200 }} /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="조직명" value="" onChange={() => {}} />
          <TextFilter label="협회지점번호" value="" onChange={() => {}} />
          <CheckboxFilter label="폐쇄조직포함" text="폐쇄조직포함" />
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
          <FormTable title="조직 기본정보" fields={orgInfoFields} />
          <FormTable title="협회등록정보" fields={assocInfoFields} />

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
              <button type="button" className="btn btn-sm">행추가</button>
              <button type="button" className="btn btn-sm">행삭제</button>
            </div>
            <DataTable columns={branchCodeColumns} data={data} totalCount={totalCount} />
          </div>
        </div>
      </div>
    </div>
  );
}
