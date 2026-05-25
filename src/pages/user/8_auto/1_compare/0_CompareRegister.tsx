import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { OrgFilter, DateRangeFilter, SelectFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSearchField, FormCheckbox } from '../../../../components/shared/FormField';
import { autoApi } from '../../../../api/8_auto';

const INSURANCE_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '개인용', value: '개인용' },
  { label: '업무용개인', value: '업무용개인' },
  { label: '업무용법인', value: '업무용법인' },
];

const SEARCH_TYPE_OPTIONS = [
  { label: '피보험자번호', value: 'insuredNumber' },
  { label: '피보험자명', value: 'insuredName' },
  { label: '차량번호', value: 'vehicleNumber' },
];

const columns = [
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'dateValue', label: '견적일자', width: 90 },
  { key: 'category', label: '보험종목', width: 80 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 100 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 100 },
  { key: 'insuredName', label: '피보험자명', width: 80 },
  { key: 'insuredNumber', label: '피보험자번호', width: 110 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'collectionEmployeeCode', label: '담당FC코드', width: 90 },
  { key: 'collectionEmployeeName', label: '담당FC명', width: 80 },
  { key: 'designEmployeeCode', label: '설계자코드', width: 90 },
  { key: 'designEmployeeName', label: '설계자명', width: 80 },
];

const fmt = (v: any) => (v != null && v !== '' ? String(v) : '');

