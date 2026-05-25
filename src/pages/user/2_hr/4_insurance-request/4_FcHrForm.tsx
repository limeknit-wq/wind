import { useState } from 'react';
import BasicTable from '../../../../components/shared/BasicTable';
import { LIFE_INSURANCE_OPTIONS, NON_LIFE_INSURANCE_OPTIONS } from '../../../../constants/options';

/* ── 당사 양식 옵션 ── */
const INTERNAL_FORM_OPTIONS = [
  { label: '메가FC 위촉계약서', value: 'MEGA_APPOINT' },
  { label: '금융사고사실 확인서', value: 'FINANCE_CONFIRM' },
  { label: '유자격자등록(생,손보)', value: 'QUALIFIED_REG' },
  { label: '전출입동의서', value: 'TRANSFER_CONSENT' },
  { label: '산재보험양식', value: 'INDUSTRIAL_INS' },
  { label: '메가FC 해촉신청서', value: 'MEGA_DISMISS' },
  { label: '각종 공문 양식(미,내외)', value: 'OFFICIAL_DOC' },
  { label: '보험사 지점코드신청', value: 'BRANCH_CODE_REQ' },
  { label: '지점 개설, 변경, 폐쇄', value: 'BRANCH_MANAGE' },
  { label: '인사업무 매뉴얼', value: 'HR_MANUAL' },
];

const columns = [
  { key: '_no', label: '순번', width: 60, align: 'center' as const },
  { key: 'fileName', label: '파일명', width: 500 },
  { key: 'fileSize', label: '사이즈', width: 100, align: 'right' as const },
];

type CategoryType = 'life' | 'nonLife' | 'internal';

export default function FcHrForm() {
  const [selectedCategory, setSelectedCategory] = useState<CategoryType>('life');
  const [selectedValue, setSelectedValue] = useState(LIFE_INSURANCE_OPTIONS[0]?.value || '');
  const [data] = useState<any[]>([]);
  const [memo, setMemo] = useState('');
  const [memoEditing, setMemoEditing] = useState(false);

  const handleCategoryChange = (category: CategoryType, value: string) => {
    setSelectedCategory(category);
    setSelectedValue(value);
  };

  const getSelectedLabel = () => {
    if (selectedCategory === 'life') {
      return LIFE_INSURANCE_OPTIONS.find(o => o.value === selectedValue)?.label || '';
    } else if (selectedCategory === 'nonLife') {
      return NON_LIFE_INSURANCE_OPTIONS.find(o => o.value === selectedValue)?.label || '';
    } else {
      return INTERNAL_FORM_OPTIONS.find(o => o.value === selectedValue)?.label || '';
    }
  };

  const numberedData = data.map((r, i) => ({ ...r, _no: i + 1 }));

  return (
    <div className="page-content">
      {/* 생명보험 양식 + 손해보험 양식 */}
      <div style={{ display: 'flex', gap: 24, marginBottom: 8 }}>
        <fieldset style={{ flex: 1, border: '1px solid #ccc', padding: '8px 12px', borderRadius: 4 }}>
          <legend style={{ fontSize: 13, fontWeight: 600 }}>생명보험 양식</legend>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '2px 16px' }}>
            {LIFE_INSURANCE_OPTIONS.map(opt => (
              <label key={opt.value} style={{ fontSize: 12, cursor: 'pointer', whiteSpace: 'nowrap' }}>
                <input
                  type="radio"
                  name="fc-hr-form"
                  checked={selectedCategory === 'life' && selectedValue === opt.value}
                  onChange={() => handleCategoryChange('life', opt.value)}
                  style={{ marginRight: 3 }}
                />
                {opt.label}
              </label>
            ))}
          </div>
        </fieldset>

        <fieldset style={{ flex: 0.6, border: '1px solid #ccc', padding: '8px 12px', borderRadius: 4 }}>
          <legend style={{ fontSize: 13, fontWeight: 600 }}>손해보험 양식</legend>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '2px 16px' }}>
            {NON_LIFE_INSURANCE_OPTIONS.map(opt => (
              <label key={opt.value} style={{ fontSize: 12, cursor: 'pointer', whiteSpace: 'nowrap' }}>
                <input
                  type="radio"
                  name="fc-hr-form"
                  checked={selectedCategory === 'nonLife' && selectedValue === opt.value}
                  onChange={() => handleCategoryChange('nonLife', opt.value)}
                  style={{ marginRight: 3 }}
                />
                {opt.label}
              </label>
            ))}
          </div>
        </fieldset>
      </div>

      {/* 당사 양식 */}
      <fieldset style={{ border: '1px solid #ccc', padding: '8px 12px', borderRadius: 4, marginBottom: 8 }}>
        <legend style={{ fontSize: 13, fontWeight: 600 }}>당사 양식</legend>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '2px 16px' }}>
          {INTERNAL_FORM_OPTIONS.map(opt => (
            <label key={opt.value} style={{ fontSize: 12, cursor: 'pointer', whiteSpace: 'nowrap' }}>
              <input
                type="radio"
                name="fc-hr-form"
                checked={selectedCategory === 'internal' && selectedValue === opt.value}
                onChange={() => handleCategoryChange('internal', opt.value)}
                style={{ marginRight: 3 }}
              />
              {opt.label}
            </label>
          ))}
        </div>
      </fieldset>

      {/* 파일 목록 그리드 */}
      <BasicTable
        columns={columns}
        data={numberedData}
        title={`파일목록`}
        totalCount={data.length}
      />

      {/* 메모 섹션 */}
      <div style={{ marginTop: 12, border: '1px solid #ccc', borderRadius: 4, padding: 8 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 4 }}>
          <span style={{ fontSize: 13, fontWeight: 600 }}>메모 ( {getSelectedLabel()} )</span>
          <div style={{ display: 'flex', gap: 4 }}>
            <button type="button" className="btn btn-sm" onClick={() => setMemoEditing(!memoEditing)}>
              {memoEditing ? '취소' : '편집'}
            </button>
            <button type="button" className="btn btn-sm" onClick={() => setMemoEditing(false)}>
              메모저장
            </button>
          </div>
        </div>
        <textarea
          value={memo}
          onChange={(e) => setMemo(e.target.value)}
          readOnly={!memoEditing}
          style={{ width: '100%', minHeight: 120, fontSize: 12, border: '1px solid #ddd', padding: 6, resize: 'vertical' }}
        />
      </div>
    </div>
  );
}
