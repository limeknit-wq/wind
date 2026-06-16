import React, { useState, useEffect, useRef, useId, useMemo } from 'react';
import { SearchIcon } from './icons';
import { orgStore, useOrgTree, MEGALIFE_ONLY, MEGALIFE_ORG_CODE, type OrgTreeNode } from '../../store/orgStore';
import {
  LIFE_INSURANCE_OPTIONS,
  NON_LIFE_INSURANCE_OPTIONS,
} from '../../constants/options';

type OptionInput = string | { label: string; value: string };

function normalizeOptions(options: OptionInput[]): { label: string; value: string }[] {
  return options.map((opt) =>
    typeof opt === 'string' ? { label: opt, value: opt } : opt,
  );
}

/**
 * OrgFilter 조직 드롭다운에서 선택된 값 중 가장 하위(구체적인) 점포코드를 추출합니다.
 * API 호출 시 storeCode 파라미터로 사용합니다.
 *
 * @example
 * const [orgValues, setOrgValues] = useState<string[]>(['', '', '', '', '']);
 * // API 호출 시:
 * contractApi.getContracts({ storeCode: getStoreCode(orgValues), ... });
 */
export function getStoreCode(values: string[]): string | undefined {
  const selected = [...values].reverse().find((v) => v) || undefined;
  // 메가라이프 전용 모드: 조직 미선택 시 메가라이프 코드를 기본값으로 강제하여
  // 백엔드가 전 회사 데이터를 반환하지 않도록 한다.
  if (!selected && MEGALIFE_ONLY) return MEGALIFE_ORG_CODE;
  return selected;
}

/* ========== OrgFilter ========== */
interface OrgFilterProps {
  values?: string[];
  onChange?: (values: string[]) => void;
  /** 표시할 드롭다운 수: 1~5 (사업단~팀). 기본값 5 */
  maxLevel?: number;
  label?: string;
}

/** 트리에서 storeCode로 노드 찾기 */
function findNode(nodes: OrgTreeNode[], code: string): OrgTreeNode | undefined {
  for (const n of nodes) {
    if (n.storeCode === code) return n;
    const found = findNode(n.children, code);
    if (found) return found;
  }
  return undefined;
}

const EMPTY_5 = ['', '', '', '', ''];

export function OrgFilter({ values, onChange, maxLevel = 5, label = '조직' }: OrgFilterProps) {
  const tree = useOrgTree();
  const [internal, setInternal] = useState<string[]>(EMPTY_5);
  const controlled = values !== undefined;
  // 외부 values 길이가 maxLevel보다 작으면 패딩
  const raw = controlled ? values : internal;
  const current = raw.length >= maxLevel ? raw : [...raw, ...Array(maxLevel - raw.length).fill('')];

  useEffect(() => {
    orgStore.fetch();
  }, []);

  // orgStore가 사업단 레벨을 roots로 반환. 단일 노드면 자식으로 내려감 (메가라이프만 있는 경우)
  const baseRoots = (tree.length === 1 && tree[0].children.length > 0) ? tree[0].children : tree;
  // 첫 칸(회사 레벨)에 메가라이프가 있으면 메가라이프만 노출하고 고정한다. (다른 회사 숨김)
  const megaCompany = baseRoots.find((n) => n.storeCode === MEGALIFE_ORG_CODE);
  const lockFirst = !!megaCompany;
  const roots = megaCompany ? [megaCompany] : baseRoots;

  // 각 레벨의 옵션 계산 (계단식, 최대 5단계)
  const level0Nodes = roots;
  // 첫 칸을 고정하는 경우 둘째 칸(사업단)은 메가라이프의 자식으로 항상 채운다 (current[0]에 의존하지 않음)
  const level1Nodes = lockFirst
    ? (megaCompany?.children || [])
    : (current[0] ? (findNode(roots, current[0])?.children || []) : []);
  const level2Nodes = current[1] ? (findNode(roots, current[1])?.children || []) : [];
  const level3Nodes = current[2] ? (findNode(roots, current[2])?.children || []) : [];
  const level4Nodes = current[3] ? (findNode(roots, current[3])?.children || []) : [];

  const allLevels: OrgTreeNode[][] = [level0Nodes, level1Nodes, level2Nodes, level3Nodes, level4Nodes];
  const levels = allLevels.slice(0, maxLevel);

  const handleChange = (index: number, value: string) => {
    const next = current.slice(0, maxLevel);
    next[index] = value;
    // 하위 레벨 초기화
    for (let i = index + 1; i < maxLevel; i++) {
      next[i] = '';
    }
    if (!controlled) setInternal(next);
    onChange?.(next);
  };

  return (
    <>
      <span className="filter-label">{label}</span>
      {levels.map((nodes, i) => {
        const locked = lockFirst && i === 0;
        return (
          <select
            key={i}
            className="filter-select"
            value={locked ? MEGALIFE_ORG_CODE : (current[i] || '')}
            disabled={locked}
            onChange={(e) => handleChange(i, e.target.value)}
          >
            {locked ? (
              <option value={MEGALIFE_ORG_CODE}>{megaCompany?.storeName || '메가라이프'}</option>
            ) : (
              <>
                <option value="">전체</option>
                {nodes.map((node) => (
                  <option key={node.storeCode} value={node.storeCode}>
                    {node.storeName}
                  </option>
                ))}
              </>
            )}
          </select>
        );
      })}
    </>
  );
}

