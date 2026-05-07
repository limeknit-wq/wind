import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'associationUniqueNumber', label: '협회고유번호', width: 100 },
  { key: 'completionPeriod', label: '이수기간', width: 140 },
  {
    key: 'lifeInsurance', label: '생명보험', children: [
      { key: 'lifeEducationDate', label: '수료일', width: 90 },
      { key: 'lifeCompleted', label: '수료여부', width: 60 },
    ],
  },
  {
    key: 'nonLifeInsurance', label: '손해보험', children: [
      { key: 'nonLifeEducationDate', label: '수료일', width: 90 },
      { key: 'nonLifeCompleted', label: '수료여부', width: 60 },
    ],
  },
  {
    key: 'thirdInsurance', label: '제3보험', children: [
      { key: 'thirdEducationDate', label: '수료일', width: 90 },
      { key: 'thirdCompleted', label: '수료여부', width: 60 },
    ],
  },
  {
    key: 'externalCommon', label: '공통(외부)', children: [
      { key: 'externalEducationDate', label: '수료일', width: 90 },
      { key: 'externalCompleted', label: '수료여부', width: 60 },
    ],
  },
  {
    key: 'internalCommon', label: '공통(내부)', children: [
      { key: 'internalEducationDate', label: '수료일', width: 90 },
      { key: 'internalCompleted', label: '수료여부', width: 60 },
    ],
  },
];

export default function ContinuingEdu() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [associationId, setAssociationId] = useState('');

  const fetchData = (page = 0) => {
    hrApi.getContinuingEducation({
      storeCode: getStoreCode(orgValues),
      page,
      size: 20,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      associationId: associationId || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setTotalPages(Math.ceil((result.totalElements ?? (Array.isArray(items) ? items.length : 0)) / 20));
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
          <TextFilter label="협회고유번호" value={associationId} onChange={setAssociationId} width={120} />
          <DateRangeFilter label="이수기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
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
