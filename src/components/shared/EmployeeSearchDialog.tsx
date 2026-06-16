import { useState, useEffect, useCallback, useRef } from 'react';
import { OrgFilter, getStoreCode, getLastSearchInputValue } from './FilterField';
import { hrApi } from '../../api/2_hr';
import apiClient from '../../api/client';
import { MEGALIFE_ONLY, getMegalifeStoreCodes } from '../../store/orgStore';

/** 메가라이프 전용 모드: 결과를 메가라이프 소속(점포코드 기준) 직원으로만 필터 */
function filterMegalifeEmployees(items: any[]): any[] {
  if (!MEGALIFE_ONLY || !Array.isArray(items)) return items;
  const allowed = getMegalifeStoreCodes();
  if (allowed.size === 0) return items; // 트리 미로딩 시 누수 방지 위해 그대로 (드물게)
  return items.filter((e) => allowed.has(e.storeCode) || allowed.has(e.directStore));
}

export interface EmployeeSearchResult {
  employeeCode: string;
  employeeName: string;
}

interface Props {
  open: boolean;
  onClose: () => void;
  onSelect: (emp: EmployeeSearchResult) => void;
  title?: string;
}

/** 재직구분 코드→한글명 매핑 (EmployeeService.EMPLOYMENT_TYPE_MAP 동일) */
const EMPLOYMENT_TYPE_MAP: Record<string, string> = {
  '001': '위촉', '002': '해촉', '003': '후보자',
  '100': '재직', '101': '퇴직', '102': '후보자',
};

const COLUMNS = [
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '사원명', width: 80 },
  { key: 'rankName', label: '직급', width: 80 },
  { key: 'employmentType', label: '재직구분', width: 70 },
  { key: 'joinDate', label: '입사일자', width: 90 },
  { key: 'storeName', label: '소속조직명', width: 200 },
  { key: 'birthDate', label: '생년월일', width: 80 },
];

function formatDate(val?: string): string {
  if (!val) return '';
  const d = val.replace(/[^0-9]/g, '');
  if (d.length === 8) return `${d.slice(0, 4)}-${d.slice(4, 6)}-${d.slice(6)}`;
  return val;
}

function extractBirthDate(residentNumber?: string): string {
  if (!residentNumber || residentNumber.length < 6) return '';
  const prefix = residentNumber.slice(0, 6);
  const yy = parseInt(prefix.slice(0, 2), 10);
  const century = yy > 30 ? '19' : '20';
  return `${century}${prefix.slice(0, 2)}-${prefix.slice(2, 4)}-${prefix.slice(4, 6)}`;
}

