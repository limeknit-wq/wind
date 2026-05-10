
import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import {
  OrgFilter, MonthFilter, RadioFilter, SelectFilter, getStoreCode,
} from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';
import { ALL_INSURANCE_OPTIONS, LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';

const INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '생보', value: '생보' },
  { label: '손보', value: '손보' },
];

const columns = [
  // 모집사원정보
  { key: 'recruitEmployeeCode', label: '모집사원코드', width: 85 },
  { key: 'recruitEmployeeName', label: '모집사원명', width: 75 },
  { key: 'recruitHeadquartersName', label: '모집사업단명', width: 90 },
  { key: 'recruitBranchName', label: '모집본부명', width: 85 },
  { key: 'recruitSubBranchName', label: '모집지점명', width: 85 },
  { key: 'recruitCenterName', label: '모집센터(팀)명', width: 95 },
  { key: 'recruitTeamName', label: '모집팀명', width: 75 },
  // 계약 정보
  { key: 'policyNumber', label: '증권번호', width: 115 },
  { key: 'productInsuranceType', label: '상품구분', width: 65 },
  { key: 'productName', label: '상품명', width: 140 },
  { key: 'contractDate', label: '계약일자', width: 75 },
  { key: 'partnerCompany', label: '보험사명', width: 85 },
  { key: 'contractor', label: '계약자', width: 70 },
  { key: 'paymentCycle', label: '납입방법', width: 60 },
  { key: 'installment', label: '납입회차', width: 60, align: 'right' as const },
  { key: 'contractType', label: '계약구분', width: 60 },
  { key: 'vehicleNumber', label: '차량번호', width: 80 },
  { key: 'detailType', label: '상세구분', width: 65 },
  { key: 'lastPaymentDate', label: '최종납입일', width: 80 },
  { key: 'contractStatus', label: '상태', width: 50 },
  { key: 'paidPremium', label: '보험료', width: 85, align: 'right' as const },
  { key: 'convertedPremium', label: '환산보험료', width: 85, align: 'right' as const },
  { key: 'oaConverted', label: 'OA환산', width: 75, align: 'right' as const },
  { key: 'recruitCommission', label: '모집수수료', width: 80, align: 'right' as const },
  { key: 'oaCommission', label: 'OA수수료', width: 75, align: 'right' as const },
  { key: 'contractManagementCommission', label: '계약관리수수료', width: 100, align: 'right' as const },
  { key: 'refundCommission', label: '환수수수료', width: 80, align: 'right' as const },
  { key: 'etcCommission', label: '기타수수료', width: 75, align: 'right' as const },
  { key: 'commissionTotal', label: '수수료총액', width: 85, align: 'right' as const },
  { key: 'totalExcludeOa', label: '총액(OA제외)', width: 90, align: 'right' as const },
  { key: 'collectionCommission', label: '수금수수료', width: 80, align: 'right' as const },
  { key: 'autoProportional', label: '자동차비례', width: 80, align: 'right' as const },
  { key: 'autoPerformance', label: '자동차성과', width: 80, align: 'right' as const },
  { key: 'affiliateType', label: '제휴사구분', width: 75 },
  { key: 'insuranceCategory', label: '보종', width: 60 },
  // 수금사원정보
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 85 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 75 },
  { key: 'collectionHeadquartersName', label: '수금사업단명', width: 90 },
  { key: 'collectionBranchName', label: '수금본부명', width: 85 },
  { key: 'collectionSubBranchName', label: '수금지점명', width: 85 },
  { key: 'collectionCenterName', label: '수금센터(팀)명', width: 95 },
  { key: 'collectionTeamName', label: '수금팀명', width: 75 },
];

export default function ListCollection() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [performanceMonth, setPerformanceMonth] = useState('');
  const [insurerType, setInsurerType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');

  const insurerCompanyOptions = useMemo(() => {
    if (insurerType === '생보') return [{ label: '-전체-', value: '' }, ...LIFE_INSURANCE_OPTIONS];
    if (insurerType === '손보') return [{ label: '-전체-', value: '' }, ...NON_LIFE_INSURANCE_OPTIONS];
    return ALL_INSURANCE_OPTIONS;
  }, [insurerType]);

  const fetchData = (page = 0) => {
    commissionApi.getPaymentList({
      storeCode: getStoreCode(orgValues),
      performanceMonth: performanceMonth?.replace(/-/g, '') || undefined,
      page,
      size: 20,
    } as any).then((res) => {
      const result = res.data?.content ?? res.data ?? [];
      setData(Array.isArray(result) ? result : []);
      setTotalCount(res.data?.totalElements ?? (Array.isArray(result) ? result.length : 0));
      setTotalPages(res.data?.totalPages ?? 1);
      setCurrentPage(res.data?.currentPage ?? page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <MonthFilter label="업적년월" value={performanceMonth} onChange={setPerformanceMonth} />
          <RadioFilter label="보험사" name="insurerType" value={insurerType} onChange={(v) => { setInsurerType(v); if (v) setInsurerCode(''); }} options={INSURER_TYPE_OPTIONS} />
          <SelectFilter label="" value={insurerCode} onChange={(v) => { setInsurerCode(v); if (v) setInsurerType(''); }} options={insurerCompanyOptions} width={140} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="수수료건별리스트(표준)_수금조직" totalCount={totalCount} currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
    </div>
  );
}