/* ========== DateRangeFilter ========== */
interface DateRangeFilterProps {
  label?: string;
  startDate?: string;
  endDate?: string;
  onStartDateChange?: (value: string) => void;
  onEndDateChange?: (value: string) => void;
  showQuickButtons?: boolean;
  quickButtons?: string[];
}

function formatDate(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function getMonthRange(offset: number): { start: string; end: string } {
  const now = new Date();
  const year = now.getFullYear();
  const month = now.getMonth() + offset;
  const start = new Date(year, month, 1);
  const end = new Date(year, month + 1, 0);
  return { start: formatDate(start), end: formatDate(end) };
}

export function DateRangeFilter({
  label = '기간',
  startDate = '',
  endDate = '',
  onStartDateChange,
  onEndDateChange,
  showQuickButtons = true,
  quickButtons,
}: DateRangeFilterProps) {
  const [activeQuick, setActiveQuick] = useState<string>('');
  const btnLabels = quickButtons || ['당월', '전월', '전전월', '전체'];

  const handleQuick = (type: string) => {
    setActiveQuick(type);
    let range: { start: string; end: string };
    switch (type) {
      case '당일': {
        const today = formatDate(new Date());
        onStartDateChange?.(today);
        onEndDateChange?.(today);
        return;
      }
      case '당월':
        range = getMonthRange(0);
        break;
      case '전월':
        range = getMonthRange(-1);
        break;
      case '전전월':
        range = getMonthRange(-2);
        break;
      case '전체':
        onStartDateChange?.('2000-01-01');
        onEndDateChange?.('9999-12-31');
        return;
      default:
        return;
    }
    onStartDateChange?.(range.start);
    onEndDateChange?.(range.end);
  };

  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="date"
        className="filter-date"
        value={startDate}
        max="9999-12-31"
        onChange={(e) => {
          setActiveQuick('');
          onStartDateChange?.(e.target.value);
        }}
      />
      <span className="filter-separator">~</span>
      <input
        type="date"
        className="filter-date"
        value={endDate}
        max="9999-12-31"
        onChange={(e) => {
          setActiveQuick('');
          onEndDateChange?.(e.target.value);
        }}
      />
      {showQuickButtons && (
        <div className="filter-quick-btns">
          {btnLabels.map((btnLabel) => (
            <button
              key={btnLabel}
              type="button"
              className={`filter-quick-btn${activeQuick === btnLabel ? ' active' : ''}`}
              onClick={() => handleQuick(btnLabel)}
            >
              {btnLabel}
            </button>
          ))}
        </div>
      )}
    </>
  );
}

/* ========== SelectFilter ========== */
interface SelectFilterProps {
  label: string;
  value?: string;
  onChange?: (value: string) => void;
  options?: OptionInput[];
  width?: number;
  disabled?: boolean;
}

export function SelectFilter({ label, value = '', onChange, options = [], width, disabled }: SelectFilterProps) {
  const normalized = normalizeOptions(options);
  return (
    <>
      <span className="filter-label">{label}</span>
      <select
        className="filter-select"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
        style={width ? { width } : undefined}
        disabled={disabled}
      >
        {normalized.map((opt) => (
          <option key={opt.value} value={opt.value}>
            {opt.label}
          </option>
        ))}
      </select>
    </>
  );
}

/* ========== TextFilter ========== */
interface TextFilterProps {
  label: string;
  value?: string;
  onChange?: (value: string) => void;
  placeholder?: string;
  width?: number;
  type?: string;
  min?: number;
  max?: number;
}

export function TextFilter({ label, value = '', onChange, placeholder, width, type = 'text', min, max }: TextFilterProps) {
  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type={type}
        className="filter-input"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
        placeholder={placeholder}
        style={width ? { width } : undefined}
        min={min}
        max={max}
      />
    </>
  );
}

/* ========== DateFilter (single date) ========== */
interface DateFilterProps {
  label: string;
  value?: string;
  onChange?: (value: string) => void;
  disabled?: boolean;
}

export function DateFilter({ label, value = '', onChange, disabled }: DateFilterProps) {
  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="date"
        className="filter-date"
        value={value}
        max="9999-12-31"
        onChange={(e) => onChange?.(e.target.value)}
        disabled={disabled}
      />
    </>
  );
}

