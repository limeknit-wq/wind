import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { OrgFilter, SelectFilter, DateFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormSearchField } from '../../../../components/shared/FormField';
import { dbApi } from '../../../../api/14_db';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'distributionDate', label: '분배일자', width: 100 },
  { key: 'dbType', label: 'DB구분', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'employeeCode', label: '설계사코드', width: 90 },
  { key: 'employeeName', label: '설계사명', width: 70 },
  { key: 'distributionCount', label: '분배건수', width: 90, align: 'right' as const },
  { key: 'contactedCount', label: '접촉건수', width: 90, align: 'right' as const },
  { key: 'contractCount', label: '계약건수', width: 90, align: 'right' as const },
  { key: 'distributionStatus', label: '분배상태', width: 80, align: 'center' as const },
  { key: 'memo', label: '메모', width: 180 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터/입력 옵션 ── */
const DB_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: 'TM', value: 'TM' },
  { label: '온라인', value: 'ON' },
  { label: '제휴', value: 'PT' },
  { label: '기타', value: 'ETC' },
];

const DB_TYPE_INPUT_OPTIONS = [
  { label: 'TM', value: 'TM' },
  { label: '온라인', value: 'ON' },
  { label: '제휴', value: 'PT' },
  { label: '기타', value: 'ETC' },
];

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '분배완료', value: 'D' },
  { label: '진행중', value: 'P' },
  { label: '마감', value: 'C' },
];

export default function DbDistribution() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [distributionDate, setDistributionDate] = useState('');
  const [dbType, setDbType] = useState('');
  const [distributionStatus, setDistributionStatus] = useState('');

  // 분배 입력 상태
  const [targetDbType, setTargetDbType] = useState('TM');
  const [targetEmployeeCode, setTargetEmployeeCode] = useState('');
  const [targetEmployeeName, setTargetEmployeeName] = useState('');
  const [targetCount, setTargetCount] = useState('');
  const [targetMemo, setTargetMemo] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    dbApi.getDistributions({
      storeCode: getStoreCode(orgValues),
      distributionDate: distributionDate ? distributionDate.replace(/-/g, '') : undefined,
      dbType: dbType || undefined,
      distributionStatus: distributionStatus || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  const handleDistribute = () => {
    dbApi.saveDistribution({
      dbType: targetDbType || undefined,
      distributionDate: distributionDate ? distributionDate.replace(/-/g, '') : undefined,
      targetStoreCode: getStoreCode(orgValues),
      targetEmployeeCode: targetEmployeeCode || undefined,
      distributionCount: targetCount ? Number(targetCount) : undefined,
      memo: targetMemo || undefined,
    }).then(() => {
      fetchData();
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateFilter label="분배일자" value={distributionDate} onChange={setDistributionDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="DB구분" value={dbType} onChange={setDbType} options={DB_TYPE_OPTIONS} />
          <SelectFilter label="분배상태" value={distributionStatus} onChange={setDistributionStatus} options={STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>

      <div className="mt-1">
        <FormTable
          title="DB 분배"
          fields={[
            [
              { label: 'DB구분', value: <FormSelect value={targetDbType} onChange={setTargetDbType} options={DB_TYPE_INPUT_OPTIONS} width={120} /> },
              {
                label: '대상설계사',
                value: (
                  <FormSearchField
                    codeValue={targetEmployeeCode}
                    onCodeChange={setTargetEmployeeCode}
                    nameValue={targetEmployeeName}
                    onSearch={() => setEmployeeDialogOpen(true)}
                    codeWidth={80}
                    nameWidth={140}
                  />
                ),
              },
              { label: '분배건수', value: <FormInput type="number" value={targetCount} onChange={setTargetCount} width={120} /> },
            ],
            [
              { label: '메모', value: <FormInput value={targetMemo} onChange={setTargetMemo} width={400} />, span: 3 },
            ],
          ]}
        />
      </div>

      <div className="page-actions">
        <button type="button" className="btn btn-primary" onClick={handleDistribute}>분배 실행</button>
      </div>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="분배 현황"
        totalCount={totalCount}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setTargetEmployeeCode(emp.employeeCode);
          setTargetEmployeeName(emp.employeeName);
        }}
        title="설계사 선택"
      />
    </div>
  );
}
