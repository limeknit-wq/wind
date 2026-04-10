import React, { useState } from 'react';
import { SearchIcon } from './icons';

type OptionInput = string | { label: string; value: string };

function normalizeOptions(options: OptionInput[]): { label: string; value: string }[] {
  return options.map((opt) =>
    typeof opt === 'string' ? { label: opt, value: opt } : opt,
  );
}

/* ========== OrgFilter ========== */
interface OrgFilterProps {
  values?: [string, string, string, string];
  onChange?: (values: [string, string, string, string]) => void;
  options?: [string[], string[], string[], string[]];
}

export function OrgFilter({ values, onChange, options }: OrgFilterProps) {
  const defaults: [string, string, string, string] = values || ['', '', '', ''];
  const defaultOptions = options || [['전체'], ['전체'], ['전체'], ['전체']];

  const handleChange = (index: number, value: string) => {
    const next = [...defaults] as [string, string, string, string];
    next[index] = value;
    onChange?.(next);
  };

  return (
    <>
      <span className="filter-label">조직</span>
      {defaultOptions.map((opts, i) => (
        <select
          key={i}
          className="filter-select"
          value={defaults[i]}
          onChange={(e) => handleChange(i, e.target.value)}
        >
          {opts.map((opt) => (
            <option key={opt} value={opt}>
              {opt || '전체'}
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

function getMonthRange(offset: number): { start: string; end: string } {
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
        onStartDateChange?.('');
        onEndDateChange?.('');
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
}

export function SelectFilter({ label, value = '', onChange, options = [], width }: SelectFilterProps) {
  const normalized = normalizeOptions(options);
  return (
    <>
      <span className="filter-label">{label}</span>
      <select
        className="filter-select"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
        style={width ? { width } : undefined}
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
}

export function DateFilter({ label, value = '', onChange }: DateFilterProps) {
  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="date"
        className="filter-date"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
      />
    </>
  );
}

/* ========== MonthFilter ========== */
interface MonthFilterProps {
  label: string;
  value?: string;
  onChange?: (value: string) => void;
}

export function MonthFilter({ label, value = '', onChange }: MonthFilterProps) {
  return (
    <>
      <span className="filter-label">{label}</span>
      <input
        type="month"
        className="filter-date"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
      />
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
  const radioName = name || label;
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
interface SearchInputProps {
  value?: string;
  onChange?: (value: string) => void;
  onSearch?: () => void;
  placeholder?: string;
  width?: number;
}

export function SearchInput({ value = '', onChange, onSearch, placeholder, width }: SearchInputProps) {
  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      onSearch?.();
    }
  };

  return (
    <>
      <input
        type="text"
        className="filter-input"
        value={value}
        onChange={(e) => onChange?.(e.target.value)}
        onKeyDown={handleKeyDown}
        placeholder={placeholder}
        style={width ? { width } : undefined}
      />
      <button type="button" className="filter-search-btn" onClick={onSearch}>
        <SearchIcon />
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
