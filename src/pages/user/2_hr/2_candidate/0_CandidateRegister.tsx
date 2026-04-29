import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, DateRangeFilter, TextFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import { hrApi } from '../../../../api/2_hr';

const DATE_MODE_OPTIONS = [
  { label: '전체', value: '' },
  { label: '신청기간', value: 'range' },
];

const STATUS_OPTIONS = [
  { label: '전체', value: '' },
  { label: '진행중', value: '01' },
  { label: '완료', value: '02' },
  { label: '반려', value: '03' },
];

const mainColumns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'storeName', label: '사업단명', width: 100 },
  { key: 'name', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'authorityCode', label: '권한명', width: 60 },
  { key: 'introducerName', label: '소개자', width: 70 },
  { key: 'applicantEmployeeCode', label: '신청자코드', width: 90 },
  { key: 'applicantName', label: '신청사원명', width: 80 },
  { key: 'joinDate', label: '입사일자', width: 90 },
  { key: 'hqProgressStatus', label: '본사진행상태', width: 90 },
  { key: 'businessUnitProgressStatus', label: '사업단진행상태', width: 100 },
  { key: 'businessUnitApprovalDate', label: '사업단승인일', width: 100 },
  { key: 'businessUnitApprover', label: '사업단승인자', width: 90 },
  { key: 'hqApprovalDate', label: '본사승인일', width: 90 },
  { key: 'hqApprover', label: '본사승인자', width: 80 },
  { key: 'mobile', label: '휴대폰', width: 120 },
];

const buHistoryColumns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'storeName', label: '사업단명', width: 100 },
  { key: 'name', label: '사원명', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'hqProgressStatus', label: '본사진행상태', width: 90 },
  { key: 'businessUnitProgressStatus', label: '사업단진행상태', width: 100 },
];

export default function CandidateRegister() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [dateMode, setDateMode] = useState('range');
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [statusType, setStatusType] = useState('');
  const [searchName, setSearchName] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [activeTab, setActiveTab] = useState(0);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    const params: any = {
      storeCode: getStoreCode(orgValues),
      page,
      size: 100,
    };
    if (dateMode === 'range') {
      if (startDate) params.startDate = startDate.replace(/-/g, '');
      if (endDate) params.endDate = endDate.replace(/-/g, '');
    }
    hrApi.getCandidates(params).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      let filtered = Array.isArray(items) ? items : [];
      if (statusType) {
        filtered = filtered.filter((r: any) => r.hqProgressStatus === statusType);
      }
      if (searchName) {
        filtered = filtered.filter((r: any) => r.name?.includes(searchName));
      }
      setData(filtered);
      setTotalCount(result.totalElements ?? filtered.length);
      setTotalPages(result.totalPages ?? Math.ceil((result.totalElements ?? filtered.length) / 100));
      setCurrentPage(page);
    });
  };

  const handleSearch = () => {
    fetchData(0);
  };

  const handlePageChange = (page: number) => {
    fetchData(page);
  };

  const handleOrgSelect = (node: OrgTreeNode) => {
    setSelectedOrg(node);
  };

  const tabs = ['후보자(지원자) 신청현황', '사업단 이력현황'];
  const columns = activeTab === 0 ? mainColumns : buHistoryColumns;

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <RadioFilter label="" value={dateMode} onChange={setDateMode} options={DATE_MODE_OPTIONS} />
          {dateMode === 'range' && (
            <DateRangeFilter label="신청기간" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          )}
        </FilterRow>
        <FilterRow>
          <RadioFilter label="상태" value={statusType} onChange={setStatusType} options={STATUS_OPTIONS} />
          <TextFilter label="후보자명" value={searchName} onChange={setSearchName} width={120} />
        </FilterRow>
      </FilterArea>
      <div className="split-layout">
        <div className="split-left">
          <OrgTree
            nodes={orgTree}
            selectedCode={selectedOrg?.storeCode}
            onSelect={handleOrgSelect}
          />
        </div>
        <div className="split-right">
          <div className="tab-bar">
            {tabs.map((tab, i) => (
              <button key={tab} className={`tab-button ${activeTab === i ? 'active' : ''}`} onClick={() => setActiveTab(i)}>
                {tab}
              </button>
            ))}
          </div>
          <DataTable columns={columns} data={data} title={tabs[activeTab]} totalCount={totalCount}
            currentPage={currentPage} totalPages={totalPages} onPageChange={handlePageChange} />
        </div>
      </div>
    </div>
  );
}
