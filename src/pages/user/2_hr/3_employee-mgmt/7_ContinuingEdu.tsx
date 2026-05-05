import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter, RadioFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부명', width: 80 },
  { key: 'branchName', label: '지점명', width: 100 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'associationUniqueNumber', label: '협회고유번호', width: 120 },
  { key: 'completionPeriod', label: '이수기간', width: 140 },
  { key: 'completionStart', label: '이수시작일', width: 90 },
  { key: 'completionEnd', label: '이수종료일', width: 90 },
  { key: 'lifeEducationDate', label: '생보수료일', width: 90 },
  { key: 'lifeCompleted', label: '생보수료', width: 60 },
  { key: 'nonLifeEducationDate', label: '손보수료일', width: 90 },
  { key: 'nonLifeCompleted', label: '손보수료', width: 60 },
  { key: 'thirdEducationDate', label: '제3보수료일', width: 90 },
  { key: 'thirdCompleted', label: '제3보수료', width: 60 },
  { key: 'lastUploadDate', label: '최종업로드일', width: 100 },
];

export default function ContinuingEdu() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [eduType, setEduType] = useState('');
  const [employmentType, setEmploymentType] = useState('재직');
  const [associationId, setAssociationId] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getContinuingEducation({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
      associationId: associationId || undefined,
      employeeCode: employeeCode || undefined,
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
          <SelectFilter label="교육종류" value={eduType} onChange={setEduType} options={['- 전체 -', '보수교육', '의무교육']} width={100} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <RadioFilter label="재적" value={employmentType} onChange={setEmploymentType} options={['전체', '재직', '퇴직']} />
          <TextFilter label="협회고유번호" value={associationId} onChange={setAssociationId} width={120} />
          <TextFilter label="사원코드" value={employeeCode} onChange={setEmployeeCode} width={100} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="보수교육관리"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
      />
    </div>
  );
}
