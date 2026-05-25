import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { OrgFilter, CheckboxFilter, getStoreCode } from '../../../../components/shared/FilterField';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'storeCode', label: '점포코드', width: 100 },
  { key: 'storeName', label: '조직명', width: 140 },
  { key: 'storeLevel', label: '점포레벨', width: 70 },
  { key: 'businessUnitName', label: '사업단명', width: 100 },
  { key: 'businessUnitCode', label: '사업단코드', width: 100 },
  { key: 'headquartersName', label: '본부명', width: 100 },
  { key: 'headquartersCode', label: '본부코드', width: 100 },
  { key: 'subBranchName', label: '지점명', width: 120 },
  { key: 'subBranchCode', label: '지점코드', width: 100 },
  { key: 'centerName', label: '센터명', width: 100 },
  { key: 'centerCode', label: '센터코드', width: 100 },
  { key: 'teamName', label: '팀명', width: 100 },
  { key: 'teamCode', label: '팀코드', width: 100 },
  { key: 'zipCode', label: '우편번호', width: 70 },
  { key: 'address', label: '주소', width: 200 },
  { key: 'phoneNumber', label: '전화번호', width: 110 },
  { key: 'faxNumber', label: '팩스번호', width: 110 },
  { key: 'openDate', label: '개설일자', width: 90 },
  { key: 'closedDate', label: '폐쇄일자', width: 90 },
  { key: 'remarks', label: '비고', width: 150 },
  { key: 'useYn', label: '사용여부', width: 60 },
  { key: 'associationBranchManagerCode', label: '협회등록지점장코드', width: 130 },
  { key: 'associationBranchManagerName', label: '협회등록지점장명', width: 110 },
  { key: 'associationDeclarationCategory', label: '협회신고구분', width: 90 },
  { key: 'associationDeclarationDate', label: '협회신고일', width: 90 },
  { key: 'associationBranchNumber', label: '협회지점번호', width: 90 },
  { key: 'associationCloseDate', label: '협회폐쇄일', width: 90 },
  { key: 'registerEmployeeCode', label: '등록사원', width: 80 },
  { key: 'registerDate', label: '등록일자', width: 140 },
  { key: 'modifyEmployeeCode', label: '수정사원', width: 80 },
  { key: 'modifyDate', label: '수정일자', width: 140 },
];

export default function OrgStatus() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [includeClosed, setIncludeClosed] = useState(false);
  const [orgValues, setOrgValues] = useState<string[]>(['0000000010', '', '', '', '']);

  /** "YYYYMMDD" → "YYYY-MM-DD" */
  const fmtDate = (v?: string) => {
    if (!v) return '';
    const d = v.replace(/[^0-9]/g, '');
    if (d.length === 8) return `${d.slice(0, 4)}-${d.slice(4, 6)}-${d.slice(6, 8)}`;
    return v;
  };

  const fetchData = () => {
    hrApi.getStores({
      storeCode: getStoreCode(orgValues),
      closedYn: includeClosed ? 'T' : 'N',
      page: 0,
      size: 10000,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? result;
      const mapped = (Array.isArray(items) ? items : []).map((row: any) => ({
        ...row,
        openDate: fmtDate(row.openDate),
        closedDate: fmtDate(row.closedDate),
        associationDeclarationDate: fmtDate(row.associationDeclarationDate),
        associationCloseDate: fmtDate(row.associationCloseDate),
        registerDate: fmtDate(row.registerDate?.replace(/[^0-9]/g, '')?.slice(0, 8)) || row.registerDate?.slice(0, 10) || '',
        modifyDate: fmtDate(row.modifyDate?.replace(/[^0-9]/g, '')?.slice(0, 8)) || row.modifyDate?.slice(0, 10) || '',
      }));
      setData(mapped);
      setTotalCount(result.totalElements ?? (Array.isArray(items) ? items.length : 0));
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <OrgFilter values={orgValues} onChange={setOrgValues} />
          <CheckboxFilter label="" checked={includeClosed} onChange={setIncludeClosed} text="폐쇄조직포함" />
        </FilterRow>
      </FilterArea>
      <BasicTable
        columns={columns}
        data={data}
        title="조직현황"
        totalCount={totalCount}
        pageSize={10000}
        scrollable
      />
    </div>
  );
}
