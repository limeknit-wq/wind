import React, { useState, useEffect, useRef, useId, useMemo } from 'react';
import { SearchIcon } from './icons';
import { orgStore, useOrgTree, type OrgTreeNode } from '../../store/orgStore';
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
  return [...values].reverse().find((v) => v) || undefined;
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
  const roots = (tree.length === 1 && tree[0].children.length > 0) ? tree[0].children : tree;

  // 각 레벨의 옵션 계산 (계단식, 최대 5단계)
  const level0Nodes = roots;
  const level1Nodes = current[0] ? (findNode(roots, current[0])?.children || []) : [];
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
      {levels.map((nodes, i) => (
        <select
          key={i}
          className="filter-select"
          value={current[i] || ''}
          onChange={(e) => handleChange(i, e.target.value)}
        >
          <option value="">전체</option>
          {nodes.map((node) => (
            <option key={node.storeCode} value={node.storeCode}>
              {node.storeName}
            </option>
          ))}
        </select>
      ))}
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

  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="month"
        className="filter-date"
        value={value}
        max="9999-12"
        onChange={(e) => {
          setActiveQuick('');
          onChange?.(e.target.value);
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

/* ========== RadioFilter ========== */
interface RadioFilterProps {
  label: string;
  name?: string;
  value?: string;
  onChange?: (value: string) => void;
  options: OptionInput[];
}

export function RadioFilter({ label, name, value = '', onChange, options }: RadioFilterProps) {
  const normalized = normalizeOptions(options);
  const uniqueId = useId();
  const radioName = (name || label) + uniqueId;
  return (
    <>
      <span className="filter-label">{label}</span>
      {normalized.map((opt) => (
        <label key={opt.value} className="filter-radio">
          <input
            type="radio"
            name={radioName}
            value={opt.value}
            checked={value === opt.value}
            onChange={(e) => onChange?.(e.target.value)}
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

  // 외부에서 value가 바뀔 때 DOM 반영 (클리어, 사원선택 등)
  useEffect(() => {
    if (inputRef.current && inputRef.current.value !== value) {
      inputRef.current.value = value;
    }
  }, [value]);

  const triggerSearch = () => {
    const val = (inputRef.current?.value ?? '').trim();
    if (inputRef.current) inputRef.current.value = val;
    _lastSearchInputValue = val;
    onChange?.(val);
    onSearch?.();
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      if (e.nativeEvent.isComposing) {
        pendingSearchRef.current = true;
      } else {
        triggerSearch();
      }
    }
  };

  const handleCompositionEnd = () => {
    if (pendingSearchRef.current) {
      pendingSearchRef.current = false;
      triggerSearch();
    }
  };

  const handleClear = () => {
    if (inputRef.current) inputRef.current.value = '';
    if (onClear) {
      onClear();
    } else {
      onChange?.('');
    }
  };

  return (
    <>
      <input
        ref={inputRef}
        type="text"
        className="filter-input"
        defaultValue={value}
        onKeyDown={handleKeyDown}
        onCompositionEnd={handleCompositionEnd}
        placeholder={placeholder}
        style={width ? { width } : undefined}
      />
      <button type="button" className="filter-search-btn" onClick={() => triggerSearch()}>
        <SearchIcon />
      </button>
      <button type="button" className="filter-clear-btn" onClick={handleClear}>
        ✕
      </button>
    </>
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
  };

  const radioOpts = showAll ? typeOptions : typeOptions.filter((o) => o.life || o.nonlife);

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
      <select
        className="filter-select"
        value={companyValue}
        onChange={(e) => onCompanyChange(e.target.value)}
        style={{ width: dropdownWidth }}
      >
        {dropdownOptions.map((opt) => (
          <option key={opt.value} value={opt.value}>{opt.label}</option>
        ))}
      </select>
    </>
  );
}
