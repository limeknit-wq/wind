import { useEffect, useRef, useState } from 'react';
import FormTable from '../../../../components/shared/FormTable';
import { FormInput, FormSelect, FormTextarea } from '../../../../components/shared/FormField';
import { DownloadIcon, UploadIcon } from '../../../../components/shared/icons';
import { noticeApi } from '../../../../api/13_notice';
import type { NoticeTemplate, NoticeTemplateType } from '../../../../types/notice';
import { TEMPLATE_TYPE_OPTIONS, templateTypeLabel, defaultTemplates } from '../utils/templates';
import '../13_notice.css';

const USE_OPTIONS = [
  { label: '사용', value: 'Y' },
  { label: '미사용', value: 'N' },
];

export default function TemplateMgmt() {
  const fileRef = useRef<HTMLInputElement>(null);
  const [templates, setTemplates] = useState<NoticeTemplate[]>(defaultTemplates());
  const [selectedId, setSelectedId] = useState<string>(templates[0]?.id || '');
  const [draft, setDraft] = useState<NoticeTemplate>(templates[0]);
  const [saving, setSaving] = useState(false);

  const fetchData = () => {
    noticeApi.getTemplates().then((res) => {
      const result = res.data as any;
      const arr = Array.isArray(result) ? result : (result?.content ?? []);
      const list: NoticeTemplate[] = Array.isArray(arr) && arr.length > 0 ? arr : defaultTemplates();
      setTemplates(list);
      setSelectedId(list[0]?.id || '');
      setDraft(list[0]);
    }).catch(() => {
      const list = defaultTemplates();
      setTemplates(list);
      setSelectedId(list[0]?.id || '');
      setDraft(list[0]);
    });
  };

  useEffect(() => { fetchData(); }, []);

  const handleSelect = (tpl: NoticeTemplate) => {
    setSelectedId(tpl.id);
    setDraft(tpl);
  };

  const set = <K extends keyof NoticeTemplate>(key: K, value: NoticeTemplate[K]) =>
    setDraft((prev) => ({ ...prev, [key]: value }));

  const handleSave = async () => {
    if (!draft?.name?.trim()) { window.alert('템플릿명을 입력하세요.'); return; }
    setSaving(true);
    try {
      await noticeApi.saveTemplate(draft);
      window.alert('템플릿이 저장되었습니다.');
      fetchData();
    } catch {
      window.alert('저장에 실패했습니다. (서버 연결 확인)');
    } finally {
      setSaving(false);
    }
  };

  const handleUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const f = e.target.files?.[0];
    if (f) {
      set('attachmentFormName', f.name);
      window.alert(`양식 "${f.name}"이(가) 첨부되었습니다. 저장 시 반영됩니다.`);
    }
    if (fileRef.current) fileRef.current.value = '';
  };

  const handleDownloadForm = () => {
    if (!draft?.attachmentFormName) {
      window.alert('다운로드할 별첨 서식이 없습니다.');
      return;
    }
    window.alert(`별첨 서식 "${draft.attachmentFormName}" 다운로드를 요청했습니다. (서버 연결 시 제공)`);
  };

  return (
    <div className="page-content">
      <div className="split-layout">
        <div className="split-left">
          <div className="section-title">템플릿 10종</div>
          <ul className="notice-tpl-list">
            {templates.map((tpl) => (
              <li
                key={tpl.id}
                className={`notice-tpl-item${selectedId === tpl.id ? ' active' : ''}`}
                onClick={() => handleSelect(tpl)}
              >
                <div>{tpl.name || templateTypeLabel(tpl.type)}</div>
                <div className="notice-tpl-item-type">{templateTypeLabel(tpl.type)}</div>
              </li>
            ))}
          </ul>
        </div>

        <div className="split-right">
          {!draft ? (
            <div className="info-box">좌측에서 템플릿을 선택하세요.</div>
          ) : (
            <div className="form-stack">
              <FormTable
                title="템플릿 작성"
                fields={[
                  [
                    { label: '종류', required: true, value: <FormSelect value={draft.type} onChange={(v) => set('type', v as NoticeTemplateType)} options={TEMPLATE_TYPE_OPTIONS} width={160} /> },
                    { label: '사용여부', value: <FormSelect value={draft.useYn || 'Y'} onChange={(v) => set('useYn', v as 'Y' | 'N')} options={USE_OPTIONS} width={120} /> },
                  ],
                  [
                    { label: '템플릿명', required: true, value: <FormInput value={draft.name} onChange={(v) => set('name', v)} width={300} /> },
                    { label: '공문 제목', value: <FormInput value={draft.title} onChange={(v) => set('title', v)} width={300} /> },
                  ],
                  [
                    { label: '본문', span: 3, value: <FormTextarea value={draft.body} onChange={(v) => set('body', v)} rows={12} width={400} placeholder="치환 토큰: {수신인} {발신인} {청구금액} {기한}" /> },
                  ],
                  [
                    {
                      label: '별첨 서식',
                      span: 3,
                      value: (
                        <div className="flex-row gap-8">
                          <FormInput value={draft.attachmentFormName || ''} onChange={(v) => set('attachmentFormName', v)} width={240} />
                          <button type="button" className="btn btn-sm btn-outline-primary" onClick={() => fileRef.current?.click()}>
                            <UploadIcon size={14} /> 양식 업로드
                          </button>
                          <button type="button" className="btn btn-sm" onClick={handleDownloadForm}>
                            <DownloadIcon size={14} /> 서식 다운로드
                          </button>
                          <input ref={fileRef} type="file" className="notice-file-input" onChange={handleUpload} />
                        </div>
                      ),
                    },
                  ],
                ]}
              />

              <div className="page-actions-center">
                <button type="button" className="btn btn-primary" disabled={saving} onClick={handleSave}>저장</button>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
