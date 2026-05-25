import { useState, useMemo } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, TextFilter, SelectFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';
import { ALL_INSURANCE_OPTIONS } from '../../../../constants/options';
import { BUSINESS_UNIT_OPTIONS } from '../../../../constants/options';

const CATEGORY_OPTIONS = [
  { label: '전체', value: '' },
  { label: '사업단', value: '사업단' },
  { label: '보험사', value: '보험사' },
];

const columns = [
  { key: 'category', label: '구분', width: 80 },
  { key: 'categoryDetail', label: '구분상세', width: 100 },
  { key: 'categoryDetail2', label: '구분상세2', width: 80 },
  { key: 'item', label: '항목', width: 80 },
  { key: 'assetNumber', label: '자산번호', width: 100 },
  { key: 'purchaseYearMonth', label: '구입년월', width: 80 },
  { key: 'status', label: '상태', width: 80 },
  { key: 'useGroup', label: '자산소속(사용자)', children: [
    { key: 'useHeadquartersName', label: '본부', width: 100 },
    { key: 'useBranchName', label: '지점', width: 100 },
    { key: 'useEmployeeCode', label: '사원코드', width: 90 },
    { key: 'useEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'managerGroup', label: '비품담당자', children: [
    { key: 'managerEmployeeCode', label: '사원코드', width: 90 },
    { key: 'managerEmployeeName', label: '사원명', width: 80 },
  ]},
  { key: 'registerDate', label: '등록일자', width: 90 },
  { key: 'modifyDate', label: '수정일자', width: 90 },
  { key: 'requestGroup', label: '보험사 전산신청', children: [
    { key: 'requestManager', label: '요청담당자', width: 90 },
    { key: 'requestManagerPhone', label: '요청담당자 전화번호', width: 120 },
    { key: 'requestAddressGroup', label: '기본주소', children: [
      { key: 'requestZipCode', label: '우편번호', width: 70 },
      { key: 'requestAddress', label: '주소', width: 200 },
      { key: 'requestAddressDetail', label: '상세주소', width: 200 },
    ]},
  ]},
  { key: 'changedGroup', label: '변경주소', children: [
    { key: 'changedZipCode', label: '우편번호', width: 70 },
    { key: 'changedAddress', label: '주소', width: 200 },
    { key: 'changedAddressDetail', label: '상세주소', width: 200 },
  ]},
  { key: 'hqGroup', label: '본사', children: [
    { key: 'headquartersApprovalStatus', label: '승인여부', width: 80 },
    { key: 'headquartersApprovalDate', label: '승인일자', width: 90 },
  ]},
];

export default function BuItEquipment() {
  const [data, setData] = useState<any[]>([]);
  const [selectedRows, setSelectedRows] = useState<number[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [assetNumberFilter, setAssetNumberFilter] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('');
  const [categoryDetailFilter, setCategoryDetailFilter] = useState('');
  const [categoryDetail2Filter, setCategoryDetail2Filter] = useState('');
  const [itemFilter, setItemFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');

  const statusOptions = [
    { label: '-전체-', value: '' },
    { label: '사용중', value: '사용중' },
    { label: '미사용', value: '미사용' },
    { label: '반납', value: '반납' },
    { label: '분실', value: '분실' },
    { label: '폐기', value: '폐기' },
    { label: '기타', value: '기타' },
    { label: '신청중', value: '신청중' },
  ];
  const itemOptions = [
    { label: '-전체-', value: '' },
    { label: 'PC', value: 'A' },
    { label: '모니터', value: 'B' },
    { label: '노트북', value: 'C' },
    { label: '서랍장', value: 'D' },
    { label: 'USB', value: 'E' },
    { label: '외장하드', value: 'F' },
    { label: '프린터', value: 'G' },
    { label: '스캐너', value: 'H' },
    { label: '회선', value: 'I' },
    { label: '제본기', value: 'K' },
  ];
  const categoryDetailOptions = useMemo(() => {
    if (categoryFilter === '사업단') return BUSINESS_UNIT_OPTIONS;
    if (categoryFilter === '보험사') return ALL_INSURANCE_OPTIONS;
    return [{ label: '-전체-', value: '' }];
  }, [categoryFilter]);
  const categoryDetail2Options = [
    { label: '-전체-', value: '' },
    { label: '신규', value: '신규' },
    { label: '교체', value: '교체' },
    { label: '추가', value: '추가' },
    { label: '반납', value: '반납' },
    { label: '폐기', value: '폐기' },
    { label: '분실', value: '분실' },
  ];

  const fetchData = () => {
    hrApi.getEquipment({
      storeCode: getStoreCode(orgValues),
      category: categoryFilter || undefined,
      categoryDetail: categoryDetailFilter || undefined,
      categoryDetail2: categoryDetail2Filter || undefined,
      item: itemFilter || undefined,
      assetNumber: assetNumberFilter || undefined,
      status: statusFilter || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const mapped = (Array.isArray(items) ? items : []).map((row: any) => ({
        ...row,
        purchaseYearMonth: (() => {
          const v = row.purchaseYearMonth?.replace(/[^0-9]/g, '') ?? '';
          if (v.length >= 6) return `${v.slice(0, 4)}-${v.slice(4, 6)}`;
          return row.purchaseYearMonth ?? '';
        })(),
        registerDate: row.registerDate?.slice(0, 10) ?? '',
        modifyDate: row.modifyDate?.slice(0, 10) ?? '',
      }));
      setData(mapped);
    });
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="자산번호" value={assetNumberFilter} onChange={setAssetNumberFilter} width={120} />
          <RadioFilter label="구분" name="category" value={categoryFilter} onChange={(v) => { setCategoryFilter(v); setCategoryDetailFilter(''); }} options={CATEGORY_OPTIONS} />
          <SelectFilter label="구분상세" value={categoryDetailFilter} onChange={setCategoryDetailFilter} options={categoryDetailOptions} width={120} />
          <SelectFilter label="구분상세2" value={categoryDetail2Filter} onChange={setCategoryDetail2Filter} options={categoryDetail2Options} width={120} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="항목" value={itemFilter} onChange={setItemFilter} options={itemOptions} width={100} />
          <SelectFilter label="상태" value={statusFilter} onChange={setStatusFilter} options={statusOptions} width={100} />
        </FilterRow>
      </FilterArea>
      <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
        <button type="button" className="btn btn-sm">행추가</button>
        <button type="button" className="btn btn-sm">행삭제</button>
        <button type="button" className="btn btn-primary btn-sm">보험사 전산신청</button>
      </div>
      <BasicTable columns={columns} data={data} title="사업단(전산,비품)관리" totalCount={data.length} pageSize={9999} scrollable selectable selectedRows={selectedRows} onSelectedRowsChange={setSelectedRows} />
    </div>
  );
}
