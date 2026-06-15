import { useState, useEffect, useRef, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import BasicTable from '../../../../components/shared/BasicTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, TextFilter, CheckboxFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormDate } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { useOrgTreeWithRoot, pickMegalifeSubtree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';

const SUB_TABS = ['지점코드', '정보변경이력', '조직변경이력', '조직대표이력'] as const;

/** "YYYYMMDD" → "YYYY-MM-DD" */
function toDateInput(val?: string): string {
  if (!val || val.length !== 8) return '';
  return `${val.slice(0, 4)}-${val.slice(4, 6)}-${val.slice(6, 8)}`;
}

/** "YYYYMM" → "YYYY-MM" */
function toYearMonth(val?: string): string {
  if (!val || val.length !== 6) return val || '';
  return `${val.slice(0, 4)}-${val.slice(4, 6)}`;
}

/** 전화번호 하이픈 포맷: "01012345678" → "010-1234-5678" */
function formatPhone(val?: string): string {
  if (!val) return '';
  const v = val.replace(/[^0-9]/g, '');
  if (v.startsWith('02')) {
    if (v.length === 9) return `${v.slice(0, 2)}-${v.slice(2, 5)}-${v.slice(5)}`;
    if (v.length === 10) return `${v.slice(0, 2)}-${v.slice(2, 6)}-${v.slice(6)}`;
  }
  if (v.length === 11) return `${v.slice(0, 3)}-${v.slice(3, 7)}-${v.slice(7)}`;
  if (v.length === 10) return `${v.slice(0, 3)}-${v.slice(3, 6)}-${v.slice(6)}`;
  return val;
}

/** 점포분류코드 → 표시명 */
const STORE_CLASS_MAP: Record<string, string> = {
  '01': '사업단', '02': '본부', '04': '지점', '05': '팀', '06': '센터',
};

/** 지역코드 → 지역명 */
const REGION_MAP: Record<string, string> = {
  '01': '서울', '02': '부산', '03': '인천', '04': '대구', '05': '광주',
  '06': '대전', '07': '울산', '08': '경기', '09': '강원', '10': '충남',
  '11': '충북', '12': '전남', '13': '전북', '14': '경북', '15': '전북',
  '16': '경북', '17': '경북', '18': '경남', '19': '제주', '20': '세종',
};

/* ── 탭별 컬럼 정의 ── */

const branchCodeColumns = [
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'registrationBranchCode', label: '지점코드', width: 90 },
  { key: 'managementSubBranchName', label: '관리지점명', width: 120 },
  { key: 'insuranceCompanySubBranchName', label: '보험사지점명', width: 120 },
  { key: 'managementSubBranchManager', label: '지점장명', width: 100 },
  { key: 'mobile', label: '지점장연락처', width: 120 },
  { key: 'personInCharge', label: '총무', width: 100 },
  { key: 'contactNumber', label: '지점전화', width: 110 },
  { key: 'fax', label: 'FAX', width: 110 },
  { key: 'userId', label: '아이디', width: 100 },
  { key: 'password', label: '패스워드', width: 100 },
  { key: 'certificationNumber', label: '인증번호', width: 100 },
  { key: 'designManager', label: '설계매니저', width: 100 },
  { key: 'remarks', label: '비고', width: 120 },
];

const infoChangeColumns = [
  { key: 'changeDate', label: '변경일자', width: 100 },
  {
    key: 'basicInfo', label: '기본정보',
    children: [
      { key: 'storeName', label: '점포명', width: 100 },
      { key: 'phoneNumber', label: '전화번호', width: 110 },
      { key: 'zipCode', label: '우편번호', width: 80 },
      { key: 'address', label: '상세주소', width: 200 },
      { key: 'branchManager', label: '지점장', width: 80 },
      { key: 'mobile', label: '휴대폰', width: 110 },
    ],
  },
  {
    key: 'assocInfo', label: '협회등록정보',
    children: [
      { key: 'registrationYn', label: '등록유무', width: 70 },
      { key: 'assocNumber', label: '협회번호', width: 80 },
      { key: 'assocBranchName', label: '협회지점명', width: 100 },
      { key: 'assocRegDate', label: '협회등록일', width: 90 },
      { key: 'assocCancelDate', label: '협회말소일', width: 90 },
      { key: 'assocBranchManager', label: '협회등록지점장', width: 100 },
    ],
  },
  { key: 'modifyEmployeeName', label: '수정사원명', width: 90 },
];

