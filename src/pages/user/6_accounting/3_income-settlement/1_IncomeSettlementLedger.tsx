import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { systemApi } from '../../../../api/9_system';
import { generateYearMonthOptions } from '../../../../constants/options';

const columns = [
  { key: 'accyymm', label: '기준년월', width: 80 },
  { key: 'cdCompany', label: '회사코드', width: 80 },
  { key: 'isrcorpcd', label: '법인코드', width: 80 },
  { key: 'closeYn', label: '마감여부', width: 80 },
];

export default function IncomeSettlementLedger() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [accyymm, setAccyymm] = useState('');
  const [cdCompany, setCdCompany] = useState('');
  const yearMonthOptions = generateYearMonthOptions();

  const fetchData = () => {
    systemApi.getIncomeClose({
      accyymm: accyymm || undefined,
      cdCompany: cdCompany || undefined,
    }).then((res) => {
      const result = res.data as any;
      const items = result.content ?? [];
      setData(items);
      setTotalCount(items.length);
    });
  };

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel showCsv>
        <FilterRow>
          <SelectFilter label="기준년월" value={accyymm} onChange={setAccyymm} options={yearMonthOptions} />
          <TextFilter label="회사코드" value={cdCompany} onChange={setCdCompany} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={data} title="소득정산대장" totalCount={totalCount} />
    </div>
  );
}
