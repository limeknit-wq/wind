import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, SelectFilter, TextFilter, SearchInput, getStoreCode } from '../../../../components/shared/FilterField';
import {
  generateYearOptions,
  MONTH_OPTIONS,
  ASSOC_INSTALLMENT_OPTIONS,
  ASSOC_PROCESSING_DETAIL_OPTIONS,
  ASSOC_HEAD_OFFICE_STATUS_OPTIONS,
  ASSOC_REGISTRATION_STATUS_OPTIONS,
  ASSOC_ASSOCIATION_STATUS_OPTIONS,
} from '../../../../constants/options';
import { hrApi } from '../../../../api/2_hr';

const SUB_TABS = ['개설', '변경', '폐점'] as const;

/* 개설 탭 컬럼 (기존) */
const openColumns = [
  { key: 'applicationInstallment', label: '신청차수', children: [
    { key: 'applicationYear', label: '년도', width: 60 },
    { key: 'applicationMonth', label: '월', width: 40 },
    { key: 'applicationInstallment', label: '회차', width: 50 },
  ]},
  { key: 'processingGroup', label: '작업구분', children: [
    { key: 'processingCategory', label: '처리구분', width: 100 },
    { key: 'processingDetail', label: '처리상세', width: 100 },
  ]},
  { key: 'orgGroup', label: '소속', children: [
    { key: 'headquartersName', label: '본부', width: 80 },
    { key: 'branchName', label: '지사', width: 80 },
  ]},
  { key: 'branchInfo', label: '지점정보', children: [
    { key: 'applicationSubBranchName', label: '신청지점명', width: 120 },
    { key: 'managerName', label: '지점장', width: 80 },
    { key: 'residentNumber', label: '주민번호', width: 110 },
    { key: 'managerMobile', label: '지점장휴대전화', width: 120 },
    { key: 'phoneNumber', label: '전화번호', width: 100 },
    { key: 'fax', label: 'FAX', width: 100 },
    { key: 'region', label: '지역', width: 60 },
    { key: 'floorArea', label: '면적㎡', width: 50 },
    { key: 'zipCode', label: '우편번호', width: 70 },
    { key: 'address', label: '주소', width: 180 },
    { key: 'detailAddress', label: '상세주소', width: 150 },
  ]},
  { key: 'fileName', label: '첨부파일', width: 100 },
  { key: 'statusGroup', label: '진행상태', children: [
    { key: 'requestDate', label: '신청일자', width: 90 },
    { key: 'headOfficeStatus', label: '본사', width: 70 },
    { key: 'registrationStatus', label: '등기', width: 70 },
    { key: 'associationStatus', label: '협회', width: 70 },
  ]},
  { key: 'remarks', label: '진행내용', width: 150 },
  { key: 'assocGroup', label: '협회사항', children: [
    { key: 'associationRegistrationCode', label: '협회등록코드', width: 100 },
    { key: 'associationRegistrationDate', label: '협회등록일', width: 90 },
  ]},
];

/* 변경 탭 컬럼 — TXT 기준: 신청지점/협회등록코드 + 변경지점정보 */
const changeColumns = [
  { key: 'applicationInstallment', label: '신청차수', children: [
    { key: 'applicationYear', label: '년도', width: 60 },
    { key: 'applicationMonth', label: '월', width: 40 },
    { key: 'applicationInstallment', label: '회차', width: 50 },
  ]},
  { key: 'processingGroup', label: '작업구분', children: [
    { key: 'processingCategory', label: '처리구분', width: 100 },
    { key: 'processingDetail', label: '처리상세', width: 100 },
  ]},
  { key: 'selectGroup', label: '선택지점정보', children: [
    { key: 'applicationSubBranchName', label: '신청지점', width: 100 },
    { key: 'associationRegistrationCode', label: '협회등록코드', width: 100 },
  ]},
  { key: 'applicationBranchName', label: '신청지점명', width: 120 },
  { key: 'changeBranchInfo', label: '변경지점정보', children: [
    { key: 'managerName', label: '지점장', width: 80 },
    { key: 'residentNumber', label: '주민번호', width: 110 },
    { key: 'managerMobile', label: '지점장휴대전화', width: 120 },
    { key: 'phoneNumber', label: '전화번호', width: 100 },
    { key: 'fax', label: 'FAX', width: 100 },
    { key: 'region', label: '지역', width: 60 },
    { key: 'floorArea', label: '면적㎡', width: 50 },
    { key: 'zipCode', label: '우편번호', width: 70 },
    { key: 'address', label: '주소', width: 180 },
    { key: 'detailAddress', label: '상세주소', width: 150 },
  ]},
  { key: 'fileName', label: '첨부파일', width: 100 },
  { key: 'statusGroup', label: '진행상태', children: [
    { key: 'requestDate', label: '신청일자', width: 90 },
    { key: 'headOfficeStatus', label: '본사', width: 70 },
    { key: 'registrationStatus', label: '등기', width: 70 },
    { key: 'associationStatus', label: '협회', width: 70 },
  ]},
  { key: 'remarks', label: '진행내용', width: 150 },
];

