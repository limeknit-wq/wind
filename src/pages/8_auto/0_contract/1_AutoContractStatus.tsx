import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import OrgTree from '../../../components/shared/OrgTree';
import {
  DateRangeFilter,
  SelectFilter,
  TextFilter,
} from '../../../components/shared/FilterField';
import {
  FormInput,
  FormSelect,
  FormDate,
} from '../../../components/shared/FormField';
import { autoApi } from '../../../api/8_auto';
import { orgStore, useOrgTree } from '../../../store/orgStore';
import type { AutoContractView, AutoContractMaster } from '../../../types';
import type { OrgTreeNode } from '../../../store/orgStore';
import {
  ALL_INSURANCE_OPTIONS,
  AUTO_CONTRACT_STATUS_OPTIONS,
  AUTO_RECEPTION_TYPE_OPTIONS,
  AUTO_INSURANCE_TYPE_OPTIONS,
  AUTO_VEHICLE_CATEGORY_OPTIONS,
  PAYMENT_CYCLE_OPTIONS,
} from '../../../constants/options';

// ── 접수현황 테이블 컬럼 (넓은 테이블, 스크린샷 기반) ──
const columns = [
  { key: '_seq', label: '순번', width: 40 },
  { key: 'contractNumber', label: '등록번호', width: 70 },
  {
    key: '_dates',
    label: '일자',
    children: [
      { key: 'contractDate', label: '등록일자', width: 90 },
      { key: 'insuranceStartDate', label: '보험시기', width: 90 },
      { key: 'insuranceEndDate', label: '보험만기', width: 90 },
    ],
  },
  {
    key: '_insuranceInfo',
    label: '보험정보',
    children: [
      { key: 'insuranceCompanyCode', label: '보험사', width: 70 },
      { key: 'policyNumber', label: '증권번호', width: 120 },
      { key: 'insurance', label: '보험종목', width: 70 },
      { key: 'insuranceType', label: '구분', width: 55 },
    ],
  },
  { key: 'paymentMethod', label: '납입방법', width: 60 },
  {
    key: '_insured',
    label: '피보험자',
    children: [
      { key: 'insuredName', label: '피보험자명', width: 80 },
      { key: 'vehicleNumber', label: '차량번호', width: 100 },
    ],
  },
  {
    key: '_vehicle',
    label: '차량정보',
    children: [
      { key: 'vehicleName', label: '차량명', width: 100 },
      { key: 'vehicleCategory', label: '차종', width: 50 },
      { key: 'modelYear', label: '연식', width: 50 },
      { key: 'cc', label: 'CC', width: 50 },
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
    key: '_collection',
    label: '수금',
    children: [
      { key: 'collectionStoreName', label: '대리점', width: 80 },
      { key: 'collectionEmployeeName', label: '수금사원', width: 70 },
    ],
  },
  {
    key: '_design',
    label: '설계',
    children: [
      { key: 'designStoreName', label: '대리점', width: 80 },
      { key: 'designEmployeeName', label: '설계사', width: 70 },
    ],
  },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'previousInsuranceCompany', label: '이전보험사', width: 80 },
  { key: 'etcMatter', label: '비고', width: 100 },
  { key: 'contractStatus', label: '상태', width: 55 },
];

