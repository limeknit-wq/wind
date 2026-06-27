import { useEffect, useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter, DateRangeFilter } from '../../../../components/shared/FilterField';
import { groupwareApi } from '../../../../api/11_groupware';
import {
  ApprovalStatusBadge,
  type ApprovalBoxType,
  type ApprovalDocStatus,
} from '../../../../components/shared/approval';
import ApprovalDetail from './2_ApprovalDetail';

const SUB_TABS: { label: string; box: ApprovalBoxType }[] = [
  { label: '상신함', box: 'sent' },
  { label: '수신함', box: 'received' },
  { label: '진행중', box: 'progress' },
  { label: '완료함', box: 'completed' },
];

const DOC_TYPE_OPTIONS = [
  { label: '- 전체 -', value: '' },
  { label: '일반기안', value: '일반기안' },
  { label: '휴가신청서', value: '휴가신청서' },
  { label: '지출결의서', value: '지출결의서' },
  { label: '품의서', value: '품의서' },
  { label: '인사발령', value: '인사발령' },
  { label: '구매요청', value: '구매요청' },
];

const columns = [
  { key: '_no', label: 'NO', width: 50, align: 'center' as const },
  { key: 'docNumber', label: '문서번호', width: 130 },
  { key: 'title', label: '제목', width: 280, align: 'left' as const },
  { key: 'docType', label: '문서종류', width: 100 },
  { key: 'drafterName', label: '기안자', width: 90 },
  {
    key: 'status',
    label: '상태',
    width: 80,
    align: 'center' as const,
    render: (v: ApprovalDocStatus) => (v ? <ApprovalStatusBadge status={v} size="sm" /> : ''),
  },
  { key: 'createdAt', label: '기안일시', width: 140 },
];

export default function ApprovalBox() {
  const [activeTab, setActiveTab] = useState(0);
  const [keyword, setKeyword] = useState('');
  const [docType, setDocType] = useState('');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const fetchData = () => {
    groupwareApi.getDocuments({
      boxType: SUB_TABS[activeTab].box,
      keyword: keyword || undefined,
      docType: docType || undefined,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
    }).then((res) => {
      const result = res.data as any;
      const list = Array.isArray(result) ? result : (result?.content ?? []);
      setData((Array.isArray(list) ? list : []).map((r: any, i: number) => ({ ...r, _no: i + 1 })));
      setTotalCount(result?.totalElements ?? (Array.isArray(list) ? list.length : 0));
    }).catch(() => {
      setData([]);
      setTotalCount(0);
    });
  };

  // 탭 변경 시 자동 재조회
  useEffect(() => {
    fetchData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab]);

  // 상세 보기 모드
  if (selectedId) {
    return <ApprovalDetail docId={selectedId} onBack={() => { setSelectedId(null); fetchData(); }} />;
  }

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData}>
        <FilterRow>
          <SelectFilter label="문서종류" value={docType} onChange={setDocType} options={DOC_TYPE_OPTIONS} />
          <TextFilter label="제목/기안자" value={keyword} onChange={setKeyword} placeholder="검색어" width={160} />
          <DateRangeFilter label="기안일자" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        {SUB_TABS.map((tab, idx) => (
          <button
            key={tab.box}
            type="button"
            className={`sub-tab${activeTab === idx ? ' active' : ''}`}
            onClick={() => setActiveTab(idx)}
          >
            {tab.label}
          </button>
        ))}
      </div>

      <div className="mt-1">
        <BasicTable
          columns={columns}
          data={data}
          title={SUB_TABS[activeTab].label}
          totalCount={totalCount}
          onRowClick={(row) => row?.id && setSelectedId(String(row.id))}
          scrollable
        />
      </div>
    </div>
  );
}
