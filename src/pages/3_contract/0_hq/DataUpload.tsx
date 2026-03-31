import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';

const columns = [
  { key: 'category', label: '구분', width: 60 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 120 },
  { key: 'newContractUploadDate', label: '신계약업로드작업일자', width: 160 },
  {
    key: 'collection',
    label: '수금',
    children: [
      { key: 'collectionReflectDate', label: '수금반영일자', width: 120 },
      { key: 'collectionUploadDate', label: '업로드작업일자', width: 120 },
    ],
  },
  {
    key: 'retention',
    label: '보유',
    children: [
      { key: 'retentionReflectDate', label: '반영기준일', width: 120 },
      { key: 'retentionUploadDate', label: '업로드작업일자', width: 120 },
    ],
  },
  { key: 'remark', label: '비고', width: 200 },
];

const footerData: Record<string, any> = {
  category: '합계',
  insuranceCompanyName: '',
  newContractUploadDate: '',
  collectionReflectDate: '',
  collectionUploadDate: '',
  retentionReflectDate: '',
  retentionUploadDate: '',
  remark: '',
};

export default function DataUpload() {
  const [writeDate, setWriteDate] = useState('');

  const handleSearch = () => {
    // Search logic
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
        <div style={{ color: '#e74c3c' }}>
          ※ 신계약 업로드는 매월 1일 ~ 말일까지의 계약을 익월 초에 업로드합니다.
        </div>
        <div style={{ color: '#e74c3c' }}>
          ※ 수금 업로드는 매월 수금반영일자 기준으로 업로드합니다.
        </div>
        <div style={{ color: '#e74c3c' }}>
          ※ 보유 업로드는 반영기준일 기준으로 업로드합니다.
        </div>
        <div style={{ color: '#e74c3c' }}>
          ※ 업로드 스케줄은 보험사별로 상이할 수 있습니다.
        </div>
      </div>

      <DataTable
        columns={columns}
        data={[]}
        footerData={footerData}
        totalCount={0}
        title="메가넷업로드현황"
      />
    </div>
  );
}
