import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import FormTable from '../../../../components/shared/FormTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSearchField } from '../../../../components/shared/FormField';
import { autoApi } from '../../../../api/8_auto';

const AUTO_INSURER_OPTIONS = [
  { label: '전체', value: '' },
  { label: 'DB손보', value: 'ISR201' },
  { label: '롯데손보', value: 'ISR203' },
  { label: '메리츠화재', value: 'ISR204' },
  { label: '현대해상', value: 'ISR205' },
  { label: 'KB손보', value: 'ISR206' },
  { label: '한화손보', value: 'ISR207' },
  { label: '삼성화재', value: 'ISR210' },
  { label: '흥국화재', value: 'ISR211' },
  { label: 'MG손보', value: 'ISR213' },
  { label: '하나손보', value: 'ISR215' },
];

const FC_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '수금사원', value: 'collection' },
  { label: '설계사원', value: 'design' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '증권번호', value: 'policyNumber' },
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '피보험자명', value: 'insuredName' },
  { label: '차량번호', value: 'vehicleNumber' },
  { label: '계약자명', value: 'contractor' },
];

const SUB_TABS = ['일반사항', '수납/배서'] as const;

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 100 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 100 },
  { key: 'insuranceTypeName', label: '보험종목', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'firstPremium', label: '초회보험료', width: 100, align: 'right' as const },
  { key: 'finalPremium', label: '최종보험료', width: 100, align: 'right' as const },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 90 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 80 },
  { key: 'designEmployeeCode', label: '설계사원코드', width: 90 },
  { key: 'designEmployeeName', label: '설계사원명', width: 80 },
];

const fmt = (v: any) => (v != null && v !== '' ? String(v) : '');
const fmtNum = (v: any) => (v != null ? Number(v).toLocaleString() : '');

