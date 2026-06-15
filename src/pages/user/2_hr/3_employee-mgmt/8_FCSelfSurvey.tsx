import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { DateRangeFilter } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import EmployeeSurveyModal from './EmployeeSurveyModal';

const columns = [
  { key: 'applicantName', label: '성명', width: 90 },
  { key: 'phone', label: '연락처', width: 120 },
  { key: 'careerText', label: '보험경력', width: 100 },
  { key: 'currentAffiliation', label: '현/전 소속', width: 160 },
  { key: 'desiredBranch', label: '희망지점', width: 140 },
  { key: 'writtenDate', label: '작성일', width: 100 },
  { key: 'agreedText', label: '개인정보동의', width: 90 },
  { key: 'registeredText', label: '등록일시', width: 150 },
];

export default function FCSelfSurvey() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [applicantName, setApplicantName] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');

  const [modalOpen, setModalOpen] = useState(false);
  const [modalMode, setModalMode] = useState<'create' | 'view'>('create');
  const [selectedId, setSelectedId] = useState<number | null>(null);

  const fetchData = (page = 0) => {
    hrApi.getEmployeeSurveys({
      applicantName: applicantName || undefined,
      writtenDateFrom: startDate || undefined,
      writtenDateTo: endDate || undefined,
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      const items = (result.content ?? result ?? []).map((r: any) => ({
        ...r,
        agreedText: r.agreedYn === 'T' ? '동의' : '미동의',
        registeredText: r.registeredAt ? String(r.registeredAt).replace('T', ' ').slice(0, 16) : '',
      }));
      setData(Array.isArray(items) ? items : []);
      const total = result.totalElements ?? (Array.isArray(items) ? items.length : 0);
      setTotalCount(total);
      setTotalPages(Math.ceil(total / 20));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => fetchData(0);
  const handlePageChange = (page: number) => fetchData(page);

  const openCreate = () => { setModalMode('create'); setSelectedId(null); setModalOpen(true); };
  const openView = (row: any) => { setModalMode('view'); setSelectedId(row.id); setModalOpen(true); };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={handleSearch}
        extraButtons={
          <button type="button" className="btn btn-primary" onClick={openCreate}>등록</button>
        }
      >
        <FilterRow>
          <span className="filter-label">성명</span>
          <input
            type="text"
            className="filter-input"
            value={applicantName}
            onChange={(e) => setApplicantName(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleSearch()}
            style={{ width: 120 }}
          />
          <DateRangeFilter
            label="작성일"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당월', '전월', '전체']}
          />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="설계사 자가설문"
        totalCount={totalCount}
        currentPage={currentPage}
        totalPages={totalPages}
        onPageChange={handlePageChange}
        onRowClick={openView}
      />
      <EmployeeSurveyModal
        open={modalOpen}
        mode={modalMode}
        surveyId={selectedId}
        onClose={() => setModalOpen(false)}
        onSaved={() => fetchData(0)}
      />
    </div>
  );
}
