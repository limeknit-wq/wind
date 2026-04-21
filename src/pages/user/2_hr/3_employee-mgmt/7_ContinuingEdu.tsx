import { useState} from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter, RadioFilter , getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 60 },
  { key: 'storeName', label: '소속', width: 120 },
  { key: 'associationUniqueNumber', label: '협회고유번호', width: 100 },
  { key: 'completionStart', label: '이수시작일', width: 90 },
  { key: 'completionEnd', label: '이수종료일', width: 90 },
  { key: 'completionPeriod', label: '이수기간', width: 90 },
  { key: 'lifeEducationDate', label: '생보수료일', width: 90 },
  { key: 'nonLifeEducationDate', label: '손보수료일', width: 90 },
  { key: 'thirdEducationDate', label: '제3보수료일', width: 90 },
];

export default function ContinuingEdu() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [eduType, setEduType] = useState('');
  const [employmentType, setEmploymentType] = useState('재직');

  const fetchData = (page = 0) => {
    hrApi.getContinuingEducation({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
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
