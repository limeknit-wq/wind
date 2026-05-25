import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'requestNo', label: '요청번호', width: 100 },
  { key: 'requestDate', label: '요청일', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'customerName', label: '고객명', width: 100 },
  { key: 'productType', label: '상품유형', width: 120 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'manager', label: '담당자', width: 100 },
  { key: 'completeDate', label: '완료일', width: 100 },
];

const dummyData = [
  { requestNo: 'DR-2026-001', requestDate: '2026-04-01', plannerName: '김설계', plannerCode: 'P001', customerName: '이고객', productType: '종신보험', status: '완료', manager: '박담당', completeDate: '2026-04-05' },
  { requestNo: 'DR-2026-002', requestDate: '2026-04-03', plannerName: '박설계', plannerCode: 'P002', customerName: '최고객', productType: '건강보험', status: '처리중', manager: '김담당', completeDate: '' },
  { requestNo: 'DR-2026-003', requestDate: '2026-04-05', plannerName: '이설계', plannerCode: 'P003', customerName: '정고객', productType: '연금보험', status: '접수', manager: '이담당', completeDate: '' },
  { requestNo: 'DR-2026-004', requestDate: '2026-04-07', plannerName: '최설계', plannerCode: 'P004', customerName: '강고객', productType: '변액보험', status: '완료', manager: '박담당', completeDate: '2026-04-10' },
  { requestNo: 'DR-2026-005', requestDate: '2026-04-09', plannerName: '정설계', plannerCode: 'P005', customerName: '한고객', productType: '저축보험', status: '처리중', manager: '김담당', completeDate: '' },
];

export default function DesignRequest() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [status, setStatus] = useState('');
  const [plannerName, setPlannerName] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <DateRangeFilter label="요청기간" />
          <SelectFilter label="상태" options={PROCESSING_STATUS_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="설계사명" value={plannerName} onChange={setPlannerName} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="설계요청 관리" totalCount={totalCount} />
    </div>
  );
}
