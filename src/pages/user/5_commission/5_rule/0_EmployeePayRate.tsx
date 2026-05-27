import { useState, useCallback, useEffect } from 'react';
import { commissionApi } from '../../../../api/5_commission';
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

/* ── 왼쪽 사원목록 그리드 컬럼 (SP 33개 컬럼 매핑) ── */
const employeeColumns = [
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'positionName', label: '직책명', width: 60 },
  { key: 'resignedStatus', label: '재직구분', width: 60 },
  { key: 'lifeFirstGradeName', label: '생보초회등급명', width: 100 },
  { key: 'lifeFirstRate', label: '생보초회지급율', width: 90 },
  { key: 'lifeFirstStandard', label: '수수료지급기준', width: 100 },
  { key: 'lifeRetentionGradeName', label: '생보유지등급명', width: 100 },
  { key: 'lifeRetentionRate', label: '생보유지지급율', width: 90 },
  { key: 'lifeRetentionStandard', label: '유지지급기준', width: 90 },
  { key: 'nonlifeFirstGradeName', label: '손보초회등급명', width: 100 },
  { key: 'nonlifeFirstRate', label: '손보초회지급율', width: 90 },
  { key: 'nonlifeFirstStandard', label: '손보지급기준', width: 90 },
  { key: 'nonlifeRetentionGradeName', label: '손보유지등급명', width: 100 },
  { key: 'nonlifeRetentionRate', label: '손보유지지급율', width: 90 },
  { key: 'nonlifeRetentionStandard', label: '손보유지지급기준', width: 100 },
  { key: 'generalGradeName', label: '일반등급명', width: 80 },
  { key: 'generalRate', label: '일반지급율', width: 80 },
  { key: 'generalStandard', label: '일반지급기준', width: 90 },
  { key: 'autoGradeName', label: '자동차등급명', width: 90 },
  { key: 'autoRate', label: '자동차지급율', width: 90 },
  { key: 'autoStandard', label: '자동차지급기준', width: 100 },
  { key: 'reserveGradeName', label: '적립등급명', width: 80 },
  { key: 'reserveRate', label: '적립율', width: 70 },
  { key: 'reserveStandard', label: '적립기준', width: 80 },
];

/* ── 등급 구성 정보: label, SP gradeTable, rateField label, key prefix ── */
interface GradeConfig {
  label: string;
  gradeTable: string;
  rateLabel: string;
  standardLabel: string;
  gradeKey: string;
  gradeNameKey: string;
  rateKey: string;
  standardKey: string;
}

