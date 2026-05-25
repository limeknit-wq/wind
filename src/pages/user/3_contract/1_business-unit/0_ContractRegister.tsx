import { useState, useEffect } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import EmployeeSearchDialog, { type EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';
import ProductSearchDialog, { type ProductSearchResult } from '../../../../components/shared/ProductSearchDialog';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';
import {
  OrgFilter,
  InsurerFilter,
  DateRangeFilter,
  RadioFilter,
  SelectFilter,
  TextFilter,
  getStoreCode,
  getMonthRange,
} from '../../../../components/shared/FilterField';
import {
  FormInput,
  FormSelect,
  FormDate,
  FormSearchField,
} from '../../../../components/shared/FormField';
import { contractApi } from '../../../../api/3_contract';
import {
  CONTRACT_STATUS_OPTIONS,
  PAYMENT_CYCLE_OPTIONS,
} from '../../../../constants/options';
import { openAddressSearch, type AddressResult } from '../../../../utils/addressSearch';

const SUB_TABS = ['생보,손보', '일반'] as const;

const topColumns = [
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractor', label: '계약자명', width: 80 },
  { key: 'paidPremium', label: '납입보험료', width: 100 },
  { key: 'convertedPremium', label: '원수사환산P', width: 100 },
  { key: 'adjustedConvertedAmount', label: '환산P', width: 80 },
  { key: 'adjustedConvertedAmount2', label: '조정성적', width: 80 },
  { key: 'productCategory', label: '상품종류', width: 80 },
  { key: 'contractType', label: '계약구분', width: 70 },
  { key: 'contractStatus', label: '계약상태', width: 70 },
  { key: 'contractDetailStatus', label: '계약상세', width: 70 },
  { key: 'receiptStatus', label: '수납상태', width: 70 },
  { key: 'collectionEmployeeName', label: '수금사원', width: 80 },
  { key: 'recruitEmployeeName', label: '계약사원', width: 80 },
  { key: 'transferDate', label: '이체일', width: 70 },
  { key: 'paymentInstallment', label: '납입회차', width: 70 },
  { key: 'lastPayDate', label: '최종납일', width: 90 },
  { key: 'lastPaymentMonth', label: '최종월도', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'productName', label: '상품명', width: 200 },
  { key: 'insured', label: '피보험자', width: 80 },
  { key: 'contractRegistrationCategory', label: '수납등록', width: 70 },
  { key: 'insurance', label: '납기', width: 70 },
  { key: 'taxQualification', label: '세제적격', width: 70 },
];

const shareColumns = [
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'employeeCode', label: '사원코드', width: 100 },
  { key: 'employeeName', label: '사원명', width: 90 },
  { key: 'shareType', label: '공유구분', width: 80 },
  { key: 'shareRate', label: '공유율', width: 70 },
];

const paymentHistoryColumns = [
  { key: 'paymentInstallment', label: '납입회차', width: 70 },
  { key: 'paymentMonth', label: '최종월도', width: 90 },
  { key: 'premium', label: '납입보험료', width: 100 },
  { key: 'paymentDate', label: '영수일자', width: 100 },
  { key: 'collectionMethod', label: '수금방법', width: 80 },
];

