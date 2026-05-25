import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import BasicTable from '../../../components/shared/BasicTable';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { LECTURE_CATEGORY_OPTIONS, COURSE_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'lectureCode', label: '강의코드', width: 100 },
  { key: 'lectureName', label: '강의명', width: 200 },
  { key: 'instructorName', label: '강사명', width: 100 },
  { key: 'category', label: '카테고리', width: 100 },
  { key: 'startDate', label: '시작일', width: 100 },
  { key: 'endDate', label: '종료일', width: 100 },
  { key: 'location', label: '장소', width: 120 },
  { key: 'capacity', label: '정원', width: 60, align: 'center' as const },
  { key: 'enrolled', label: '수강인원', width: 80, align: 'center' as const },
  { key: 'status', label: '상태', width: 80 },
];

const dummyData = [
  { lectureCode: 'LEC-001', lectureName: '변액보험 상품교육', instructorName: '김강사', category: '상품교육', startDate: '2026-04-01', endDate: '2026-04-03', location: '본사 3층', capacity: 30, enrolled: 25, status: '완료' },
  { lectureCode: 'LEC-002', lectureName: '영업 커뮤니케이션 스킬', instructorName: '박강사', category: '영업스킬', startDate: '2026-04-10', endDate: '2026-04-11', location: '본사 5층', capacity: 40, enrolled: 32, status: '진행중' },
  { lectureCode: 'LEC-003', lectureName: '보험업법 기초', instructorName: '이강사', category: '법정교육', startDate: '2026-04-15', endDate: '2026-04-15', location: '온라인', capacity: 100, enrolled: 45, status: '예정' },
  { lectureCode: 'LEC-004', lectureName: '팀장 리더십 과정', instructorName: '최강사', category: '리더십', startDate: '2026-04-20', endDate: '2026-04-22', location: '연수원', capacity: 20, enrolled: 18, status: '예정' },
  { lectureCode: 'LEC-005', lectureName: '온라인 세일즈 기법', instructorName: '정강사', category: '온라인', startDate: '2026-03-01', endDate: '2026-03-31', location: '온라인', capacity: 200, enrolled: 156, status: '완료' },
];

export default function LectureList() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [category, setCategory] = useState('');
  const [status, setStatus] = useState('');
  const [lectureName, setLectureName] = useState('');

  const handleSearch = () => { /* noop */ };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="카테고리" options={LECTURE_CATEGORY_OPTIONS} value={category} onChange={setCategory} />
          <SelectFilter label="상태" options={COURSE_STATUS_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="강의명" value={lectureName} onChange={setLectureName} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="강의 목록" totalCount={totalCount} />
    </div>
  );
}