const GRADE_CONFIGS: GradeConfig[] = [
  { label: '생보초회등급', gradeTable: '수수료등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'lifeFirstGrade', gradeNameKey: 'lifeFirstGradeName', rateKey: 'lifeFirstRate', standardKey: 'lifeFirstStandard' },
  { label: '생보유지등급', gradeTable: '유지등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'lifeRetentionGrade', gradeNameKey: 'lifeRetentionGradeName', rateKey: 'lifeRetentionRate', standardKey: 'lifeRetentionStandard' },
  { label: '손보초회등급', gradeTable: '수수료등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'nonlifeFirstGrade', gradeNameKey: 'nonlifeFirstGradeName', rateKey: 'nonlifeFirstRate', standardKey: 'nonlifeFirstStandard' },
  { label: '손보유지등급', gradeTable: '유지등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'nonlifeRetentionGrade', gradeNameKey: 'nonlifeRetentionGradeName', rateKey: 'nonlifeRetentionRate', standardKey: 'nonlifeRetentionStandard' },
  { label: '일반등급', gradeTable: '일반등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'generalGrade', gradeNameKey: 'generalGradeName', rateKey: 'generalRate', standardKey: 'generalStandard' },
  { label: '자동차등급', gradeTable: '자동차등급', rateLabel: '지급율', standardLabel: '지급기준', gradeKey: 'autoGrade', gradeNameKey: 'autoGradeName', rateKey: 'autoRate', standardKey: 'autoStandard' },
  { label: '수수료적립율', gradeTable: '적립등급', rateLabel: '적립율', standardLabel: '적립기준', gradeKey: 'reserveGrade', gradeNameKey: 'reserveGradeName', rateKey: 'reserveRate', standardKey: 'reserveStandard' },
];

/* ── SP 응답 → 프론트 필드 매핑 ── */
function mapRow(r: any) {
  return {
    employeeName: r['사원명'] ?? '',
    employeeCode: r['사원코드'] ?? '',
    positionCode: r['직책코드'] ?? '',
    positionName: r['직책명'] ?? '',
    resignedStatus: r['재직구분'] ?? '',
    // 생보초회 (수수료등급)
    lifeFirstGrade: r['수수료등급'] ?? '',
    lifeFirstGradeName: r['수수료등급명'] ?? '',
    lifeFirstRate: r['수수료지급율'] ?? 0,
    lifeFirstStandard: r['수수료지급기준'] ?? '',
    // 생보유지
    lifeRetentionGrade: r['유지등급'] ?? '',
    lifeRetentionGradeName: r['유지등급명'] ?? '',
    lifeRetentionRate: r['유지지급율'] ?? 0,
    lifeRetentionStandard: r['유지지급기준'] ?? '',
    // 손보초회
    nonlifeFirstGrade: r['손보등급'] ?? '',
    nonlifeFirstGradeName: r['손보등급명'] ?? '',
    nonlifeFirstRate: r['손보지급율'] ?? 0,
    nonlifeFirstStandard: r['손보지급기준'] ?? '',
    // 손보유지
    nonlifeRetentionGrade: r['손보유지등급'] ?? '',
    nonlifeRetentionGradeName: r['손보유지등급명'] ?? '',
    nonlifeRetentionRate: r['손보유지지급율'] ?? 0,
    nonlifeRetentionStandard: r['손보유지지급기준'] ?? '',
    // 자동차
    autoGrade: r['자동차등급'] ?? '',
    autoGradeName: r['자동차등급명'] ?? '',
    autoRate: r['자동차지급율'] ?? 0,
    autoStandard: r['자동차지급기준'] ?? '',
    // 일반
    generalGrade: r['일반등급'] ?? '',
    generalGradeName: r['일반등급명'] ?? '',
    generalRate: r['일반지급율'] ?? 0,
    generalStandard: r['일반지급기준'] ?? '',
    // 적립
    reserveGrade: r['적립등급'] ?? '',
    reserveGradeName: r['적립등급명'] ?? '',
    reserveRate: r['적립율'] ?? 0,
    reserveStandard: r['적립기준'] ?? '',
  };
}

/* ── 등급 조회 다이얼로그 ── */
function GradeLookupDialog({
  open,
  onClose,
  onSelect,
  gradeTable,
  title,
}: {
  open: boolean;
  onClose: () => void;
  onSelect: (row: any) => void;
  gradeTable: string;
  title: string;
}) {
  const [grades, setGrades] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!open || !gradeTable) return;
    setLoading(true);
    setGrades([]);
    (async () => {
      try {
        const res = await commissionApi.getEmployeePayRateGrades({ gradeTable });
        const d = res.data;
        const items = Array.isArray(d) ? d : d.content ?? [];
        setGrades(items);
      } catch (e) {
        console.error('등급 조회 실패', e);
        setGrades([]);
      } finally {
        setLoading(false);
      }
    })();
  }, [open, gradeTable]);

  if (!open) return null;

  return (
    <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.4)', zIndex: 9999, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <div style={{ background: '#fff', borderRadius: 6, padding: 16, minWidth: 500, maxHeight: '70vh', display: 'flex', flexDirection: 'column', boxShadow: '0 4px 20px rgba(0,0,0,0.3)' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
          <h3 style={{ margin: 0, fontSize: 14 }}>{title}</h3>
          <button onClick={onClose} style={{ border: 'none', background: 'none', cursor: 'pointer', fontSize: 18 }}>X</button>
        </div>
        {loading ? (
          <div style={{ padding: 20, textAlign: 'center' }}>조회 중...</div>
        ) : (
          <div style={{ overflow: 'auto', flex: 1 }}>
            <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 12 }}>
              <thead>
                <tr style={{ background: '#f0f0f0', position: 'sticky', top: 0 }}>
                  <th style={thStyle}>등급</th>
                  <th style={thStyle}>등급명</th>
                  <th style={thStyle}>등급구분</th>
                  <th style={thStyle}>지급기준</th>
                  <th style={thStyle}>지급율</th>
                </tr>
              </thead>
              <tbody>
                {grades.map((g, i) => (
                  <tr
                    key={i}
                    style={{ cursor: 'pointer' }}
                    onClick={() => { onSelect(g); onClose(); }}
                    onMouseEnter={e => (e.currentTarget.style.background = '#e8f0fe')}
                    onMouseLeave={e => (e.currentTarget.style.background = '')}
                  >
                    <td style={tdStyle}>{g['등급'] ?? ''}</td>
                    <td style={tdStyle}>{g['등급명'] ?? ''}</td>
                    <td style={tdStyle}>{g['등급구분'] ?? ''}</td>
                    <td style={tdStyle}>{g['지급기준'] ?? ''}</td>
                    <td style={{ ...tdStyle, textAlign: 'right' }}>{formatNumber(g['지급율'])}</td>
                  </tr>
                ))}
                {grades.length === 0 && (
                  <tr><td colSpan={5} style={{ textAlign: 'center', padding: 20 }}>데이터 없음</td></tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

const thStyle: React.CSSProperties = { padding: '4px 8px', borderBottom: '1px solid #ccc', textAlign: 'left', whiteSpace: 'nowrap' };
const tdStyle: React.CSSProperties = { padding: '3px 8px', borderBottom: '1px solid #eee', whiteSpace: 'nowrap' };

function formatNumber(val: any): string {
  if (val == null) return '';
  const n = Number(val);
  return isNaN(n) ? String(val) : n.toFixed(3);
}

/* ── 메인 컴포넌트 ── */
export default function EmployeePayRate() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeCode, setEmployeeCode] = useState('');
  const [_employeeName, setEmployeeName] = useState('');
  const [resignedStatus, setResignedStatus] = useState('재직');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  // right panel: selected employee
  const [selectedRow, setSelectedRow] = useState<any | null>(null);

  // grade lookup dialog
  const [gradeDialogOpen, setGradeDialogOpen] = useState(false);
  const [gradeDialogConfig, setGradeDialogConfig] = useState<GradeConfig | null>(null);

  const fetchData = useCallback(async () => {
    try {
      const res = await commissionApi.getEmployeePayRate({
        storeCode: getStoreCode(orgValues),
        employeeCode: employeeCode || undefined,
        resignedStatus: resignedStatus || undefined,
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      const mapped = items.map(mapRow);
      setData(mapped);
      setTotalCount(d.totalElements ?? mapped.length);
      setSelectedRow(null);
    } catch (e) {
      console.error('사원지급율 조회 실패', e);
    }
  }, [orgValues, employeeCode, resignedStatus]);

  const handleRowClick = useCallback((_row: any, index: number) => {
    setSelectedRow(data[index] ?? null);
  }, [data]);

  const openGradeLookup = (config: GradeConfig) => {
    setGradeDialogConfig(config);
    setGradeDialogOpen(true);
  };

  const handleGradeSelect = (gradeRow: any) => {
    if (!selectedRow || !gradeDialogConfig) return;
    const updated = { ...selectedRow };
    updated[gradeDialogConfig.gradeKey] = gradeRow['등급'] ?? '';
    updated[gradeDialogConfig.gradeNameKey] = gradeRow['등급명'] ?? '';
    updated[gradeDialogConfig.rateKey] = gradeRow['지급율'] ?? 0;
    updated[gradeDialogConfig.standardKey] = gradeRow['지급기준'] ?? '';
    setSelectedRow(updated);
    // also update in data array
    setData(prev => prev.map(r => r.employeeCode === updated.employeeCode ? updated : r));
  };

  const clearGrade = (config: GradeConfig) => {
    if (!selectedRow) return;
    const updated = { ...selectedRow };
    updated[config.gradeKey] = '';
    updated[config.gradeNameKey] = '';
    updated[config.rateKey] = 0;
    updated[config.standardKey] = '';
    setSelectedRow(updated);
    setData(prev => prev.map(r => r.employeeCode === updated.employeeCode ? updated : r));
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

      <div style={{ display: 'flex', gap: 8 }}>
        {/* Left: employee list (70%) */}
        <div style={{ flex: 7, minWidth: 0 }}>
          <BasicTable
            columns={employeeColumns}
            data={data}
            totalCount={totalCount}
            title="사원지급율등록(A)"
            pageSize={10000}
            onRowClick={handleRowClick}
            selectedIndex={selectedRow ? data.findIndex(r => r.employeeCode === selectedRow.employeeCode) : -1}
          />
        </div>

        {/* Right: detail panel (30%) */}
        <div style={{ flex: 3, minWidth: 280, border: '1px solid #ccc', borderRadius: 4, padding: 12, fontSize: 12, background: '#fafafa' }}>
          {selectedRow ? (
            <>
              <div style={{ marginBottom: 12, borderBottom: '1px solid #ddd', paddingBottom: 8 }}>
                <span style={{ fontWeight: 'bold', marginRight: 12 }}>사원</span>
                <span style={{ marginRight: 8 }}>{selectedRow.employeeCode}</span>
                <span style={{ marginRight: 8 }}>{selectedRow.employeeName}</span>
                <span>{selectedRow.positionName}</span>
              </div>

              {GRADE_CONFIGS.map(config => (
                <div key={config.gradeKey} style={{ display: 'flex', alignItems: 'center', marginBottom: 6, gap: 4 }}>
                  <span style={{ width: 90, fontWeight: 500, flexShrink: 0 }}>{config.label}</span>
                  <input
                    type="text"
                    readOnly
                    value={selectedRow[config.gradeNameKey] ?? ''}
                    style={{ width: 90, fontSize: 11, padding: '2px 4px', border: '1px solid #ccc' }}
                  />
                  <button
                    onClick={() => openGradeLookup(config)}
                    style={{ padding: '1px 6px', fontSize: 12, cursor: 'pointer', border: '1px solid #aaa', background: '#fff' }}
                    title="등급 조회"
                  >Q</button>
                  <button
                    onClick={() => clearGrade(config)}
                    style={{ padding: '1px 6px', fontSize: 12, cursor: 'pointer', border: '1px solid #aaa', background: '#fff' }}
                    title="초기화"
                  >..</button>
                  <span style={{ marginLeft: 4, flexShrink: 0 }}>{config.rateLabel}</span>
                  <input
                    type="text"
                    readOnly
                    value={formatNumber(selectedRow[config.rateKey])}
                    style={{ width: 60, fontSize: 11, padding: '2px 4px', border: '1px solid #ccc', textAlign: 'right' }}
                  />
                  <span style={{ marginLeft: 4, flexShrink: 0 }}>{config.standardLabel}</span>
                  <input
                    type="text"
                    readOnly
                    value={selectedRow[config.standardKey] ?? ''}
                    style={{ width: 50, fontSize: 11, padding: '2px 4px', border: '1px solid #ccc' }}
                  />
                </div>
              ))}
            </>
          ) : (
            <div style={{ color: '#999', textAlign: 'center', paddingTop: 40 }}>
              좌측 목록에서 사원을 선택하세요
            </div>
          )}
        </div>
      </div>

      {/* Grade Lookup Dialog */}
      <GradeLookupDialog
        open={gradeDialogOpen}
        onClose={() => setGradeDialogOpen(false)}
        onSelect={handleGradeSelect}
        gradeTable={gradeDialogConfig?.gradeTable ?? ''}
        title={gradeDialogConfig ? `${gradeDialogConfig.label} 조회` : '등급 조회'}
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
