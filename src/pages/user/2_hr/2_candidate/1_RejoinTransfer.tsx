import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import OrgTree from '../../../../components/shared/OrgTree';
import { OrgFilter, SelectFilter, DateRangeFilter, TextFilter, RadioFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { useOrgTree } from '../../../../store/orgStore';
import type { OrgTreeNode } from '../../../../store/orgStore';
import { REJOIN_TYPE_OPTIONS, TRANSFER_PROGRESS_OPTIONS } from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const mainColumns = [
  { key: 'requestDate', label: '신청일자', width: 90 },
  { key: 'moveType', label: '이동구분', width: 70 },
  { key: 'applicationCategory', label: '신청구분', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 50 },
  { key: 'employmentType', label: '재직구분', width: 70 },
  { key: 'prevBranch', label: '변경전소속', width: 120 },
  { key: 'newBranch', label: '변경후소속', width: 120 },
  { key: 'progressStatus', label: '진행상태', width: 70 },
  { key: 'businessUnitProcessDate', label: '사업단승인일자', width: 100 },
  { key: 'headOfficeProcessDate', label: '본사승인일자', width: 100 },
  { key: 'collectionTransferYn', label: '수금이관여부', width: 90 },
  { key: 'retainedContractCount', label: '보유계약건', width: 80 },
  { key: 'changeReason', label: '변경사유', width: 150 },
];

const managerColumns = [
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'rankCode', label: '직급', width: 50 },
  { key: 'storeName', label: '소속', width: 120 },
];

export default function RejoinTransfer() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [currentPage, setCurrentPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [progressStatus, setProgressStatus] = useState('');
  const [applicationCategory, setApplicationCategory] = useState('');
  const [searchName, setSearchName] = useState('');
  const [selectedOrg, setSelectedOrg] = useState<OrgTreeNode | null>(null);
  const [activeTab, setActiveTab] = useState(0);
  const orgTree = useOrgTree();

  const fetchData = (page = 0) => {
    hrApi.getTransfers({
      storeCode: getStoreCode(orgValues),
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      progressStatus: progressStatus || undefined,
      applicationCategory: applicationCategory || undefined,
      page,
      size: 20,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      setData(Array.isArray(items) ? items : []);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
      setTotalPages(result.totalPages ?? Math.ceil((result.totalElements ?? (Array.isArray(items) ? items.length : 0)) / 20));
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

  const tabs = ['재입사(전출입)신청내역서', '사업단담당자'];
  const columns = activeTab === 0 ? mainColumns : managerColumns;

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <DateRangeFilter label="조건" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} />
          <RadioFilter label="진행상태" value={progressStatus} onChange={setProgressStatus} options={TRANSFER_PROGRESS_OPTIONS} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="신청구분" value={applicationCategory} onChange={setApplicationCategory} options={REJOIN_TYPE_OPTIONS} width={80} />
          <TextFilter label="사원" value={searchName} onChange={setSearchName} width={120} />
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