/* 폐점 탭 컬럼 — TXT 기준: 신청지점 + 지점정보(지점장협회상태 추가) + 신청사유 + 폐점일자 */
const closeColumns = [
  { key: 'applicationInstallment', label: '신청차수', children: [
    { key: 'applicationYear', label: '년도', width: 60 },
    { key: 'applicationMonth', label: '월', width: 40 },
    { key: 'applicationInstallment', label: '회차', width: 50 },
  ]},
  { key: 'processingGroup', label: '작업구분', children: [
    { key: 'processingCategory', label: '처리구분', width: 100 },
    { key: 'processingDetail', label: '처리상세', width: 100 },
  ]},
  { key: 'applicationSubBranchName', label: '신청지점', width: 100 },
  { key: 'branchInfo', label: '지점정보', children: [
    { key: 'associationRegistrationCode', label: '협회등록코드', width: 100 },
    { key: 'managerName', label: '지점장', width: 80 },
    { key: 'residentNumber', label: '주민번호', width: 110 },
    { key: 'managerMobile', label: '지점장휴대전화', width: 120 },
    { key: 'managerAssocStatus', label: '지점장협회상태', width: 90 },
    { key: 'phoneNumber', label: '전화번호', width: 100 },
    { key: 'fax', label: 'FAX', width: 100 },
    { key: 'region', label: '지역', width: 60 },
    { key: 'floorArea', label: '면적㎡', width: 50 },
    { key: 'zipCode', label: '우편번호', width: 70 },
    { key: 'address', label: '주소', width: 180 },
    { key: 'detailAddress', label: '상세주소', width: 150 },
  ]},
  { key: 'applicationReason', label: '신청사유', width: 120 },
  { key: 'statusGroup', label: '진행상태', children: [
    { key: 'requestDate', label: '신청일자', width: 90 },
    { key: 'headOfficeStatus', label: '본사', width: 70 },
    { key: 'registrationStatus', label: '등기', width: 70 },
    { key: 'closeDate', label: '폐점일자', width: 90 },
    { key: 'associationStatus', label: '협회', width: 70 },
  ]},
  { key: 'remarks', label: '진행내용', width: 150 },
];

function formatResidentNumber(val?: string): string {
  if (!val) return '';
  const digits = val.replace(/[^0-9]/g, '');
  if (digits.length === 13) return `${digits.slice(0, 6)}-${digits.slice(6)}`;
  return val;
}

const yearOptions = generateYearOptions();