export default function EmployeeSearchDialog({ open, onClose, onSelect, title = '사용자 선택' }: Props) {
  const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [employeeName, setEmployeeName] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');
  const [mobile, setMobile] = useState('');
  const [residentNumber, setResidentNumber] = useState('');
  const [uniqueNumber, setUniqueNumber] = useState('');
  const [includeRetired, setIncludeRetired] = useState(true);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(false);
  const [selectedCode, setSelectedCode] = useState<string | null>(null);
  const prevOpen = useRef(false);

  const doSearch = useCallback((storeCode?: string, empName?: string, empCode?: string, retired?: boolean, resNum?: string, uniNum?: string) => {
    setLoading(true);
    apiClient.get('/v1/hr/employees', {
      params: {
        storeCode: storeCode || undefined,
        employeeName: empName || undefined,
        employeeCode: empCode || undefined,
        employmentType: retired ? undefined : '재직',
        residentNumber: resNum || undefined,
        uniqueNumber: uniNum || undefined,
        includeSubOrg: storeCode ? 'Y' : undefined,
        page: 0,
        size: 500,
      },
      skipLoading: true,
    } as any).then((res) => {
      const result = res.data as any;
      const rawItems = (result.content ?? result) as any[];
      const items = filterMegalifeEmployees(Array.isArray(rawItems) ? rawItems : []);
      setData(items);
      setTotalCount(items.length);
    }).catch(() => {
      setData([]);
      setTotalCount(0);
    }).finally(() => setLoading(false));
  }, []);

  // 다이얼로그 열릴 때: SearchInput에서 입력한 값이 있으면 자동 검색
  useEffect(() => {
    if (open && !prevOpen.current) {
      setData([]);
      setTotalCount(0);
      setSelectedCode(null);
      const term = getLastSearchInputValue().trim();
      if (term) {
        const isCode = /\d/.test(term);
        if (isCode) {
          setEmployeeCode(term);
          setEmployeeName('');
          doSearch(undefined, undefined, term, includeRetired);
        } else {
          setEmployeeName(term);
          setEmployeeCode('');
          doSearch(undefined, term, undefined, includeRetired);
        }
      } else {
        setEmployeeName('');
        setEmployeeCode('');
      }
    }
    prevOpen.current = open;
  }, [open, doSearch, includeRetired]);

  const handleSearch = () => {
    const trimmedName = employeeName.trim();
    const trimmedCode = employeeCode.trim();
    if (trimmedName !== employeeName) setEmployeeName(trimmedName);
    if (trimmedCode !== employeeCode) setEmployeeCode(trimmedCode);
    doSearch(getStoreCode(orgValues), trimmedName, trimmedCode, includeRetired, residentNumber.trim(), uniqueNumber.trim());
  };

  const handleSelect = (emp: any) => {
    onSelect({ employeeCode: emp.employeeCode, employeeName: emp.employeeName });
    onClose();
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter') handleSearch();
  };

  if (!open) return null;

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog modal-lg" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h3 className="modal-title">{title}</h3>
          <button type="button" className="modal-close" onClick={onClose}>&times;</button>
        </div>
        <div className="modal-body">
          {/* 필터 영역 */}
          <div className="dialog-filters">
            <div className="dialog-filter-row">
              <OrgFilter values={orgValues} onChange={setOrgValues} />
            </div>
            <div className="dialog-filter-row">
              <span className="filter-label">사원</span>
              <input type="text" className="filter-input" value={employeeName}
                onChange={(e) => setEmployeeName(e.target.value)} onKeyDown={handleKeyDown}
                placeholder="사원명" style={{ width: 80 }} />
              <span className="filter-label">사번</span>
              <input type="text" className="filter-input" value={employeeCode}
                onChange={(e) => setEmployeeCode(e.target.value)} onKeyDown={handleKeyDown}
                placeholder="사번" style={{ width: 80 }} />
              <span className="filter-label">휴대폰</span>
              <input type="text" className="filter-input" value={mobile}
                onChange={(e) => setMobile(e.target.value)} onKeyDown={handleKeyDown}
                placeholder="" style={{ width: 100 }} />
              <span className="filter-label">주민번호</span>
              <input type="text" className="filter-input" value={residentNumber}
                onChange={(e) => setResidentNumber(e.target.value)} onKeyDown={handleKeyDown}
                placeholder="" style={{ width: 120 }} />
              <span className="filter-label">고유번호</span>
              <input type="text" className="filter-input" value={uniqueNumber}
                onChange={(e) => setUniqueNumber(e.target.value)} onKeyDown={handleKeyDown}
                placeholder="" style={{ width: 120 }} />
              <label className="filter-checkbox" style={{ marginLeft: 8 }}>
                <input type="checkbox" checked={includeRetired}
                  onChange={(e) => setIncludeRetired(e.target.checked)} />
                퇴직자
              </label>
              <button type="button" className="btn btn-primary btn-sm" onClick={handleSearch}
                style={{ marginLeft: 8 }}>조회</button>
            </div>
          </div>

          {/* 결과 그리드 */}
          <div className="dialog-result-header">
            <span>조회된 사용자</span>
            <span style={{ float: 'right' }}>[총 {totalCount.toLocaleString()} 건]</span>
          </div>
          <div className="dialog-table-wrap">
            <table className="dialog-table">
              <thead>
                <tr>
                  {COLUMNS.map((col) => (
                    <th key={col.key} style={{ width: col.width, minWidth: col.width }}>{col.label}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr><td colSpan={COLUMNS.length} style={{ textAlign: 'center', padding: 20 }}>조회 중...</td></tr>
                ) : data.length === 0 ? (
                  <tr><td colSpan={COLUMNS.length} style={{ textAlign: 'center', padding: 20 }}>데이터 없음</td></tr>
                ) : (
                  data.map((row) => (
                    <tr key={row.employeeCode}
                      className={selectedCode === row.employeeCode ? 'selected' : ''}
                      onClick={() => setSelectedCode(row.employeeCode)}
                      onDoubleClick={() => handleSelect(row)}>
                      {COLUMNS.map((col) => {
                        let val = row[col.key] ?? '';
                        if (col.key === 'joinDate') val = formatDate(val);
                        if (col.key === 'employmentType') val = EMPLOYMENT_TYPE_MAP[val] ?? val;
                        if (col.key === 'birthDate') {
                          // actualBirthday(실제생일) 우선, 없으면 residentNumber 앞6자리에서 추출
                          val = row.actualBirthday ? formatDate(row.actualBirthday) : extractBirthDate(row.residentNumber);
                        }
                        if (col.key === 'storeName') val = row.storeName || row.orgName || '';
                        return <td key={col.key}>{val}</td>;
                      })}
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
        <div className="modal-footer">
          <button type="button" className="btn btn-secondary" onClick={onClose}>닫기</button>
        </div>
      </div>
    </div>
  );
}
