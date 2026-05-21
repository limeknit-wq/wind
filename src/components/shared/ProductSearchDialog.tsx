import { useState, useEffect, useCallback, useRef } from 'react';
import { SelectFilter } from './FilterField';
import { commonApi } from '../../api/common';
import { ALL_INSURANCE_OPTIONS, INSURANCE_NAME_MAP } from '../../constants/options';

export interface ProductSearchResult {
  productCode: string;
  productName: string;
  partnerCompanyCode: string;
  productType?: string;
}

interface Props {
  open: boolean;
  onClose: () => void;
  onSelect: (product: ProductSearchResult) => void;
  title?: string;
  /** 보험사코드 기본값 */
  defaultInsuranceCode?: string;
}

const COLUMNS = [
  { key: 'insuranceCompanyName', label: '보험사', width: 100 },
  { key: 'productCode', label: '상품코드', width: 100 },
  { key: 'productName', label: '상품명', width: 260 },
  { key: 'productType', label: '상품구분', width: 70 },
  { key: 'productMajorCategory', label: '대분류', width: 70 },
  { key: 'saleStartDate', label: '판매시작', width: 90 },
  { key: 'saleEndDate', label: '판매종료', width: 90 },
];

export default function ProductSearchDialog({
  open,
  onClose,
  onSelect,
  title = '상품 검색',
  defaultInsuranceCode,
}: Props) {
  const [insuranceCode, setInsuranceCode] = useState(defaultInsuranceCode ?? '');
  const [productName, setProductName] = useState('');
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
    commonApi
      .getProducts({
        partnerCompanyCode: insuranceCode || undefined,
        productName: productName || undefined,
      })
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
  }, [insuranceCode, productName]);

  const handleSelect = (row: any) => {
    onSelect({
      productCode: row.productCode,
      productName: row.productName,
      partnerCompanyCode: row.partnerCompanyCode,
      productType: row.productType,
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
            <div className="dialog-filter-row">
              <SelectFilter
                label="보험사"
                value={insuranceCode}
                onChange={setInsuranceCode}
                options={[{ label: '전체', value: '' }, ...ALL_INSURANCE_OPTIONS]}
              />
              <span className="filter-label">상품명</span>
              <input
                type="text"
                className="filter-input"
                value={productName}
                onChange={(e) => setProductName(e.target.value)}
                onKeyDown={handleKeyDown}
                placeholder="상품명 입력"
                style={{ width: 200 }}
              />
              <button
                type="button"
                className="btn btn-primary btn-sm"
                onClick={doSearch}
                style={{ marginLeft: 8 }}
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
