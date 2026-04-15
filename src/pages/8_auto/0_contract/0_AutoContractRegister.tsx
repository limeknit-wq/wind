import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import {
  OrgFilter,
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
  AUTO_VEHICLE_CATEGORY_OPTIONS,
  PAYMENT_CYCLE_OPTIONS,
} from '../../../constants/options';

// ── 상단 테이블 컬럼 (스크린샷 기반) ──
const upperColumns = [
  { key: 'insuranceType', label: '구분', width: 60 },
  { key: 'contractDate', label: '청약일자', width: 90 },
  {
    key: '_prevInsurance',
    label: '이전보험',
    children: [
      { key: 'previousInsuranceCompany', label: '이전보험사', width: 80 },
      { key: 'policyNumber', label: '증권번호', width: 120 },
      { key: 'premium', label: '보험료', width: 80, align: 'right' as const },
    ],
  },
  {
    key: '_period',
    label: '보험기간',
    children: [
      { key: 'insuranceStartDate', label: '시작일', width: 90 },
      { key: 'insuranceEndDate', label: '만기일', width: 90 },
    ],
  },
  { key: 'insuredName', label: '피보험자', width: 80 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'vehicleCategory', label: '차종', width: 60 },
  {
    key: '_vehicleSpec',
    label: '차량정보',
    children: [
      { key: 'modelYear', label: '연식', width: 50 },
      { key: 'cc', label: 'CC', width: 60 },
    ],
  },
  { key: 'finalPremium', label: '보험료', width: 90, align: 'right' as const },
  {
    key: '_agent',
    label: '대리점/설계사',
    children: [
      { key: 'collectionStoreName', label: '대리점', width: 80 },
      { key: 'collectionEmployeeName', label: '수금사원', width: 70 },
      { key: 'designEmployeeName', label: '설계사', width: 70 },
    ],
  },
  { key: 'etcMatter', label: '비고', width: 100 },
  { key: 'contractStatus', label: '상태', width: 60 },
];