const orgChangeColumns = [
  { key: 'reorganizationDate', label: '개편일', width: 110 },
  { key: 'reorganizationReason', label: '개편사유', width: 200 },
  { key: 'startYearMonth', label: '시작년월', width: 100 },
  { key: 'endYearMonth', label: '종료년월', width: 100 },
  { key: 'orgNameHistory', label: '조직명 (변경이력)', width: 200 },
];

const orgRepColumns = [
  { key: 'branchManager', label: '조직장(지점)', width: 120 },
  { key: 'category', label: '구 분', width: 100 },
  { key: 'startDate', label: '시작년월', width: 120 },
  { key: 'endDate', label: '종료년월', width: 120 },
  { key: 'changeReason', label: '변경사유', width: 200 },
];

/* ── 유틸: API 결과에서 배열 추출 ── */
function extractList(data: any): any[] {
  return Array.isArray(data) ? data : (data?.content ?? []);
}

interface OrgCacheEntry {
  storeDetail: any;
  branchCodeData: any[];
  infoChangeData: any[];
  orgChangeData: any[];
  orgRepData: any[];
}

/** orgTree 전체에서 storeCode → node 맵 빌드 */
function buildNodeMap(nodes: OrgTreeNode[]): Map<string, OrgTreeNode> {
  const map = new Map<string, OrgTreeNode>();
  const walk = (list: OrgTreeNode[]) => {
    for (const n of list) {
      map.set(n.storeCode, n);
      if (n.children.length) walk(n.children);
    }
  };
  walk(nodes);
  return map;
}

/** directStoreCode 체인을 루트까지 올라가며 경로 문자열 생성 */
function buildParentPath(storeCode: string, nodeMap: Map<string, OrgTreeNode>): string {
  const path: string[] = [];
  let cur = nodeMap.get(storeCode);
  // 자기 자신 제외, 부모부터 시작
  if (cur) cur = nodeMap.get(cur.directStoreCode);
  while (cur) {
    path.unshift(cur.storeName);
    const parent = nodeMap.get(cur.directStoreCode);
    if (!parent || parent.storeCode === cur.storeCode) break;
    cur = parent;
  }
  return path.join(' > ');
}