export default function AssocBranchRequest() {
  const [data, setData] = useState<any[]>([]);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);
  const [activeTab, setActiveTab] = useState<string>(SUB_TABS[0]);
  const [selectedRows, setSelectedRows] = useState<number[]>([]);

  // 백엔드 필터
  const [applicationYear, setApplicationYear] = useState('2022');
  const [applicationMonth, setApplicationMonth] = useState('01');
  const [applicationInstallment, setApplicationInstallment] = useState('');
  const [applicationDate, setApplicationDate] = useState('');

  // 클라이언트 필터
  const [branchNameFilter, setBranchNameFilter] = useState('');
  const [managerFilter, setManagerFilter] = useState('');
  const [processingDetailFilter, setProcessingDetailFilter] = useState('');
  const [headOfficeStatusFilter, setHeadOfficeStatusFilter] = useState('');
  const [registrationStatusFilter, setRegistrationStatusFilter] = useState('');
  const [associationStatusFilter, setAssociationStatusFilter] = useState('');

  const fetchData = () => {
    hrApi.getGSApplications({
      headquartersCode: getStoreCode(orgValues),
      applicationYear: applicationYear || undefined,
      applicationMonth: applicationMonth || undefined,
      applicationInstallment: applicationInstallment || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = (result.content ?? result) as any[];
      const mapped = Array.isArray(items) ? items.map((row: any) => ({
        ...row,
        residentNumber: formatResidentNumber(row.residentNumber),
      })) : [];
      setData(mapped);
    });
  };

  const filteredData = data.filter(row => {
    // 탭으로 처리구분 필터 (개설/변경/폐점)
    if (activeTab && row.processingCategory !== activeTab) return false;
    if (branchNameFilter && !row.applicationSubBranchName?.includes(branchNameFilter)) return false;
    if (managerFilter && !row.managerName?.includes(managerFilter)) return false;
    if (processingDetailFilter && row.processingDetail !== processingDetailFilter) return false;
    if (headOfficeStatusFilter && row.headOfficeStatus !== headOfficeStatusFilter) return false;
    if (registrationStatusFilter && row.registrationStatus !== registrationStatusFilter) return false;
    if (associationStatusFilter && row.associationStatus !== associationStatusFilter) return false;
    return true;
  });

  return (
    <div className="page-content">
      <FilterArea onSearch={fetchData} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} maxLevel={2} label="소속" />
          <TextFilter label="지점명" value={branchNameFilter} onChange={setBranchNameFilter} width={120} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="기간" value={applicationYear} onChange={setApplicationYear} options={yearOptions} width={100} />
          <SelectFilter label="월" value={applicationMonth} onChange={setApplicationMonth} options={MONTH_OPTIONS} width={80} />
          <SelectFilter label="신청차수" value={applicationInstallment} onChange={setApplicationInstallment} options={ASSOC_INSTALLMENT_OPTIONS} width={80} />
          <SelectFilter label="신청일자" value={applicationDate} onChange={setApplicationDate} options={[{ label: '-전체-', value: '' }]} width={100} />
          <span className="filter-label">지점장</span>
          <SearchInput value={managerFilter} onChange={setManagerFilter} placeholder="지점장" onSearch={() => {}} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="처리구분" value={processingDetailFilter} onChange={setProcessingDetailFilter} options={ASSOC_PROCESSING_DETAIL_OPTIONS} width={140} />
          <SelectFilter label="상태(본사)" value={headOfficeStatusFilter} onChange={setHeadOfficeStatusFilter} options={ASSOC_HEAD_OFFICE_STATUS_OPTIONS} width={100} />
          <SelectFilter label="상태(등기)" value={registrationStatusFilter} onChange={setRegistrationStatusFilter} options={ASSOC_REGISTRATION_STATUS_OPTIONS} width={100} />
          <SelectFilter label="상태(협회)" value={associationStatusFilter} onChange={setAssociationStatusFilter} options={ASSOC_ASSOCIATION_STATUS_OPTIONS} width={100} />
        </FilterRow>
      </FilterArea>

      <div className="sub-tabs">
        {SUB_TABS.map((tab) => (
          <button
            key={tab}
            type="button"
            className={`sub-tab${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>

      <BasicTable
        columns={activeTab === '개설' ? openColumns : activeTab === '변경' ? changeColumns : closeColumns}
        data={filteredData}
        title={activeTab === '개설' ? '지점개설 리스트' : activeTab === '변경' ? '지점변경 리스트' : '지점폐점 리스트'}
        totalCount={filteredData.length}
        selectable
        selectedRows={selectedRows}
        onSelectedRowsChange={setSelectedRows}
        showRowActions
        onAddRow={() => {}}
        onDeleteRows={() => {}}
      />
    </div>
  );
}