/* ========== MonthFilter ========== */
interface MonthFilterProps {
  label: string;
  value?: string;
  onChange?: (value: string) => void;
  showQuickButtons?: boolean;
  quickButtons?: string[];
}

function getMonthValue(offset: number): string {
  const now = new Date();
  const d = new Date(now.getFullYear(), now.getMonth() + offset, 1);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  return `${y}-${m}`;
}

export function MonthFilter({ label, value = '', onChange, showQuickButtons = false, quickButtons }: MonthFilterProps) {
  const [activeQuick, setActiveQuick] = useState<string>('');
  const btnLabels = quickButtons || ['당월', '전월', '전전월'];

  const handleQuick = (type: string) => {
    setActiveQuick(type);
    switch (type) {
      case '당월':
        onChange?.(getMonthValue(0));
        break;
      case '전월':
        onChange?.(getMonthValue(-1));
        break;
      case '전전월':
        onChange?.(getMonthValue(-2));
        break;
      default:
        break;
    }
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace') {
      e.preventDefault();
      const prev = (value || '').replace(/[^0-9]/g, '');
      if (prev.length === 0) return;
      const trimmed = prev.substring(0, prev.length - 1);
      setActiveQuick('');
      if (trimmed.length > 4) {
        onChange?.(trimmed.substring(0, 4) + '-' + trimmed.substring(4));
      } else {
        onChange?.(trimmed);
      }
    }
  };

  const handleInput = (e: React.ChangeEvent<HTMLInputElement>) => {
    const raw = e.target.value.replace(/[^0-9]/g, '');
    const prev = (value || '').replace(/[^0-9]/g, '');

    // 이미 YYYYMM(6자리) 완성 상태에서 숫자 추가 입력 → 월 부분 교체
    if (prev.length === 6 && raw.length >= 7) {
      const newDigit = raw.charAt(raw.length - 1);
      const oldMonth = prev.substring(4, 6);
      let newMonth: string;
      if (oldMonth.startsWith('0')) {
        newMonth = oldMonth.charAt(1) + newDigit;
        const nm = parseInt(newMonth, 10);
        if (nm > 12) newMonth = '0' + newDigit;
      } else {
        newMonth = '0' + newDigit;
      }
      setActiveQuick('');
      onChange?.(prev.substring(0, 4) + '-' + newMonth);
      return;
    }

    // 5자리(YYYYM) → 자동으로 YYYY-0M 완성
    if (raw.length === 5 && prev.length < 5) {
      setActiveQuick('');
      onChange?.(raw.substring(0, 4) + '-0' + raw.charAt(4));
      return;
    }

    let v = raw;
    if (v.length > 6) v = v.substring(0, 6);
    if (v.length > 4) {
      v = v.substring(0, 4) + '-' + v.substring(4);
    }
    setActiveQuick('');
    onChange?.(v);
  };

  const handleBlur = () => {
    if (!value) return;
    const digits = (value || '').replace(/[^0-9]/g, '');
    if (digits.length >= 6) {
      const y = digits.substring(0, 4);
      let m = parseInt(digits.substring(4, 6), 10);
      if (m < 1) m = 1;
      if (m > 12) m = 12;
      onChange?.(`${y}-${String(m).padStart(2, '0')}`);
    }
  };

  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="text"
        className="filter-date"
        value={value}
        placeholder="YYYY-MM"
        maxLength={8}
        onChange={handleInput}
        onKeyDown={handleKeyDown}
        onBlur={handleBlur}
      />
      {showQuickButtons && (
        <div className="filter-quick-btns">
          {btnLabels.map((btnLabel) => (
            <button
              key={btnLabel}
              type="button"
              className={`filter-quick-btn${activeQuick === btnLabel ? ' active' : ''}`}
              onClick={() => handleQuick(btnLabel)}
            >
              {btnLabel}
            </button>
          ))}
        </div>
      )}
    </>
  );
}

/* ========== RadioFilter ========== */
interface RadioFilterProps {
  label: string;
  name?: string;
  value?: string;
  onChange?: (value: string) => void;
  options: OptionInput[];
  disabled?: boolean;
}

export function RadioFilter({ label, name, value = '', onChange, options, disabled }: RadioFilterProps) {
  const normalized = normalizeOptions(options);
  const uniqueId = useId();
  const radioName = (name || label) + uniqueId;
  return (
    <>
      <span className="filter-label">{label}</span>
      {normalized.map((opt) => (
        <label key={opt.value} className="filter-radio" style={disabled ? { opacity: 0.5, pointerEvents: 'none' } : undefined}>
          <input
            type="radio"
            name={radioName}
            value={opt.value}
            checked={value === opt.value}
            onChange={(e) => onChange?.(e.target.value)}
            disabled={disabled}
          />
          {opt.label}
        </label>
      ))}
    </>
  );
}

