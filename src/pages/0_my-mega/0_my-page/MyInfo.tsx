import { useState, useEffect } from 'react';
import { mypageApi } from '../../../api/0_mypage';
import FormTable from '../../../components/shared/FormTable';
import DataTable from '../../../components/shared/DataTable';

const SUB_TABS = [
  '재정보증(서울보증보험)',
  '재재이력',
  '상벌사항',
  '민원(VOC)',
  '보수교육이력',
  '사용연코드(사업단)',
  '계좌정보',
  '가족',
  '조직변경이력',
  '직급변경',
] as const;

const INSURANCE_COMPANIES = [
  '교보생명', '동양생명', '라이나생명', '메트라이프', '미래에셋생명',
  '삼성생명', '신한라이프', '처브라이프', '하나생명', '한화생명',
  'ABL생명', 'DB생명', 'KB라이프', 'NH농협생명',
];

const insuranceColumns = [
  { key: 'company', label: '보험사', width: 140 },
  { key: 'isRepresentative', label: '대표원수사', width: 80 },
  { key: 'linkedCode', label: '사용연코드', width: 120 },
  { key: 'appointDate', label: '위촉일자', width: 110 },
  { key: 'dismissDate', label: '해촉일자', width: 110 },
  { key: 'remark', label: '비고', width: 200 },
];

const insuranceData = INSURANCE_COMPANIES.map((name) => ({
  company: name,
  isRepresentative: '',
  linkedCode: '',
  appointDate: '',
  dismissDate: '',
  remark: '',
}));

