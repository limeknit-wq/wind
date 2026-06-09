import { useState, useCallback } from 'react';
import { commissionApi } from '../../../../api/5_commission';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import {
  OrgFilter,
  RadioFilter,
  SelectFilter,
  getStoreCode,
} from '../../../../components/shared/FilterField';

/* 지급규정등록 탭 컬럼 — SAZ 100컬럼 기준, 60회차 */
const ruleRegColumns = [
  { key: 'ruleDelete', label: '규정삭제', width: 60 },
  { key: 'paymentDateValue', label: '지급제한일자', width: 90 },
  { key: 'inputDate', label: '입력일자', width: 80 },
  { key: 'headquartersName', label: '사업단', width: 80 },
  { key: 'branchName', label: '본부', width: 80 },
  { key: 'subBranchName', label: '지점', width: 80 },
  { key: 'centerName', label: '센터(팀)', width: 80 },
  { key: 'teamName', label: '팀', width: 70 },
  { key: 'employeeCode', label: '사원코드', width: 80 },
  { key: 'employeeName', label: '사원명', width: 70 },
  { key: 'commissionPositionGrade', label: '직급', width: 60 },
  { key: 'resignedStatus', label: '재직구분', width: 65 },
  { key: 'insuranceCompanyType', label: '보험사구분', width: 75 },
  { key: 'insuranceCompanyName', label: '보험사명', width: 90 },
  { key: 'advancePaymentMonth', label: '선지급월', width: 65 },
  { key: 'totalPaymentInstallment', label: '총지급회차', width: 75 },
  { key: 'productInsuranceType', label: '상품보종', width: 70 },
  { key: 'startDate', label: '시작일자', width: 80 },
  { key: 'endDate', label: '종료일자', width: 80 },
  ...Array.from({ length: 60 }, (_, i) => ({
    key: `installment${i + 1}`,
    label: `${i + 1}회차`,
    width: 55,
  })),
];

/* 규정조회 탭 컬럼 — SAZ 67컬럼 기준, 60회차 */
const ruleSearchColumns = [
  { key: 'productInsuranceType', label: '상품보종', width: 70 },
  { key: 'startDate', label: '시작일자', width: 85 },
  { key: 'endDate', label: '종료일자', width: 85 },
  { key: 'advancePaymentMonth', label: '선지급월', width: 65 },
  { key: 'totalPaymentInstallment', label: '총지급회차', width: 75 },
  ...Array.from({ length: 60 }, (_, i) => ({
    key: `installment${i + 1}`,
    label: `${i + 1}회차`,
    width: 55,
  })),
];

