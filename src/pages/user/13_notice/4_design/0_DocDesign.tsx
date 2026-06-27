import { useEffect, useState } from 'react';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormTextarea, FormCheckbox } from '../../../../components/shared/FormField';
import { noticeApi } from '../../../../api/13_notice';
import type { DesignAccent, DocDesign, NoticeTemplateType } from '../../../../types/notice';
import { TEMPLATE_TYPE_OPTIONS, defaultTemplate, fillTemplate } from '../utils/templates';
import { formatClaimAmount } from '../utils/koreanAmount';
import '../13_notice.css';

const ACCENTS: { value: DesignAccent; label: string; swatch: string }[] = [
  { value: 'default', label: '기본', swatch: 'notice-swatch-default' },
  { value: 'danger', label: '레드', swatch: 'notice-swatch-danger' },
  { value: 'info', label: '블루', swatch: 'notice-swatch-info' },
  { value: 'success', label: '그린', swatch: 'notice-swatch-success' },
  { value: 'warning', label: '옐로', swatch: 'notice-swatch-warning' },
];

const FONT_OPTIONS = [
  { label: '명조(바탕)', value: 'serif' },
  { label: '고딕(돋움)', value: 'sans-serif' },
];

const DEFAULT_DESIGN: DocDesign = {
  letterheadText: '',
  useSeal: true,
  sealImageUrl: '',
  footerText: '',
  accent: 'default',
  fontFamily: 'serif',
};

export default function DocDesign() {
  const [design, setDesign] = useState<DocDesign>(DEFAULT_DESIGN);
  const [saving, setSaving] = useState(false);
  // 미리보기에 적용할 상세 템플릿 (10종 중 선택)
  const [previewType, setPreviewType] = useState<NoticeTemplateType>('loan');
  const previewTpl = defaultTemplate(previewType);
  const previewBody = fillTemplate(previewTpl.body, {
    receiver: '홍길동',
    sender: design.letterheadText || '발신 기관',
    claimAmount: formatClaimAmount(1250000),
    dueDate: '20○○년 ○○월 ○○일',
  });

  useEffect(() => {
    noticeApi.getDesign().then((res) => {
      const d = res.data as DocDesign;
      if (d && typeof d === 'object') setDesign({ ...DEFAULT_DESIGN, ...d });
    }).catch(() => { /* 기본값 유지 */ });
  }, []);

  const set = <K extends keyof DocDesign>(key: K, value: DocDesign[K]) =>
    setDesign((prev) => ({ ...prev, [key]: value }));

  const handleSave = async () => {
    setSaving(true);
    try {
      await noticeApi.saveDesign(design);
      window.alert('공문 디자인이 저장되었습니다.');
    } catch {
      window.alert('저장에 실패했습니다. (서버 연결 확인)');
    } finally {
      setSaving(false);
    }
  };

  const accentClass = `notice-accent-${design.accent || 'default'}`;

  return (
    <div className="page-content">
      <div className="split-layout">
        <div className="split-left notice-design-left">
          <FormTable
            title="공문 디자인"
            fields={[
              [
                { label: '레터헤드', span: 3, value: <FormInput value={design.letterheadText || ''} onChange={(v) => set('letterheadText', v)} width={300} placeholder="상단 회사/기관명" /> },
              ],
              [
                { label: '직인 사용', value: <FormCheckbox checked={!!design.useSeal} onChange={(v) => set('useSeal', v)} text="직인 표시" /> },
                { label: '서식(글꼴)', value: <FormSelect value={design.fontFamily || 'serif'} onChange={(v) => set('fontFamily', v)} options={FONT_OPTIONS} width={140} /> },
              ],
              [
                {
                  label: '강조색',
                  span: 3,
                  value: (
                    <div className="notice-swatch-row">
                      {ACCENTS.map((a) => (
                        <button
                          key={a.value}
                          type="button"
                          className={`notice-swatch ${a.swatch}${design.accent === a.value ? ' active' : ''}`}
                          aria-label={a.label}
                          title={a.label}
                          onClick={() => set('accent', a.value)}
                        />
                      ))}
                    </div>
                  ),
                },
              ],
              [
                { label: '바닥글', span: 3, value: <FormTextarea value={design.footerText || ''} onChange={(v) => set('footerText', v)} rows={3} width={400} placeholder="하단 안내문 (주소·연락처 등)" /> },
              ],
            ]}
          />

          <div className="page-actions-center mt-2">
            <button type="button" className="btn btn-primary" disabled={saving} onClick={handleSave}>저장</button>
          </div>
        </div>

        <div className="split-right">
          <div className="section-title">미리보기</div>
          <div className="notice-preview-bar">
            <span className="notice-preview-bar-label">미리보기 템플릿</span>
            <FormSelect value={previewType} onChange={(v) => setPreviewType(v as NoticeTemplateType)} options={TEMPLATE_TYPE_OPTIONS} width={200} />
          </div>
          <div className="notice-doc-wrap">
            <div className={`notice-doc ${accentClass}`} style={{ fontFamily: design.fontFamily || 'serif' }}>
              <div className="notice-doc-letterhead">{design.letterheadText || '레터헤드 (회사/기관명)'}</div>
              <h1 className="notice-doc-title accent">내 용 증 명</h1>
              <div className="notice-doc-subject">제 : {previewTpl.title}</div>
              <div className="notice-doc-body">{previewBody}</div>
              <div className="notice-doc-date">20○○년 ○○월 ○○일</div>
              <div className="notice-doc-foot">
                <div className="notice-doc-foot-text">{design.footerText || '바닥글 안내문이 여기에 표시됩니다.'}</div>
                {design.useSeal && <div className="notice-doc-seal">직인</div>}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
