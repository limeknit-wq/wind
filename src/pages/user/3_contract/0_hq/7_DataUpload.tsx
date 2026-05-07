import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { DateFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 120 },
  { key: 'newContractUploadDate', label: '신계약업로드작업일자', width: 160 },
  {
    key: 'collection',
    label: '수금',
    children: [
      { key: 'collectionReflectionDate', label: '수금반영일자', width: 120 },
      { key: 'collectionUploadDate', label: '업로드작업일자', width: 120 },
    ],
  },
  {
    key: 'retention',
    label: '보유',
    children: [
      { key: 'retentionBaseMonth', label: '반영기준월', width: 120 },
      { key: 'retentionUploadDate', label: '업로드작업일자', width: 120 },
    ],
  },
  { key: 'remarks', label: '비고', width: 200 },
];

const footerData: Record<string, any> = { category: '합계' };

export default function DataUpload() {
  const [writeDate, setWriteDate] = useState('');
  const [dateCycle, setDateCycle] = useState('15');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getUploadStatus().then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        extraButtons={
          <>
            <button type="button" className="btn btn-outline-primary">
              수금반영일자 일괄 적용
            </button>
            <button type="button" className="btn btn-outline-primary">
              반영기준일 일괄 적용
            </button>
            <button type="button" className="btn btn-outline-primary">
              보유 업로드 작업일자 일괄 적용
            </button>
          </>
        }
      >
        <FilterRow>
          <DateFilter label="작성일자" value={writeDate} onChange={setWriteDate} />
          <SelectFilter
            label="15일자"
            value={dateCycle}
            onChange={setDateCycle}
            options={[
              { label: '15일차', value: '15' },
              { label: '20일차', value: '20' },
              { label: '25일차', value: '25' },
              { label: '말일차', value: '末' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      <div className="info-text">
        ※ 메가넷 본사DATA 업로드 일정은 [필독]사용방법 버튼을 누르시면 월 업로드 일정이 첨부되어있습니다. 해당 일정 참고 하시기바랍니다
      </div>
      <div className="info-text" style={{ color: 'var(--color-danger)' }}>
        ※ 수금데이터 반영 일정은 원수사 사정에 의하여 일부 변동 및 반영시점이 변경 될 수 있습니다.
      </div>
      <div className="info-text">
        ※ 수금데이터 업로드는 15일, 20일, 25일, 말일자 를 기준으로 업로드가 진행됩니다.
      </div>
      <div className="info-text">
        ※ 동양생명, DB생명, 라이나생명, 삼성생명, DB손보,메리츠화재, MG손보 의 경우 원수사 최종 수금 반영 시점이 D+3일 입니다.
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="메가넷업로드현황"
      />
    </div>
  );
}
