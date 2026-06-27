import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, DateRangeFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { commissionApi } from '../../../../api/5_commission';

import EmployeeSearchDialog from '../../../../components/shared/EmployeeSearchDialog';
import type { EmployeeSearchResult } from '../../../../components/shared/EmployeeSearchDialog';

const columns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'registerDate', label: '등록일자', width: 100 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'goodsType', label: '물품구분', width: 90 },
  { key: 'goodsName', label: '물품명', width: 150 },
  { key: 'quantity', label: '수량', width: 70, align: 'right' as const },
  { key: 'unitPrice', label: '단가(원)', width: 100, align: 'right' as const },
  { key: 'totalAmount', label: '금액(원)', width: 110, align: 'right' as const },
  { key: 'employeeCode', label: '사원코드', width: 90 },
  { key: 'employeeName', label: '대상자', width: 70 },
  { key: 'deliveryStatus', label: '지급상태', width: 80, align: 'center' as const },
  { key: 'deliveryDate', label: '지급일자', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const GOODS_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '상품권', value: '1' },
  { label: '가전', value: '2' },
  { label: '여행', value: '3' },
  { label: '기타', value: '9' },
];

const DELIVERY_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '지급대기', value: 'W' },
  { label: '지급완료', value: 'D' },
];

export default function GoodsSichaek() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [goodsType, setGoodsType] = useState('');
  const [deliveryStatus, setDeliveryStatus] = useState('');
  const [employeeName, setEmployeeName] = useState('');
  const [employeeDialogOpen, setEmployeeDialogOpen] = useState(false);

  const fetchData = () => {
    commissionApi.getGoodsSichaek({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      goodsType: goodsType || undefined,
      deliveryStatus: deliveryStatus || undefined,
      employeeName: employeeName || undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <DateRangeFilter label="등록일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="물품구분" value={goodsType} onChange={setGoodsType} options={GOODS_TYPE_OPTIONS} />
          <SelectFilter label="지급상태" value={deliveryStatus} onChange={setDeliveryStatus} options={DELIVERY_STATUS_OPTIONS} />
          <SearchInput value={employeeName} onChange={setEmployeeName} placeholder="대상자명" onSearch={() => setEmployeeDialogOpen(true)} />
        </FilterRow>
      </FilterArea>

      <BasicTable
        columns={columns}
        data={addRowNumbers(data)}
        title="물품시책 관리"
        totalCount={totalCount}
      />

      <EmployeeSearchDialog
        open={employeeDialogOpen}
        onClose={() => setEmployeeDialogOpen(false)}
        onSelect={(emp: EmployeeSearchResult) => {
          setEmployeeName(emp.employeeName);
        }}
        title="사원 선택"
      />
    </div>
  );
}