export default function OrgCode() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);

  const [storeDetail, setStoreDetail] = useState<any>(null);
  const [branchCodeData, setBranchCodeData] = useState<any[]>([]);
  const [infoChangeData, setInfoChangeData] = useState<any[]>([]);
  const [orgChangeData, setOrgChangeData] = useState<any[]>([]);
  const [orgRepData, setOrgRepData] = useState<any[]>([]);

  const cache = useRef<Map<string, OrgCacheEntry>>(new Map());

  const orgTree = useOrgTreeWithRoot();

  // 트리 로딩 후 루트 노드 자동 선택
  useEffect(() => {
    if (orgTree.length > 0 && !selectedOrg) {
      setSelectedOrg(orgTree[0]);
    }
  }, [orgTree, selectedOrg]);

  const applyCache = useCallback((entry: OrgCacheEntry) => {
    setStoreDetail(entry.storeDetail);
    setBranchCodeData(entry.branchCodeData);
    setInfoChangeData(entry.infoChangeData);
    setOrgChangeData(entry.orgChangeData);
    setOrgRepData(entry.orgRepData);
  }, []);

  // 선택 조직 변경 시 데이터 조회 (캐시 우선)
  useEffect(() => {
    const code = selectedOrg?.storeCode;
    if (!code) {
      setStoreDetail(null);
      setBranchCodeData([]);
      setInfoChangeData([]);
      setOrgChangeData([]);
      setOrgRepData([]);
      return;
    }

    const cached = cache.current.get(code);
    if (cached) {
      applyCache(cached);
      return;
    }

    const entry: OrgCacheEntry = { storeDetail: null, branchCodeData: [], infoChangeData: [], orgChangeData: [], orgRepData: [] };
    let done = 0;
    const tryFinalize = () => {
      done++;
      if (done === 5) cache.current.set(code, entry);
    };

    const sl = { skipLoading: true } as any;

    hrApi.getStore(code, sl).then((res) => {
      const result = res.data as any;
      const detail = result.content ?? result;
      entry.storeDetail = detail;
      setStoreDetail(detail);
    }).catch(() => setStoreDetail(null)).finally(tryFinalize);

    hrApi.getInsuranceBranchCodes({ storeCode: code }, sl).then((res) => {
      const list = extractList(res.data);
      entry.branchCodeData = list;
      setBranchCodeData(list);
    }).catch(() => setBranchCodeData([])).finally(tryFinalize);

    hrApi.getStoreInfoChangeHistory({ storeCode: code }, sl).then((res) => {
      const list = extractList(res.data).map((r: any) => ({
        ...r,
        changeDate: toDateInput(r.changeDate),
        phoneNumber: formatPhone(r.phoneNumber),
        mobile: formatPhone(r.mobile),
        assocRegDate: toDateInput(r.assocRegDate),
        assocCancelDate: toDateInput(r.assocCancelDate),
      }));
      entry.infoChangeData = list;
      setInfoChangeData(list);
    }).catch(() => setInfoChangeData([])).finally(tryFinalize);

    hrApi.getStoreChangeHistory({ storeCode: code }, sl).then((res) => {
      const nm = buildNodeMap(orgTree);
      const list = extractList(res.data).map((r: any) => {
        const sc = r.storeCode || code;
        const parentPath = buildParentPath(sc, nm);
        const orgName = r.orgNameHistory || r.storeName || '';
        return {
          ...r,
          reorganizationDate: toDateInput(r.reorganizationDate),
          startYearMonth: toYearMonth(r.startYearMonth),
          endYearMonth: toYearMonth(r.endYearMonth),
          orgNameHistory: parentPath ? `${parentPath} > ${orgName}` : orgName,
        };
      });
      entry.orgChangeData = list;
      setOrgChangeData(list);
    }).catch((e) => {
      console.error('조직변경이력 조회 실패:', e);
      setOrgChangeData([]);
    }).finally(tryFinalize);

    hrApi.getStoreDPHistory({ storeCode: code }, sl).then((res) => {
      const list = extractList(res.data).map((r: any) => ({
        ...r,
        startDate: toDateInput(r.startDate),
        endDate: toDateInput(r.endDate),
      }));
      entry.orgRepData = list;
      setOrgRepData(list);
    }).catch(() => setOrgRepData([])).finally(tryFinalize);
  }, [selectedOrg?.storeCode, applyCache]);

  const handleSearch = () => {
    // TODO: 필터 조건으로 트리 재조회
  };

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  const raw = storeDetail ?? selectedOrg?.raw;
  const nodeMap = buildNodeMap(orgTree);
  const parentPath = selectedOrg ? buildParentPath(selectedOrg.storeCode, nodeMap) : '';
  const storeClass = raw?.storeClassification || selectedOrg?.storeClassification || '';

  const orgInfoFields = [
    [
      { label: '조직분류', value: <FormInput value={STORE_CLASS_MAP[storeClass] || storeClass} readOnly width={80} /> },
      {
        label: '조직명',
        value: (
          <div className="flex-row">
            <FormInput value={raw?.storeName || ''} readOnly width={120} />
            <span>{raw?.storeCode || ''}</span>
          </div>
        ),
      },
    ],
    [
      {
        label: '상위점포',
        value: <FormInput value={parentPath} readOnly width={300} />,
        span: 3,
      },
    ],
    [
      { label: '개설일자', value: <FormDate value={toDateInput(raw?.openDate)} /> },
      { label: '폐설일자', value: <FormDate value={toDateInput(raw?.closedDate)} /> },
    ],
    [
      { label: '사용여부', value: <FormSelect value={raw?.useYn || ''} options={[{ label: '예', value: 'Y' }, { label: '아니오', value: 'N' }, { label: '예', value: 'T' }, { label: '아니오', value: 'F' }]} /> },
      { label: '개편사유', value: <FormInput value={raw?.lastReorganizationReason || ''} width={200} /> },
    ],
  ];

  const managerDisplay = raw?.associationBranchManagerCode
    ? `${raw.associationBranchManagerCode}(${raw.associationBranchManagerName || ''})`
    : raw?.associationBranchManagerName || '';
  const regionDisplay = raw?.regionCode ? (REGION_MAP[raw.regionCode] || raw.regionCode) : '';

  const assocInfoFields = [
    [
      { label: '협회등록유무', value: <FormSelect value={raw?.associationRegistrationYn === 'T' ? '등록' : raw?.associationRegistrationYn === 'F' ? '미등록' : ''} options={['', '등록', '미등록']} /> },
      { label: '협회등록지점장', value: <FormInput value={managerDisplay} readOnly width={160} /> },
      { label: '지점장휴대폰', value: <FormInput value={formatPhone(raw?.associationBranchManagerMobile || raw?.branchManagerMobile)} readOnly width={120} /> },
    ],
    [
      { label: '협회번호', value: <FormInput value={raw?.associationBranchNumber || ''} readOnly width={120} /> },
      { label: '협회지점명', value: <FormInput value={raw?.associationDeclarationName || ''} readOnly width={120} /> },
    ],
    [
      { label: '협회등록일', value: <FormDate value={toDateInput(raw?.associationDeclarationDate)} /> },
      { label: '협회폐점일', value: <FormDate value={toDateInput(raw?.associationCloseDate)} /> },
      { label: '지역', value: <FormInput value={regionDisplay} readOnly width={80} /> },
    ],
    [
      { label: '전화번호', value: <FormInput value={formatPhone(raw?.phoneNumber)} readOnly width={120} /> },
      { label: '팩스번호', value: <FormInput value={formatPhone(raw?.faxNumber)} readOnly width={120} /> },
      { label: '면적 ㎡', value: <FormInput value={raw?.floorArea || ''} readOnly width={120} /> },
    ],
    [
      { label: '주소', value: <FormInput value={raw?.address || ''} readOnly width={400} />, span: 3 },
    ],
    [
      { label: '비고', value: <FormInput value={raw?.remarks || ''} readOnly />, span: 3 },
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
          {/* 조직트리: 메가라이프만 노출 */}
          <OrgTree
            nodes={pickMegalifeSubtree(orgTree)}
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
            {activeSubTab === '지점코드' && (
              <BasicTable columns={branchCodeColumns} data={branchCodeData} totalCount={branchCodeData.length} />
            )}
            {activeSubTab === '정보변경이력' && (
              <BasicTable columns={infoChangeColumns} data={infoChangeData} totalCount={infoChangeData.length} title="변경 이력" scrollable />
            )}
            {activeSubTab === '조직변경이력' && (
              <BasicTable columns={orgChangeColumns} data={orgChangeData} totalCount={orgChangeData.length} />
            )}
            {activeSubTab === '조직대표이력' && (
              <BasicTable columns={orgRepColumns} data={orgRepData} totalCount={orgRepData.length} title="조직 대표 이력관리 (점포별 1명)" />
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
