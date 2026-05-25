import { useState, useEffect, useCallback, useRef } from 'react';
import { SelectFilter } from './FilterField';
import { commonApi } from '../../api/common';
import { ALL_INSURANCE_OPTIONS, INSURANCE_NAME_MAP } from '../../constants/options';

export interface ProductSearchResult {
  productCode: string;
  productName: string;
  partnerCompanyCode: string;
  productType?: string;
  partnerProductCode?: string;
}

interface Props {
  open: boolean;
  onClose: () => void;
  onSelect: (product: ProductSearchResult) => void;
  title?: string;
  /** 보험사코드 기본값 */
  defaultInsuranceCode?: string;
}

const SEARCH_TYPE_OPTIONS = [
  { label: '상품명', value: 'productName' },
  { label: '보험사상품코드', value: 'partnerProductCode' },
];

const COLUMNS = [
  { key: 'insuranceCompanyName', label: '보험사명', width: 100 },
  { key: 'partnerProductCode', label: '보험사상품코드', width: 120 },
  { key: 'productName', label: '상품명', width: 260 },
  { key: 'productMiddleCategory', label: '중분류', width: 80 },
  { key: 'productType', label: '상품종류', width: 80 },
];

export default function ProductSearchDialog({
  open,
  onClose,
  onSelect,
  title = '상품 검색',
  defaultInsuranceCode,
}: Props) {
  const [insuranceCode, setInsuranceCode] = useState(defaultInsuranceCode ?? '');
  const [searchType, setSearchType] = useState('productName');
  const [searchTerm, setSearchTerm] = useState('');
  const [recentOnly, setRecentOnly] = useState(false);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(false);
  const [selectedCode, setSelectedCode] = useState<string | null>(null);
  const prevOpen = useRef(false);

  useEffect(() => {
    if (open && !prevOpen.current) {
      setData([]);
      setTotalCount(0);
      setSelectedCode(null);
      if (defaultInsuranceCode) setInsuranceCode(defaultInsuranceCode);
    }
    prevOpen.current = open;
  }, [open, defaultInsuranceCode]);

  const doSearch = useCallback(() => {
    setLoading(true);
    const params: Record<string, string | undefined> = {
      partnerCompanyCode: insuranceCode || undefined,
    };
    if (searchTerm) {
      if (searchType === 'partnerProductCode') {
        params.partnerProductCode = searchTerm;
      } else {
        params.productName = searchTerm;
      }
    }
    if (recentOnly) {
      params.recentOnly = 'true';
    }
    commonApi
      .getProducts(params as any)
      .then((res) => {
        const result = res.data as any;
        const items = (result.content ?? result) as any[];
        setData(Array.isArray(items) ? items.map((item: any) => ({
          ...item,
          insuranceCompanyName: INSURANCE_NAME_MAP[item.partnerCompanyCode] || item.partnerCompanyCode,
        })) : []);
        setTotalCount(result.totalElements ?? items?.length ?? 0);
      })
      .catch(() => {
        setData([]);
        setTotalCount(0);
      })
      .finally(() => setLoading(false));
  }, [insuranceCode, searchType, searchTerm, recentOnly]);

  const handleSelect = (row: any) => {
    onSelect({
      productCode: row.productCode,
      productName: row.productName,
      partnerCompanyCode: row.partnerCompanyCode,
      productType: row.productType,
      partnerProductCode: row.partnerProductCode,
    });
    onClose();
  };

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter') doSearch();
  };

  if (!open) return null;

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div className="modal-dialog modal-lg" onClick={(e) => e.stopPropagation()}>
        <div className="modal-header">
          <h3 className="modal-title">{title}</h3>
          <button type="button" className="modal-close" onClick={onClose}>
            &times;
          </button>
        </div>
        <div className="modal-body">
          <div className="dialog-filters">
            <div className="dialog-filter-row" style={{ display: 'flex', alignItems: 'center', flexWrap: 'nowrap', gap: 4 }}>
              <SelectFilter
                label="원수사"
                value={insuranceCode}
                onChange={setInsuranceCode}
                options={[{ label: '전체', value: '' }, ...ALL_INSURANCE_OPTIONS]}
              />
              <select
                className="filter-select"
                value={searchType}
                onChange={(e) => setSearchType(e.target.value)}
                style={{ width: 120 }}
              >
                {SEARCH_TYPE_OPTIONS.map((opt) => (
                  <option key={opt.value} value={opt.value}>{opt.label}</option>
                ))}
              </select>
              <input
                type="text"
                className="filter-input"
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                onKeyDown={handleKeyDown}
                placeholder={searchType === 'productName' ? '상품명 입력' : '보험사상품코드 입력'}
                style={{ width: 200 }}
              />
              <label className="filter-checkbox" style={{ display: 'inline-flex', alignItems: 'center', whiteSpace: 'nowrap', gap: 3 }}>
                <input
                  type="checkbox"
                  checked={recentOnly}
                  onChange={(e) => setRecentOnly(e.target.checked)}
                />
                2년이내 상품검색
              </label>
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={doSearch}
              >
                조회
              </button>
            </div>
          </div>

          <div className="dialog-result-header">
            <span>검색 결과</span>
            <span style={{ float: 'right' }}>[총 {totalCount.toLocaleString()} 건]</span>
          </div>
          <div className="dialog-table-wrap">
            <table className="dialog-table">
              <thead>
                <tr>
                  {COLUMNS.map((col) => (
                    <th key={col.key} style={{ width: col.width, minWidth: col.width }}>
                      {col.label}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr>
                    <td colSpan={COLUMNS.length} style={{ textAlign: 'center', padding: 20 }}>
                      조회 중...
                    </td>
                  </tr>
                ) : data.length === 0 ? (
                  <tr>
                    <td colSpan={COLUMNS.length} style={{ textAlign: 'center', padding: 20 }}>
                      데이터 없음
                    </td>
                  </tr>
                ) : (
                  data.map((row, i) => (
                    <tr
                      key={`${row.partnerCompanyCode}-${row.productCode}-${i}`}
                      className={selectedCode === row.productCode ? 'selected' : ''}
                      onClick={() => setSelectedCode(row.productCode)}
                      onDoubleClick={() => handleSelect(row)}
                    >
                      {COLUMNS.map((col) => (
                        <td key={col.key}>{row[col.key] ?? ''}</td>
                      ))}
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
        <div className="modal-footer">
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            닫기
          </button>
        </div>
      </div>
    </div>
  );
}
