import { useState, useCallback, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect } from '../../../../components/shared/FormField';
import { systemApi, type CommonCode } from '../../../../api/9_system';
import './admin-system.css';

const USE_YN_OPTIONS = [
  { value: '', label: '전체' },
  { value: 'Y', label: '사용' },
  { value: 'N', label: '미사용' },
];

const USE_YN_FORM_OPTIONS = [
  { value: 'Y', label: '사용' },
  { value: 'N', label: '미사용' },
];

const groupColumns = [
  { key: 'groupCode', label: '그룹코드', width: 120 },
  { key: 'groupName', label: '그룹명', width: 180, align: 'left' as const },
];

const codeColumns = [
  { key: 'code', label: '코드', width: 110 },
  { key: 'codeName', label: '코드명', width: 200, align: 'left' as const },
  { key: 'sortOrder', label: '정렬', width: 70, align: 'right' as const },
  {
    key: 'useYn',
    label: '사용',
    width: 70,
    render: (v: string) => (
      <span className={`sys-badge ${v === 'Y' ? 'sys-badge--success' : 'sys-badge--neutral'}`}>
        {v === 'Y' ? '사용' : '미사용'}
      </span>
    ),
  },
  { key: 'remarks', label: '비고', width: 160, align: 'left' as const },
];

const EMPTY_FORM: Partial<CommonCode> = {
  groupCode: '', groupName: '', code: '', codeName: '', sortOrder: 0, useYn: 'Y', remarks: '',
};

export default function CodeMgmt() {
  const [useYn, setUseYn] = useState('');
  const [keyword, setKeyword] = useState('');

  const [data, setData] = useState<CommonCode[]>([]);
  const [selectedGroup, setSelectedGroup] = useState<string>('');
  const [selectedGroupIndex, setSelectedGroupIndex] = useState<number>(-1);
  const [selectedCodeIndex, setSelectedCodeIndex] = useState<number>(-1);
  const [form, setForm] = useState<Partial<CommonCode>>(EMPTY_FORM);

  const fetchData = useCallback(async () => {
    try {
      const res = await systemApi.getCodes({
        useYn: useYn || undefined,
        keyword: keyword || undefined,
      });
      const list = Array.isArray(res.data) ? res.data : [];
      setData(list);
      setSelectedGroup('');
      setSelectedGroupIndex(-1);
      setSelectedCodeIndex(-1);
    } catch {
      setData([]);
    }
  }, [useYn, keyword]);

  /* 코드그룹 목록 (groupCode 기준 중복 제거) */
  const groups = useMemo(() => {
    const map = new Map<string, { groupCode: string; groupName: string }>();
    for (const c of data) {
      if (!map.has(c.groupCode)) map.set(c.groupCode, { groupCode: c.groupCode, groupName: c.groupName });
    }
    return Array.from(map.values());
  }, [data]);

  /* 선택 그룹의 코드 목록 */
  const codesInGroup = useMemo(
    () => (selectedGroup ? data.filter((c) => c.groupCode === selectedGroup) : []),
    [data, selectedGroup],
  );

  const handleGroupClick = (row: { groupCode: string; groupName: string }, index: number) => {
    setSelectedGroup(row.groupCode);
    setSelectedGroupIndex(index);
    setSelectedCodeIndex(-1);
    setForm({ ...EMPTY_FORM, groupCode: row.groupCode, groupName: row.groupName });
  };

  const handleCodeClick = (row: CommonCode, index: number) => {
    setSelectedCodeIndex(index);
    setForm({ ...row });
  };

  const handleNew = () => {
    setSelectedCodeIndex(-1);
    const grp = groups.find((g) => g.groupCode === selectedGroup);
    setForm({ ...EMPTY_FORM, groupCode: grp?.groupCode ?? '', groupName: grp?.groupName ?? '' });
  };

  const handleSave = async () => {
    try {
      await systemApi.saveCode(form);
      await fetchData();
    } catch {
      /* 저장 실패 시 목록 유지 */
    }
  };

  const setField = (key: keyof CommonCode, value: string) =>
    setForm((prev) => ({ ...prev, [key]: key === 'sortOrder' ? Number(value) || 0 : value }));

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <SelectFilter label="사용여부" options={USE_YN_OPTIONS} value={useYn} onChange={setUseYn} />
          <TextFilter label="검색어" value={keyword} onChange={setKeyword} placeholder="그룹코드/코드명" />
        </FilterRow>
      </FilterArea>

      <div className="split-layout mt-1">
        <div className="split-left">
          <BasicTable
            columns={groupColumns}
            data={groups}
            title="코드그룹"
            totalCount={groups.length}
            selectedIndex={selectedGroupIndex}
            onRowClick={handleGroupClick}
          />
        </div>

        <div className="split-right">
          <div className="form-stack">
            <BasicTable
              columns={codeColumns}
              data={codesInGroup}
              title={selectedGroup ? `코드 목록 (${selectedGroup})` : '코드 목록'}
              totalCount={codesInGroup.length}
              selectedIndex={selectedCodeIndex}
              onRowClick={handleCodeClick}
            />

            <FormTable
              title={selectedCodeIndex >= 0 ? '코드 상세' : '코드 등록'}
              fields={[
                [
                  { label: '그룹코드', value: <FormInput value={form.groupCode ?? ''} onChange={(v) => setField('groupCode', v)} width={140} readOnly />, required: true },
                  { label: '그룹명', value: <FormInput value={form.groupName ?? ''} onChange={(v) => setField('groupName', v)} width={200} /> },
                ],
                [
                  { label: '코드', value: <FormInput value={form.code ?? ''} onChange={(v) => setField('code', v)} width={140} />, required: true },
                  { label: '코드명', value: <FormInput value={form.codeName ?? ''} onChange={(v) => setField('codeName', v)} width={200} />, required: true },
                ],
                [
                  { label: '정렬순서', value: <FormInput type="number" value={String(form.sortOrder ?? 0)} onChange={(v) => setField('sortOrder', v)} width={100} /> },
                  { label: '사용여부', value: <FormSelect value={form.useYn ?? ''} onChange={(v) => setField('useYn', v)} options={USE_YN_FORM_OPTIONS} width={120} /> },
                ],
                [
                  { label: '비고', value: <FormInput value={form.remarks ?? ''} onChange={(v) => setField('remarks', v)} width={400} />, span: 3 },
                ],
              ]}
            />
            <div className="page-actions-center">
              <button type="button" className="btn btn-outline-secondary" onClick={handleNew} disabled={!selectedGroup}>신규</button>
              <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
