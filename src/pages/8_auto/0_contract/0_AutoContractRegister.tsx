import { useState, useEffect} from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import {
  OrgFilter,
  getStoreCode,
  DateRangeFilter,
  SelectFilter,
  TextFilter,
} from '../../../components/shared/FilterField';
import {
  FormInput,
  FormSelect,
  FormDate,
  FormTextarea,
  FormSearchField,
} from '../../../components/shared/FormField';
import { autoApi } from '../../../api/8_auto';
import type { AutoContractView, AutoContractMaster } from '../../../types';
import {
  ALL_INSURANCE_OPTIONS,
  AUTO_CONTRACT_STATUS_OPTIONS,
  AUTO_RECEPTION_TYPE_OPTIONS,
  AUTO_INSURANCE_TYPE_OPTIONS,
  AUTO_VEHICLE_CATEGORY_OPTIONS,
  PAYMENT_CYCLE_OPTIONS,
} from '../../../constants/options';

// ── 상단 테이블 컬럼 (스크린샷 기반) ──
const columns = [
  { key: '_seq', label: '순번', width: 45 },
  { key: 'contractDate', label: '등록일자', width: 90 },
  { key: 'contractNumber', label: '등록번호', width: 75 },
  {
    key: '_insuranceInfo',
    label: '보험정보',
    children: [
      { key: 'insuranceCompanyCode', label: '보험사', width: 70 },
      { key: 'insurance', label: '보험종목', width: 70 },
      { key: 'insuranceType', label: '보험구분', width: 60 },
      { key: 'paymentMethod', label: '납입방법', width: 60 },
      { key: 'paymentInstallment', label: '분납', width: 40 },
    ],
  },
  {
    key: '_premium',
    label: '보험료',
    children: [
      { key: 'firstPremium', label: '보험료', width: 90, align: 'right' as const },
      { key: 'finalPremium', label: '최종보험료', width: 90, align: 'right' as const },
    ],
  },
  {
    key: '_period',
    label: '보험기간',
    children: [
      { key: 'insuranceStartDate', label: '보험시기', width: 90 },
      { key: 'insuranceEndDate', label: '보험만기', width: 90 },
    ],
  },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  {
    key: '_agent',
    label: '담당',
    children: [
      { key: 'collectionEmployeeName', label: '수금', width: 70 },
      { key: 'designEmployeeName', label: '설계', width: 70 },
    ],
  },
  { key: 'etcMatter', label: '비고', width: 100 },
  { key: 'contractStatus', label: '상태', width: 55 },
];