export default function AutoContractRegister() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcType, setFcType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [searchType, setSearchType] = useState('policyNumber');
  const [searchValue, setSearchValue] = useState('');
  const [selectedRowIndex, setSelectedRowIndex] = useState<number | undefined>(undefined);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);

  const selectedRow = selectedRowIndex != null ? data[selectedRowIndex] : null;

  const fetchData = () => {
    autoApi.getContractViews({
      storeCode: getStoreCode(orgValues) || undefined,
      contractDateFrom: startDate?.replace(/-/g, '') || undefined,
      contractDateTo: endDate?.replace(/-/g, '') || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      employeeType: fcType || undefined,
      ...(searchValue ? { [searchType]: searchValue } : {}),
    }).then((res) => {
      const result = res.data as any;
      const items = Array.isArray(result) ? result : (result.content ?? []);
      setData(items);
      setTotalCount(Array.isArray(result) ? result.length : (result.totalElements ?? items.length));
      setSelectedRowIndex(undefined);
    });
  };

  // ── 계약 사항 ──
  const contractFields = [
    [
      {
        label: '수금사원',
        value: (
          <FormSearchField
            codeValue={fmt(selectedRow?.collectionEmployeeCode)}
            nameValue={fmt(selectedRow?.collectionEmployeeName)}
            codeWidth={100}
            nameWidth={120}
          />
        ),
      },
      { label: '계약상태', value: <FormInput value={fmt(selectedRow?.contractStatus)} width={120} readOnly /> },
    ],
    [
      { label: '이전계약사', value: <FormInput value={fmt(selectedRow?.previousInsuranceCompany)} width={120} readOnly /> },
      { label: '계약일자', value: <FormInput value={fmt(selectedRow?.contractDate)} width={120} readOnly /> },
    ],
    [
      { label: '초회보험료', value: <FormInput value={fmtNum(selectedRow?.firstPremium)} width={120} readOnly /> },
      { label: '납입방법', value: <FormInput value={fmt(selectedRow?.paymentMethod)} width={120} readOnly /> },
    ],
    [
      { label: '최종보험료', value: <FormInput value={fmtNum(selectedRow?.finalPremium)} width={120} readOnly /> },
      { label: '물건구분', value: <FormInput value={fmt(selectedRow?.objectCategory)} width={120} readOnly /> },
    ],
    [
      { label: '증권번호', value: <FormInput value={fmt(selectedRow?.policyNumber)} width={200} readOnly /> },
      {
        label: '설계사원',
        value: (
          <FormSearchField
            codeValue={fmt(selectedRow?.designEmployeeCode)}
            nameValue={fmt(selectedRow?.designEmployeeName)}
            codeWidth={100}
            nameWidth={120}
          />
        ),
      },
    ],
  ];

  // ── 계약자 / 피보험자 사항 ──
  const contractorFields = [
    [
      { label: '계약자명', value: <FormInput value={fmt(selectedRow?.contractorName)} width={120} readOnly /> },
      { label: '주민번호', value: <FormInput value={fmt(selectedRow?.contractorResidentNumber)} width={120} readOnly /> },
    ],
    [
      { label: '계약자HP', value: <FormInput value={fmt(selectedRow?.contractorHP)} width={120} readOnly /> },
      { label: '계약자TEL', value: <FormInput value={fmt(selectedRow?.contractorTEL)} width={120} readOnly /> },
    ],
    [
      { label: '메일주소', value: <FormInput value={fmt(selectedRow?.contractor2)} width={200} readOnly />, span: 3 },
    ],
    [
      { label: '은행', value: <FormInput value={fmt(selectedRow?.contractorBankCode)} width={100} readOnly /> },
      { label: '계좌번호', value: <FormInput value={fmt(selectedRow?.contractorAccountNumber)} width={160} readOnly /> },
    ],
    [
      { label: '가상계좌은행', value: <FormInput value={fmt(selectedRow?.virtualAccountBankCode)} width={100} readOnly /> },
      { label: '가상계좌번호', value: <FormInput value={fmt(selectedRow?.virtualAccountNumber)} width={160} readOnly /> },
    ],
    [
      {
        label: '계약자주소',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.contractorZipCode)} width={60} readOnly />
            <FormInput value={fmt(selectedRow?.contractor3)} width={140} readOnly />
            <FormInput value={fmt(selectedRow?.contractorDetail)} width={140} readOnly />
          </div>
        ),
        span: 3,
      },
    ],
    [
      { label: '피보험자HP', value: <FormInput value={fmt(selectedRow?.insuredHP)} width={120} readOnly /> },
      { label: '피보험자TEL', value: <FormInput value={fmt(selectedRow?.insuredTEL)} width={120} readOnly /> },
    ],
    [
      {
        label: '피보험자주소',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.insuredZipCode)} width={60} readOnly />
            <FormInput value={fmt(selectedRow?.insured2)} width={140} readOnly />
            <FormInput value={fmt(selectedRow?.insuredDetail)} width={140} readOnly />
          </div>
        ),
        span: 3,
      },
    ],
  ];

  // ── 차량관련 사항 ──
  const vehicleFields = [
    [
      { label: '차명코드', value: <FormInput value={fmt(selectedRow?.vehicleCode)} width={120} readOnly /> },
      { label: '등급', value: <FormInput value={fmt(selectedRow?.grade)} width={80} readOnly /> },
      { label: 'CC', value: <FormInput value={fmt(selectedRow?.cc)} width={80} readOnly /> },
      { label: '톤', value: <FormInput value={fmt(selectedRow?.tonPassengerCount)} width={80} readOnly /> },
    ],
    [
      { label: '연식', value: <FormInput value={fmt(selectedRow?.modelYear)} width={100} readOnly /> },
      { label: '차종', value: <FormInput value={fmt(selectedRow?.vehicleCategory)} width={100} readOnly /> },
      { label: '차명', value: <FormInput value={fmt(selectedRow?.vehicleName)} width={200} readOnly />, span: 2 },
    ],
    [
      { label: '특별요율', value: <FormInput value={fmt(selectedRow?.vehicleSpecialRate)} width={120} readOnly /> },
      { label: '차량가액', value: <FormInput value={fmtNum(selectedRow?.vehicleValue)} width={120} readOnly /> },
    ],
    [
      { label: '부속품가액', value: <FormInput value={fmtNum(selectedRow?.accessoryValue)} width={120} readOnly /> },
      { label: '차량합계', value: <FormInput value={fmtNum(selectedRow?.vehicleTotal)} width={120} readOnly /> },
      { label: '일부', value: <FormInput value={fmtNum(selectedRow?.partialValue)} width={120} readOnly /> },
    ],
  ];

  // ── 담보관련 사항 ──
  const coverageFields = [
    [
      { label: '연령한정', value: <FormInput value={fmt(selectedRow?.ageLimit)} width={120} readOnly /> },
      { label: '운전자한정', value: <FormInput value={fmt(selectedRow?.driverLimit)} width={120} readOnly /> },
    ],
    [
      { label: '대인II', value: <FormInput value={fmt(selectedRow?.personalInjury2)} width={120} readOnly /> },
      { label: '대물배상', value: <FormInput value={fmt(selectedRow?.propertyDamage)} width={120} readOnly /> },
    ],
    [
      { label: '자손/자상', value: <FormInput value={fmt(selectedRow?.ownInjury)} width={120} readOnly /> },
      { label: '무보험차', value: <FormInput value={fmt(selectedRow?.uninsured)} width={120} readOnly /> },
    ],
    [
      { label: '자차손해', value: <FormInput value={fmt(selectedRow?.ownVehicle)} width={120} readOnly /> },
      { label: '물적할증', value: <FormInput value={fmt(selectedRow?.propertySurcharge)} width={120} readOnly /> },
    ],
    [
      { label: '자필서명일', value: <FormInput value={fmt(selectedRow?.handwrittenSignatureDate)} width={120} readOnly /> },
    ],
    [
      { label: '마일리지적용', value: <FormInput value={fmt(selectedRow?.mileageApplyYn)} width={80} readOnly /> },
      { label: '마일리지할인', value: <FormInput value={fmt(selectedRow?.mileageDiscount)} width={120} readOnly /> },
      { label: '연간주행거리', value: <FormInput value={fmt(selectedRow?.annualMileage)} width={120} readOnly /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="조회일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="설계사(FC)" value={fcType} onChange={setFcType} options={FC_TYPE_OPTIONS} />
          <SelectFilter label="보험사" value={insurerCode} onChange={setInsurerCode} options={AUTO_INSURER_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      {/* 상단 그리드 (4행만 표시) */}
      <div className="auto-grid-compact" style={{ flex: 'none' }}>
        <DataTable
          columns={columns}
          data={data}
          title="계약등록"
          totalCount={totalCount}
          onRowClick={(_, index) => setSelectedRowIndex(index)}
          selectedIndex={selectedRowIndex}
          pageSize={4}
        />
      </div>

      {/* 하단 상세 패널 (항상 표시, 미선택 시 빈칸) */}
      {/* 액션 버튼 (POST 미구현 → disabled) */}
      <div className="mt-2" style={{ display: 'flex', gap: 4 }}>
        <button type="button" className="btn btn-sm" disabled>신규</button>
        <button type="button" className="btn btn-sm" disabled>갱신</button>
        <button type="button" className="btn btn-sm" disabled>비교견적</button>
        <button type="button" className="btn btn-sm" disabled>저장</button>
        <button type="button" className="btn btn-sm" disabled>추가저장</button>
        <button type="button" className="btn btn-sm" disabled>삭제</button>
      </div>

      {/* 헤더 필드 */}
      <FormTable
        fields={[
          [
            { label: '보험종목', value: <FormInput value={fmt(selectedRow?.insuranceTypeName)} width={120} readOnly /> },
            { label: '피보험자번호', value: <FormInput value={fmt(selectedRow?.insuredNumber)} width={140} readOnly /> },
            { label: '차량번호', value: <FormInput value={fmt(selectedRow?.vehicleNumber)} width={120} readOnly /> },
            {
              label: '보험기간',
              value: (
                <div className="flex-row">
                  <FormInput value={fmt(selectedRow?.insuranceStartDate)} width={100} readOnly />
                  <span>~</span>
                  <FormInput value={fmt(selectedRow?.insuranceEndDate)} width={100} readOnly />
                </div>
              ),
            },
            { label: '보험사', value: <FormInput value={fmt(selectedRow?.insuranceCompanyName)} width={120} readOnly /> },
          ],
        ]}
      />

      {/* 탭 */}
      <div className="sub-tabs mt-2">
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

      {activeSubTab === '일반사항' && (
        <div className="form-stack" style={{ gap: 2 }}>
          <div style={{ display: 'flex', gap: 8 }}>
            <div style={{ flex: 1 }}>
              <FormTable title="계약 사항" fields={contractFields} />
            </div>
            <div style={{ flex: 1 }}>
              <FormTable title="계약자 사항" fields={contractorFields} />
            </div>
          </div>
          <div style={{ display: 'flex', gap: 8 }}>
            <div style={{ flex: 1 }}>
              <FormTable title="차량관련 사항" fields={vehicleFields} />
            </div>
            <div style={{ flex: 1 }}>
              <FormTable title="담보관련 사항" fields={coverageFields} />
            </div>
          </div>
        </div>
      )}

      {activeSubTab === '수납/배서' && (
        <div className="form-stack">
          <div style={{ padding: '20px', color: '#888', textAlign: 'center' }}>
            수납/배서 탭은 추후 구현 예정입니다.
          </div>
        </div>
      )}
    </div>
  );
}
