import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import FormTable from '../../../../components/shared/FormTable';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, DateRangeFilter, RadioFilter, CheckboxFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormDate } from '../../../../components/shared/FormField';
import { hrApi } from '../../../../api/2_hr';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';

const appointmentColumns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'insuranceCompanyCode', label: '보험사코드', width: 80 },
  { key: 'commission2Name', label: '위촉접수명', width: 150 },
  { key: 'commission2', label: '위촉년월', width: 80 },
  { key: 'commission22', label: '차수', width: 50 },
  { key: 'applicationStartDate', label: '신청시작일', width: 90 },
  { key: 'applicationEndDate', label: '신청종료일', width: 90 },
  { key: 'commissionDate', label: '위촉일자', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
];

const insuranceStatusColumns = [
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'agentCode', label: '사용인코드', width: 100 },
  { key: 'commissionDate', label: '위촉일자', width: 100 },
  { key: 'dismissalDate', label: '해촉일자', width: 100 },
  { key: 'status', label: '상태', width: 80 },
];

export default function AppointmentBranch() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [statusFilter, setStatusFilter] = useState('전체');
  const [onlyPending, setOnlyPending] = useState(false);
  const [insurerType, setInsurerType] = useState('전체');
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [selectedRow] = useState<any>(null);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    hrApi.getAppointments({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      insurerType: insurerType !== '전체' ? insurerType : undefined,
      employeeCode: employeeCode || undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(items);
      setTotalCount(result.totalElements ?? items.length);
      setTotalPages(Math.ceil((result.totalElements ?? items.length) / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  const emp = selectedRow;

  const personalInfoFields = [
    [
      { label: '사원코드', value: <FormInput value={emp?.employeeCode ?? ''} readOnly width={120} /> },
      { label: '사원명', value: <FormInput value={emp?.employeeName ?? ''} readOnly width={100} /> },
      { label: '주민번호', value: <FormInput value={emp?.residentNo ?? ''} readOnly width={140} /> },
    ],
    [
      { label: '소속', value: <FormInput value={emp?.storeName ?? ''} readOnly width={200} /> },
      { label: '직급', value: <FormInput value={emp?.rankCode ?? ''} readOnly width={80} /> },
      { label: '입사일', value: <FormDate value={emp?.joinDate ?? ''} /> },
    ],
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="보험사구분" value={insurerType} onChange={setInsurerType} options={['전체', '생보', '손보']} />
          <RadioFilter label="상태" value={statusFilter} onChange={setStatusFilter} options={['전체', '진행중', '완료', '반려']} />
          <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <CheckboxFilter label="" checked={onlyPending} onChange={setOnlyPending} text="미처리건만" />
        </FilterRow>
        <FilterRow>
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} width={100} />
          <TextFilter label="사원명" value={employeeName} onChange={setEmployeeName} width={100} />
        </FilterRow>
      </FilterArea>

      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
          />
        </div>

        <div className="split-right">
          <FormTable title="위촉인자 개인신상" fields={personalInfoFields} />

          <div className="mt-2">
            <DataTable
              columns={insuranceStatusColumns}
              data={[]}
              title="보험사위촉현황"
              totalCount={0}
            />
          </div>

          <div className="mt-2">
            <div className="page-actions">
              <button type="button" className="btn btn-primary">위촉신청서등록(지점)</button>
              <button type="button" className="btn btn-outline-primary">위촉현황확인(지점)</button>
            </div>
            <DataTable
              columns={appointmentColumns}
              data={data}
              title="위촉신청 목록"
              totalCount={totalCount}
              currentPage={currentPage}
              totalPages={totalPages}
              onPageChange={handlePageChange}
            />
          </div>
        </div>
      </div>
    </div>
  );
}