export default function AutoContractStatus() {
  const orgTree = useOrgTree();
  const [data, setData] = useState<(AutoContractView & { _seq: number })[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>(undefined);
  const [selectedRow, setSelectedRow] = useState<AutoContractView | null>(null);
  const [activeTab, setActiveTab] = useState<'접수MAP' | '이상물건'>('접수MAP');

  // ── 트리 선택 상태 ──
  const [selectedOrgCode, setSelectedOrgCode] = useState('');

  // ── 필터 상태 ──
  const [receptionType, setReceptionType] = useState('');
  const [contractDateFrom, setContractDateFrom] = useState('');
  const [contractDateTo, setContractDateTo] = useState('');
  const [contractNumberFilter, setContractNumberFilter] = useState('');
  const [insuranceCompanyCode, setInsuranceCompanyCode] = useState('');
  const [status, setStatus] = useState('');
  const [vehicleNumber, setVehicleNumber] = useState('');
  const [contractor, setContractor] = useState('');

  // ── 상세 폼 상태 ──
  const [detail, setDetail] = useState<Partial<AutoContractMaster>>({});

  useEffect(() => {
    orgStore.fetch();
  }, []);

  const fetchData = () => {
    autoApi
      .getContractViews({
        org: selectedOrgCode || undefined,
        contractDateFrom: contractDateFrom || undefined,
        contractDateTo: contractDateTo || undefined,
        insuranceCompanyCode: insuranceCompanyCode || undefined,
        insuranceType: receptionType || undefined,
        status: status || undefined,
        vehicleNumber: vehicleNumber || undefined,
        contractor: contractor || undefined,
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

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrgCode(node.storeCode);
  };

  const handleRowClick = (row: AutoContractView, index: number) => {
    setSelectedIndex(index);
    setSelectedRow(row);
    if (row.contractNumber) {
      autoApi.getContract(row.contractNumber).then((res) => {
        setDetail(res.data || {});
      });
    }
  };

  // ── 접수MAP FormTable: 기본정보 ──
  const mapBasicFields = [
    [
      {
        label: '접수번호',
        value: <FormInput value={detail.contractNumber != null ? String(detail.contractNumber) : ''} readOnly width={100} />,
      },
      {
        label: '보험사',
        value: (
          <FormSelect
            value={detail.insuranceCompanyCode || ''}
            options={ALL_INSURANCE_OPTIONS}
            disabled
            width={140}
          />
        ),
      },
    ],
    [
      {
        label: '증권번호',
        value: <FormInput value={detail.policyNumber || ''} readOnly width={160} />,
      },
      {
        label: '보험종목',
        value: (
          <FormSelect
            value={detail.insuranceType || ''}
            options={AUTO_INSURANCE_TYPE_OPTIONS}
            disabled
            width={120}
          />
        ),
      },
    ],
    [
      {
        label: '계약일자',
        value: <FormDate value={detail.contractDate || ''} disabled />,
      },
      {
        label: '계약상태',
        value: (
          <FormSelect
            value={detail.contractStatus || ''}
            options={AUTO_CONTRACT_STATUS_OPTIONS}
            disabled
            width={100}
          />
        ),
      },
    ],
    [
      {
        label: '보험시기',
        value: <FormDate value={detail.insuranceStartDate || ''} disabled />,
      },
      {
        label: '보험만기',
        value: <FormDate value={detail.insuranceEndDate || ''} disabled />,
      },
    ],
  ];

  // ── 접수MAP FormTable: 보험료/납입 ──
  const mapPremiumFields = [
    [
      {
        label: '초회보험료',
        value: <FormInput value={detail.firstPremium != null ? String(detail.firstPremium) : ''} readOnly type="number" width={120} />,
      },
      {
        label: '최종보험료',
        value: <FormInput value={detail.Premium != null ? String(detail.Premium) : ''} readOnly type="number" width={120} />,
      },
    ],
    [
      {
        label: '납입방법',
        value: (
          <FormSelect
            value={detail.paymentMethod || ''}
            options={PAYMENT_CYCLE_OPTIONS}
            disabled
            width={100}
          />
        ),
      },
      {
        label: '분납횟수',
        value: <FormInput value={detail.paymentInstallment != null ? String(detail.paymentInstallment) : ''} readOnly type="number" width={80} />,
      },
    ],
    [
      {
        label: '이전보험사',
        value: <FormInput value={detail.Contract || ''} readOnly width={120} />,
      },
      {
        label: '이전보험료',
        value: <FormInput value={detail.premium != null ? String(detail.premium) : ''} readOnly type="number" width={120} />,
      },
    ],
  ];

  // ── 접수MAP FormTable: 담보내역 ──
  const mapCoverageFields = [
    [
      {
        label: '대인배상II',
        value: <FormInput value={detail.personalInjury2 || ''} readOnly width={120} />,
      },
      {
        label: '대물배상',
        value: <FormInput value={detail.propertyDamage || ''} readOnly width={120} />,
      },
    ],
    [
      {
        label: '자기신체',
        value: <FormInput value={detail.ownInjury || ''} readOnly width={120} />,
      },
      {
        label: '무보험',
        value: <FormInput value={detail.uninsured || ''} readOnly width={120} />,
      },
    ],
    [
      {
        label: '자기차량',
        value: <FormInput value={detail.ownVehicle || ''} readOnly width={120} />,
      },
      {
        label: '긴급출동',
        value: <FormInput value={detail.colUnnamed6 || ''} readOnly width={120} />,
      },
    ],
  ];

  // ── 접수MAP FormTable: 차량정보 ──
  const mapVehicleFields = [
    [
      {
        label: '차량번호',
        value: <FormInput value={detail.vehicleNumber || ''} readOnly width={120} />,
      },
      {
        label: '차종구분',
        value: (
          <FormSelect
            value={detail.Category3 || ''}
            options={AUTO_VEHICLE_CATEGORY_OPTIONS}
            disabled
            width={100}
          />
        ),
      },
    ],
    [
      {
        label: '차량명',
        value: <FormInput value={detail.vehicleName || ''} readOnly width={200} />,
        span: 3,
      },
    ],
    [
      {
        label: '연식',
        value: <FormInput value={detail.year || ''} readOnly width={80} />,
      },
      {
        label: 'CC',
        value: <FormInput value={detail.cc || ''} readOnly width={80} />,
      },
    ],
    [
      {
        label: '등급',
        value: <FormInput value={detail.grade || ''} readOnly width={80} />,
      },
      {
        label: '차량가액',
        value: <FormInput value={detail.vehicleValue != null ? String(detail.vehicleValue) : ''} readOnly type="number" width={120} />,
      },
    ],
  ];

  // ── 접수MAP FormTable: 인적사항 ──
  const mapPersonFields = [
    [
      {
        label: '피보험자',
        value: <FormInput value={detail.insuredName || ''} readOnly width={120} />,
      },
      {
        label: '피보험자번호',
        value: <FormInput value={detail.insuredNumber || ''} readOnly width={140} />,
      },
    ],
    [
      {
        label: '피보험자HP',
        value: <FormInput value={detail.insuredHP || ''} readOnly width={140} />,
      },
      {
        label: '피보험자TEL',
        value: <FormInput value={detail.insuredTEL || ''} readOnly width={140} />,
      },
    ],
    [
      {
        label: '계약자',
        value: <FormInput value={detail.contractorName || ''} readOnly width={120} />,
      },
      {
        label: '주민번호',
        value: <FormInput value={detail.contractorResidentNumber || ''} readOnly width={140} />,
      },
    ],
    [
      {
        label: '계약자HP',
        value: <FormInput value={detail.contractorHP || ''} readOnly width={140} />,
      },
      {
        label: '계약자TEL',
        value: <FormInput value={detail.contractorTEL || ''} readOnly width={140} />,
      },
    ],
  ];

  return (
    <div className="page-content">
      <div className="split-layout">
        {/* 좌측: 조직 트리 */}
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
            selectedCode={selectedOrgCode}
            onSelect={handleOrgSelect}
          />
        </div>

        {/* 우측: 필터 + 테이블 + 상세 */}
        <div className="split-right">
          <FilterArea onSearch={handleSearch} showExcel showCsv>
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
              <TextFilter
                label="접수번호"
                value={contractNumberFilter}
                onChange={setContractNumberFilter}
                width={100}
              />
              <SelectFilter
                label="보험사"
                value={insuranceCompanyCode}
                onChange={setInsuranceCompanyCode}
                options={ALL_INSURANCE_OPTIONS}
              />
              <SelectFilter
                label="상태"
                value={status}
                onChange={setStatus}
                options={AUTO_CONTRACT_STATUS_OPTIONS}
              />
              <TextFilter
                label="차량번호"
                value={vehicleNumber}
                onChange={setVehicleNumber}
                width={100}
              />
              <TextFilter
                label="계약자"
                value={contractor}
                onChange={setContractor}
                width={100}
              />
            </FilterRow>
          </FilterArea>

          <DataTable
            columns={columns}
            data={data}
            title="자동차 접수현황"
            totalCount={totalCount}
            onRowClick={handleRowClick}
            selectedIndex={selectedIndex}
          />

          {/* 선택된 행이 있을 때 상세 영역 표시 */}
          {selectedRow && (
            <div className="card mt-3">
              <div className="card-header">
                <button
                  type="button"
                  className={`btn btn-sm${activeTab === '접수MAP' ? ' btn-primary' : ''}`}
                  onClick={() => setActiveTab('접수MAP')}
                >
                  접수 MAP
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
                {activeTab === '접수MAP' && (
                  <div className="form-stack">
                    <FormTable title="기본정보" fields={mapBasicFields} />
                    <FormTable title="보험료/납입" fields={mapPremiumFields} />
                    <FormTable title="담보내역" fields={mapCoverageFields} />
                    <FormTable title="차량정보" fields={mapVehicleFields} />
                    <FormTable title="인적사항" fields={mapPersonFields} />
                  </div>
                )}

                {activeTab === '이상물건' && (
                  <div style={{ textAlign: 'center', padding: 40, color: 'var(--text-muted)' }}>
                    이상물건 내역이 없습니다.
                  </div>
                )}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
