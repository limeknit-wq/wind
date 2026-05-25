import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate } from '../../../components/shared/FormField';
import { SelectFilter } from '../../../components/shared/FilterField';
import { POPUP_TYPE_OPTIONS, USE_YN_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'no', label: '번호', width: 60 },
  { key: 'title', label: '제목', width: 200 },
  { key: 'popupType', label: '유형', width: 100 },
  { key: 'startDate', label: '노출시작', width: 100 },
  { key: 'endDate', label: '노출종료', width: 100 },
  { key: 'position', label: '위치', width: 70 },
  { key: 'status', label: '상태', width: 70 },
];

const dummyData = [
  { no: 1, title: '4월 이벤트 팝업', popupType: '레이어팝업', startDate: '2026-04-01', endDate: '2026-04-30', position: '중앙', status: '사용' },
  { no: 2, title: '시스템 점검 안내', popupType: '윈도우팝업', startDate: '2026-04-14', endDate: '2026-04-15', position: '상단', status: '사용' },
  { no: 3, title: '신규 가입 프로모션', popupType: '레이어팝업', startDate: '2026-03-01', endDate: '2026-03-31', position: '중앙', status: '미사용' },
  { no: 4, title: '연말정산 안내 배너', popupType: '윈도우팝업', startDate: '2026-01-01', endDate: '2026-01-31', position: '하단', status: '미사용' },
  { no: 5, title: '설계사 모집 배너', popupType: '레이어팝업', startDate: '2026-04-10', endDate: '2026-05-10', position: '상단', status: '사용' },
];

export default function PopupBanner() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [popupType, setPopupType] = useState('');
  const [status, setStatus] = useState('');
  const [showModal, setShowModal] = useState(false);

  // Modal form state
  const [formTitle, setFormTitle] = useState('');
  const [formType, setFormType] = useState('');
  const [formStartDate, setFormStartDate] = useState('');
  const [formEndDate, setFormEndDate] = useState('');
  const [formImageUrl, setFormImageUrl] = useState('');
  const [formLinkUrl, setFormLinkUrl] = useState('');
  const [formPosition, setFormPosition] = useState('');
  const [formStatus, setFormStatus] = useState('Y');

  const handleSearch = () => { /* noop */ };

  const handleOpenModal = () => {
    setFormTitle('');
    setFormType('');
    setFormStartDate('');
    setFormEndDate('');
    setFormImageUrl('');
    setFormLinkUrl('');
    setFormPosition('');
    setFormStatus('Y');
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
          <SelectFilter label="유형" options={POPUP_TYPE_OPTIONS} value={popupType} onChange={setPopupType} />
          <SelectFilter label="상태" options={USE_YN_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <div className="page-actions">
        <button className="btn btn-primary" onClick={handleOpenModal}>등록</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="팝업/배너 관리"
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
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>팝업/배너 등록</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              fields={[
                [
                  { label: '제목', value: <FormInput value={formTitle} onChange={setFormTitle} width={300} />, span: 3 },
                ],
                [
                  { label: '유형', value: <FormSelect value={formType} onChange={setFormType} options={POPUP_TYPE_OPTIONS} width={120} /> },
                ],
                [
                  { label: '노출시작일', value: <FormDate value={formStartDate} onChange={setFormStartDate} /> },
                  { label: '노출종료일', value: <FormDate value={formEndDate} onChange={setFormEndDate} /> },
                ],
                [
                  { label: '이미지URL', value: <FormInput value={formImageUrl} onChange={setFormImageUrl} width={300} />, span: 3 },
                ],
                [
                  { label: '링크URL', value: <FormInput value={formLinkUrl} onChange={setFormLinkUrl} width={300} />, span: 3 },
                ],
                [
                  { label: '위치', value: <FormSelect value={formPosition} onChange={setFormPosition} options={['상단', '중앙', '하단']} width={100} /> },
                  { label: '상태', value: <FormSelect value={formStatus} onChange={setFormStatus} options={USE_YN_OPTIONS} width={100} /> },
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
