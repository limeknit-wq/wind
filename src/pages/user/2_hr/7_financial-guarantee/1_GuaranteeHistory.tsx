import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, TextFilter, MonthFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'storeName', label: '소속', width: 100 },
  { key: 'insuranceContractStatus', label: '계약상태', width: 80 },
  { key: 'enrollmentMethod', label: '가입방법', width: 80 },
  { key: 'amount', label: '보증금액', width: 100, align: 'right' as const },
  { key: 'approvedAmount', label: '승인금액', width: 100, align: 'right' as const },
  { key: 'limitAmount', label: '한도금액', width: 100, align: 'right' as const },
  { key: 'policyNumber', label: '증권번호', width: 120 },
  { key: 'insuranceStartDate', label: '보험시작일', width: 90 },
  { key: 'insuranceEndDate', label: '보험종료일', width: 90 },
  { key: 'contractStartDate', label: '계약시작일', width: 90 },
  { key: 'contractEndDate', label: '계약종료일', width: 90 },
  { key: 'renewalDate', label: '갱신일', width: 90 },
  { key: 'requestDate', label: '신청일', width: 90 },
];

export default function GuaranteeHistory() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [employeeName, setEmployeeName] = useState('');
  const [renewalTarget, setRenewalTarget] = useState('');

  const fetchData = async (page = 0) => {
    try {
      const res = await hrApi.getGuaranteeHistory({
        storeCode: getStoreCode(orgValues), page, size: 20,
        renewalTarget: renewalTarget ? renewalTarget.replace('-', '') : undefined,
      });
      const result = res.data as any;
      setData(result.content ?? result);
      setTotalCount(result.totalElements ?? (result.content ?? result).length);
      setTotalPages(Math.ceil((result.totalElements ?? (result.content ?? result).length) / 20));
      setCurrentPage(page);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} />
          <MonthFilter label="갱신대상" value={renewalTarget} onChange={setRenewalTarget} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="재정보증이력조회"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
