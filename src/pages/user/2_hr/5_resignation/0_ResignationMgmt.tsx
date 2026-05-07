
import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { OrgFilter, DateRangeFilter, SelectFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { SearchIcon } from '../../../../components/shared/icons';
import { hrApi } from '../../../../api/2_hr';

const DATE_TYPE_OPTIONS = [
  { label: '퇴사신청일', value: '' },
  { label: '퇴사요청일', value: 'A' },
  { label: '최종퇴사일', value: 'C' },
];

const EMPLOYEE_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '영업사원', value: '001' },
  { label: '임직원', value: '002' },
];

const DISMISSAL_CATEGORY_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '영업사원퇴사', value: '01' },
  { label: '임직원퇴사', value: '02' },
  { label: '임직원퇴사+협회말소', value: '03' },
  { label: '임직원유지+협회말소', value: '04' },
  { label: '임직원퇴사+협회유지', value: '05' },
];

const BU_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '신청', value: '01' },
  { label: '사업단승인', value: '02' },
  { label: '사업단반려', value: '03' },
];

const HQ_STATUS_OPTIONS = [
  { label: '-전체-', value: '' },
  { label: '본사승인', value: '02' },
  { label: '본사반려', value: '01' },
];

const mainColumns = [
  { key: 'no', label: 'NO', width: 35 },
  { key: 'requestDate', label: '퇴사신청일', width: 75 },
  { key: 'category', label: '퇴사구분', width: 80 },
  { key: 'detailType', label: '퇴사상세구분', width: 80 },
  {
    key: 'empInfo', label: '사원정보', children: [
      { key: 'businessUnitName', label: '사업단명', width: 80 },
      { key: 'headquartersName', label: '본부명', width: 80 },
      { key: 'branchName', label: '지점명', width: 90 },
      { key: 'employeeCode', label: '사원코드', width: 75 },
      { key: 'employeeName', label: '사원명', width: 65 },
      { key: 'employeeType', label: '사원구분', width: 60 },
      { key: 'rankName', label: '직급', width: 55 },
    ],
  },
  { key: 'dismissalRequestDate', label: '퇴사요청일', width: 75 },
  { key: 'contractCount', label: '수금계약건수', width: 65 },
  {
    key: 'lifeCollector', label: '생보 수금이관자', children: [
      { key: 'lifeCollectionEmployeeCode', label: '사원코드', width: 75 },
      { key: 'lifeCollectionEmployeeName', label: '사원명', width: 65 },
    ],
  },
  { key: 'finalDismissalDate', label: '최종퇴사일', width: 75 },
  {
    key: 'buApproval', label: '사업단 승인', children: [
      { key: 'businessUnitProcessingStatus', label: '처리상태', width: 60 },
      { key: 'businessUnitApprovalDate', label: '일자', width: 75 },
    ],
  },
  {
    key: 'hqApproval', label: '본사 승인', children: [
      { key: 'hqProcessingStatus', label: '처리상태', width: 60 },
      { key: 'hqApprovalDate', label: '일자', width: 75 },
    ],
  },
  { key: 'applicantName', label: '신청사원', width: 65 },
];

const detailColumns = [
  {
    key: 'targetInsurer', label: '퇴사 대상 협약사', children: [
      { key: 'insuranceCompanyName', label: '보험사명', width: 80 },
      { key: 'agentCode', label: '설계사코드', width: 100 },
      { key: 'appointmentDate', label: '위촉일자', width: 75 },
      { key: 'dismissalDate', label: '해촉일자', width: 75 },
      { key: 'associationInsurer', label: '협회등록보험사', width: 70 },
      { key: 'associationQualification', label: '협회등록자격', width: 60 },
      { key: 'variableQualification', label: '변액자격', width: 55 },
      { key: 'contractCount', label: '계약건수', width: 55 },
      { key: 'fullTransferYn', label: '전권이관여부', width: 70 },
    ],
  },
  {
    key: 'transferTarget', label: '수금이관 대상자', children: [
      { key: 'transferEmployeeCode', label: '사원코드', width: 75 },
      { key: 'transferEmployeeName', label: '사원명', width: 65 },
      { key: 'transferAgentCode', label: '설계사코드', width: 100 },
      { key: 'transferVariableQualification', label: '변액자격', width: 55 },
    ],
  },
  { key: 'collectionTransferMethod', label: '보험사별수금이관처리방법', width: 130 },
];