export default function AutoContractRegister() {
  const [activeTab, setActiveTab] = useState<'일반사항' | '수납/배서'>('일반사항');
  const [data, setData] = useState<AutoContractView[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>(undefined);
  const [selectedRow, setSelectedRow] = useState<AutoContractView | null>(null);

  // ── 필터 상태 ──
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [vehicleNumber, setVehicleNumber] = useState('');
  const [vehicleCategory, setVehicleCategory] = useState('');
  const [contractNumberFilter, setContractNumberFilter] = useState('');

  // ── 상세 폼 상태 ──
  const [detail, setDetail] = useState<Partial<AutoContractMaster>>({});

  const fetchData = () => {
    autoApi
      .getContractViews({
        org: orgValues[3] || orgValues[2] || orgValues[1] || orgValues[0] || undefined,
        contractDateFrom: contractDateFrom || undefined,
        contractDateTo: contractDateTo || undefined,
        insuranceCompanyCode: insuranceCompanyCode || undefined,
        vehicleNumber: vehicleNumber || undefined,
        vehicleCategory: vehicleCategory || undefined,
        contractNumber: contractNumberFilter ? Number(contractNumberFilter) : undefined,
      })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : (res.data as any)?.content ?? [];
        setData(list);
        setTotalCount(list.length);
        setSelectedIndex(undefined);
        setSelectedRow(null);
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

  const handleNew = () => {
    setSelectedIndex(undefined);
    setSelectedRow(null);
    setDetail({});
  };

  const handleSave = () => {
    autoApi.registerContract(detail).then(() => {
      fetchData();
    });
  };

  const handleDelete = () => {};

  const setField = (key: string, value: string | number) => {
    setDetail((prev) => ({ ...prev, [key]: value }));
  };

  // ── 계약사항 FormTable ──
  const contractFields = [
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
        label: '이전계약사',
        value: (
          <FormInput
            value={detail.Contract || ''}
            onChange={(v) => setField('previousInsuranceCompany', v)}
            width={120}
          />
        ),
      },
      {
        label: '계약일자',
        value: (
          <FormDate
            value={detail.contractDate || ''}
            onChange={(v) => setField('contractDate', v)}
          />
        ),
      },
    ],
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
    ],
    [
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
    [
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
  ];

  // ── 계약자사항 FormTable ──
  const contractorFields = [
    [
      {
        label: '계약자명',
        value: (
          <FormInput
            value={detail.contractorName || ''}
            onChange={(v) => setField('contractorName', v)}
            width={120}
          />
        ),
      },
      {
        label: '주민번호',
        value: (
          <FormInput
            value={detail.contractorResidentNumber || ''}
            onChange={(v) => setField('contractorResidentNumber', v)}
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: 'HP',
        value: (
          <FormInput
            value={detail.contractorHP || ''}
            onChange={(v) => setField('contractorHP', v)}
            type="tel"
            width={140}
          />
        ),
      },
      {
        label: 'TEL',
        value: (
          <FormInput
            value={detail.contractorTEL || ''}
            onChange={(v) => setField('contractorTEL', v)}
            type="tel"
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: '메일주소',
        value: (
          <FormInput
            value={detail.contractor2 || ''}
            onChange={(v) => setField('contractor2', v)}
            type="email"
            width={200}
          />
        ),
      },
      {
        label: '은행/계좌',
        value: (
          <FormInput
            value={detail.contractorAccountNumber || ''}
            onChange={(v) => setField('contractorAccountNumber', v)}
            width={200}
          />
        ),
      },
    ],
    [
      {
        label: '주소',
        value: (
          <FormInput
            value={detail.contractor3 || ''}
            onChange={(v) => setField('contractor3', v)}
            width={300}
          />
        ),
        span: 3,
      },
    ],
  ];

  // ── 피보험자사항 FormTable ──
  const insuredFields = [
    [
      {
        label: '피보험자',
        value: (
          <FormInput
            value={detail.insuredName || ''}
            onChange={(v) => setField('insuredName', v)}
            width={120}
          />
        ),
      },
      {
        label: '피보험자번호',
        value: (
          <FormInput
            value={detail.insuredNumber || ''}
            onChange={(v) => setField('insuredNumber', v)}
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: 'HP',
        value: (
          <FormInput
            value={detail.insuredHP || ''}
            onChange={(v) => setField('insuredHP', v)}
            type="tel"
            width={140}
          />
        ),
      },
      {
        label: 'TEL',
        value: (
          <FormInput
            value={detail.insuredTEL || ''}
            onChange={(v) => setField('insuredTEL', v)}
            type="tel"
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: '주소',
        value: (
          <FormInput
            value={detail.insured2 || ''}
            onChange={(v) => setField('insured2', v)}
            width={300}
          />
        ),
        span: 3,
      },
    ],
  ];

  // ── 차량관련사항 FormTable ──
  const vehicleFields = [
    [
      {
        label: '차량구분',
        value: (
          <FormSelect
            value={detail.Category3 || ''}
            onChange={(v) => setField('vehicleCategory', v)}
            options={AUTO_VEHICLE_CATEGORY_OPTIONS}
            width={100}
          />
        ),
      },
      {
        label: '등급',
        value: (
          <FormInput
            value={detail.grade || ''}
            onChange={(v) => setField('grade', v)}
            width={80}
          />
        ),
      },
    ],
    [
      {
        label: 'CC',
        value: (
          <FormInput
            value={detail.cc || ''}
            onChange={(v) => setField('cc', v)}
            width={80}
          />
        ),
      },
      {
        label: '톤/탑승자수',
        value: (
          <FormInput
            value={detail.colUnnamed2 || ''}
            onChange={(v) => setField('tonPassengerCount', v)}
            width={80}
          />
        ),
      },
    ],
    [
      {
        label: '연식',
        value: (
          <FormInput
            value={detail.year || ''}
            onChange={(v) => setField('modelYear', v)}
            width={80}
          />
        ),
      },
      {
        label: '차종코드',
        value: (
          <FormInput
            value={detail.Code2 || ''}
            onChange={(v) => setField('vehicleModelCode', v)}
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
    [
      {
        label: '차량가액',
        value: (
          <FormInput
            value={detail.vehicleValue != null ? String(detail.vehicleValue) : ''}
            onChange={(v) => setField('vehicleValue', Number(v))}
            type="number"
            width={120}
          />
        ),
      },
      {
        label: '부속품가액',
        value: (
          <FormInput
            value={detail.colUnnamed4 != null ? String(detail.colUnnamed4) : ''}
            onChange={(v) => setField('accessoryValue', Number(v))}
            type="number"
            width={120}
          />
        ),
      },
    ],
  ];

  // ── 기타사항 FormTable ──
  const etcFields = [
    [
      {
        label: '기타사항',
        value: (
          <FormTextarea
            value={detail.etcMatter || ''}
            onChange={(v) => setField('etcMatter', v)}
            rows={3}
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
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <TextFilter
            label="접수번호"
            value={contractNumberFilter}
            onChange={setContractNumberFilter}
            width={100}
          />
          <DateRangeFilter
            label="기간"
            onStartDateChange={setContractDateFrom}
            onEndDateChange={setContractDateTo}
          />
          <SelectFilter
            label="보험사"
            value={insuranceCompanyCode}
            onChange={setInsuranceCompanyCode}
            options={ALL_INSURANCE_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <TextFilter
            label="차량번호"
            value={vehicleNumber}
            onChange={setVehicleNumber}
            width={120}
          />
          <SelectFilter
            label="차종구분"
            value={vehicleCategory}
            onChange={setVehicleCategory}
            options={AUTO_VEHICLE_CATEGORY_OPTIONS}
          />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={upperColumns}
        data={data}
        title="자동차 계약등록"
        totalCount={totalCount}
        onRowClick={handleRowClick}
        selectedIndex={selectedIndex}
      />

      <div className="card mt-3">
        <div className="card-header">
          <button
            type="button"
            className={`btn btn-sm ${activeTab === '일반사항' ? 'btn-primary' : 'btn-outline-secondary'}`}
            onClick={() => setActiveTab('일반사항')}
          >
            일반사항
          </button>
          <button
            type="button"
            className={`btn btn-sm ${activeTab === '수납/배서' ? 'btn-primary' : 'btn-outline-secondary'}`}
            onClick={() => setActiveTab('수납/배서')}
          >
            수납/배서
          </button>
        </div>
        <div className="card-body">
          {activeTab === '일반사항' && (
            <div className="form-stack">
              <FormTable title="계약사항" fields={contractFields} />
              <FormTable title="피보험자사항" fields={insuredFields} />
              <FormTable title="계약자사항" fields={contractorFields} />
              <FormTable title="차량관련사항" fields={vehicleFields} />
              <FormTable title="기타사항" fields={etcFields} />
            </div>
          )}

          {activeTab === '수납/배서' && (
            <div style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
              수납/배서 내용
            </div>
          )}

          <div className="page-actions-center">
            <button type="button" className="btn btn-primary" onClick={handleNew}>
              신규
            </button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>
              저장
            </button>
            <button type="button" className="btn btn-danger" onClick={handleDelete}>
              삭제
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