export default function AutoContractRegister() {
  const [activeTab, setActiveTab] = useState<'정산내역' | '이상물건'>('정산내역');
  const [data, setData] = useState<(AutoContractView & { _seq: number })[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>(undefined);
  const [selectedRow, setSelectedRow] = useState<AutoContractView | null>(null);

  // ── 필터 상태 ──
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [receptionType, setReceptionType] = useState('');
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [contractNumberFilter, setContractNumberFilter] = useState('');

  // ── 상세 폼 상태 ──
  const [detail, setDetail] = useState<Partial<AutoContractMaster>>({});

  const fetchData = () => {
    autoApi
      .getContractViews({
        storeCode: getStoreCode(orgValues),
        org: orgValues[3] || orgValues[2] || orgValues[1] || orgValues[0] || undefined,
        contractDateFrom: contractDateFrom || undefined,
        contractDateTo: contractDateTo || undefined,
        insuranceType: receptionType || undefined,
        contractNumber: contractNumberFilter ? Number(contractNumberFilter) : undefined,
      })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : (res.data as any)?.content ?? [];
        setData(list.map((item: AutoContractView, i: number) => ({ ...item, _seq: i + 1 })));
        setTotalCount(list.length);
        setSelectedIndex(undefined);
        setSelectedRow(null);
        setDetail({});
      });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => fetchData();

  const handleRowClick = (row: AutoContractView, index: number) => {
    setSelectedIndex(index);
    setSelectedRow(row);
    if (row.contractNumber) {
      autoApi.getContract(row.contractNumber).then((res) => {
        setDetail(res.data || {});
      });
    }
  };

  const setField = (key: string, value: string | number) => {
    setDetail((prev) => ({ ...prev, [key]: value }));
  };

  // ── 정산내역 FormTable: 계약정보 ──
  const settlementContractFields = [
    [
      {
        label: '접수번호',
        value: (
          <FormInput
            value={detail.contractNumber != null ? String(detail.contractNumber) : ''}
            readOnly
            width={100}
          />
        ),
      },
      {
        label: '보험사',
        value: (
          <FormSelect
            value={detail.insuranceCompanyCode || ''}
            onChange={(v) => setField('insuranceCompanyCode', v)}
            options={ALL_INSURANCE_OPTIONS}
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: '보험종목',
        value: (
          <FormSelect
            value={detail.insuranceType || ''}
            onChange={(v) => setField('insuranceType', v)}
            options={AUTO_INSURANCE_TYPE_OPTIONS}
            width={120}
          />
        ),
      },
      {
        label: '계약상태',
        value: (
          <FormSelect
            value={detail.contractStatus || ''}
            onChange={(v) => setField('contractStatus', v)}
            options={AUTO_CONTRACT_STATUS_OPTIONS}
            width={100}
          />
        ),
      },
    ],
    [
      {
        label: '계약일자',
        value: (
          <FormDate
            value={detail.contractDate || ''}
            onChange={(v) => setField('contractDate', v)}
          />
        ),
      },
      {
        label: '증권번호',
        value: (
          <FormInput
            value={detail.policyNumber || ''}
            onChange={(v) => setField('policyNumber', v)}
            width={160}
          />
        ),
      },
    ],
  ];

  // ── 정산내역 FormTable: 보험료 ──
  const settlementPremiumFields = [
    [
      {
        label: '초회보험료',
        value: (
          <FormInput
            value={detail.firstPremium != null ? String(detail.firstPremium) : ''}
            onChange={(v) => setField('firstPremium', Number(v))}
            type="number"
            width={120}
          />
        ),
      },
      {
        label: '최종보험료',
        value: (
          <FormInput
            value={detail.Premium != null ? String(detail.Premium) : ''}
            onChange={(v) => setField('finalPremium', Number(v))}
            type="number"
            width={120}
          />
        ),
      },
    ],
    [
      {
        label: '납입방법',
        value: (
          <FormSelect
            value={detail.paymentMethod || ''}
            onChange={(v) => setField('paymentMethod', v)}
            options={PAYMENT_CYCLE_OPTIONS}
            width={100}
          />
        ),
      },
      {
        label: '분납횟수',
        value: (
          <FormInput
            value={detail.paymentInstallment != null ? String(detail.paymentInstallment) : ''}
            onChange={(v) => setField('paymentInstallment', Number(v))}
            type="number"
            width={80}
          />
        ),
      },
    ],
  ];

  // ── 정산내역 FormTable: 담당자 ──
  const settlementAgentFields = [
    [
      {
        label: '수금사원',
        value: (
          <FormSearchField
            codeValue={detail.collectionEmployeeCode || ''}
            onCodeChange={(v) => setField('collectionEmployeeCode', v)}
            nameValue={selectedRow?.collectionEmployeeName || ''}
            onSearch={() => {}}
            codeWidth={80}
            nameWidth={100}
          />
        ),
      },
      {
        label: '설계사원',
        value: (
          <FormSearchField
            codeValue={detail.EmployeeCode || ''}
            onCodeChange={(v) => setField('designEmployeeCode', v)}
            nameValue={selectedRow?.designEmployeeName || ''}
            onSearch={() => {}}
            codeWidth={80}
            nameWidth={100}
          />
        ),
      },
    ],
  ];

  // ── 정산내역 FormTable: 차량정보 ──
  const settlementVehicleFields = [
    [
      {
        label: '차량번호',
        value: (
          <FormInput
            value={detail.vehicleNumber || ''}
            onChange={(v) => setField('vehicleNumber', v)}
            width={120}
          />
        ),
      },
      {
        label: '차종구분',
        value: (
          <FormSelect
            value={detail.Category3 || ''}
            onChange={(v) => setField('vehicleCategory', v)}
            options={AUTO_VEHICLE_CATEGORY_OPTIONS}
            width={100}
          />
        ),
      },
    ],
    [
      {
        label: '차량명',
        value: (
          <FormInput
            value={detail.vehicleName || ''}
            onChange={(v) => setField('vehicleName', v)}
            width={200}
          />
        ),
        span: 3,
      },
    ],
  ];

  // ── 정산내역 FormTable: 기타사항 ──
  const settlementEtcFields = [
    [
      {
        label: '비고',
        value: (
          <FormTextarea
            value={detail.etcMatter || ''}
            onChange={(v) => setField('etcMatter', v)}
            rows={2}
          />
        ),
        span: 3,
      },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter
            label="접수유형"
            value={receptionType}
            onChange={setReceptionType}
            options={AUTO_RECEPTION_TYPE_OPTIONS}
          />
          <DateRangeFilter
            label="기간"
            startDate={contractDateFrom}
            endDate={contractDateTo}
            onStartDateChange={setContractDateFrom}
            onEndDateChange={setContractDateTo}
          />
        </FilterRow>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <TextFilter
            label="접수번호"
            value={contractNumberFilter}
            onChange={setContractNumberFilter}
            width={100}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="자동차 접수등록"
        totalCount={totalCount}
        onRowClick={handleRowClick}
        selectedIndex={selectedIndex}
      />

      <div className="card mt-3">
        <div className="card-header">
          <button
            type="button"
            className={`btn btn-sm${activeTab === '정산내역' ? ' btn-primary' : ''}`}
            onClick={() => setActiveTab('정산내역')}
          >
            정산내역
          </button>
          <button
            type="button"
            className={`btn btn-sm${activeTab === '이상물건' ? ' btn-primary' : ''}`}
            onClick={() => setActiveTab('이상물건')}
          >
            이상물건
          </button>
        </div>
        <div className="card-body">
          {activeTab === '정산내역' && (
            <div className="form-stack">
              <FormTable title="계약정보" fields={settlementContractFields} />
              <FormTable title="보험료정보" fields={settlementPremiumFields} />
              <FormTable title="담당자" fields={settlementAgentFields} />
              <FormTable title="차량정보" fields={settlementVehicleFields} />
              <FormTable title="기타사항" fields={settlementEtcFields} />
            </div>
          )}

          {activeTab === '이상물건' && (
            <div style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
              이상물건 내역이 없습니다.
            </div>
          )}

          <div className="page-actions-center">
            <button type="button" className="btn btn-primary" onClick={() => {
              setSelectedIndex(undefined);
              setSelectedRow(null);
              setDetail({});
            }}>
              신규
            </button>
            <button type="button" className="btn btn-primary" onClick={() => {
              if (Object.keys(detail).length > 0) {
                autoApi.registerContract(detail).then(() => fetchData());
              }
            }}>
              저장
            </button>
            <button type="button" className="btn btn-danger" onClick={() => {}}>
              삭제
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
