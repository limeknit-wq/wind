import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { FormTextarea } from '../../../components/shared/FormField';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { PROCESSING_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'inquiryNo', label: '문의번호', width: 100 },
  { key: 'category', label: '카테고리', width: 100 },
  { key: 'title', label: '제목', width: 200 },
  { key: 'author', label: '작성자', width: 80 },
  { key: 'createdDate', label: '작성일', width: 100 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'answerDate', label: '답변일', width: 100 },
];

const dummyData = [
  { inquiryNo: 'INQ-001', category: '수수료', title: '이번 달 수수료 정산 문의', author: '김설계', createdDate: '2026-04-10', status: '접수', answerDate: '', content: '이번 달 수수료 정산이 예정일보다 늦어지고 있는데 확인 부탁드립니다.' },
  { inquiryNo: 'INQ-002', category: '시스템', title: '로그인 오류 문의', author: '박설계', createdDate: '2026-04-08', status: '처리중', answerDate: '', content: '오전에 로그인 시 비밀번호가 맞는데 접속이 안 됩니다.' },
  { inquiryNo: 'INQ-003', category: '상품', title: '신규 상품 판매 가능 여부', author: '이설계', createdDate: '2026-04-05', status: '완료', answerDate: '2026-04-06', content: 'A상품이 내 계정에서 판매 가능한 상품 목록에 표시되지 않습니다.' },
  { inquiryNo: 'INQ-004', category: '가입/탈퇴', title: '소속 변경 요청', author: '최설계', createdDate: '2026-04-03', status: '완료', answerDate: '2026-04-04', content: '2사업단에서 3사업단으로 소속 변경을 요청합니다.' },
  { inquiryNo: 'INQ-005', category: '기타', title: '명함 재발급 요청', author: '정설계', createdDate: '2026-04-01', status: '접수', answerDate: '', content: '직함 변경으로 인해 명함 재발급을 요청합니다.' },
];

export default function InquiryMgmt() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [status, setStatus] = useState('');
  const [searchAuthor, setSearchAuthor] = useState('');
  const [showModal, setShowModal] = useState(false);
  const [selectedInquiry, setSelectedInquiry] = useState<typeof dummyData[0] | null>(null);
  const [answer, setAnswer] = useState('');

  const handleSearch = () => { /* noop */ };

  const handleRowClick = (row: typeof dummyData[0]) => {
    setSelectedInquiry(row);
    setAnswer('');
    setShowModal(true);
  };

  const handleSaveAnswer = () => {
    alert('답변이 저장되었습니다.');
    setShowModal(false);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <DateRangeFilter label="등록기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <SelectFilter label="상태" options={PROCESSING_STATUS_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="작성자" value={searchAuthor} onChange={setSearchAuthor} />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="1:1 문의 관리"
        totalCount={totalCount}
        onRowClick={handleRowClick}
      />

      {showModal && selectedInquiry && (
        <div
          style={{
            position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
            background: 'rgba(0,0,0,0.5)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            zIndex: 1000,
          }}
          onClick={() => setShowModal(false)}
        >
          <div
            style={{
              background: 'var(--bg-primary)', borderRadius: 8, padding: 24,
              width: 600, maxHeight: '80vh', overflowY: 'auto',
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>문의 상세 / 답변</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <div style={{ marginBottom: 12 }}>
              <div className="flex-row" style={{ marginBottom: 8 }}>
                <span style={{ color: 'var(--text-muted)', minWidth: 70 }}>문의번호</span>
                <span style={{ color: 'var(--text-primary)' }}>{selectedInquiry.inquiryNo}</span>
                <span style={{ color: 'var(--text-muted)', minWidth: 70, marginLeft: 16 }}>카테고리</span>
                <span style={{ color: 'var(--text-primary)' }}>{selectedInquiry.category}</span>
              </div>
              <div className="flex-row" style={{ marginBottom: 8 }}>
                <span style={{ color: 'var(--text-muted)', minWidth: 70 }}>작성자</span>
                <span style={{ color: 'var(--text-primary)' }}>{selectedInquiry.author}</span>
                <span style={{ color: 'var(--text-muted)', minWidth: 70, marginLeft: 16 }}>작성일</span>
                <span style={{ color: 'var(--text-primary)' }}>{selectedInquiry.createdDate}</span>
              </div>
              <div style={{ marginBottom: 4, color: 'var(--text-muted)' }}>제목</div>
              <div style={{ color: 'var(--text-primary)', fontWeight: 600, marginBottom: 8 }}>{selectedInquiry.title}</div>
              <div style={{ marginBottom: 4, color: 'var(--text-muted)' }}>문의내용</div>
              <div style={{
                color: 'var(--text-primary)',
                background: 'var(--bg-secondary)',
                border: '1px solid var(--border-primary)',
                borderRadius: 4,
                padding: 12,
                marginBottom: 16,
                whiteSpace: 'pre-wrap',
              }}>
                {selectedInquiry.content}
              </div>
            </div>
            <div style={{ marginBottom: 4, color: 'var(--text-muted)' }}>답변</div>
            <FormTextarea value={answer} onChange={setAnswer} rows={5} width={400} />
            <div className="page-actions-center mt-2">
              <button className="btn btn-primary" onClick={handleSaveAnswer}>답변저장</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
