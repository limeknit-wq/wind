import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import BasicTable from '../../../../components/shared/BasicTable';
import { hrApi } from '../../../../api/2_hr';

const columns = [
  { key: 'businessUnitName', label: '소속사업단', width: 120 },
  { key: 'employeeCode', label: '관리사원코드', width: 100 },
  { key: 'managerName', label: '관리사원', width: 80 },
  { key: 'passwordMasked', label: '비밀번호', width: 100 },
  { key: 'passwordManage', label: '비번관리', width: 120 },
  { key: 'passwordChangeDateFormatted', label: '비번최종변경일자', width: 160 },
  { key: 'lastModifier', label: '최종수정자', width: 80 },
];

function maskPassword(pw: string | null | undefined): string {
  if (!pw) return '';
  return '*'.repeat(pw.length);
}

function formatDatetime(raw: string | null | undefined): string {
  if (!raw) return '';
  // Backend may return "2020-06-10 11:08:16.037" or "20200610110816037" format
  const s = raw.replace(/[^0-9]/g, '');
  if (s.length >= 14) {
    return `${s.slice(0, 4)}-${s.slice(4, 6)}-${s.slice(6, 8)} ${s.slice(8, 10)}:${s.slice(10, 12)}:${s.slice(12, 14)}`;
  }
  return raw;
}

export default function BuPassword() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);

  const fetchData = async () => {
    try {
      const res = await hrApi.getBuPasswords({});
      const result = res.data as any;
      const list: any[] = result.content ?? result;
      const enriched = list.map((row: any) => ({
        ...row,
        passwordMasked: maskPassword(row.password),
        passwordManage: '비번조회 및 변경',
        passwordChangeDateFormatted: formatDatetime(row.passwordChangeDate),
      }));
      setData(enriched);
      setTotalCount(enriched.length);
    } catch (e) {
      console.error(e);
    }
  };

  const handleSearch = () => fetchData();

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel />
      <BasicTable
        columns={columns}
        data={data}
        title="사업단 비밀번호 관리"
        totalCount={totalCount}
      />
    </div>
  );
}
