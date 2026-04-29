import React from 'react';
import { SearchIcon } from './icons';

/**
 * FormTable 내부에서 사용하는 입력 필드 컴포넌트 모음.
 *
 * - 라벨은 FormTable의 `label` prop이 담당하므로 여기 컴포넌트들은 입력 요소만 렌더한다.
 * - width prop이 표준 폭(60~400)이면 `w-*` 유틸 클래스를 사용하고,
 *   비표준 값이면 inline style로 fallback 한다.
 * - FilterArea용 FilterField와 시각/네이밍을 통일했다.
 */

const STANDARD_WIDTHS = new Set([60, 80, 100, 120, 140, 160, 180, 200, 240, 300, 400]);

function widthProps(
  width: number | undefined,
  baseClass: string,
): { className: string; style?: React.CSSProperties } {
  if (!width) return { className: baseClass };
  if (STANDARD_WIDTHS.has(width)) return { className: `${baseClass} w-${width}` };
  return { className: baseClass, style: { width } };
}

type OptionInput = string | { label: string; value: string };

function normalizeOptions(options: OptionInput[]): { label: string; value: string }[] {
  return options.map((opt) => (typeof opt === 'string' ? { label: opt, value: opt } : opt));
}

/* ========== FormInput ========== */
interface FormInputProps {
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  type?: 'text' | 'number' | 'email' | 'tel' | 'password';
  placeholder?: string;
  width?: number;
  readOnly?: boolean;
  disabled?: boolean;
  maxLength?: number;
}

export function FormInput({
  value,
  defaultValue,
  onChange,
  type = 'text',
  placeholder,
  width,
  readOnly,
  disabled,
  maxLength,
}: FormInputProps) {
  const wp = widthProps(width, 'filter-input');
  return (
    <input
      type={type}
      className={wp.className}
      style={wp.style}
      value={value}
      defaultValue={defaultValue}
      onChange={(e) => onChange?.(e.target.value)}
      placeholder={placeholder}
      readOnly={readOnly}
      disabled={disabled}
      maxLength={maxLength}
    />
  );
}

/* ========== FormSelect ========== */
interface FormSelectProps {
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  options: OptionInput[];
  width?: number;
  disabled?: boolean;
}

export function FormSelect({
  value,
  defaultValue,
  onChange,
  options,
  width,
  disabled,
}: FormSelectProps) {
  const wp = widthProps(width, 'filter-select');
  const normalized = normalizeOptions(options);
  return (
    <select
      className={wp.className}
      style={wp.style}
      value={value}
      defaultValue={defaultValue}
      onChange={(e) => onChange?.(e.target.value)}
      disabled={disabled}
    >
      {normalized.map((opt) => (
        <option key={opt.value} value={opt.value}>
          {opt.label}
        </option>
      ))}
    </select>
  );
}

/* ========== FormDate ========== */
interface FormDateProps {
  value?: string;
  onChange?: (value: string) => void;
  width?: number;
  disabled?: boolean;
}

export function FormDate({ value, onChange, width, disabled }: FormDateProps) {
  const wp = widthProps(width, 'filter-date');
  return (
    <input
      type="date"
      className={wp.className}
      style={wp.style}
      value={value}
      max="9999-12-31"
      onChange={(e) => onChange?.(e.target.value)}
      disabled={disabled}
    />
  );
}

/* ========== FormMonth ========== */
interface FormMonthProps {
  value?: string;
  onChange?: (value: string) => void;
  width?: number;
}

export function FormMonth({ value, onChange, width }: FormMonthProps) {
  const wp = widthProps(width, 'filter-date');
  return (
    <input
      type="month"
      className={wp.className}
      style={wp.style}
      value={value}
      max="9999-12"
      onChange={(e) => onChange?.(e.target.value)}
    />
  );
}

/* ========== FormTextarea ========== */
interface FormTextareaProps {
  value?: string;
  onChange?: (value: string) => void;
  rows?: number;
  placeholder?: string;
  width?: number;
}

export function FormTextarea({
  value,
  onChange,
  rows = 3,
  placeholder,
  width,
}: FormTextareaProps) {
  const wp = widthProps(width, 'filter-input');
  return (
    <textarea
      className={wp.className}
      style={wp.style}
      value={value}
      onChange={(e) => onChange?.(e.target.value)}
      rows={rows}
      placeholder={placeholder}
    />
  );
}

/* ========== FormCheckbox ========== */
interface FormCheckboxProps {
  checked?: boolean;
  onChange?: (checked: boolean) => void;
  text?: string;
  disabled?: boolean;
}

export function FormCheckbox({ checked, onChange, text, disabled }: FormCheckboxProps) {
  return (
    <label className="filter-radio">
      <input
        type="checkbox"
        checked={checked}
        onChange={(e) => onChange?.(e.target.checked)}
        disabled={disabled}
      />
      {text}
    </label>
  );
}

/* ========== FormRadio ========== */
interface FormRadioProps {
  name: string;
  value?: string;
  onChange?: (value: string) => void;
  options: OptionInput[];
}

export function FormRadio({ name, value, onChange, options }: FormRadioProps) {
  const normalized = normalizeOptions(options);
  return (
    <>
      {normalized.map((opt) => (
        <label key={opt.value} className="filter-radio">
          <input
            type="radio"
            name={name}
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

/* ========== FormSearchField ========== */
/**
 * 코드 입력 + 검색 버튼 + (선택) 결과 표시 input 패턴.
 * 예: 사원코드 입력 → 팝업 검색 → 사원명 자동 채움
 */
interface FormSearchFieldProps {
  codeValue?: string;
  onCodeChange?: (value: string) => void;
  nameValue?: string;
  onNameChange?: (value: string) => void;
  onSearch?: () => void;
  codeWidth?: number;
  nameWidth?: number;
  placeholder?: string;
  showName?: boolean;
}

export function FormSearchField({
  codeValue,
  onCodeChange,
  nameValue,
  onNameChange,
  onSearch,
  codeWidth = 80,
  nameWidth,
  placeholder,
  showName = true,
}: FormSearchFieldProps) {
  const codeWp = widthProps(codeWidth, 'filter-input');
  const nameWp = widthProps(nameWidth, 'filter-input');
  return (
    <div className="flex-row">
      <input
        type="text"
        className={codeWp.className}
        style={codeWp.style}
        value={codeValue}
        onChange={(e) => onCodeChange?.(e.target.value)}
        placeholder={placeholder}
      />
      <button type="button" className="btn btn-sm" onClick={onSearch}>
        <SearchIcon />
      </button>
      {showName && (
        <input
          type="text"
          className={nameWp.className}
          style={nameWp.style}
          value={nameValue}
          onChange={(e) => onNameChange?.(e.target.value)}
          readOnly
        />
      )}
    </div>
  );
}