export default function CommissionRuleMCB() {
  const [activeTab, setActiveTab] = useState<'register' | 'search'>('register');

  /* 지급규정등록 탭 상태 */
  const [regData, setRegData] = useState<any[]>([]);
  const [regTotalCount, setRegTotalCount] = useState(0);
  const [regOrgValues, setRegOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [regInsurerType, setRegInsurerType] = useState('생보');
  const [regProductType, setRegProductType] = useState('');
  const [regSearchType, setRegSearchType] = useState('현재규정');

  /* 규정조회 탭 상태 */
  const [searchData, setSearchData] = useState<any[]>([]);
  const [searchTotalCount, setSearchTotalCount] = useState(0);
  const [searchOrgValues, setSearchOrgValues] = useState<string[]>(['', '', '', '', '']);
  const [searchInsurerType, setSearchInsurerType] = useState('생보');
  const [searchPosition, setSearchPosition] = useState('FC');

  const fetchRegData = useCallback(async () => {
    try {
      const res = await commissionApi.getRegulationMcbRegister({
        storeCode: getStoreCode(regOrgValues),
        insuranceCompanyType: regInsurerType,
        productInsuranceType: regProductType || undefined,
        includeEnded: regSearchType === '전체규정',
      });
      const d = res.data;
      const items = Array.isArray(d) ? d : d.content ?? [];
      const mapped = items.map((r: any) => {
        const row: any = {
          ruleDelete: '',
          paymentDateValue: r.paymentDateValue,
          inputDate: r.inputDate,
          headquartersName: r.headquartersName,
          branchName: r.branchName,
          subBranchName: r.subBranchName,
          centerName: '',
          teamName: r.teamName,
          employeeCode: r.employeeCode,
          employeeName: r.employeeName,
          commissionPositionGrade: r.commissionPositionGrade,
          resignedStatus: '',
          insuranceCompanyType: r.insuranceCompanyType,
          insuranceCompanyName: r.insuranceCompanyName,
          advancePaymentMonth: r.advancePaymentMonth,
          totalPaymentInstallment: r.totalPaymentInstallment,
          productInsuranceType: r.productInsuranceType,
          startDate: r.startDate,
          endDate: r.endDate,
        };
        for (let i = 1; i <= 60; i++) {
          const k = `payRate${String(i).padStart(2, '0')}`;
          row[`installment${i}`] = r[k];
        }
        return row;
      });
      setRegData(mapped);
      setRegTotalCount(d.totalElements ?? mapped.length);
    } catch (e) { console.error('MCB 규정 조회 실패', e); }
  }, [regOrgValues, regInsurerType, regProductType, regSearchType]);

  const fetchSearchData = useCallback(async () => {
    try {
      const res = await commissionApi.getRegulationMcbView({
        storeCode: getStoreCode(searchOrgValues),
        insuranceCompanyType: searchInsurerType,
        commissionPosition: searchPosition,
      });
      const d = res.data;
      const items2 = Array.isArray(d) ? d : d.content ?? [];
      const mapped = items2.map((r: any) => {
        const row: any = {
          productInsuranceType: r.productInsuranceType,
          startDate: r.startDate,
          endDate: r.endDate,
          advancePaymentMonth: r.advancePaymentMonth,
          totalPaymentInstallment: r.totalPaymentInstallment,
        };
        for (let i = 1; i <= 60; i++) {
          const k = `payRate${String(i).padStart(2, '0')}`;
          row[`installment${i}`] = r[k];
        }
        return row;
      });
      setSearchData(mapped);
      setSearchTotalCount(d.totalElements ?? mapped.length);
    } catch (e) { console.error('MCB 규정조회 실패', e); }
  }, [searchOrgValues, searchInsurerType, searchPosition]);

  return (
    <div className="page-content">
      {/* 탭 */}
      <div className="tab-bar" style={{ marginBottom: 8 }}>
        <button
          type="button"
          className={`tab-item${activeTab === 'register' ? ' active' : ''}`}
          onClick={() => setActiveTab('register')}
        >
          지급규정등록
        </button>
        <button
          type="button"
          className={`tab-item${activeTab === 'search' ? ' active' : ''}`}
          onClick={() => setActiveTab('search')}
        >
          규정조회
        </button>
      </div>

      {/* 지급규정등록 탭 */}
      {activeTab === 'register' && (
        <>
          <FilterArea onSearch={fetchRegData}>
            <FilterRow>
              <OrgFilter values={regOrgValues} onChange={setRegOrgValues} />
            </FilterRow>
            <FilterRow>
              <RadioFilter
                label="·보험사"
                name="regInsurerType"
                value={regInsurerType}
                onChange={setRegInsurerType}
                options={[
                  { label: '생보', value: '생보' },
                  { label: '손보', value: '손보' },
                ]}
              />
              <SelectFilter
                label="·보종"
                value={regProductType}
                onChange={setRegProductType}
                options={[
                  { label: '전체', value: '' },
                  { label: '장기', value: '장기' },
                  { label: '자동차', value: '자동차' },
                  { label: '일반', value: '일반' },
                ]}
                width={100}
              />
              <RadioFilter
                label="·조회구분"
                name="regSearchType"
                value={regSearchType}
                onChange={setRegSearchType}
                options={[
                  { label: '현재규정', value: '현재규정' },
                  { label: '전체규정', value: '전체규정' },
                ]}
              />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={ruleRegColumns}
            data={regData}
            totalCount={regTotalCount}
            title="수수료규정등록(MCB) 지급규정등록"
            pageSize={10000}
          />
        </>
      )}

      {/* 규정조회 탭 */}
      {activeTab === 'search' && (
        <>
          <FilterArea onSearch={fetchSearchData}>
            <FilterRow>
              <OrgFilter values={searchOrgValues} onChange={setSearchOrgValues} />
            </FilterRow>
            <FilterRow>
              <RadioFilter
                label="·보험사"
                name="searchInsurerType"
                value={searchInsurerType}
                onChange={setSearchInsurerType}
                options={[
                  { label: '생보', value: '생보' },
                  { label: '손보', value: '손보' },
                ]}
              />
              <SelectFilter
                label="·직책"
                value={searchPosition}
                onChange={setSearchPosition}
                options={[
                  { label: 'FC', value: 'FC' },
                  { label: '팀장', value: '팀장' },
                  { label: '지점장', value: '지점장' },
                  { label: '본부장', value: '본부장' },
                ]}
                width={100}
              />
            </FilterRow>
          </FilterArea>

          <BasicTable
            columns={ruleSearchColumns}
            data={searchData}
            totalCount={searchTotalCount}
            title="수수료규정등록(MCB) 규정조회"
            pageSize={10000}
          />
        </>
      )}
    </div>
  );
}
