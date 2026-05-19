import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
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

const PAYMENT_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '수납', value: '수납' },
  { label: '배���', value: '배서' },
];

const columns = [
  { key: 'paymentType', label: '수납/배서구분', width: 100 },
  { key: 'vehicleNumber', label: '차량번호', width: 100 },
  { key: 'insuredName', label: '피보험자명', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
  { key: 'insuranceType', label: '보험종목', width: 80 },
  { key: 'contractorName', label: '계약자', width: 80 },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 90 },
  { key: 'insuranceStartDate', label: '보험시작일자', width: 100 },
  { key: 'insuranceEndDate', label: '보험종료일자', width: 100 },
  { key: 'objectCategory', label: '물건구분', width: 70 },
  { key: 'receiptDate', label: '영수일자', width: 90 },
  { key: 'installment', label: '회차', width: 50 },
  { key: 'premium', label: '보험료', width: 100, align: 'right' as const },
  { key: 'receiptCategory', label: '수납구분', width: 70 },
  { key: 'endorsementCategory', label: '배서구분', width: 70 },
  { key: 'businessUnitName', label: '사업단', width: 90 },
  { key: 'headquartersName', label: '본부', width: 90 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 80 },
  { key: 'collectionEmployeeCode', label: '수금사원코드', width: 90 },
  { key: 'collectionEmployeeName', label: '수금사원명', width: 80 },
  { key: 'designEmployeeCode', label: '설계사���코드', width: 90 },
  { key: 'designEmployeeName', label: '설계사원명', width: 80 },
];

export default function PaymentEndorsement() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [fcType, setFcType] = useState('');
  const [insurerCode, setInsurerCode] = useState('');
  const [paymentType, setPaymentType] = useState('');

  const fetchData = () => {
    autoApi.getPaymentEndorsements({
      storeCode: getStoreCode(orgValues) || undefined,
      dateFrom: startDate?.replace(/-/g, '') || undefined,
      dateTo: endDate?.replace(/-/g, '') || undefined,
      insuranceCompanyCode: insurerCode || undefined,
      paymentType: paymentType || undefined,
      employeeType: fcType || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = Array.isArray(result) ? result : (result.content ?? []);
      setData(items);
      setTotalCount(Array.isArray(result) ? result.length : (result.totalElements ?? items.length));
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="영수일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="설계사(FC)" value={fcType} onChange={setFcType} options={FC_TYPE_OPTIONS} />
          <SelectFilter label="보험사" value={insurerCode} onChange={setInsurerCode} options={AUTO_INSURER_OPTIONS} />
          <SelectFilter label="수납/배���구분" value={paymentType} onChange={setPaymentType} options={PAYMENT_TYPE_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <DataTable
        columns={columns}
        data={data}
        title="수납/배서현황"
        totalCount={totalCount}
        footerData={useMemo(() => {
          if (data.length === 0) return undefined;
          const premiumSum = data.reduce((sum, row) => sum + (row.premium || 0), 0);
          return {
            paymentType: '합계',
            vehicleNumber: `${data.length}건`,
            premium: premiumSum,
          };
        }, [data])}
      />
    </div>
  );
}