export default function ContractRegister() {
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [startDate, setStartDate] = useState(() => getMonthRange(0).start);
  const [endDate, setEndDate] = useState(() => getMonthRange(0).end);
  const [contractType, setContractType] = useState('all');
  const [insuranceType, setInsuranceType] = useState('all');
  const [insuranceCompany, setInsuranceCompany] = useState('ISR101');
  const [contractStatus, setContractStatus] = useState('');
  const [paymentCycle, setPaymentCycle] = useState('');
  const [searchCondition, setSearchCondition] = useState('');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [selectedRowIndex, setSelectedRowIndex] = useState<number | undefined>(undefined);

  // Detail form states
  const [recruitEmployeeCode, setRecruitEmployeeCode] = useState('');
  const [recruitEmployeeName, setRecruitEmployeeName] = useState('');
  const [collectionEmployeeCode, setCollectionEmployeeCode] = useState('');
  const [collectionEmployeeName, setCollectionEmployeeName] = useState('');
  const [formContractorName, setFormContractorName] = useState('');
  const [formContractorBirth, setFormContractorBirth] = useState('');
  const [formContractorPhone, setFormContractorPhone] = useState('');
  const [formContractorAddress, setFormContractorAddress] = useState('');
  const [formInsuredName, setFormInsuredName] = useState('');
  const [formInsuredBirth, setFormInsuredBirth] = useState('');
  const [formInsuredPhone, setFormInsuredPhone] = useState('');
  const [formProductName, setFormProductName] = useState('');
  const [formProductCode, setFormProductCode] = useState('');
  const [formProductType, setFormProductType] = useState('');
  const [formInsuranceCompanyName, setFormInsuranceCompanyName] = useState('');
  const [formPolicyNumber, setFormPolicyNumber] = useState('');
  const [formContractDate, setFormContractDate] = useState('');
  const [formMonthlyPremium, setFormMonthlyPremium] = useState('');
  const [formConverted1st, setFormConverted1st] = useState('');
  const [formConverted2nd, setFormConverted2nd] = useState('');
  const [formConverted3rd, setFormConverted3rd] = useState('');
  const [formPaymentCycle, setFormPaymentCycle] = useState('');
  const [formCollectionMethod, setFormCollectionMethod] = useState('');
  const [formPaymentPeriod, setFormPaymentPeriod] = useState('');
  const [formContractStatus, setFormContractStatus] = useState('');
  const [formLastPaymentDate, setFormLastPaymentDate] = useState('');
  const [formInstallment, setFormInstallment] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [shareData, setShareData] = useState<any[]>([]);
  const [paymentData, setPaymentData] = useState<any[]>([]);

  // Employee search dialog state
  const [empDialogOpen, setEmpDialogOpen] = useState(false);
  const [empDialogTarget, setEmpDialogTarget] = useState<'recruit' | 'collection'>('recruit');

  // Share employee add dialog
  const [shareDialogOpen, setShareDialogOpen] = useState(false);
  const [shareSelectedRows, setShareSelectedRows] = useState<number[]>([]);

  // Product search dialog
  const [productDialogOpen, setProductDialogOpen] = useState(false);

  const resetForm = () => {
    setSelectedRowIndex(undefined);
    setRecruitEmployeeCode('');
    setRecruitEmployeeName('');
    setCollectionEmployeeCode('');
    setCollectionEmployeeName('');
    setFormContractorName('');
    setFormContractorBirth('');
    setFormContractorPhone('');
    setFormContractorAddress('');
    setFormInsuredName('');
    setFormInsuredBirth('');
    setFormInsuredPhone('');
    setFormProductName('');
    setFormProductCode('');
    setFormProductType('');
    setFormInsuranceCompanyName('');
    setFormPolicyNumber('');
    setFormContractDate('');
    setFormMonthlyPremium('');
    setFormConverted1st('');
    setFormConverted2nd('');
    setFormConverted3rd('');
    setFormPaymentCycle('');
    setFormCollectionMethod('');
    setFormPaymentPeriod('');
    setFormContractStatus('');
    setFormLastPaymentDate('');
    setFormInstallment('');
    setShareData([]);
    setPaymentData([]);
  };

  const fetchData = () => {
    const searchParams: Record<string, string | undefined> = {};
    if (searchKeyword && searchCondition) {
      searchParams[searchCondition] = searchKeyword;
    }

    contractApi.getContractsGa({
      storeCode: getStoreCode(orgValues),
      partnerCompany: insuranceCompany || undefined,
      insuranceTypeCode: insuranceType !== 'all' ? insuranceType : undefined,
      contractDateFrom: startDate || undefined,
      contractDateTo: endDate || undefined,
      contractStatus: contractStatus || undefined,
      contractType: contractType !== 'all' ? contractType : undefined,
      paymentMethod: paymentCycle || undefined,
      contractor: searchParams.contractor,
      insured: searchParams.insured,
      policyNumber: searchParams.policyNumber,
      collectionEmployeeCode: searchParams.collectionEmployeeCode,
      recruitEmployeeCode: searchParams.recruitEmployeeCode,
      contractorPhone: searchParams.contractorPhone,
      birthDate: searchParams.birthDate,
      productName: searchParams.productName,
      productCode: searchParams.productCode,
      recruitEmployeeName: searchParams.recruitEmployeeName,
      collectionEmployeeName: searchParams.collectionEmployeeName,
    }).then((res) => {
      setData(res.data?.content ?? []);
      setTotalCount(res.data?.totalElements ?? 0);
    }).catch((err) => {
      console.error('계약등록 조회 실패:', err);
      setData([]);
      setTotalCount(0);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleNew = () => {
    resetForm();
  };

  const handleSave = () => {
    // TODO: Save logic
  };

  const handleDelete = () => {
    if (selectedRowIndex == null) {
      alert('삭제할 계약을 선택하세요.');
      return;
    }
    if (!confirm('선택한 계약을 삭제하시겠습니까?')) return;
    // TODO: Delete API call
  };

  // Employee search dialog handlers
  const openRecruitSearch = () => {
    setEmpDialogTarget('recruit');
    setEmpDialogOpen(true);
  };

  const openCollectionSearch = () => {
    setEmpDialogTarget('collection');
    setEmpDialogOpen(true);
  };

  const handleEmployeeSelect = (emp: EmployeeSearchResult) => {
    if (empDialogTarget === 'recruit') {
      setRecruitEmployeeCode(emp.employeeCode);
      setRecruitEmployeeName(emp.employeeName);
    } else {
      setCollectionEmployeeCode(emp.employeeCode);
      setCollectionEmployeeName(emp.employeeName);
    }
  };

  // Share employee handlers
  const handleAddShare = () => {
    setShareDialogOpen(true);
  };

  const handleShareEmployeeSelect = (emp: EmployeeSearchResult) => {
    setShareData((prev) => [
      ...prev,
      {
        policyNumber: selectedRow?.policyNumber ?? '',
        employeeCode: emp.employeeCode,
        employeeName: emp.employeeName,
        shareType: '',
        shareRate: '',
      },
    ]);
  };

  const handleDeleteShare = () => {
    if (shareSelectedRows.length === 0) {
      alert('삭제할 공유사원을 선택하세요.');
      return;
    }
    const toRemove = new Set(shareSelectedRows);
    setShareData((prev) => prev.filter((_, i) => !toRemove.has(i)));
    setShareSelectedRows([]);
  };

  // Product search handler — 상품선택 시 상품종류/보험사명/상품코드 자동입력
  const handleProductSelect = (p: ProductSearchResult) => {
    setFormProductName(p.productName);
    setFormProductCode(p.productCode);
    setFormProductType(p.productType || '');
    setFormInsuranceCompanyName(INSURANCE_NAME_MAP[p.partnerCompanyCode] || p.partnerCompanyCode || '');
  };

  // Address search handler (다음 우편번호 API)
  const handleAddressSearch = () => {
    openAddressSearch((result: AddressResult) => {
      setFormContractorAddress(result.address);
    });
  };

  const selectedRow = selectedRowIndex != null ? data[selectedRowIndex] : null;

  useEffect(() => {
    if (selectedRow) {
      const contractCode = selectedRow.contractCode;
      const insuranceCompanyCode = selectedRow.partnerCompany ?? selectedRow.insuranceCompanyCode;
      const policyNumber = selectedRow.policyNumber;

      if (contractCode) {
        contractApi.getSharesByContractCode(contractCode).then((res) => {
          setShareData(res.data?.content ?? []);
        });
      } else {
        setShareData([]);
      }

      if (insuranceCompanyCode && policyNumber) {
        contractApi.getPaymentHistory({ insuranceCompanyCode, policyNumber }).then((res) => {
          setPaymentData(res.data?.content ?? []);
        });
      } else {
        setPaymentData([]);
      }

      // Populate form fields from selected row
      setRecruitEmployeeCode(selectedRow.recruitEmployeeCode ?? '');
      setRecruitEmployeeName(selectedRow.recruitEmployeeName ?? '');
      setCollectionEmployeeCode(selectedRow.collectionEmployeeCode ?? '');
      setCollectionEmployeeName(selectedRow.collectionEmployeeName ?? '');
    } else {
      setShareData([]);
      setPaymentData([]);
    }
  }, [selectedRowIndex]);

  const detailContractorFields = [
    [
      {
        label: '모집사원',
        required: true,
        value: (
          <FormSearchField
            codeValue={selectedRow?.recruitEmployeeCode ?? recruitEmployeeCode}
            onCodeChange={setRecruitEmployeeCode}
            nameValue={selectedRow?.recruitEmployeeName ?? recruitEmployeeName}
            onSearch={openRecruitSearch}
            codeWidth={100}
            nameWidth={120}
          />
        ),
      },
      {
        label: '수금사원',
        required: true,
        value: (
          <FormSearchField
            codeValue={selectedRow?.collectionEmployeeCode ?? collectionEmployeeCode}
            onCodeChange={setCollectionEmployeeCode}
            nameValue={selectedRow?.collectionEmployeeName ?? collectionEmployeeName}
            onSearch={openCollectionSearch}
            codeWidth={100}
            nameWidth={120}
          />
        ),
      },
    ],
    [
      {
        label: '계약자',
        required: true,
        value: (
          <div className="flex-row">
            <FormSelect
              value={selectedRow?.contractorType ?? ''}
              options={[
                { label: '내국인', value: '내국인' },
                { label: '외국인', value: '외국인' },
              ]}
              width={80}
              disabled
            />
            <FormInput value={selectedRow?.contractor ?? formContractorName} onChange={setFormContractorName} width={120} />
          </div>
        ),
      },
      {
        label: '피보험자',
        required: true,
        value: (
          <div className="flex-row">
            <FormSelect
              value={selectedRow?.insuredCategory ?? ''}
              options={[
                { label: '내국인', value: '내국인' },
                { label: '외국인', value: '외국인' },
              ]}
              width={80}
              disabled
            />
            <FormInput value={selectedRow?.insured ?? formInsuredName} onChange={setFormInsuredName} width={120} />
          </div>
        ),
      },
    ],
    [
      { label: '계약자 생년월일', value: <FormInput value={selectedRow?.contractorResidentNumber ?? formContractorBirth} onChange={setFormContractorBirth} width={140} placeholder="YYYYMMDD" /> },
      { label: '피보험자 생년월일', value: <FormInput value={selectedRow?.insuredResidentNumber ?? formInsuredBirth} onChange={setFormInsuredBirth} width={140} placeholder="YYYYMMDD" /> },
    ],
    [
      { label: '계약자 휴대폰', value: <FormInput value={selectedRow?.contractorMobilePhone ?? formContractorPhone} onChange={setFormContractorPhone} width={140} /> },
      { label: '피보험자 휴대폰', value: <FormInput value={selectedRow?.insuredMobile ?? formInsuredPhone} onChange={setFormInsuredPhone} width={140} /> },
    ],
    [
      {
        label: '계약자 주소',
        value: (
          <FormSearchField
            codeValue={selectedRow?.contractorAddress1 ?? formContractorAddress}
            onCodeChange={setFormContractorAddress}
            onSearch={handleAddressSearch}
            codeWidth={300}
            showName={false}
            placeholder="주소 검색"
          />
        ),
        span: 3,
      },
    ],
    [
      { label: '피보험자 주소', value: <FormInput value={selectedRow?.insuredAddress ?? ''} width={300} readOnly />, span: 3 },
    ],
    [
      { label: '계약자 전화번호', value: <FormInput value={selectedRow?.contractorPhone ?? ''} width={140} readOnly /> },
      { label: '피보험자 전화번호', value: <FormInput value={selectedRow?.insuredPhone ?? ''} width={140} readOnly /> },
    ],
  ];

  const detailContractFields = [
    [
      {
        label: '상품명',
        required: true,
        value: (
          <div className="flex-row">
            <FormInput value={selectedRow?.insuranceTypeCode === '1' ? '생보' : selectedRow?.insuranceTypeCode === '2' ? '손보' : selectedRow?.insuranceTypeCode ?? ''} width={60} readOnly />
            <FormInput value={selectedRow?.insuranceCompanyName ?? formInsuranceCompanyName} width={100} readOnly />
            <FormSearchField
              codeValue={selectedRow?.productName ?? formProductName}
              onCodeChange={setFormProductName}
              onSearch={() => setProductDialogOpen(true)}
              codeWidth={200}
              showName={false}
              placeholder="상품명 검색"
            />
          </div>
        ),
        span: 3,
      },
      { label: '상품종류', value: <FormInput value={selectedRow?.productCategory ?? formProductType} width={100} readOnly /> },
    ],
    [
      {
        label: '계약구분',
        value: <FormInput value={selectedRow?.contractType ?? ''} width={80} readOnly />,
      },
      { label: '상품코드', value: <FormInput value={selectedRow?.productCode ?? formProductCode} width={120} readOnly /> },
    ],
    [
      { label: '증권번호', required: true, value: <FormInput value={selectedRow?.policyNumber ?? formPolicyNumber} onChange={setFormPolicyNumber} width={140} /> },
      { label: '계약일자', required: true, value: <FormDate value={selectedRow?.contractDate ?? formContractDate} onChange={setFormContractDate} /> },
      {
        label: '보험기간',
        required: true,
        value: (
          <div className="flex-row">
            <FormInput value={selectedRow?.dateValue ?? ''} width={100} readOnly placeholder="시작일" />
            <span>~</span>
            <FormInput value={selectedRow?.maturityDate ?? ''} width={100} readOnly placeholder="만기일" />
          </div>
        ),
      },
    ],
    [
      { label: '보험료(원)', required: true, value: <FormInput value={selectedRow?.paidPremium ?? formMonthlyPremium} onChange={setFormMonthlyPremium} width={120} /> },
      { label: '환산1차', value: <FormInput value={selectedRow?.convertedPremium ?? formConverted1st} onChange={setFormConverted1st} width={100} /> },
      { label: '환산2차', value: <FormInput value={selectedRow?.convertedPremium2 ?? formConverted2nd} onChange={setFormConverted2nd} width={100} /> },
      { label: '환산3차', value: <FormInput value={selectedRow?.convertedPremium3 ?? formConverted3rd} onChange={setFormConverted3rd} width={100} /> },
    ],
    [
      {
        label: '납입방법',
        value: (
          <FormSelect
            value={selectedRow?.paymentMethod ?? formPaymentCycle}
            onChange={setFormPaymentCycle}
            options={['', '월납', '2월납', '3월납', '6월납', '연납', '일시납']}
            width={120}
          />
        ),
      },
      { label: '실납입금액', value: <FormInput value={selectedRow?.amount ?? ''} width={120} readOnly /> },
      { label: '효율성적', value: <FormInput value={selectedRow?.adjustedConvertedAmount ?? ''} width={100} readOnly /> },
    ],
    [
      {
        label: '수금방법',
        required: true,
        value: (
          <FormSelect
            value={selectedRow?.collectionMethod ?? formCollectionMethod}
            onChange={setFormCollectionMethod}
            options={['', '자동이체', '카드', '방문수금', '가상계좌']}
            width={120}
          />
        ),
      },
      { label: '납입기간', required: true, value: <FormInput value={selectedRow?.insurance ?? formPaymentPeriod} onChange={setFormPaymentPeriod} width={100} /> },
      { label: '납입구분', value: <FormInput value={selectedRow?.paymentCategory ?? ''} width={80} readOnly /> },
      { label: '보험만기구분', value: <FormInput value={selectedRow?.insuranceCategory ?? ''} width={80} readOnly /> },
    ],
    [
      { label: '초회납일', value: <FormInput value={selectedRow?.dateValue ?? ''} width={100} readOnly /> },
    ],
    [
      {
        label: '계약상태',
        required: true,
        value: (
          <div className="flex-row">
            <FormSelect
              value={selectedRow?.contractStatus ?? formContractStatus}
              onChange={setFormContractStatus}
              options={CONTRACT_STATUS_OPTIONS.map(o => o.value ? { label: o.label, value: o.value } : o.label)}
              width={120}
            />
            <FormInput value={selectedRow?.contractDetailStatus ?? ''} width={100} readOnly />
          </div>
        ),
      },
      { label: '최종납월', value: <FormInput value={selectedRow?.lastPaymentMonth ?? ''} width={100} readOnly /> },
      { label: '회차', value: <FormInput value={selectedRow?.paymentInstallment ?? formInstallment} onChange={setFormInstallment} width={80} /> },
      { label: '최종납일', value: <FormDate value={selectedRow?.lastPayDate ?? formLastPaymentDate} onChange={setFormLastPaymentDate} /> },
    ],
    [
      { label: '상태변경일자', value: <FormInput value={selectedRow?.statusChangeDate ?? ''} width={100} readOnly /> },
      { label: '이관계약', value: <FormInput value={selectedRow?.transferContract ?? ''} width={100} readOnly /> },
    ],
    [
      { label: '비고', value: <FormInput value={selectedRow?.remarks ?? ''} width={400} readOnly />, span: 3 },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        showExcel
        showCsv
        extraButtons={
          <>
            <button type="button" className="btn btn-outline-primary" onClick={handleNew}>
              신규
            </button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>
              저장
            </button>
            <button type="button" className="btn btn-danger" onClick={handleDelete}>
              삭제
            </button>
          </>
        }
      >
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter
            label="조회기간"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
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
              { label: '장기', value: '장기' },
              { label: '일반', value: '일반' },
            ]}
          />
          <InsurerFilter mode="contract" typeValue={insuranceType} companyValue={insuranceCompany} onTypeChange={setInsuranceType} onCompanyChange={setInsuranceCompany} />
          <SelectFilter
            label="계약상태"
            value={contractStatus}
            onChange={setContractStatus}
            options={CONTRACT_STATUS_OPTIONS}
          />
          <SelectFilter
            label="납입방법"
            value={paymentCycle}
            onChange={setPaymentCycle}
            options={PAYMENT_CYCLE_OPTIONS}
          />
        </FilterRow>
        <FilterRow>
          <SelectFilter
            label="검색조건"
            value={searchCondition}
            onChange={setSearchCondition}
            options={[
              { label: '전체', value: '' },
              { label: '증권번호', value: 'policyNumber' },
              { label: '계약자명', value: 'contractor' },
              { label: '수금사원코드', value: 'collectionEmployeeCode' },
              { label: '수금사원명', value: 'collectionEmployeeName' },
              { label: '모집사원코드', value: 'recruitEmployeeCode' },
              { label: '모집사원명', value: 'recruitEmployeeName' },
              { label: '피보험자명', value: 'insured' },
              { label: '생년월일', value: 'birthDate' },
              { label: '휴대폰', value: 'contractorPhone' },
              { label: '상품명', value: 'productName' },
              { label: '상품코드', value: 'productCode' },
            ]}
          />
          <TextFilter
            label=""
            value={searchKeyword}
            onChange={setSearchKeyword}
            placeholder="검색어 입력"
          />
        </FilterRow>
      </FilterArea>

      {/* Top DataTable: contract list */}
      <div style={{ flex: 'none' }}>
        <BasicTable
          columns={topColumns}
          data={data}
          totalCount={totalCount}
          title="계약목록"
          pageSize={10}
          onRowClick={(_, index) => setSelectedRowIndex(index)}
          selectedIndex={selectedRowIndex}
          footerData={{
            contractDate: `${data.length}`,
            insuranceCompanyName: '건',
            paidPremium: data.reduce((sum, r) => sum + (Number(r.paidPremium) || 0), 0),
            convertedPremium: data.reduce((sum, r) => sum + (Number(r.convertedPremium) || 0), 0),
            adjustedConvertedAmount: 0,
            adjustedConvertedAmount2: 0,
          }}
        />
      </div>

      {/* Sub-tabs */}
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

      <div className="form-stack">
        <FormTable title="계약자 / 피보험자 정보" fields={detailContractorFields} />
        <FormTable title="계약 정보" fields={detailContractFields} />

        <BasicTable
          columns={shareColumns}
          data={shareData}
          totalCount={shareData.length}
          title="공유사원"
          selectable
          selectedRows={shareSelectedRows}
          onSelectedRowsChange={setShareSelectedRows}
          showRowActions
          onAddRow={handleAddShare}
          onDeleteRows={() => handleDeleteShare()}
        />

        <BasicTable
          columns={paymentHistoryColumns}
          data={paymentData}
          totalCount={paymentData.length}
          title="수납이력(본사관리)"
        />
      </div>

      {/* 사원검색 다이얼로그 (모집/수금) */}
      <EmployeeSearchDialog
        open={empDialogOpen}
        onClose={() => setEmpDialogOpen(false)}
        onSelect={handleEmployeeSelect}
        title={empDialogTarget === 'recruit' ? '모집사원 검색' : '수금사원 검색'}
      />

      {/* 공유사원 추가용 다이얼로그 */}
      <EmployeeSearchDialog
        open={shareDialogOpen}
        onClose={() => setShareDialogOpen(false)}
        onSelect={handleShareEmployeeSelect}
        title="공유사원 검색"
      />

      {/* 상품검색 다이얼로그 */}
      <ProductSearchDialog
        open={productDialogOpen}
        onClose={() => setProductDialogOpen(false)}
        onSelect={handleProductSelect}
        defaultInsuranceCode={selectedRow?.partnerCompany ?? selectedRow?.insuranceCompanyCode}
      />
    </div>
  );
}
