import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter } from '../../../components/shared/FilterField';
import { SERVICE_TYPE_OPTIONS, PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'requestNo', label: '요청번호', width: 100 },
  { key: 'requestDate', label: '요청일', width: 100 },
  { key: 'plannerName', label: '설계사명', width: 100 },
  { key: 'customerName', label: '고객명', width: 100 },
  { key: 'serviceType', label: '서비스유형', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'manager', label: '담당자', width: 100 },
  { key: 'completeDate', label: '완료일', width: 100 },
  { key: 'memo', label: '메모', width: 200 },
];

const dummyData = [
  { requestNo: 'CR-2026-001', requestDate: '2026-04-01', plannerName: '김설계', customerName: '이고객', serviceType: '세무상담', status: '완료', manager: '박담당', completeDate: '2026-04-04', memo: '종합소득세 상담 완료' },
  { requestNo: 'CR-2026-002', requestDate: '2026-04-02', plannerName: '박설계', customerName: '최고객', serviceType: '법률상담', status: '처리중', manager: '김담당', completeDate: '', memo: '계약 분쟁 관련' },
  { requestNo: 'CR-2026-003', requestDate: '2026-04-05', plannerName: '이설계', customerName: '정고객', serviceType: '부동산상담', status: '접수', manager: '이담당', completeDate: '', memo: '투자 상담 요청' },
  { requestNo: 'CR-2026-004', requestDate: '2026-04-07', plannerName: '최설계', customerName: '강고객', serviceType: '건강검진', status: '완료', manager: '박담당', completeDate: '2026-04-09', memo: '종합검진 예약 완료' },
  { requestNo: 'CR-2026-005', requestDate: '2026-04-10', plannerName: '정설계', customerName: '한고객', serviceType: '기타', status: '처리중', manager: '김담당', completeDate: '', memo: '기타 서비스 요청' },
];

export default function ConciergeRequest() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [serviceType, setServiceType] = useState('');
  const [status, setStatus] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <DateRangeFilter label="요청기간" />
          <SelectFilter label="서비스유형" options={SERVICE_TYPE_OPTIONS} value={serviceType} onChange={setServiceType} />
          <SelectFilter label="상태" options={PROCESSING_STATUS_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="컨시어지 요청관리" totalCount={totalCount} />
    </div>
  );
}
