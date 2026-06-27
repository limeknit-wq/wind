import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, DateRangeFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import { accountingApi } from '../../../../api/6_accounting';

const SUB_TABS = ['카드목록', '사용내역'] as const;

/* ── 탭별 컬럼 정의 ── */

const cardColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'branchName', label: '지점', width: 90 },
  { key: 'cardCompany', label: '카드사', width: 90 },
  { key: 'cardNumber', label: '카드번호', width: 140 },
  { key: 'holderName', label: '사용자명', width: 80 },
  { key: 'cardType', label: '카드구분', width: 80 },
  { key: 'creditLimit', label: '한도금액(원)', width: 110, align: 'right' as const },
  { key: 'issueDate', label: '발급일', width: 90 },
  { key: 'expiryDate', label: '유효기간', width: 90 },
  { key: 'cardStatus', label: '상태', width: 70, align: 'center' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

const usageColumns = [
  { key: '_no', label: 'NO', width: 40, align: 'center' as const },
  { key: 'usageDate', label: '사용일자', width: 100 },
  { key: 'cardNumber', label: '카드번호', width: 140 },
  { key: 'holderName', label: '사용자명', width: 80 },
  { key: 'merchantName', label: '가맹점명', width: 150 },
  { key: 'accountSubject', label: '계정과목', width: 100 },
  { key: 'usageAmount', label: '사용금액(원)', width: 110, align: 'right' as const },
  { key: 'vatAmount', label: '부가세(원)', width: 100, align: 'right' as const },
  { key: 'approvalNumber', label: '승인번호', width: 100 },
  { key: 'approvalStatus', label: '승인상태', width: 80, align: 'center' as const },
  { key: 'remarks', label: '비고', width: 150 },
];

/* ── 행번호 부여 ── */
function addRowNumbers(rows: any[]): any[] {
  return rows.map((r, i) => ({ ...r, _no: i + 1 }));
}

/* ── 필터 옵션 ── */
const CARD_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '정상', value: '1' },
  { label: '정지', value: '2' },
  { label: '해지', value: '3' },
];

const APPROVAL_STATUS_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '승인', value: 'A' },
  { label: '취소', value: 'C' },
  { label: '대기', value: 'W' },
];

export default function CorpCard() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[0]);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  // 필터 상태
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [cardStatus, setCardStatus] = useState('');
  const [approvalStatus, setApprovalStatus] = useState('');
  const [holderName, setHolderName] = useState('');
  const [merchantName, setMerchantName] = useState('');

  const fetchData = () => {
    if (activeSubTab === '카드목록') {
      accountingApi.getCorpCards({
        storeCode: getStoreCode(orgValues),
        cardStatus: cardStatus || undefined,
        holderName: holderName || undefined,
      }).then((res) => {
        const result = res.data as any;
        const list = result.content ?? result;
        setData(Array.isArray(list) ? list : []);
        setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
      });
    } else {
      accountingApi.getCorpCardUsages({
        storeCode: getStoreCode(orgValues),
        startDate: startDate ? startDate.replace(/-/g, '') : undefined,
        endDate: endDate ? endDate.replace(/-/g, '') : undefined,
        approvalStatus: approvalStatus || undefined,
        holderName: holderName || undefined,
        merchantName: merchantName || undefined,
      }).then((res) => {
        const result = res.data as any;
        const list = result.content ?? result;
        setData(Array.isArray(list) ? list : []);
        setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
      });
    }
  };

  const handleSearch = () => {
    fetchData();
  };

  const isCardTab = activeSubTab === '카드목록';
  const getTabColumns = () => (isCardTab ? cardColumns : usageColumns);

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <SearchInput value={holderName} onChange={setHolderName} placeholder="사용자명" onSearch={handleSearch} />
        </FilterRow>
        {isCardTab ? (
          <FilterRow>
            <SelectFilter label="카드상태" value={cardStatus} onChange={setCardStatus} options={CARD_STATUS_OPTIONS} />
          </FilterRow>
        ) : (
          <FilterRow>
            <DateRangeFilter label="사용일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
            <SelectFilter label="승인상태" value={approvalStatus} onChange={setApprovalStatus} options={APPROVAL_STATUS_OPTIONS} />
            <TextFilter label="가맹점명" value={merchantName} onChange={setMerchantName} />
          </FilterRow>
        )}
      </FilterArea>

      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeSubTab === tab ? ' active' : ''}`}
            onClick={() => setActiveSubTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>

      <div className="mt-1">
        <BasicTable
          columns={getTabColumns()}
          data={addRowNumbers(data)}
          title={activeSubTab}
          totalCount={totalCount}
          scrollable
        />
      </div>
    </div>
  );
}
