import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import FormTable from '../../../../components/shared/FormTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FormInput, FormSelect, FormTextarea, FormCheckbox } from '../../../../components/shared/FormField';
import { paymentApi } from '../../../../api/12_payment';
import type { PaymentProduct } from '../../../../types/payment';
import '../payment.css';

const listColumns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'productCode', label: '상품코드', width: 110 },
  { key: 'productName', label: '상품/이용권명', width: 200 },
  { key: 'category', label: '구분', width: 90 },
  { key: 'price', label: '금액(원)', width: 110, align: 'right' as const },
  { key: 'validDays', label: '유효기간(일)', width: 100, align: 'right' as const },
  { key: 'status', label: '판매상태', width: 90, align: 'center' as const },
];

const CATEGORY_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '단건상품', value: '단건상품' },
  { label: '이용권', value: '이용권' },
];

const STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '판매중', value: '판매중' },
  { label: '판매중지', value: '판매중지' },
];

const FORM_CATEGORY = ['단건상품', '이용권'];
const FORM_STATUS = ['판매중', '판매중지'];

const EMPTY_PRODUCT: PaymentProduct = {
  productCode: '',
  productName: '',
  category: '단건상품',
  price: 0,
  vatIncluded: true,
  validDays: undefined,
  status: '판매중',
  description: '',
};

function addRowNumbers(rows: PaymentProduct[]) {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

export default function ProductMaster() {
  const [data, setData] = useState<PaymentProduct[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [filterCategory, setFilterCategory] = useState('');
  const [filterStatus, setFilterStatus] = useState('');
  const [keyword, setKeyword] = useState('');

  const [form, setForm] = useState<PaymentProduct>(EMPTY_PRODUCT);
  const [selectedIndex, setSelectedIndex] = useState<number>(-1);

  const fetchData = () => {
    paymentApi
      .getProducts({ category: filterCategory, status: filterStatus, keyword })
      .then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        setData(list);
        setTotalCount(list.length);
      })
      .catch(() => {
        setData([]);
        setTotalCount(0);
      });
  };

  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const setField = <K extends keyof PaymentProduct>(key: K, value: PaymentProduct[K]) =>
    setForm((prev) => ({ ...prev, [key]: value }));

  const handleNew = () => {
    setForm(EMPTY_PRODUCT);
    setSelectedIndex(-1);
  };

  const handleSave = () => {
    paymentApi
      .saveProduct(form)
      .then(() => {
        handleNew();
        fetchData();
      })
      .catch(() => {});
  };

  const handleRowClick = (row: PaymentProduct, index: number) => {
    setForm({ ...EMPTY_PRODUCT, ...row });
    setSelectedIndex(index);
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <SelectFilter label="구분" value={filterCategory} onChange={setFilterCategory} options={CATEGORY_OPTIONS} />
          <SelectFilter label="판매상태" value={filterStatus} onChange={setFilterStatus} options={STATUS_OPTIONS} />
          <TextFilter label="상품명" value={keyword} onChange={setKeyword} placeholder="상품/이용권명" />
        </FilterRow>
      </FilterArea>

      <div className="split-layout mt-1">
        <div className="split-left" style={{ width: 560 }}>
          <BasicTable
            columns={listColumns}
            data={addRowNumbers(data)}
            title="상품·이용권 목록"
            totalCount={totalCount}
            onRowClick={handleRowClick}
            selectedIndex={selectedIndex}
          />
        </div>

        <div className="split-right">
          <FormTable
            title="상품·이용권 등록"
            fields={[
              [
                { label: '상품코드', value: <FormInput value={form.productCode} onChange={(v) => setField('productCode', v)} width={140} /> },
                { label: '구분', value: <FormSelect value={form.category} onChange={(v) => setField('category', v)} options={FORM_CATEGORY} width={120} />, required: true },
              ],
              [
                { label: '상품/이용권명', value: <FormInput value={form.productName} onChange={(v) => setField('productName', v)} width={300} />, span: 3, required: true },
              ],
              [
                { label: '금액(원)', value: <FormInput type="number" value={String(form.price)} onChange={(v) => setField('price', Number(v) || 0)} width={140} />, required: true },
                { label: '부가세', value: <FormCheckbox checked={form.vatIncluded} onChange={(v) => setField('vatIncluded', v)} text="부가세 포함" /> },
              ],
              [
                { label: '유효기간(일)', value: <FormInput type="number" value={form.validDays != null ? String(form.validDays) : ''} onChange={(v) => setField('validDays', v ? Number(v) : undefined)} width={120} /> },
                { label: '판매상태', value: <FormSelect value={form.status} onChange={(v) => setField('status', v)} options={FORM_STATUS} width={120} /> },
              ],
              [
                { label: '설명', value: <FormTextarea value={form.description} onChange={(v) => setField('description', v)} rows={3} width={400} />, span: 3 },
              ],
            ]}
          />

          <div className="info-text mt-1">
            ※ 이용권은 유효기간(일) 동안 사용할 수 있으며, 단건상품은 유효기간을 비워둡니다.
          </div>

          <div className="page-actions-center mt-1">
            <button type="button" className="btn btn-primary" onClick={handleNew}>신규</button>
            <button type="button" className="btn btn-primary" onClick={handleSave}>저장</button>
          </div>
        </div>
      </div>
    </div>
  );
}
