import { useState } from 'react';
import BasicTable from '../../../components/shared/BasicTable';
import FormTable from '../../../components/shared/FormTable';
import { FormInput, FormSelect, FormDate, FormTextarea } from '../../../components/shared/FormField';
import { PRODUCT_CATEGORY_OPTIONS, USE_YN_OPTIONS, ALL_INSURANCE_OPTIONS } from '../../../constants/options';
//
const columns = [
  { key: 'productCode', label: '상품코드', width: 100 },
  { key: 'productName', label: '상품명', width: 160 },
  { key: 'category', label: '카테고리', width: 90 },
  { key: 'insurer', label: '보험사', width: 100 },
  { key: 'saleStart', label: '판매시작', width: 100 },
  { key: 'saleEnd', label: '판매종료', width: 100 },
  { key: 'status', label: '상태', width: 70 },
];

const dummyData = [
  { productCode: 'PRD001', productName: '무배당 종신보험', category: '종신보험', insurer: '한화생명', saleStart: '2024-01-01', saleEnd: '2026-12-31', price: '50000', status: 'Y', description: '무배당 종신보험 상품입니다.' },
  { productCode: 'PRD002', productName: '건강플러스 보험', category: '건강보험', insurer: '삼성생명', saleStart: '2024-03-01', saleEnd: '2026-06-30', price: '35000', status: 'Y', description: '건강플러스 보험 상품입니다.' },
  { productCode: 'PRD003', productName: '연금저축 보험', category: '연금보험', insurer: '교보생명', saleStart: '2023-07-01', saleEnd: '2025-12-31', price: '80000', status: 'N', description: '연금저축 보험 상품입니다.' },
  { productCode: 'PRD004', productName: '스마트저축 보험', category: '저축보험', insurer: 'DB생명', saleStart: '2025-01-01', saleEnd: '2027-12-31', price: '45000', status: 'Y', description: '스마트저축 보험 상품입니다.' },
  { productCode: 'PRD005', productName: '변액유니버셜 보험', category: '변액보험', insurer: '미래에셋생명', saleStart: '2025-06-01', saleEnd: '2028-05-31', price: '100000', status: 'Y', description: '변액유니버셜 보험 상품입니다.' },
];

const emptyForm = {
  productCode: '', productName: '', category: '', insurer: '', saleStart: '', saleEnd: '', price: '', status: 'Y', description: '',
};

export default function ProductMgmt() {
  const [data] = useState(dummyData);
  const [totalCount] = useState(dummyData.length);
  const [form, setForm] = useState(emptyForm);
  const [selectedIndex, setSelectedIndex] = useState<number | undefined>(undefined);

  const updateField = (key: string, value: string) => {
    setForm((prev) => ({ ...prev, [key]: value }));
  };

  const handleRowClick = (row: typeof dummyData[0], index: number) => {
    setForm({
      productCode: row.productCode,
      productName: row.productName,
      category: row.category,
      insurer: row.insurer,
      saleStart: row.saleStart,
      saleEnd: row.saleEnd,
      price: row.price,
      status: row.status,
      description: row.description,
    });
    setSelectedIndex(index);
  };

  const handleNew = () => {
    setForm(emptyForm);
    setSelectedIndex(undefined);
  };
  const handleSave = () => { alert('저장되었습니다.'); };
  const handleDelete = () => { alert('삭제되었습니다.'); };

  return (
    <div className="page-content">
      <FormTable
        title="상품정보"
        fields={[
          [
            { label: '상품코드', value: <FormInput value={form.productCode} onChange={(v) => updateField('productCode', v)} width={120} /> },
            { label: '상품명', value: <FormInput value={form.productName} onChange={(v) => updateField('productName', v)} width={200} /> },
          ],
          [
            { label: '카테고리', value: <FormSelect value={form.category} onChange={(v) => updateField('category', v)} options={PRODUCT_CATEGORY_OPTIONS} width={120} /> },
            { label: '보험사', value: <FormSelect value={form.insurer} onChange={(v) => updateField('insurer', v)} options={ALL_INSURANCE_OPTIONS} width={140} /> },
          ],
          [
            { label: '판매시작일', value: <FormDate value={form.saleStart} onChange={(v) => updateField('saleStart', v)} /> },
            { label: '판매종료일', value: <FormDate value={form.saleEnd} onChange={(v) => updateField('saleEnd', v)} /> },
          ],
          [
            { label: '가격', value: <FormInput value={form.price} onChange={(v) => updateField('price', v)} type="number" width={120} /> },
            { label: '상태', value: <FormSelect value={form.status} onChange={(v) => updateField('status', v)} options={USE_YN_OPTIONS} width={100} /> },
          ],
          [
            { label: '설명', value: <FormTextarea value={form.description} onChange={(v) => updateField('description', v)} rows={3} width={400} />, span: 3 },
          ],
        ]}
      />
      <div className="page-actions-center">
        <button className="btn btn-primary" onClick={handleNew}>신규</button>
        <button className="btn btn-primary" onClick={handleSave}>저장</button>
        <button className="btn btn-danger" onClick={handleDelete}>삭제</button>
      </div>
      <BasicTable
        columns={columns}
        data={data}
        title="상품 목록"
        totalCount={totalCount}
        onRowClick={handleRowClick}
        selectedIndex={selectedIndex}
      />
    </div>
  );
}
