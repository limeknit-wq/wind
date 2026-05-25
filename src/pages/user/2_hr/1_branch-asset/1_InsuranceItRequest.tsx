import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const REQUEST_TYPE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신규', value: '0' },
  { label: '이전', value: '1' },
  { label: '교체', value: '2' },
  { label: '반납', value: '3' },
  { label: '재설치', value: '4' },
];

const columns = [
  { key: '_no', label: 'NO', width: 45 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'headquartersName', label: '본부', width: 100 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'requestType', label: '요청형태', width: 80 },
  { key: 'requestManager', label: '요청담당자', width: 100 },
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'requestDate', label: '신청일', width: 100 },
  { key: 'requestManagerPhone', label: '요청담당자전화번호', width: 140 },
  { key: 'baseAddressGroup', label: '기본주소', children: [
    { key: 'requestPostalCode', label: '우편번호', width: 80 },
    { key: 'requestAddressBase', label: '주소', width: 200 },
    { key: 'requestAddressDetail', label: '주소상세', width: 150 },
  ]},
  { key: 'changedAddressGroup', label: '변경주소', children: [
    { key: 'changedPostalCode', label: '우편번호', width: 80 },
    { key: 'changedAddressBase', label: '주소', width: 200 },
    { key: 'changedAddressDetail', label: '상세주소', width: 150 },
  ]},
  { key: 'equipmentItem', label: '전산장비', width: 80 },
  { key: 'assetNumber', label: '자산번호', width: 100 },
  { key: 'attachmentFileName', label: '공문첨부', width: 120 },
  { key: 'insuranceCompanyRecipient', label: '보험사수신인', width: 100 },
  { key: 'insuranceCompanyContact', label: '보험사연락처', width: 120 },
  { key: 'insuranceCompanyFax', label: '보험사FAX', width: 120 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'approvalStatus', label: '승인여부', width: 80 },
  { key: 'approvalDate', label: '승인일자', width: 100 },
];

export default function InsuranceItRequest() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [requestType, setRequestType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const fetchData = () => {
    hrApi.getInsuranceItRequest({
      storeCode: getStoreCode(orgValues),
      requestType: requestType || undefined,
      startDate: startDate || undefined,
      endDate: endDate || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const mapped = (Array.isArray(items) ? items : []).map((row: any, idx: number) => ({
        ...row,
        _no: idx + 1,
      }));
      setData(mapped);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="요청형태" value={requestType} onChange={setRequestType} options={REQUEST_TYPE_OPTIONS} width={100} />
          <DateRangeFilter label="신청일" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
        <button type="button" className="btn btn-sm">행추가</button>
        <button type="button" className="btn btn-sm">행삭제</button>
        <button type="button" className="btn btn-primary btn-sm">승인저장</button>
      </div>
      <BasicTable columns={columns} data={data} title="신청현황" totalCount={data.length} pageSize={9999} scrollable />
    </div>
  );
}
