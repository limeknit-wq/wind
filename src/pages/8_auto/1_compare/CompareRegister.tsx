import FormTable from '../../../components/shared/FormTable';

const vehicleFields = [
  [{ label: '차량번호' }, { label: '차명' }],
  [{ label: '연식' }, { label: '차종' }],
  [{ label: 'cc/톤' }, { label: '차량가액' }],
];

const contractorFields = [
  [{ label: '계약자명' }, { label: '생년월일' }],
  [{ label: '휴대전화' }, { label: '메일주소' }],
];

const compareFields = [
  [{ label: '보험사1' }, { label: '보험료1' }],
  [{ label: '보험사2' }, { label: '보험료2' }],
  [{ label: '보험사3' }, { label: '보험료3' }],
];

export default function CompareRegister() {
  const handleSave = () => {};
  const handleReset = () => {};

  return (
    <div className="page-content">
      <div className="card">
        <div className="card-header">
          <h6 className="mb-0">비교견적 등록</h6>
        </div>
        <div className="card-body" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <FormTable title="차량정보" fields={vehicleFields} />
          <FormTable title="계약자정보" fields={contractorFields} />
          <FormTable title="보험사별 비교견적" fields={compareFields} />

          <div style={{ display: 'flex', justifyContent: 'center', gap: '8px' }}>
            <button type="button" className="btn btn-sm btn-primary" onClick={handleSave}>저장</button>
            <button type="button" className="btn btn-sm btn-outline-secondary" onClick={handleReset}>초기화</button>
          </div>
        </div>
      </div>
    </div>
  );
}
