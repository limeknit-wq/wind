
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import { RESIGNATION_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'serialNumber', label: '일련번호', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'requestDate', label: '신청일', width: 90 },
  { key: 'dismissalRequestDate', label: '해촉신청일', width: 90 },
  { key: 'finalDismissalDate', label: '최종해촉일', width: 90 },
  { key: 'category', label: '구분', width: 60 },
  { key: 'dismissalReason', label: '해촉사유', width: 120 },
  { key: 'businessUnitProcessingStatus', label: '사업단상태', width: 80 },
  { key: 'hqProcessingStatus', label: '본사상태', width: 70 },
  { key: 'applicantName', label: '신청자', width: 80 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function ResignationMgmt() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [status, setStatus] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getResignations({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      processingStatus: status || undefined,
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

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="퇴사신청일" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" options={RESIGNATION_STATUS_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="퇴사신청관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
