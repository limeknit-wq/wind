import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormTextarea } from '../../../components/shared/FormField';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { FAQ_CATEGORY_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: '번호', width: 60 },
  { key: 'category', label: '카테고리', width: 100 },
  { key: 'question', label: '질문', width: 280 },
  { key: 'sortOrder', label: '정렬순서', width: 70 },
  { key: 'viewCount', label: '조회수', width: 70 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'createdDate', label: '작성일', width: 100 },
];

const dummyData = [
  { no: 1, category: '가입/탈퇴', question: '설계사 가입 절차는 어떻게 되나요?', sortOrder: 1, viewCount: 342, status: '게시', createdDate: '2026-01-15' },
  { no: 2, category: '수수료', question: '수수료 정산일은 언제인가요?', sortOrder: 2, viewCount: 285, status: '게시', createdDate: '2026-02-01' },
  { no: 3, category: '상품', question: '신규 상품 교육은 어디서 받나요?', sortOrder: 3, viewCount: 156, status: '게시', createdDate: '2026-02-20' },
  { no: 4, category: '시스템', question: '비밀번호를 분실했습니다.', sortOrder: 4, viewCount: 410, status: '게시', createdDate: '2026-03-05' },
  { no: 5, category: '기타', question: '명함 신청은 어떻게 하나요?', sortOrder: 5, viewCount: 89, status: '비게시', createdDate: '2026-03-20' },
];

export default function FaqMgmt() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [category, setCategory] = useState('');
  const [searchQuestion, setSearchQuestion] = useState('');
  const [showModal, setShowModal] = useState(false);

  // Modal form state
  const [formCategory, setFormCategory] = useState('');
  const [formQuestion, setFormQuestion] = useState('');
  const [formAnswer, setFormAnswer] = useState('');
  const [formSortOrder, setFormSortOrder] = useState('');

  const handleSearch = () => { /* noop */ };

  const handleOpenModal = () => {
    setFormCategory('');
    setFormQuestion('');
    setFormAnswer('');
    setFormSortOrder('');
    setShowModal(true);
  };

  const handleSave = () => {
    alert('저장되었습니다.');
    setShowModal(false);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="카테고리" options={FAQ_CATEGORY_OPTIONS} value={category} onChange={setCategory} />
          <SearchInput placeholder="질문" value={searchQuestion} onChange={setSearchQuestion} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleOpenModal}>등록</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="FAQ 관리"
        totalCount={totalCount}
      />

      {showModal && (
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
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>FAQ 등록</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              fields={[
                [
                  { label: '카테고리', value: <FormSelect value={formCategory} onChange={setFormCategory} options={FAQ_CATEGORY_OPTIONS} width={120} /> },
                  { label: '정렬순서', value: <FormInput value={formSortOrder} onChange={setFormSortOrder} type="number" width={80} /> },
                ],
                [
                  { label: '질문', value: <FormInput value={formQuestion} onChange={setFormQuestion} width={400} />, span: 3 },
                ],
                [
                  { label: '답변', value: <FormTextarea value={formAnswer} onChange={setFormAnswer} rows={6} width={400} />, span: 3 },
                ],
              ]}
            />
            <div className="page-actions-center mt-2">
              <button className="btn btn-primary" onClick={handleSave}>저장</button>
              <button className="btn btn-outline-secondary" onClick={() => setShowModal(false)}>취소</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
