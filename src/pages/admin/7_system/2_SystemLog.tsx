import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { LOG_ACTION_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'logDate', label: '일시', width: 100 },
  { key: 'logTime', label: '시간', width: 80 },
  { key: 'adminId', label: '관리자ID', width: 100 },
  { key: 'adminName', label: '관리자명', width: 100 },
  { key: 'action', label: '액션', width: 80 },
  { key: 'module', label: '모듈', width: 120 },
  { key: 'ipAddress', label: 'IP주소', width: 130 },
  { key: 'detail', label: '상세', width: 200 },
  { key: 'result', label: '결과', width: 80 },
];

const dummyData = [
  { logDate: '2026-04-14', logTime: '09:15:32', adminId: 'admin01', adminName: '김관리', action: '로그인', module: '인증', ipAddress: '192.168.1.101', detail: '로그인 성공', result: '성공' },
  { logDate: '2026-04-14', logTime: '09:20:15', adminId: 'admin01', adminName: '김관리', action: '조회', module: '설계사관리', ipAddress: '192.168.1.101', detail: '설계사 목록 조회', result: '성공' },
  { logDate: '2026-04-14', logTime: '10:05:48', adminId: 'admin02', adminName: '박관리', action: '수정', module: '상품관리', ipAddress: '192.168.1.102', detail: '상품정보 수정 (PRD-001)', result: '성공' },
  { logDate: '2026-04-14', logTime: '11:30:22', adminId: 'admin03', adminName: '이관리', action: '다운로드', module: '정산관리', ipAddress: '192.168.1.103', detail: '정산 내역 엑셀 다운로드', result: '성공' },
  { logDate: '2026-04-14', logTime: '14:45:10', adminId: 'admin01', adminName: '김관리', action: '삭제', module: '게시판관리', ipAddress: '192.168.1.101', detail: '게시글 삭제 (BRD-052)', result: '성공' },
];

export default function SystemLog() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [action, setAction] = useState('');
  const [adminId, setAdminId] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="조회기간" />
          <SelectFilter label="액션" options={LOG_ACTION_OPTIONS} value={action} onChange={setAction} />
          <SearchInput placeholder="관리자ID" value={adminId} onChange={setAdminId} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="시스템 로그" totalCount={totalCount} />
    </div>
  );
}
