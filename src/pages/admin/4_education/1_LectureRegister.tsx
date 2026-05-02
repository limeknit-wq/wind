import { useState } from 'react';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../components/shared/FormField';
import { LECTURE_CATEGORY_OPTIONS } from '../../../constants/options';

export default function LectureRegister() {
  const [lectureCode, setLectureCode] = useState('');
  const [lectureName, setLectureName] = useState('');
  const [instructorName, setInstructorName] = useState('');
  const [category, setCategory] = useState('');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [location, setLocation] = useState('');
  const [capacity, setCapacity] = useState('');
  const [content, setContent] = useState('');
  const [remark, setRemark] = useState('');

  const handleSave = () => { /* noop */ };
  const handleReset = () => {
    setLectureCode('');
    setLectureName('');
    setInstructorName('');
    setCategory('');
    setStartDate('');
    setEndDate('');
    setLocation('');
    setCapacity('');
    setContent('');
    setRemark('');
  };

  return (
    <div className="page-content">
      <div className="form-stack">
        <FormTable
          title="강의정보"
          fields={[
            [
              { label: '강의코드', value: <FormInput value={lectureCode} onChange={setLectureCode} width={120} /> },
              { label: '강의명', value: <FormInput value={lectureName} onChange={setLectureName} width={300} />, span: 3 },
            ],
            [
              { label: '강사명', value: <FormInput value={instructorName} onChange={setInstructorName} width={140} /> },
              { label: '카테고리', value: <FormSelect value={category} onChange={setCategory} options={LECTURE_CATEGORY_OPTIONS} width={120} /> },
            ],
            [
              { label: '시작일', value: <FormDate value={startDate} onChange={setStartDate} /> },
              { label: '종료일', value: <FormDate value={endDate} onChange={setEndDate} /> },
            ],
            [
              { label: '장소', value: <FormInput value={location} onChange={setLocation} width={200} /> },
              { label: '정원', value: <FormInput value={capacity} onChange={setCapacity} type="number" width={80} /> },
            ],
          ]}
        />
        <FormTable
          title="상세정보"
          fields={[
            [
              { label: '교육내용', value: <FormTextarea value={content} onChange={setContent} width={400} rows={5} />, span: 3 },
            ],
            [
              { label: '비고', value: <FormTextarea value={remark} onChange={setRemark} width={400} rows={3} />, span: 3 },
            ],
          ]}
        />
      </div>
      <div className="page-actions-center">
        <button className="btn btn-outline-secondary" onClick={handleReset}>초기화</button>
        <button className="btn btn-primary" onClick={handleSave}>저장</button>
      </div>
    </div>
  );
}