export default function MyInfo() {
  const [activeSubTab, setActiveSubTab] = useState<string>(SUB_TABS[5]);
  const [myInfoData, setMyInfoData] = useState<any>(null);

  const fetchData = async () => {
    try {
      const res = await mypageApi.getInfo({ employeeCode: '' });
      setMyInfoData(res.data);
    } catch (error) {
      console.error('Failed to fetch my info:', error);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  const basicFields = [
    [
      { label: '소속', value: <span>{myInfoData?.organization || '메가본사'}</span>, required: true },
      { label: '사원코드', value: <span>{myInfoData?.empCode || 'COCEO'}</span> },
      {
        label: '유치사원',
        value: (
          <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
            <input type="text" className="filter-input" style={{ width: 120 }} readOnly />
            <button type="button" className="btn btn-sm">검색</button>
          </div>
        ),
      },
    ],
    [
      { label: '사원명', value: <input type="text" className="filter-input" defaultValue={myInfoData?.empName || '공동대표'} style={{ width: 140 }} />, required: true },
      { label: '영문', value: <input type="text" className="filter-input" defaultValue={myInfoData?.empNameEn || ''} style={{ width: 140 }} /> },
      { label: '휴대폰', value: <input type="text" className="filter-input" defaultValue={myInfoData?.phone || '010-0000-0000'} style={{ width: 140 }} />, required: true },
    ],
    [
      { label: '주민번호', value: <input type="text" className="filter-input" defaultValue={myInfoData?.ssn || '000000-0000000'} style={{ width: 140 }} /> },
      { label: '고유번호', value: <input type="text" className="filter-input" defaultValue={myInfoData?.uniqueNo || ''} style={{ width: 140 }} /> },
      { label: '직통전화', value: <input type="text" className="filter-input" defaultValue={myInfoData?.directPhone || ''} style={{ width: 140 }} /> },
    ],
    [
      { label: '이메일', value: <input type="text" className="filter-input" defaultValue={myInfoData?.email || ''} style={{ width: 200 }} /> },
      { label: '입사일', value: <input type="date" className="filter-date" defaultValue={myInfoData?.joinDate || '2014-09-01'} /> },
      { label: '퇴사일자', value: <input type="date" className="filter-date" defaultValue={myInfoData?.leaveDate || ''} /> },
    ],
    [
      {
        label: '재적구분',
        value: (
          <div style={{ display: 'flex', gap: 4 }}>
            <select className="filter-select" defaultValue="임직원">
              <option value="임직원">임직원</option>
              <option value="위촉직">위촉직</option>
              <option value="기타">기타</option>
            </select>
            <select className="filter-select" defaultValue="재적">
              <option value="재적">재적</option>
              <option value="퇴직">퇴직</option>
            </select>
          </div>
        ),
      },
      {
        label: '직급',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="사원">사원</option>
            <option value="주임">주임</option>
            <option value="대리">대리</option>
            <option value="과장">과장</option>
            <option value="차장">차장</option>
            <option value="부장">부장</option>
            <option value="이사">이사</option>
            <option value="대표">대표</option>
          </select>
        ),
      },
    ],
  ];

  const addressFields = [
    [
      {
        label: '주소',
        value: (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <input type="text" className="filter-input" placeholder="우편번호" style={{ width: 100 }} readOnly />
              <button type="button" className="btn btn-sm">검색</button>
            </div>
            <input type="text" className="filter-input" placeholder="기본주소" style={{ width: '100%' }} readOnly />
            <input type="text" className="filter-input" placeholder="상세주소" style={{ width: '100%' }} />
          </div>
        ),
        span: 5,
      },
    ],
  ];

  const associationFields = [
    [
      {
        label: '협회등록여부',
        value: (
          <select className="filter-select" defaultValue="무">
            <option value="무">무</option>
            <option value="유">유</option>
          </select>
        ),
      },
      { label: '생보수급인', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
      { label: '손보수급인', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
    ],
    [
      {
        label: '생보협회',
        value: (
          <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
            <select className="filter-select">
              <option value="">-선택-</option>
              <option value="등록">등록</option>
              <option value="말소">말소</option>
            </select>
            <span className="filter-label" style={{ marginLeft: 8 }}>협회등록일</span>
            <input type="date" className="filter-date" />
            <span className="filter-label" style={{ marginLeft: 8 }}>협회말소일</span>
            <input type="date" className="filter-date" />
          </div>
        ),
        span: 5,
      },
    ],
    [
      {
        label: '손보협회',
        value: (
          <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
            <select className="filter-select">
              <option value="">-선택-</option>
              <option value="등록">등록</option>
              <option value="말소">말소</option>
            </select>
            <span className="filter-label" style={{ marginLeft: 8 }}>협회등록일</span>
            <input type="date" className="filter-date" />
            <span className="filter-label" style={{ marginLeft: 8 }}>협회말소일</span>
            <input type="date" className="filter-date" />
          </div>
        ),
        span: 5,
      },
    ],
  ];

  const accountFields = [
    [
      { label: '계좌번호', value: <input type="text" className="filter-input" style={{ width: 180 }} /> },
      {
        label: '은행',
        value: (
          <select className="filter-select" defaultValue="산업은행">
            <option value="산업은행">산업은행</option>
            <option value="기업은행">기업은행</option>
            <option value="국민은행">국민은행</option>
            <option value="수협은행">수협은행</option>
            <option value="농협은행">농협은행</option>
            <option value="우리은행">우리은행</option>
            <option value="SC은행">SC은행</option>
            <option value="한국시티은행">한국시티은행</option>
            <option value="대구은행">대구은행</option>
            <option value="부산은행">부산은행</option>
            <option value="광주은행">광주은행</option>
            <option value="제주은행">제주은행</option>
            <option value="전북은행">전북은행</option>
            <option value="경남은행">경남은행</option>
            <option value="새마을금고">새마을금고</option>
            <option value="신협">신협</option>
            <option value="우체국">우체국</option>
            <option value="하나은행">하나은행</option>
            <option value="신한은행">신한은행</option>
            <option value="카카오뱅크">카카오뱅크</option>
            <option value="케이뱅크">케이뱅크</option>
            <option value="토스뱅크">토스뱅크</option>
          </select>
        ),
      },
      { label: '예금주', value: <input type="text" className="filter-input" defaultValue="공동대표" style={{ width: 120 }} /> },
    ],
  ];

  const licenseFields = [
    [
      {
        label: '병역유무',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="유">유</option>
            <option value="무">무</option>
            <option value="면제">면제</option>
          </select>
        ),
      },
      { label: '병역취득일', value: <input type="date" className="filter-date" /> },
      { label: '병역자격번호', value: <input type="text" className="filter-input" style={{ width: 140 }} /> },
    ],
    [
      {
        label: '자격증종류',
        value: (
          <select className="filter-select">
            <option value="">-선택-</option>
            <option value="손해사정사">손해사정사</option>
            <option value="보험계리사">보험계리사</option>
            <option value="보험중개사">보험중개사</option>
            <option value="기타">기타</option>
          </select>
        ),
      },
    ],
  ];

  const incomeFields = [
    [
      {
        label: '소득구분',
        value: (
          <div style={{ display: 'flex', gap: 12 }}>
            <label className="filter-radio">
              <input type="checkbox" /> 근로소득
            </label>
            <label className="filter-radio">
              <input type="checkbox" /> 사업소득
            </label>
            <label className="filter-radio">
              <input type="checkbox" /> 기타소득
            </label>
          </div>
        ),
        span: 5,
      },
    ],
  ];

  return (
    <div className="page-content">
      <div className="page-actions" style={{ marginBottom: 8 }}>
        <button type="button" className="btn btn-primary">저장</button>
      </div>

      <FormTable title="기본항목" fields={basicFields} />
      <FormTable fields={addressFields} />
      <FormTable title="협회등록여부" fields={associationFields} />
      <FormTable title="계좌정보" fields={accountFields} />
      <FormTable fields={licenseFields} />
      <FormTable fields={incomeFields} />

      {/* Sub-tabs area */}
      <div style={{ marginTop: 16 }}>
        <div className="sub-tab-bar">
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

        <div style={{ marginTop: 8 }}>
          {activeSubTab === '사용연코드(사업단)' && (
            <DataTable
              columns={insuranceColumns}
              data={insuranceData}
              title="보험사별 사용연코드"
              totalCount={insuranceData.length}
            />
          )}

          {activeSubTab === '재정보증(서울보증보험)' && (
            <DataTable
              columns={[
                { key: 'guaranteeType', label: '보증종류', width: 120 },
                { key: 'guaranteeNo', label: '보증번호', width: 140 },
                { key: 'guaranteeAmount', label: '보증금액', width: 120 },
                { key: 'startDate', label: '보증시작일', width: 110 },
                { key: 'endDate', label: '보증종료일', width: 110 },
                { key: 'status', label: '상태', width: 80 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="재정보증(서울보증보험)"
              totalCount={0}
            />
          )}

          {activeSubTab === '재재이력' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'type', label: '구분', width: 100 },
                { key: 'date', label: '일자', width: 110 },
                { key: 'reason', label: '사유', width: 200 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="재재이력"
              totalCount={0}
            />
          )}

          {activeSubTab === '상벌사항' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'type', label: '구분', width: 100 },
                { key: 'date', label: '일자', width: 110 },
                { key: 'content', label: '내용', width: 200 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="상벌사항"
              totalCount={0}
            />
          )}

          {activeSubTab === '민원(VOC)' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'receiveDate', label: '접수일자', width: 110 },
                { key: 'vocType', label: '민원유형', width: 100 },
                { key: 'content', label: '내용', width: 200 },
                { key: 'handleDate', label: '처리일자', width: 110 },
                { key: 'status', label: '처리상태', width: 80 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="민원(VOC)"
              totalCount={0}
            />
          )}

          {activeSubTab === '보수교육이력' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'eduType', label: '교육종류', width: 120 },
                { key: 'eduName', label: '교육명', width: 200 },
                { key: 'startDate', label: '교육시작일', width: 110 },
                { key: 'endDate', label: '교육종료일', width: 110 },
                { key: 'hours', label: '이수시간', width: 80 },
                { key: 'status', label: '이수여부', width: 80 },
              ]}
              data={[]}
              title="보수교육이력"
              totalCount={0}
            />
          )}

          {activeSubTab === '계좌정보' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'bank', label: '은행', width: 100 },
                { key: 'accountNo', label: '계좌번호', width: 160 },
                { key: 'holder', label: '예금주', width: 100 },
                { key: 'useYn', label: '사용여부', width: 80 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="계좌정보"
              totalCount={0}
            />
          )}

          {activeSubTab === '가족' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'relation', label: '관계', width: 80 },
                { key: 'name', label: '성명', width: 100 },
                { key: 'birthDate', label: '생년월일', width: 110 },
                { key: 'phone', label: '연락처', width: 130 },
                { key: 'remark', label: '비고', width: 200 },
              ]}
              data={[]}
              title="가족"
              totalCount={0}
            />
          )}

          {activeSubTab === '조직변경이력' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'changeDate', label: '변경일자', width: 110 },
                { key: 'beforeOrg', label: '변경전 조직', width: 160 },
                { key: 'afterOrg', label: '변경후 조직', width: 160 },
                { key: 'reason', label: '사유', width: 200 },
              ]}
              data={[]}
              title="조직변경이력"
              totalCount={0}
            />
          )}

          {activeSubTab === '직급변경' && (
            <DataTable
              columns={[
                { key: 'seq', label: '순번', width: 60 },
                { key: 'changeDate', label: '변경일자', width: 110 },
                { key: 'beforeRank', label: '변경전 직급', width: 120 },
                { key: 'afterRank', label: '변경후 직급', width: 120 },
                { key: 'reason', label: '사유', width: 200 },
              ]}
              data={[]}
              title="직급변경"
              totalCount={0}
            />
          )}
        </div>
      </div>
    </div>
  );
}
