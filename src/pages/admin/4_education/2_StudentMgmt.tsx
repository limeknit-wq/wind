import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { COMPLETION_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'studentCode', label: '수강생코드', width: 100 },
  { key: 'name', label: '이름', width: 100 },
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'lectureName', label: '강의명', width: 200 },
  { key: 'enrollDate', label: '등록일', width: 100 },
  { key: 'completeDate', label: '수료일', width: 100 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'score', label: '점수', width: 60, align: 'center' as const },
];

const dummyData = [
  { studentCode: 'STU-001', name: '김수강', plannerCode: 'P001', lectureName: '변액보험 상품교육', enrollDate: '2026-03-25', completeDate: '2026-04-03', status: '이수', score: 92 },
  { studentCode: 'STU-002', name: '박수강', plannerCode: 'P002', lectureName: '영업 커뮤니케이션 스킬', enrollDate: '2026-04-05', completeDate: '', status: '미이수', score: 0 },
  { studentCode: 'STU-003', name: '이수강', plannerCode: 'P003', lectureName: '보험업법 기초', enrollDate: '2026-04-10', completeDate: '', status: '미이수', score: 0 },
  { studentCode: 'STU-004', name: '최수강', plannerCode: 'P004', lectureName: '변액보험 상품교육', enrollDate: '2026-03-25', completeDate: '2026-04-03', status: '이수', score: 85 },
  { studentCode: 'STU-005', name: '정수강', plannerCode: 'P005', lectureName: '온라인 세일즈 기법', enrollDate: '2026-03-01', completeDate: '2026-03-28', status: '이수', score: 78 },
];

export default function StudentMgmt() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [studentName, setStudentName] = useState('');
  const [lectureName, setLectureName] = useState('');
  const [status, setStatus] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SearchInput placeholder="수강생명" value={studentName} onChange={setStudentName} />
          <SearchInput placeholder="강의명" value={lectureName} onChange={setLectureName} />
          <SelectFilter label="상태" options={COMPLETION_STATUS_OPTIONS} value={status} onChange={setStatus} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="수강생 관리" totalCount={totalCount} />
    </div>
  );
}
