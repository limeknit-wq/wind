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
  { no: 5, label: '(필수)클린보험서비스 \'본인정보조회\' 화면출력 (경력자만)', required: true },
  { no: 6, label: '경력증명서 (경력자만, 상벌사항 포함)', required: false },
  { no: 7, label: '협회등록 신청서류 (시험합격증, 교육수료증)', required: false },
  { no: 8, label: '변액 자격 확인 서류 (해당자만)', required: false },
  { no: 9, label: '즉시상위차감확인서 (위촉제한자만)', required: false },
  { no: 10, label: '가족관계증명서(3개월내)', required: false },
];

export default function AppointDocModal({ open, onClose, data }: Props) {
  if (!open) return null;

  const handleDownload = () => { alert('파일 다운로드 기능은 준비 중입니다.'); };
  const handleAttach = () => { alert('파일첨부 기능은 준비 중입니다.'); };
  const handleDeleteFile = () => { alert('파일삭제 기능은 준비 중입니다.'); };
  const handleSave = () => { alert('저장 기능은 준비 중입니다.'); };

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog modal-xl" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h3 className="modal-title">위촉서류 확인</h3>
          <button type="button" className="modal-close" onClick={onClose}>&times;</button>
        </div>
        <div className="modal-body" style={{ display: 'flex', gap: 16 }}>
          {/* 좌측: 선택된 row 정보 */}
          <div style={{ flex: '0 0 400px', borderRight: '1px solid #ddd', paddingRight: 12 }}>
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 8 }}>※문자발송은 통신사 서버상태에 따라 최대 3시간까지 소요될 수 있습니다.</div>

            {/* 문자발송 정보 */}
            <table className="dialog-table" style={{ width: '100%', marginBottom: 12 }}>
              <thead>
                <tr>
                  <th style={{ width: 100 }}>항목</th>
                  <th>값</th>
                </tr>
              </thead>
              <tbody>
                <tr><td>전자서명 발송</td><td>{data?.signSmsSent === 'Y' ? '발송' : '-'}</td></tr>
                <tr><td>발송여부</td><td>{data?.signSmsSent || ''}</td></tr>
                <tr><td>발송일시</td><td>{data?.signSmsSentDate || ''}</td></tr>
                <tr><td>필수첨부파일</td><td>{data?.requiredAttachment || ''}</td></tr>
              </tbody>
            </table>

            {/* 위촉제한 정보 */}
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>위촉제한</div>
            <table className="dialog-table" style={{ width: '100%', marginBottom: 12 }}>
              <thead>
                <tr>
                  <th>불완전판매</th><th>수당환수</th><th>보증보험</th><th>이클린미제공</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td>{data?.restrictionMisselling || 'N'}</td>
                  <td>{data?.restrictionClawback || 'N'}</td>
                  <td>{data?.restrictionGuarantee || 'N'}</td>
                  <td>{data?.restrictionEclean || 'N'}</td>
                </tr>
              </tbody>
            </table>

            {/* 사업단 승인 정보 */}
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 4 }}>사업단 승인</div>
            <table className="dialog-table" style={{ width: '100%' }}>
              <thead>
                <tr>
                  <th>처리일자</th><th>승인결과</th><th>미결사유</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td>{data?.buApprovalDate || ''}</td>
                  <td>{data?.buProgressStatus || ''}</td>
                  <td>{data?.buRejectReason || ''}</td>
                </tr>
              </tbody>
            </table>
          </div>

          {/* 우측: 입사신청서류 */}
          <div style={{ flex: 1 }}>
            <div style={{ fontSize: 12, fontWeight: 600, marginBottom: 8 }}>입사신청서류</div>
            <table className="dialog-table" style={{ width: '100%' }}>
              <thead>
                <tr>
                  <th style={{ width: 30 }}>순번</th>
                  <th>서류명</th>
                  <th style={{ width: 200 }}>파일명</th>
                  <th style={{ width: 80 }}>사이즈</th>
                </tr>
              </thead>
              <tbody>
                {DOC_LIST.map((doc) => (
                  <tr key={doc.no}>
                    <td style={{ textAlign: 'center' }}>{doc.no}</td>
                    <td>{doc.label}</td>
                    <td></td>
                    <td></td>
                  </tr>
                ))}
              </tbody>
            </table>
            <div style={{ marginTop: 8, display: 'flex', gap: 4 }}>
              <button type="button" className="btn btn-sm" onClick={handleDownload} disabled>파일 다운로드</button>
              <button type="button" className="btn btn-sm" onClick={handleAttach} disabled>파일첨부</button>
              <button type="button" className="btn btn-danger btn-sm" onClick={handleDeleteFile} disabled>파일삭제</button>
            </div>
          </div>
        </div>
        <div className="modal-footer" style={{ display: 'flex', gap: 4, justifyContent: 'flex-end' }}>
          <button type="button" className="btn btn-primary btn-sm" onClick={handleSave}>저장</button>
          <button type="button" className="btn btn-secondary btn-sm" onClick={onClose}>닫기</button>
        </div>
      </div>
    </div>
  );
}
