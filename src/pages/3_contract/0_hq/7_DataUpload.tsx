import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { contractApi } from '../../../api/3_contract';

const columns = [
  { key: 'insuranceCompanyCode', label: '구분', width: 60 },
  { key: 'insuranceCompanyCode', label: '보험사명', width: 120 },
  { key: 'registerDate', label: '신계약업로드작업일자', width: 160 },
  {
    key: 'collection',
    label: '수금',
    children: [
      { key: 'DateValue', label: '수금반영일자', width: 120 },
      { key: 'modifyDate', label: '업로드작업일자', width: 120 },
    ],
  },
  {
    key: 'retention',
    label: '보유',
    children: [
      { key: 'retentionStandard', label: '반영기준일', width: 120 },
      { key: 'retentionUploadDateValue', label: '업로드작업일자', width: 120 },
    ],
  },
  { key: 'remarks', label: '비고', width: 200 },
];

const footerData: Record<string, any> = {
  insuranceCompanyCode: '합계',
  registerDate: '',
  DateValue: '',
  modifyDate: '',
  retentionStandard: '',
  retentionUploadDateValue: '',
  remarks: '',
};

export default function DataUpload() {
  const [writeDate, setWriteDate] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = () => {
    contractApi.getUploadStatus().then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        extraButtons={
          <>
            <button type="button" className="btn">
              수금반영일자 일괄 적용
            </button>
            <button type="button" className="btn">
              반영기준일 일괄 적용
            </button>
            <button type="button" className="btn">
              보유 업로드 작업일자 일괄 적용
            </button>
          </>
        }
      >
        <FilterRow>
          <span className="filter-label">작성일자</span>
          <input
            type="date"
            className="filter-date"
            value={writeDate}
            onChange={(e) => setWriteDate(e.target.value)}
          />
        </FilterRow>
      </FilterArea>

      {/* Info texts */}
      <div style={{ margin: '8px 0', fontSize: 12 }}>
        <div style={{ color: 'var(--color-danger)' }}>
          ※ 신계약 업로드는 매월 1일 ~ 말일까지의 계약을 익월 초에 업로드합니다.
        </div>
        <div style={{ color: 'var(--color-danger)' }}>
          ※ 수금 업로드는 매월 수금반영일자 기준으로 업로드합니다.
        </div>
        <div style={{ color: 'var(--color-danger)' }}>
          ※ 보유 업로드는 반영기준일 기준으로 업로드합니다.
        </div>
        <div style={{ color: 'var(--color-danger)' }}>
          ※ 업로드 스케줄은 보험사별로 상이할 수 있습니다.
        </div>
      </div>

      <DataTable
        columns={columns}
        data={data}
        footerData={footerData}
        totalCount={totalCount}
        title="루트넷업로드현황"
      />
    </div>
  );
}
