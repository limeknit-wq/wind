import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, SelectFilter, DateRangeFilter, TextFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const CATEGORY_OPTIONS = [
  { value: '', label: '전체' },
  { value: '결정', label: '결정' },
  { value: '자료송부청구서', label: '자료송부청구서' },
];

const SEARCH_CONDITION_OPTIONS = [
  { value: '0', label: '전체' },
  { value: '1', label: '사건번호' },
  { value: '2', label: '채권자' },
  { value: '3', label: '채무자' },
];

const columns = [
  { key: 'receptionDate', label: '접수일', width: 90 },
  { key: 'businessUnitName', label: '사업단', width: 100 },
  { key: 'receiverName', label: '수신자', width: 70 },
  { key: 'mobilePhone', label: '연락처(휴대폰)', width: 120 },
  { key: 'extensionNumber', label: '연락처(내선)', width: 100 },
  { key: 'caseNumber', label: '사건번호', width: 130 },
  { key: 'creditor', label: '채권자', width: 80 },
  { key: 'debtor', label: '채무자', width: 80 },
  { key: 'content', label: '내용', width: 150 },
  { key: 'seizureDate', label: '압류일', width: 90 },
  { key: 'seizureReleaseDate', label: '압류해제일', width: 90 },
  { key: 'category', label: '구분', width: 100 },
  { key: 'sender', label: '발신처', width: 120 },
  { key: 'amount', label: '금액', width: 100, align: 'right' as const },
  { key: 'attachmentFile', label: '첨부파일', width: 150 },
  { key: 'remarks', label: '비고', width: 120 },
];

export default function CourtDocs() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('');
  const [searchCondition, setSearchCondition] = useState('0');
  const [searchKeyword, setSearchKeyword] = useState('');
  const [receiverName, setReceiverName] = useState('');

  const handleSearch = async () => {
    try {
      const res = await hrApi.getCourtDocs({
        storeCode: getStoreCode(orgValues),
        startDate: startDate.replace(/-/g, '') || undefined,
        endDate: endDate.replace(/-/g, '') || undefined,
        category: categoryFilter || undefined,
        searchCondition: searchCondition !== '0' ? searchCondition : undefined,
        searchKeyword: searchKeyword || undefined,
        receiverName: receiverName || undefined,
      });
      const result = res.data as any;
      const list = result.content ?? result;
      setData(Array.isArray(list) ? list : []);
      setTotalCount(result.totalElements ?? (Array.isArray(list) ? list.length : 0));
    } catch (e) {
      console.error(e);
    }
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter
            label="접수일자"
            startDate={startDate}
            endDate={endDate}
            onStartDateChange={setStartDate}
            onEndDateChange={setEndDate}
            quickButtons={['당일', '당월', '전월', '전전월', '전체']}
          />
          <SelectFilter label="구분" value={categoryFilter} onChange={setCategoryFilter} options={CATEGORY_OPTIONS} width={120} />
        </FilterRow>
        <FilterRow>
          <TextFilter label="수신자" value={receiverName} onChange={setReceiverName} width={120} />
          <SelectFilter label="" value={searchCondition} onChange={setSearchCondition} options={SEARCH_CONDITION_OPTIONS} width={100} />
          <TextFilter label="" value={searchKeyword} onChange={setSearchKeyword} width={140} />
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={columns}
        data={data}
        title="법원서류"
        totalCount={totalCount}
        scrollable
      />
    </div>
  );
}