export default function ResignationMgmt() {
  const [orgValues, setOrgValues] = useState<[string, string, string, string]>(['0000000010', '', '', '']);
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [detailData, setDetailData] = useState<any[]>([]);
  const [detailTotalCount, setDetailTotalCount] = useState(0);
  const [selectedSerialNumber, setSelectedSerialNumber] = useState<number | null>(null);
  const [startDate, setStartDate] = useState('2022-01-01');
  const [endDate, setEndDate] = useState('2022-01-31');
  const [dateType, setDateType] = useState('');
  const [employeeCategory, setEmployeeCategory] = useState('');
  const [dismissalCategory, setDismissalCategory] = useState('');
  const [buProcessingStatus, setBuProcessingStatus] = useState('');
  const [hqProcessingStatus, setHqProcessingStatus] = useState('');
  const [associationId, setAssociationId] = useState('');
  const [employeeCode, setEmployeeCode] = useState('');

  const fetchData = () => {
    hrApi.getResignations({
      storeCode: getStoreCode(orgValues),
      page: 0,
      size: 9999,
      startDate: startDate ? startDate.replace(/-/g, '') : undefined,
      endDate: endDate ? endDate.replace(/-/g, '') : undefined,
      dateType: dateType || undefined,
      employeeCategory: employeeCategory || undefined,
      dismissalCategory: dismissalCategory || undefined,
      buProcessingStatus: buProcessingStatus || undefined,
      hqProcessingStatus: hqProcessingStatus || undefined,
      associationId: associationId || undefined,
      employeeCode: employeeCode || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const list = Array.isArray(items) ? items : [];
      list.forEach((item: any, i: number) => { item.no = i + 1; });
      setData(list);
      setTotalCount(result.totalElements ?? list.length);
      setDetailData([]);
      setDetailTotalCount(0);
      setSelectedSerialNumber(null);
    }).catch((err) => {
      console.error('퇴사신청관리 조회 실패:', err);
    });
  };

  const handleRowClick = (row: any) => {
    setSelectedSerialNumber(row.serialNumber);
    if (row.serialNumber) {
      hrApi.getResignationDetail({ serialNumber: row.serialNumber }).then((res) => {
        const result = res.data as any;
        const items = result.content ?? result;
        const list = Array.isArray(items) ? items : [];
        setDetailData(list);
        setDetailTotalCount(result.totalElements ?? list.length);
      }).catch((err) => {
        console.error('퇴사신청관리 상세 조회 실패:', err);
      });
    }
  };

  const handleSearch = () => fetchData();

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="" value={dateType} onChange={setDateType} options={DATE_TYPE_OPTIONS} width={90} />
          <DateRangeFilter label="" startDate={startDate} endDate={endDate} onStartDateChange={setStartDate} onEndDateChange={setEndDate} quickButtons={['당월', '당분기', '전분기', '전전분기', '전체']} />
          <SelectFilter label="사원구분" value={employeeCategory} onChange={setEmployeeCategory} options={EMPLOYEE_CATEGORY_OPTIONS} width={80} />
          <SelectFilter label="퇴사구분" value={dismissalCategory} onChange={setDismissalCategory} options={DISMISSAL_CATEGORY_OPTIONS} width={130} />
        </FilterRow>
        <FilterRow>
          <SelectFilter label="사업단처리상태" value={buProcessingStatus} onChange={setBuProcessingStatus} options={BU_STATUS_OPTIONS} width={90} />
          <SelectFilter label="본사처리상태" value={hqProcessingStatus} onChange={setHqProcessingStatus} options={HQ_STATUS_OPTIONS} width={80} />
          <span className="filter-label">협회고유번호</span>
          <input
            type="text"
            className="filter-input"
            value={associationId}
            onChange={(e) => setAssociationId(e.target.value)}
            style={{ width: 120 }}
          />
          <span className="filter-label">사원</span>
          <input
            type="text"
            className="filter-input"
            value={employeeCode}
            onChange={(e) => setEmployeeCode(e.target.value)}
            style={{ width: 80 }}
          />
          <button type="button" className="btn btn-sm" onClick={handleSearch}><SearchIcon /></button>
          <button type="button" className="btn btn-sm">..</button>
        </FilterRow>
      </FilterArea>
      <DataTable
        columns={mainColumns}
        data={data}
        title="퇴사자 신청 목록"
        totalCount={totalCount}
        scrollable
        onRowClick={handleRowClick}
      />
      <div style={{ marginTop: 8 }}>
        <DataTable
          columns={detailColumns}
          data={detailData}
          title="퇴사자 보험사별 계약 목록"
          totalCount={detailTotalCount}
          scrollable
        />
      </div>
    </div>
  );
}
