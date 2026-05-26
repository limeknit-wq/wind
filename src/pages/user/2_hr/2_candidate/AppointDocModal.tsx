import { useState, useEffect } from 'react';
import { hrApi } from '../../../../api/2_hr';

interface Props {
  open: boolean;
  onClose: () => void;
  data?: any; // selected row data
}

const DOC_LIST = [
  { no: 1, label: '(필수)FC위촉계약서', required: true },
  { no: 2, label: '(필수)신분증사본', required: true },
  { no: 3, label: '(필수)통장사본', required: true },
  { no: 4, label: '(필수)주민등록초본 또는 등본 (3개월이내)', required: true },
  { no: 5, label: '(필수)E클린보험서비스 \'본인정보조회\' 화면출력 (경력자만)', required: true },
  { no: 6, label: '경력증명서 (경력자만, 상벌사항 포함)', required: false },
  { no: 7, label: '협회등록 신청서류 (시험합격증, 교육수료증)', required: false },
  { no: 8, label: '변액 자격 확인 서류 (해당자만)', required: false },
  { no: 9, label: '즉시상위차감확인서 (위촉제한자만)', required: false },
  { no: 10, label: '가족관계증명서(3개월내)', required: false },
];

export default function AppointDocModal({ open, onClose, data }: Props) {
  const [selectedFiles, setSelectedFiles] = useState<number[]>([]);
  const [selectedDoc, setSelectedDoc] = useState<number | null>(null);
  const [uploadedFiles, setUploadedFiles] = useState<{ no: number; fileName: string; size: string }[]>([]);

  const [docChecks, setDocChecks] = useState<Record<number, boolean>>(() => {
    const init: Record<number, boolean> = {};
    DOC_LIST.forEach((d) => { init[d.no] = false; });
    return init;
  });

  // 모달 열릴 때 파일 목록 조회
  useEffect(() => {
    if (open && data?.employeeCode) {
      hrApi.getCandidateFiles({ employeeCode: data.employeeCode }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? result;
        if (Array.isArray(items)) {
          setUploadedFiles(items.map((f: any) => ({
            no: f.no ?? 0,
            fileName: f.fileName ?? '',
            size: f.size ?? '',
          })));
        }
      }).catch(() => {
        setUploadedFiles([]);
      });
    } else if (open) {
      setUploadedFiles([]);
    }
  }, [open, data?.employeeCode]);

  if (!open) return null;

  const handleFileCheckToggle = (no: number) => {
    setSelectedFiles((prev) =>
      prev.includes(no) ? prev.filter((n) => n !== no) : [...prev, no]
    );
  };

  const handleFileCheckAll = (checked: boolean) => {
    setSelectedFiles(checked ? uploadedFiles.map((f) => f.no) : []);
  };

  const handleDocCheckToggle = (no: number) => {
    setDocChecks((prev) => ({ ...prev, [no]: !prev[no] }));
  };

  const handleDownload = () => { alert('파일 다운로드 기능은 준비 중입니다.'); };
  const handleUpload = () => { alert('파일업로드 기능은 준비 중입니다.'); };
  const handleDeleteFile = () => { alert('파일삭제 기능은 준비 중입니다.'); };
  const handleSave = () => { alert('저장 기능은 준비 중입니다.'); };

  const fileCount = uploadedFiles.length;

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog" style={{ minWidth: 700, maxWidth: 800 }} onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h3 className="modal-title">위촉서류조회</h3>
          <button type="button" className="modal-close" onClick={onClose}>&times;</button>
        </div>
        <div className="modal-body" style={{ padding: '8px 12px' }}>
          {/* 섹션 헤더 + 버튼 */}
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 6 }}>
            <span style={{ fontSize: 12, fontWeight: 600 }}>◈ 위촉서류 업로드</span>
            <div style={{ display: 'flex', gap: 4 }}>
              <button type="button" className="btn btn-sm" onClick={handleDownload}>파일 다운로드</button>
              <button type="button" className="btn btn-sm" onClick={handleUpload}>파일업로드</button>
              <button type="button" className="btn btn-danger btn-sm" onClick={handleDeleteFile}>파일삭제</button>
              <button type="button" className="btn btn-primary btn-sm" onClick={handleSave}>저장</button>
              <button type="button" className="btn btn-secondary btn-sm" onClick={onClose}>닫기</button>
            </div>
          </div>

          {/* 상단: 업로드된 파일 테이블 */}
          <table className="dialog-table" style={{ width: '100%', marginBottom: 8 }}>
            <thead>
              <tr>
                <th style={{ width: 30 }}>
                  <input
                    type="checkbox"
                    checked={uploadedFiles.length > 0 && selectedFiles.length === uploadedFiles.length}
                    onChange={(e) => handleFileCheckAll(e.target.checked)}
                  />
                </th>
                <th style={{ width: 40 }}>순번</th>
                <th>파일명</th>
                <th style={{ width: 80 }}>사이즈</th>
              </tr>
            </thead>
            <tbody>
              {uploadedFiles.length === 0 ? (
                <tr>
                  <td colSpan={4} style={{ textAlign: 'center', padding: '20px 0', color: '#999', fontSize: 12 }}>
                    업로드된 파일이 없습니다.
                  </td>
                </tr>
              ) : (
                uploadedFiles.map((file) => (
                  <tr key={file.no}>
                    <td style={{ textAlign: 'center' }}>
                      <input
                        type="checkbox"
                        checked={selectedFiles.includes(file.no)}
                        onChange={() => handleFileCheckToggle(file.no)}
                      />
                    </td>
                    <td style={{ textAlign: 'center' }}>{file.no}</td>
                    <td>{file.fileName}</td>
                    <td style={{ textAlign: 'right' }}>{file.size}</td>
                  </tr>
                ))
              )}
            </tbody>
          </table>

          {/* 건수 표시 */}
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 8, fontSize: 12 }}>
            <span style={{ fontWeight: 600, minWidth: 30, textAlign: 'center' }}>{fileCount}</span>
            <span>건</span>
          </div>

          {/* 하단: 입사신청서류 체크리스트 */}
          <table className="dialog-table" style={{ width: '100%' }}>
            <thead>
              <tr>
                <th style={{ width: 40 }}>No</th>
                <th style={{ width: 30 }}>
                  <input type="checkbox" disabled />
                </th>
                <th>입사신청서류</th>
              </tr>
            </thead>
            <tbody>
              {DOC_LIST.map((doc) => (
                <tr
                  key={doc.no}
                  style={{
                    cursor: 'pointer',
                    backgroundColor: selectedDoc === doc.no ? '#3a7bd5' : undefined,
                    color: selectedDoc === doc.no ? '#fff' : undefined,
                  }}
                  onClick={() => setSelectedDoc(doc.no)}
                >
                  <td style={{ textAlign: 'center' }}>{doc.no}</td>
                  <td style={{ textAlign: 'center' }}>
                    <input
                      type="checkbox"
                      checked={docChecks[doc.no] ?? false}
                      onChange={(e) => { e.stopPropagation(); handleDocCheckToggle(doc.no); }}
                    />
                  </td>
                  <td>{doc.label}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