/* ========== SearchInput ========== */
let _lastSearchInputValue = '';
export function getLastSearchInputValue(): string {
  const v = _lastSearchInputValue;
  _lastSearchInputValue = '';
  return v;
}

interface SearchInputProps {
  value?: string;
  onChange?: (value: string) => void;
  onSearch?: () => void;
  onClear?: () => void;
  placeholder?: string;
  width?: number;
}

export function SearchInput({ value = '', onChange, onSearch, onClear, placeholder, width }: SearchInputProps) {
  const inputRef = useRef<HTMLInputElement>(null);
  const pendingSearchRef = useRef(false);
  const selectingRef = useRef(false);
  const selectedCodeRef = useRef('');  // 선택된 사원코드 추적
  const [suggestions, setSuggestions] = useState<any[]>([]);
  const [showSuggestions, setShowSuggestions] = useState(false);
  const [highlightIdx, setHighlightIdx] = useState(-1);
  const [searchText, setSearchText] = useState('');
  const [selectedLabel, setSelectedLabel] = useState('');
  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const wrapperRef = useRef<HTMLDivElement>(null);
  const listRef = useRef<HTMLDivElement>(null);

  // 외부에서 value가 변경될 때 (사원 선택 다이얼로그 등)
  useEffect(() => {
    if (selectingRef.current) return;
    if (!value) {
      setSelectedLabel(''); selectedCodeRef.current = '';
      return;
    }
    // 이미 '이름(코드)' 형태면 그대로
    if (selectedLabel.includes('(') && selectedLabel.includes(value)) return;
    // 사원코드로 보이면 suggest API로 이름 조회 → '이름(코드)' 표시
    if (/^[A-Za-z]/.test(value)) {
      selectedCodeRef.current = value;
      import('../../api/client').then(({ default: apiClient }) => {
        apiClient.get('/v1/system/generic/employees/suggest', { params: { term: value }, skipLoading: true } as any)
          .then((res) => {
            const items = Array.isArray(res.data) ? res.data : [];
            const match = items.find((e: any) => e.employeeCode === value);
            if (match) {
              setSelectedLabel(`${match.employeeName}(${value})`);
            } else {
              setSelectedLabel(value);
            }
          }).catch(() => setSelectedLabel(value));
      });
    } else {
      setSelectedLabel(value);
    }
  }, [value]);

  useEffect(() => {
    const handle = (e: MouseEvent) => {
      if (wrapperRef.current && !wrapperRef.current.contains(e.target as Node)) {
        setShowSuggestions(false);
        setHighlightIdx(-1);
      }
    };
    document.addEventListener('mousedown', handle);
    return () => document.removeEventListener('mousedown', handle);
  }, []);

  const handleSelect = (emp: any) => {
    selectingRef.current = true;
    const code = (emp.employeeCode || '').trim();
    const name = (emp.employeeName || '').trim();
    const display = `${name}(${code})`;
    selectedCodeRef.current = code;
    setSelectedLabel(display);
    setSearchText('');
    setSuggestions([]); setShowSuggestions(false); setHighlightIdx(-1);
    _lastSearchInputValue = code;
    onChange?.(code);
    setTimeout(() => { selectingRef.current = false; inputRef.current?.focus(); }, 50);
  };

  const triggerSearch = () => {
    const raw = inputRef.current?.value ?? '';
    const val = raw.trim();
    _lastSearchInputValue = val;
    setSelectedLabel(val);
    setSearchText('');
    onChange?.(val);
    setShowSuggestions(false); setHighlightIdx(-1);
  };

  const fetchSuggestions = (term: string) => {
    if (term.length < 2) { setSuggestions([]); setShowSuggestions(false); return; }
    import('../../api/client').then(({ default: apiClient }) => {
      // 메가라이프 전용 모드: 백엔드 쿼리 단계에서 사업단 필터 (상위 10건 자르기 전에 적용)
      const params: any = { term };
      if (MEGALIFE_ONLY) params.businessUnit = '메가라이프';
      apiClient.get('/v1/system/generic/employees/suggest', { params, skipLoading: true } as any)
        .then((res) => {
          let items = Array.isArray(res.data) ? res.data : [];
          // 이중 안전장치: 백엔드 필터에 더해 프론트에서도 메가라이프 소속만 노출
          if (MEGALIFE_ONLY) items = items.filter((e: any) => (e.orgName || '').startsWith('메가라이프'));
          setSuggestions(items);
          setShowSuggestions(items.length > 0);
          setHighlightIdx(-1);
        }).catch(() => { setSuggestions([]); setShowSuggestions(false); });
    });
  };

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const val = e.target.value;
    setSearchText(val);
    setShowSuggestions(true);
    setHighlightIdx(-1);
    if (debounceRef.current) clearTimeout(debounceRef.current);
    const trimmed = val.trim();
    if (trimmed.length >= 2) {
      debounceRef.current = setTimeout(() => fetchSuggestions(trimmed), 300);
    } else {
      setSuggestions([]);
    }
  };

  const handleFocus = () => {
    if (!selectingRef.current) {
      setSearchText('');
      setHighlightIdx(-1);
    }
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    // 백스페이스 → 기존 선택 사원 초기화
    if (e.key === 'Backspace' && selectedCodeRef.current) {
      selectedCodeRef.current = '';
      setSelectedLabel('');
      setSearchText('');
      setSuggestions([]); setShowSuggestions(false); setHighlightIdx(-1);
      onChange?.('');
      return;
    }
    if (showSuggestions && suggestions.length > 0) {
      if (e.key === 'ArrowDown') {
        e.preventDefault();
        setHighlightIdx((prev) => {
          const next = prev < suggestions.length - 1 ? prev + 1 : 0;
          listRef.current?.children[next]?.scrollIntoView?.({ block: 'nearest' });
          return next;
        });
        return;
      }
      if (e.key === 'ArrowUp') {
        e.preventDefault();
        setHighlightIdx((prev) => {
          const next = prev > 0 ? prev - 1 : suggestions.length - 1;
          listRef.current?.children[next]?.scrollIntoView?.({ block: 'nearest' });
          return next;
        });
        return;
      }
      if (e.key === 'Enter') {
        e.preventDefault();
        if (highlightIdx >= 0) {
          handleSelect(suggestions[highlightIdx]);
        }
        return;
      }
    }
    if (e.key === 'Enter') {
      e.preventDefault();
      if (e.nativeEvent.isComposing) { pendingSearchRef.current = true; }
      else if (selectedCodeRef.current || selectedLabel) { inputRef.current?.blur(); }
      else { triggerSearch(); }
    }
    if (e.key === 'Escape') {
      e.preventDefault();
      if (showSuggestions) { setShowSuggestions(false); setHighlightIdx(-1); }
      else { handleClear(); }
    }
  };

  const handleCompositionEnd = () => {
    if (pendingSearchRef.current) { pendingSearchRef.current = false; triggerSearch(); }
  };

  const handleClear = () => {
    setSearchText(''); setSelectedLabel(''); selectedCodeRef.current = '';
    setSuggestions([]); setShowSuggestions(false); setHighlightIdx(-1);
    if (onClear) { onClear(); } else { onChange?.(''); }
  };

  // 입력 중(searchText 존재)이면 그대로 표시, 아니면 선택된 라벨 표시
  // (추천목록 0건이어도 입력 텍스트가 사라지지 않도록 showSuggestions와 분리)
  const displayValue = !selectingRef.current && searchText ? searchText : selectedLabel;

  return (
    <div ref={wrapperRef} style={{ position: 'relative', display: 'inline-flex', alignItems: 'center', gap: 0 }}>
      <input
        ref={inputRef}
        type="text"
        className="filter-input"
        value={displayValue}
        onChange={handleInputChange}
        onFocus={handleFocus}
        onBlur={() => { if (!selectingRef.current) { setShowSuggestions(false); setHighlightIdx(-1); } }}
        onKeyDown={handleKeyDown}
        onCompositionEnd={handleCompositionEnd}
        placeholder={placeholder}
        style={width ? { width } : undefined}
        autoComplete="off"
      />
      <button type="button" className="filter-search-btn" onMouseDown={() => {
        // mousedown은 blur보다 먼저 발생 → input 값이 아직 살아있음
        _lastSearchInputValue = selectedCodeRef.current || (inputRef.current?.value ?? '').trim();
        setSuggestions([]); setShowSuggestions(false); setHighlightIdx(-1);
      }} onClick={() => {
        onSearch?.();
      }}>
        <SearchIcon />
      </button>
      <button type="button" className="filter-clear-btn" onClick={handleClear}>
        ✕
      </button>
      {showSuggestions && suggestions.length > 0 && (
        <div ref={listRef} style={{
          position: 'absolute', top: '100%', left: 0, zIndex: 9999,
          minWidth: 320, maxHeight: 240, overflowY: 'auto',
          background: 'var(--bg-secondary)', border: '1px solid var(--border-input)',
          borderRadius: 4, boxShadow: '0 4px 12px rgba(0,0,0,0.15)',
        }}>
          {suggestions.map((emp, i) => (
            <div key={emp.employeeCode || i}
              style={{
                padding: '7px 10px', cursor: 'pointer', fontSize: 12,
                borderBottom: '1px solid var(--border-subtle)',
                display: 'flex', gap: 8, alignItems: 'center',
                background: i === highlightIdx ? 'var(--bg-hover, #f0f0f0)' : 'transparent',
              }}
              onMouseEnter={() => setHighlightIdx(i)}
              onMouseDown={(e) => { e.preventDefault(); handleSelect(emp); }}
            >
              <span style={{ fontWeight: 600 }}>{emp.employeeName}</span>
              <span style={{ opacity: 0.6 }}>({emp.employeeCode})</span>
              <span style={{ opacity: 0.4, fontSize: 11, marginLeft: 'auto' }}>{emp.orgName || ''}</span>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

/* ========== CheckboxFilter ========== */
interface CheckboxFilterProps {
  label: string;
  checked?: boolean;
  onChange?: (checked: boolean) => void;
  text?: string;
}

export function CheckboxFilter({ label, checked = false, onChange, text }: CheckboxFilterProps) {
  return (
    <>
      <span className="filter-label">{label}</span>
      <label className="filter-radio">
        <input
          type="checkbox"
          checked={checked}
          onChange={(e) => onChange?.(e.target.checked)}
        />
        {text || label}
      </label>
    </>
  );
}

/* ========== InsurerFilter (보험사 라디오 + 드롭다운 통합) ========== */

/** 기본 라디오 옵션: ''=전체, '생보', '손보' */
const DEFAULT_INSURER_TYPE_OPTIONS = [
  { label: '전체', value: '', life: false, nonlife: false },
  { label: '생보', value: '생보', life: true, nonlife: false },
  { label: '손보', value: '손보', life: false, nonlife: true },
];
/** 계약 모듈용: 'all'=전체, 'life', 'nonlife' */
const CONTRACT_INSURER_TYPE_OPTIONS = [
  { label: '전체', value: 'all', life: false, nonlife: false },
  { label: '생보', value: 'life', life: true, nonlife: false },
  { label: '손보', value: 'nonlife', life: false, nonlife: true },
];

interface InsurerFilterProps {
  /** 라디오 값 */
  typeValue: string;
  /** 드롭다운 값: '' (전체) | 'ISRxxx' */
  companyValue: string;
  onTypeChange: (value: string) => void;
  onCompanyChange: (value: string) => void;
  /** 라디오 라벨 (기본: '보험사') */
  label?: string;
  /** 드롭다운 너비 (기본: 150) */
  dropdownWidth?: number;
  /** 전체 옵션 포함 여부 (기본: true) */
  showAll?: boolean;
  /** 'contract' = all/life/nonlife 값 사용, 기본 = ''/생보/손보 */
  mode?: 'default' | 'contract';
}

/**
 * 보험사 필터 공통 컴포넌트
 * - 생보/손보 라디오 선택 시 드롭다운이 자동 필터링
 * - 라디오 변경 시 드롭다운 자동 초기화
 *
 * 사용 예 (통계/수수료/준법):
 * ```tsx
 * const [insurerType, setInsurerType] = useState('');
 * const [insurerCode, setInsurerCode] = useState('');
 * <InsurerFilter typeValue={insurerType} companyValue={insurerCode}
 *   onTypeChange={setInsurerType} onCompanyChange={setInsurerCode} />
 * ```
 *
 * 사용 예 (계약 모듈):
 * ```tsx
 * const [insuranceType, setInsuranceType] = useState('all');
 * const [insuranceCompany, setInsuranceCompany] = useState('');
 * <InsurerFilter mode="contract" typeValue={insuranceType} companyValue={insuranceCompany}
 *   onTypeChange={setInsuranceType} onCompanyChange={setInsuranceCompany} />
 * ```
 */
export function InsurerFilter({
  typeValue,
  companyValue,
  onTypeChange,
  onCompanyChange,
  label = '보험사',
  dropdownWidth = 150,
  showAll = true,
  mode = 'default',
}: InsurerFilterProps) {
  const uniqueId = useId();
  const typeOptions = mode === 'contract' ? CONTRACT_INSURER_TYPE_OPTIONS : DEFAULT_INSURER_TYPE_OPTIONS;
  const selected = typeOptions.find((o) => o.value === typeValue);

  const dropdownOptions = useMemo(() => {
    const base = [{ label: '-전체-', value: '' }];
    if (selected?.life) return [...base, ...LIFE_INSURANCE_OPTIONS];
    if (selected?.nonlife) return [...base, ...NON_LIFE_INSURANCE_OPTIONS];
    if (showAll) return [...base, ...LIFE_INSURANCE_OPTIONS, ...NON_LIFE_INSURANCE_OPTIONS];
    return base;
  }, [typeValue, showAll, selected]);

  const handleTypeChange = (v: string) => {
    onTypeChange(v);
    onCompanyChange('');
    setSearchText('');
  };

  const radioOpts = showAll ? typeOptions : typeOptions.filter((o) => o.life || o.nonlife);

  // 콤보박스 상태
  const [searchText, setSearchText] = useState('');
  const [isOpen, setIsOpen] = useState(false);
  const [highlightIdx, setHighlightIdx] = useState(-1);
  const comboRef = useRef<HTMLDivElement>(null);
  const listRef = useRef<HTMLUListElement>(null);

  // 현재 선택된 보험사 라벨
  const selectedLabel = dropdownOptions.find(o => o.value === companyValue)?.label || '';

  // 검색 필터링
  const filteredOptions = useMemo(() => {
    if (!searchText) return dropdownOptions;
    const q = searchText.toLowerCase();
    return dropdownOptions.filter(o => o.label.toLowerCase().includes(q) || o.value.toLowerCase().includes(q));
  }, [dropdownOptions, searchText]);

  // 외부 클릭 시 닫기
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (comboRef.current && !comboRef.current.contains(e.target as Node)) setIsOpen(false);
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const inputRef = useRef<HTMLInputElement>(null);
  const selectingRef = useRef(false);
  const handleSelect = (val: string) => {
    selectingRef.current = true;
    onCompanyChange(val);
    setSearchText('');
    setIsOpen(false);
    setHighlightIdx(-1);
    setTimeout(() => { selectingRef.current = false; inputRef.current?.focus(); }, 50);
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (!isOpen) {
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { setIsOpen(true); setHighlightIdx(0); e.preventDefault(); }
      if (e.key === 'Escape') { e.preventDefault(); handleSelect(''); }
      if (e.key === 'Enter') { e.preventDefault(); inputRef.current?.blur(); }
      return;
    }
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setHighlightIdx(prev => {
        const next = Math.min(prev + 1, filteredOptions.length - 1);
        listRef.current?.children[next]?.scrollIntoView({ block: 'nearest' });
        return next;
      });
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setHighlightIdx(prev => {
        const next = Math.max(prev - 1, 0);
        listRef.current?.children[next]?.scrollIntoView({ block: 'nearest' });
        return next;
      });
    } else if (e.key === 'Enter') {
      e.preventDefault();
      if (highlightIdx >= 0 && highlightIdx < filteredOptions.length) {
        handleSelect(filteredOptions[highlightIdx].value);
      }
    } else if (e.key === 'Escape') {
      e.preventDefault();
      onCompanyChange('');
      setSearchText('');
      setIsOpen(false);
      setHighlightIdx(-1);
    }
  };

  return (
    <>
      <span className="filter-label">{label}</span>
      {radioOpts.map((opt) => (
        <label key={opt.value} className="filter-radio">
          <input
            type="radio"
            name={`insurer-type-${uniqueId}`}
            value={opt.value}
            checked={typeValue === opt.value}
            onChange={(e) => handleTypeChange(e.target.value)}
          />
          {opt.label}
        </label>
      ))}
      <div ref={comboRef} style={{ position: 'relative', display: 'inline-flex', width: dropdownWidth, flexShrink: 0 }}>
          <input
            ref={inputRef}
            type="text"
            className="filter-input"
            value={isOpen && !selectingRef.current ? searchText : selectedLabel || ''}
            placeholder="-전체-"
            onChange={(e) => { setSearchText(e.target.value); setIsOpen(true); setHighlightIdx(0); }}
            onFocus={() => { if (!selectingRef.current) { setIsOpen(true); setSearchText(''); setHighlightIdx(-1); } }}
            onBlur={() => { if (!selectingRef.current) { setIsOpen(false); setHighlightIdx(-1); } }}
            onKeyDown={handleKeyDown}
            style={{ width: '100%' }}
          />
        {isOpen && (
          <ul ref={listRef} style={{
            position: 'absolute', top: '100%', left: 0, right: 0, zIndex: 100,
            maxHeight: 200, overflowY: 'auto', margin: 0, padding: 0, listStyle: 'none',
            border: '1px solid var(--border-color, #d1d5db)',
            background: 'var(--bg-primary, #fff)', borderRadius: 4, boxShadow: '0 2px 8px rgba(0,0,0,0.15)',
          }}>
            {filteredOptions.map((opt, idx) => {
              const isSelected = opt.value === companyValue;
              const isHighlight = idx === highlightIdx;
              return (
                <li
                  key={opt.value}
                  onMouseDown={(e) => { e.preventDefault(); handleSelect(opt.value); }}
                  onMouseEnter={() => setHighlightIdx(idx)}
                  style={{
                    padding: '4px 8px', cursor: 'pointer', fontSize: 13,
                    background: isSelected ? 'var(--accent-color, #FF7033)' : isHighlight ? 'var(--bg-hover, #f0f0f0)' : undefined,
                    color: isSelected ? '#fff' : undefined,
                  }}
                >{opt.label}</li>
              );
            })}
            {filteredOptions.length === 0 && <li style={{ padding: '4px 8px', color: '#999', fontSize: 13 }}>결과 없음</li>}
          </ul>
        )}
      </div>
    </>
  );
}

/* ========== ComboFilter (검색 가능한 드롭다운) ========== */

interface ComboFilterProps {
  label: string;
  value: string;
  onChange: (value: string) => void;
  options: { label: string; value: string }[];
  width?: number;
  placeholder?: string;
}

export function ComboFilter({ label, value, onChange, options, width = 180, placeholder = '-전체-' }: ComboFilterProps) {
  const [searchText, setSearchText] = useState('');
  const [isOpen, setIsOpen] = useState(false);
  const [highlightIdx, setHighlightIdx] = useState(-1);
  const comboRef = useRef<HTMLDivElement>(null);
  const listRef = useRef<HTMLUListElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const selectingRef = useRef(false);

  const selectedLabel = options.find(o => o.value === value)?.label || '';

  const filteredOptions = useMemo(() => {
    if (!searchText) return options;
    const q = searchText.toLowerCase();
    return options.filter(o => o.label.toLowerCase().includes(q) || o.value.toLowerCase().includes(q));
  }, [options, searchText]);

  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (comboRef.current && !comboRef.current.contains(e.target as Node)) setIsOpen(false);
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  const handleSelect = (val: string) => {
    selectingRef.current = true;
    onChange(val);
    setSearchText('');
    setIsOpen(false);
    setHighlightIdx(-1);
    setTimeout(() => { selectingRef.current = false; inputRef.current?.focus(); }, 50);
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (!isOpen) {
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { setIsOpen(true); setHighlightIdx(0); e.preventDefault(); }
      if (e.key === 'Escape') { e.preventDefault(); handleSelect(''); }
      if (e.key === 'Enter') { e.preventDefault(); inputRef.current?.blur(); }
      return;
    }
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      setHighlightIdx(prev => {
        const next = Math.min(prev + 1, filteredOptions.length - 1);
        listRef.current?.children[next]?.scrollIntoView({ block: 'nearest' });
        return next;
      });
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      setHighlightIdx(prev => {
        const next = Math.max(prev - 1, 0);
        listRef.current?.children[next]?.scrollIntoView({ block: 'nearest' });
        return next;
      });
    } else if (e.key === 'Enter') {
      e.preventDefault();
      if (highlightIdx >= 0 && highlightIdx < filteredOptions.length) {
        handleSelect(filteredOptions[highlightIdx].value);
      }
    } else if (e.key === 'Escape') {
      e.preventDefault();
      handleSelect('');
    }
  };

  return (
    <>
      <span className="filter-label">{label}</span>
      <div ref={comboRef} style={{ position: 'relative', display: 'inline-flex', width, flexShrink: 0 }}>
        <input
          ref={inputRef}
          type="text"
          className="filter-input"
          value={isOpen && !selectingRef.current ? searchText : selectedLabel || ''}
          placeholder={placeholder}
          onChange={(e) => { setSearchText(e.target.value); setIsOpen(true); setHighlightIdx(0); }}
          onFocus={() => { if (!selectingRef.current) { setIsOpen(true); setSearchText(''); setHighlightIdx(-1); } }}
          onBlur={() => { if (!selectingRef.current) { setIsOpen(false); setHighlightIdx(-1); } }}
          onKeyDown={handleKeyDown}
          style={{ width: '100%' }}
        />
        {isOpen && (
          <ul ref={listRef} style={{
            position: 'absolute', top: '100%', left: 0, right: 0, zIndex: 100,
            maxHeight: 200, overflowY: 'auto', margin: 0, padding: 0, listStyle: 'none',
            border: '1px solid var(--border-color, #d1d5db)',
            background: 'var(--bg-primary, #fff)', borderRadius: 4, boxShadow: '0 2px 8px rgba(0,0,0,0.15)',
          }}>
            {filteredOptions.map((opt, idx) => {
              const isSelected = opt.value === value;
              const isHighlight = idx === highlightIdx;
              return (
                <li
                  key={`${opt.value}-${idx}`}
                  onMouseDown={(e) => { e.preventDefault(); handleSelect(opt.value); }}
                  onMouseEnter={() => setHighlightIdx(idx)}
                  style={{
                    padding: '4px 8px', cursor: 'pointer', fontSize: 13,
                    background: isSelected ? 'var(--accent-color, #FF7033)' : isHighlight ? 'var(--bg-hover, #f0f0f0)' : undefined,
                    color: isSelected ? '#fff' : undefined,
                  }}
                >{opt.label}</li>
              );
            })}
            {filteredOptions.length === 0 && <li style={{ padding: '4px 8px', color: '#999', fontSize: 13 }}>결과 없음</li>}
          </ul>
        )}
      </div>
    </>
  );
}
