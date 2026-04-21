import { useState } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput } from '../../../components/shared/FormField';
import { OrgFilter, SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { PLANNER_STATUS_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'plannerCode', label: '설계사코드', width: 100 },
  { key: 'name', label: '이름', width: 80 },
  { key: 'phone', label: '전화번호', width: 120 },
  { key: 'email', label: '이메일', width: 160 },
  { key: 'businessUnit', label: '사업단', width: 80 },
  { key: 'branch', label: '지점', width: 80 },
  { key: 'status', label: '상태', width: 70 },
  { key: 'registerDate', label: '등록일', width: 100 },
  { key: 'licenseNo', label: '자격번호', width: 120 },
];

const dummyData = [
  { plannerCode: 'P001', name: '김설계', phone: '010-1234-5678', email: 'kim@test.com', businessUnit: '1사업단', branch: '강남지점', status: '활동', registerDate: '2024-03-01', licenseNo: 'LIC-2024-001' },
  { plannerCode: 'P002', name: '박설계', phone: '010-2345-6789', email: 'park@test.com', businessUnit: '2사업단', branch: '서초지점', status: '활동', registerDate: '2024-05-15', licenseNo: 'LIC-2024-002' },
  { plannerCode: 'P003', name: '이설계', phone: '010-3456-7890', email: 'lee@test.com', businessUnit: '1사업단', branch: '송파지점', status: '휴면', registerDate: '2023-11-20', licenseNo: 'LIC-2023-003' },
  { plannerCode: 'P004', name: '최설계', phone: '010-4567-8901', email: 'choi@test.com', businessUnit: '3사업단', branch: '마포지점', status: '해촉', registerDate: '2023-06-10', licenseNo: 'LIC-2023-004' },
  { plannerCode: 'P005', name: '정설계', phone: '010-5678-9012', email: 'jung@test.com', businessUnit: '2사업단', branch: '영등포지점', status: '대기', registerDate: '2026-04-01', licenseNo: 'LIC-2026-005' },
];

export default function PlannerList() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['', '', '', '']);
  const [status, setStatus] = useState('');
  const [searchName, setSearchName] = useState('');
  const [selectedPlanner, setSelectedPlanner] = useState<typeof dummyData[0] | null>(null);
  const [showModal, setShowModal] = useState(false);

  const handleSearch = () => { /* noop */ };

  const handleRowClick = (row: typeof dummyData[0]) => {
    setSelectedPlanner(row);
    setShowModal(true);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SelectFilter label="상태" options={PLANNER_STATUS_OPTIONS} value={status} onChange={setStatus} />
          <SearchInput placeholder="설계사명" value={searchName} onChange={setSearchName} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="설계사 목록"
        totalCount={totalCount}
        onRowClick={handleRowClick}
      />

      {showModal && selectedPlanner && (
        <div
          style={{
            position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
            background: 'rgba(0,0,0,0.5)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            zIndex: 1000,
          }}
          onClick={() => setShowModal(false)}
        >
          <div
            style={{
              background: 'var(--bg-primary)', borderRadius: 8, padding: 24,
              width: 600, maxHeight: '80vh', overflowY: 'auto',
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <h3 style={{ margin: 0, color: 'var(--text-primary)' }}>설계사 상세정보</h3>
              <button className="btn btn-sm" onClick={() => setShowModal(false)}>X</button>
            </div>
            <FormTable
              title="기본정보"
              fields={[
                [
                  { label: '설계사코드', value: <FormInput value={selectedPlanner.plannerCode} readOnly width={120} /> },
                  { label: '이름', value: <FormInput value={selectedPlanner.name} readOnly width={100} /> },
                ],
                [
                  { label: '전화번호', value: <FormInput value={selectedPlanner.phone} readOnly width={140} /> },
                  { label: '이메일', value: <FormInput value={selectedPlanner.email} readOnly width={200} /> },
                ],
                [
                  { label: '사업단', value: <FormInput value={selectedPlanner.businessUnit} readOnly width={120} /> },
                  { label: '지점', value: <FormInput value={selectedPlanner.branch} readOnly width={120} /> },
                ],
                [
                  { label: '상태', value: <FormInput value={selectedPlanner.status} readOnly width={100} /> },
                  { label: '등록일', value: <FormInput value={selectedPlanner.registerDate} readOnly width={120} /> },
                ],
                [
                  { label: '자격번호', value: <FormInput value={selectedPlanner.licenseNo} readOnly width={160} /> },
                ],
              ]}
            />
          </div>
        </div>
      )}
    </div>
  );
}
