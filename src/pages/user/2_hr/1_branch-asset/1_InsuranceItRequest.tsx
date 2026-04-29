import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '사업단명', width: 80 },
  { key: 'headquartersName', label: '본부', width: 80 },
  { key: 'branchName', label: '지점', width: 100 },
  { key: 'requestType', label: '요청형태', width: 80 },
  { key: 'insuranceCompany', label: '보험사', width: 100 },
  { key: 'requestDate', label: '요청일', width: 100 },
  { key: 'requestManager', label: '요청담당자', width: 100 },
  { key: 'requestManagerPhone', label: '전화번호', width: 120 },
  { key: 'pc', label: 'PC', width: 50 },
  { key: 'printer', label: '프린터', width: 60 },
  { key: 'line', label: '회선', width: 60 },
  { key: 'baseAddress', label: '기본주소', width: 200 },
  { key: 'changedAddress', label: '변경후주소', width: 200 },
  { key: 'previousEquipment', label: '이전장비', width: 120 },
  { key: 'replaceReason', label: '교체/반납/재설치사유', width: 150 },
  { key: 'approvalYn', label: '승인여부', width: 70 },
  { key: 'remarks', label: '비고', width: 150 },
];

export default function InsuranceItRequest() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');

  const fetchData = () => {
    hrApi.getInsuranceItRequest({
      storeCode: getStoreCode(orgValues),
      startDate: startDate || undefined,
      endDate: endDate || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={3} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="신청일" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="보험사전산신청" totalCount={data.length} pageSize={9999} />
    </div>
  );
}