export default function CompareRegister() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcCode, setFcCode] = useState('');
  const [insuranceType, setInsuranceType] = useState('');
  const [searchType, setSearchType] = useState('insuredNumber');
  const [searchValue, setSearchValue] = useState('');
  const [selectedRowIndex, setSelectedRowIndex] = useState<number | undefined>(undefined);

  const selectedRow = selectedRowIndex != null ? data[selectedRowIndex] : null;

  const fetchData = () => {
    autoApi.getCompareList({
      storeCode: getStoreCode(orgValues) || undefined,
      dateFrom: startDate?.replace(/-/g, '') || undefined,
      dateTo: endDate?.replace(/-/g, '') || undefined,
      vehicleNumber: searchType === 'vehicleNumber' && searchValue ? searchValue : undefined,
      insuredName: searchType === 'insuredName' && searchValue ? searchValue : undefined,
      collectionEmployeeCode: fcCode || undefined,
      insuranceType: insuranceType || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = Array.isArray(result) ? result : (result.content ?? []);
      setData(items);
      setTotalCount(Array.isArray(result) ? result.length : (result.totalElements ?? items.length));
      setSelectedRowIndex(undefined);
    });
  };

  // ── 기본사항 ──
  const basicFields = [
    [
      { label: '보험종목', value: <FormInput value={fmt(selectedRow?.category)} width={120} readOnly />, required: true },
      { label: '피보험자명', value: <FormInput value={fmt(selectedRow?.insuredName)} width={140} readOnly />, required: true },
      {
        label: '피보험자번호',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.insuredNumber)} width={200} readOnly />
          </div>
        ),
        required: true,
      },
      { label: '차량번호', value: <FormInput value={fmt(selectedRow?.vehicleNumber)} width={120} readOnly />, required: true },
    ],
    [
      {
        label: '보험기간',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.insuranceStartDate)} width={100} readOnly />
            <span>~</span>
            <FormInput value={fmt(selectedRow?.insuranceEndDate)} width={100} readOnly />
          </div>
        ),
        required: true,
      },
      { label: '이전보험사', value: <FormInput value={fmt(selectedRow?.insuranceCompany)} width={120} readOnly /> },
    ],
  ];

  // ── 상담관련 사항 ──
  const consultFields = [
    [
      {
        label: '설계사',
        value: (
          <FormSearchField
            codeValue={fmt(selectedRow?.designEmployeeCode)}
            nameValue={fmt(selectedRow?.designEmployeeName)}
            codeWidth={100}
            nameWidth={120}
          />
        ),
      },
      { label: '업무', value: <FormInput value={fmt(selectedRow?.colUnnamed14)} width={120} readOnly /> },
      { label: '설계상태', value: <FormInput value={fmt(selectedRow?.status)} width={120} readOnly /> },
      { label: '선택회사', value: <FormInput value={fmt(selectedRow?.colUnnamed15)} width={120} readOnly /> },
    ],
    [
      {
        label: '재상담예약',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.colUnnamed16)} width={60} readOnly />
            <span>일</span>
            <FormInput value={fmt(selectedRow?.colUnnamed17)} width={60} readOnly />
            <span>시</span>
          </div>
        ),
      },
      { label: '설계번호', value: <FormInput value={fmt(selectedRow?.number4)} width={120} readOnly /> },
      { label: '입력일시', value: <FormInput value={fmt(selectedRow?.colUnnamed18)} width={140} readOnly /> },
      { label: '개발원조회', value: <FormInput value="" width={120} readOnly /> },
    ],
    [
      { label: '사전동의', value: <FormInput value={fmt(selectedRow?.consentAlt)} width={120} readOnly /> },
      { label: '동의일자', value: <FormInput value={fmt(selectedRow?.consentDateValue)} width={120} readOnly /> },
      { label: '동의번호', value: <FormInput value={fmt(selectedRow?.consentNumber)} width={140} readOnly /> },
    ],
    [
      {
        label: '담당FC',
        value: (
          <FormSearchField
            codeValue={fmt(selectedRow?.collectionEmployeeCode)}
            nameValue={fmt(selectedRow?.collectionEmployeeName)}
            codeWidth={100}
            nameWidth={120}
          />
        ),
        required: true,
      },
      { label: '메모', value: <FormInput value={fmt(selectedRow?.etc)} width={300} readOnly />, span: 2 },
    ],
  ];

  // ── 요율관련 사항 ──
  const rateFields = [
    [
      { label: '가입경력', value: <FormInput value={fmt(selectedRow?.career)} width={140} readOnly />, required: true },
      { label: '법규위반', value: <FormInput value={fmt(selectedRow?.colUnnamed)} width={140} readOnly /> },
      { label: '법규위반 횟수', value: <FormInput value={fmt(selectedRow?.colUnnamed27)} width={120} readOnly /> },
    ],
    [
      { label: '할인할증', value: <FormInput value={fmt(selectedRow?.colUnnamed2)} width={140} readOnly />, required: true },
      {
        label: '특별할증',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.by_1)} width={100} readOnly />
            <FormInput value={fmt(selectedRow?.by_2)} width={100} readOnly />
          </div>
        ),
      },
    ],
    [
      { label: '3년간사고요율', value: <FormInput value={fmt(selectedRow?.count_3)} width={140} readOnly />, required: true },
      { label: '1보관사고건수', value: <FormInput value={fmt(selectedRow?.col1)} width={140} readOnly />, required: true },
      {
        label: '3년관사고건수',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.col3)} width={100} readOnly />
            <FormInput value={fmt(selectedRow?.count_32)} width={100} readOnly />
          </div>
        ),
        required: true,
      },
    ],
    [
      { label: '차량가입경력', value: <FormInput value={fmt(selectedRow?.career2)} width={140} readOnly /> },
      { label: '그외 보유차량', value: <FormInput value={fmt(selectedRow?.retention)} width={140} readOnly />, required: true },
    ],
    [
      {
        label: '무사고정산요율',
        value: (
          <div className="flex-row">
            <FormCheckbox checked={selectedRow?.rate === 'Y'} disabled text="적용" />
          </div>
        ),
      },
      { label: '3년간사고요율2', value: <FormInput value={fmt(selectedRow?.count_32)} width={140} readOnly /> },
      {
        label: '동일증권여부',
        value: (
          <div className="flex-row">
            <FormCheckbox checked={selectedRow?.yn3 === 'Y'} disabled text="적용" />
          </div>
        ),
      },
    ],
  ];

  // ── 기타특약사항 ──
  const specialFields = [
    [
      { label: '자녀할인특약', value: <FormInput value={fmt(selectedRow?.colUnnamed3)} width={100} readOnly /> },
      {
        label: '자녀수',
        value: (
          <div className="flex-row">
            <FormInput value={fmt(selectedRow?.colUnnamed4)} width={60} readOnly />
            <span>명</span>
          </div>
        ),
      },
      { label: '자녀생년월일', value: <FormInput value={fmt(selectedRow?.birthDate)} width={120} readOnly /> },
      {
        label: '태아여부',
        value: <FormCheckbox checked={selectedRow?.yn === 'Y'} disabled />,
      },
    ],
    [
      {
        label: '종교단체특약',
        value: (
          <div className="flex-row">
            <FormCheckbox checked={selectedRow?.colUnnamed28 === 'Y'} disabled text="적용" />
          </div>
        ),
      },
      { label: 'UBI', value: <FormInput value={fmt(selectedRow?.ubikind)} width={140} readOnly /> },
      { label: '안전운전할인', value: <FormInput value={fmt(selectedRow?.colUnnamed29)} width={140} readOnly /> },
      {
        label: 'UBI선할인',
        value: <FormCheckbox checked={selectedRow?.monthly__Yn === 'Y'} disabled />,
      },
    ],
  ];

  // ── 차량관련 사항 ──
  const fmtNum = (v: any) => (v != null && v !== '' ? Number(v).toLocaleString() : '');
  const vehicleFields = [
    [
      { label: '차명코드', value: <FormInput value={fmt(selectedRow?.code)} width={120} readOnly />, required: true },
      { label: '등급', value: <FormInput value={fmt(selectedRow?.grade)} width={60} readOnly /> },
      { label: 'cc', value: <FormInput value={fmt(selectedRow?.cc)} width={60} readOnly /> },
      { label: '톤', value: <FormInput value={fmt(selectedRow?.colUnnamed6)} width={60} readOnly /> },
      { label: '연식', value: <FormInput value={fmt(selectedRow?.colUnnamed7)} width={80} readOnly />, required: true },
      { label: '차량등록일', value: <FormInput value={fmt(selectedRow?.registration)} width={100} readOnly /> },
    ],
    [
      { label: '차종', value: <FormInput value={fmt(selectedRow?.code2)} width={120} readOnly /> },
      { label: '차명', value: <FormInput value={fmt(selectedRow?.vehicleName)} width={240} readOnly /> },
    ],
    [
      { label: '특별요율', value: <FormInput value={fmt(selectedRow?.rate)} width={200} readOnly /> },
      { label: '추가부속품', value: <FormInput value={fmt(selectedRow?.colUnnamed8)} width={200} readOnly /> },
    ],
    [
      {
        label: '첨단안전장치',
        value: (
          <div className="flex-row">
            <label className="filter-radio"><input type="radio" disabled checked={false} />직접선택</label>
            <label className="filter-radio"><input type="radio" disabled checked={true} />자동반영</label>
            <FormInput value="" width={200} readOnly />
          </div>
        ),
        span: 3,
      },
    ],
    [
      {
        label: '차량가액',
        value: (
          <div className="flex-row">
            <FormInput value={fmtNum(selectedRow?.vehicleValue)} width={100} readOnly />
            <span>만원</span>
          </div>
        ),
        required: true,
      },
      {
        label: '부속품가액',
        value: (
          <div className="flex-row">
            <FormInput value={fmtNum(selectedRow?.colUnnamed8)} width={100} readOnly />
            <span>만원</span>
          </div>
        ),
      },
      {
        label: '차량합계',
        value: (
          <div className="flex-row">
            <FormInput value={fmtNum(selectedRow?.total)} width={100} readOnly />
            <span>만원</span>
          </div>
        ),
        required: true,
      },
      {
        label: '일부',
        value: (
          <div className="flex-row">
            <FormInput value={fmtNum(selectedRow?.colUnnamed9)} width={100} readOnly />
            <span>만원</span>
          </div>
        ),
      },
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
          <span className="filter-label">담당FC</span>
          <SearchInput value={fcCode} onChange={setFcCode} placeholder="" />
          <SelectFilter label="보험종목" value={insuranceType} onChange={setInsuranceType} options={INSURANCE_TYPE_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="직접입력" value={searchType} onChange={setSearchType} options={SEARCH_TYPE_OPTIONS} />
          <SearchInput value={searchValue} onChange={setSearchValue} placeholder="검색어 입력" />
        </FilterRow>
      </FilterArea>

      {/* 상단 그리드 */}
      <BasicTable
        columns={columns}
        data={data}
        title="비교견적 등록"
        totalCount={totalCount}
        onRowClick={(_, index) => setSelectedRowIndex(index)}
        selectedIndex={selectedRowIndex}
        pageSize={5}
      />

      {/* 하단 상세 패널 */}
      {/* 탭 버튼 */}
      <div className="mt-2" style={{ display: 'flex', gap: 4 }}>
        <button type="button" className="btn btn-sm" disabled>+ 견적작성</button>
        <button type="button" className="btn btn-sm" disabled>- 견적삭제</button>
        <button type="button" className="btn btn-sm" disabled># 보험사별 무이자 할부안내</button>
      </div>

      <div className="form-stack" style={{ gap: 2 }}>
        <FormTable title="기본사항" fields={basicFields} />
        <FormTable title="상담관련 사항" fields={consultFields} />

        {/* 요율관련 사항 (with action buttons) */}
        <div>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <div className="section-title">요율관련 사항</div>
            <div style={{ display: 'flex', gap: 4 }}>
              <button type="button" className="btn btn-sm" disabled>초기화</button>
              <button type="button" className="btn btn-sm" disabled>요율직접입력</button>
              <button type="button" className="btn btn-sm" disabled>요율자동산출</button>
            </div>
          </div>
          <FormTable fields={rateFields} />
        </div>

        <FormTable title="기타특약사항" fields={specialFields} />

        {/* 차량관련 사항 (with action buttons) */}
        <div>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <div className="section-title">차량관련 사항</div>
            <div style={{ display: 'flex', gap: 4 }}>
              <button type="button" className="btn btn-sm" disabled>초기화</button>
              <button type="button" className="btn btn-sm" disabled>승용차</button>
              <button type="button" className="btn btn-sm" disabled>승합 / 화물차</button>
              <button type="button" className="btn btn-sm" disabled>임시코드선택</button>
              <button type="button" className="btn btn-sm" disabled>외제차선택</button>
            </div>
          </div>
          <FormTable fields={vehicleFields} />
        </div>
      </div>
    </div>
  );
}
