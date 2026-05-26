import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  RadioFilter,
  SearchInput,
  getStoreCode,
} from '../../../../components/shared/FilterField';
import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

/* 왼쪽 사원목록 그리드 컬럼 */
const employeeColumns = [
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'positionName', label: '직책명', width: 60 },
  { key: 'resignedStatus', label: '재직구분', width: 60 },
  { key: 'lifeFirstGrade', label: '생보초회등급명', width: 100 },
  { key: 'lifeFirstRate', label: '생보초회지급율', width: 90 },
  { key: 'commissionPayStandard', label: '수수료지급기준', width: 100 },
  { key: 'lifeRetentionGrade', label: '생보유지등급명', width: 100 },
  { key: 'lifeRetentionRate', label: '생보유지지급율', width: 90 },
  { key: 'retentionPayStandard', label: '유지지급기준', width: 90 },
  { key: 'nonlifeFirstGrade', label: '손보초회등급명', width: 100 },
  { key: 'nonlifeFirstRate', label: '손보초회지급율', width: 90 },
  { key: 'nonlifePayStandard', label: '손보지급기준', width: 90 },
  { key: 'nonlifeRetentionRate', label: '손보유지지급율', width: 90 },
  { key: 'nonlifeRetentionStandard', label: '손보유지지급기준', width: 100 },
  { key: 'generalGrade', label: '일반등급명', width: 80 },
  { key: 'generalRate', label: '일반지급율', width: 80 },
  { key: 'generalStandard', label: '일반지급기준', width: 90 },
  { key: 'autoGrade', label: '자동차등급명', width: 90 },
  { key: 'autoRate', label: '자동차지급율', width: 90 },
  { key: 'autoStandard', label: '자동차지급기준', width: 100 },
  { key: 'reserveGrade', label: '적립등급명', width: 80 },
  { key: 'reserveRate', label: '적립율', width: 70 },
  { key: 'reserveStandard', label: '적립기준', width: 80 },
];

export default function EmployeePayRate() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [resignedStatus, setResignedStatus] = useState('재직');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    // TODO: 백엔드 API 연결
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <span className="filter-label">·사원</span>
          <SearchInput value={employeeCode} onChange={setEmployeeCode} placeholder="" onSearch={() => setEmployeeDialogOpen(true)} />
          <RadioFilter
            label="·재직구분"
            name="resignedStatus"
            value={resignedStatus}
            onChange={setResignedStatus}
            options={[
              { label: '재직', value: '재직' },
              { label: '퇴직', value: '퇴직' },
              { label: '전체', value: '' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={employeeColumns}
        data={data}
        totalCount={totalCount}
        title="사원지급율등록(A)"
        pageSize={10000}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeCode(emp.employeeCode);
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
