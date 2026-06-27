import { useState, useCallback } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { systemApi, type MenuAuthRow } from '../../../../api/9_system';
import './admin-system.css';

/* ── 역할 정의 (매트릭스 컬럼) ── */
const ROLES: { code: string; name: string }[] = [
  { code: 'HQ_ADMIN', name: '본사관리자' },
  { code: 'COMPLIANCE', name: '준법감시인' },
  { code: 'BU_HEAD', name: '사업단장' },
  { code: 'BRANCH_HEAD', name: '지점장' },
  { code: 'STAFF', name: '내근사원' },
  { code: 'PLANNER', name: '설계사' },
];

const ROLE_FILTER_OPTIONS = [
  { value: '', label: '전체' },
  ...ROLES.map((r) => ({ value: r.code, label: r.name })),
];

export default function MenuAuth() {
  const [role, setRole] = useState('');
  const [keyword, setKeyword] = useState('');
  const [rows, setRows] = useState<MenuAuthRow[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = useCallback(async () => {
    try {
      const res = await systemApi.getMenuAuth({
        role: role || undefined,
        keyword: keyword || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setRows(list);
      setTotalCount(list.length);
    } catch {
      setRows([]);
      setTotalCount(0);
    }
  }, [role, keyword]);

  const toggle = (menuId: string, roleCode: string) => {
    setRows((prev) =>
      prev.map((r) =>
        r.menuId === menuId
          ? { ...r, roles: { ...r.roles, [roleCode]: !r.roles?.[roleCode] } }
          : r,
      ),
    );
  };

  const handleSave = async () => {
    try {
      await systemApi.saveMenuAuth(rows);
      await fetchData();
    } catch {
      /* 저장 실패 시 현재 편집 상태 유지 */
    }
  };

  /* 역할 필터 적용 시 해당 역할 컬럼만, 아니면 전체 역할 컬럼 */
  const visibleRoles = role ? ROLES.filter((r) => r.code === role) : ROLES;

  const columns = [
    { key: 'parentName', label: '대분류', width: 150, align: 'left' as const },
    { key: 'menuName', label: '메뉴', width: 220, align: 'left' as const },
    ...visibleRoles.map((r) => ({
      key: `role_${r.code}`,
      label: r.name,
      width: 100,
      render: (_v: unknown, row: MenuAuthRow) => (
        <div className="sys-matrix-check">
          <input
            type="checkbox"
            checked={!!row.roles?.[r.code]}
            onChange={() => toggle(row.menuId, r.code)}
          />
        </div>
      ),
    })),
  ];

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <SelectFilter label="역할" options={ROLE_FILTER_OPTIONS} value={role} onChange={setRole} />
          <TextFilter label="메뉴명" value={keyword} onChange={setKeyword} placeholder="메뉴명 검색" />
        </FilterRow>
      </FilterArea>

      <div className="page-top-bar mt-1">
        <span className="section-title">역할별 메뉴 권한</span>
        <div className="page-actions">
          <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
        </div>
      </div>

      <BasicTable
        columns={columns}
        data={rows}
        totalCount={totalCount}
        sortable={false}
      />
      <p className="info-text sys-note">※ 체크된 메뉴만 해당 역할 사용자에게 노출됩니다. 변경 후 반드시 저장하세요.</p>
    </div>
  );
}
