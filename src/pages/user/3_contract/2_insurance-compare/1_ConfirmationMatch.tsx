import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, DateRangeFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'documentNumber', label: '신청번호', width: 90 },
  { key: 'requestDate', label: '신청일자', width: 100 },
  { key: 'contractor', label: '계약자', width: 80 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'insuranceProduct', label: '보험상품', width: 140 },
  { key: 'matchStatus', label: '매칭상태', width: 80, align: 'center' as const },
  { key: 'policyNumber', label: '매칭증권번호', width: 120 },
  { key: 'contractDate', label: '계약일자', width: 100 },
  { key: 'employeeCode', label: '설계사코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'businessUnitName', label: '사업단명', width: 100 },
  { key: 'branchName', label: '지점', width: 80 },
  { key: 'matchDate', label: '매칭일자', width: 100 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const MATCH_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '매칭완료', value: 'M' },
  { label: '미매칭', value: 'U' },
];

export default function ConfirmationMatch() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [insuranceCompany, setInsuranceCompany] = useState('');
  const [matchStatus, setMatchStatus] = useState('');
  const [contractorName, setContractorName] = useState('');
  const [policyNumber, setPolicyNumber] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    contractApi.getConfirmationMatches({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      insuranceCompanyCode: insuranceCompany || undefined,
      matchStatus: matchStatus || undefined,
      contractorName: contractorName || undefined,
      policyNumber: policyNumber || undefined,
      employeeCode: employeeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} label="영업조직" />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="사원" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="보험사" value={insuranceCompany} onChange={setInsuranceCompany} options={ALL_INSURANCE_OPTIONS} />
          <SelectFilter label="매칭상태" value={matchStatus} onChange={setMatchStatus} options={MATCH_STATUS_OPTIONS} />
          <TextFilter label="계약자명" value={contractorName} onChange={setContractorName} />
          <TextFilter label="증권번호" value={policyNumber} onChange={setPolicyNumber} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="상품비교확인서 계약매칭"
        totalCount={totalCount}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
        }}
        title="사원 선택"
      />
    </div>
  );
}
