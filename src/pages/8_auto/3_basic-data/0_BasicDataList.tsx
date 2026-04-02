
import { useState, useEffect } from 'react';
import FilterArea from '../../../components/shared/FilterArea';
import FilterRow from '../../../components/shared/FilterRow';
import DataTable from '../../../components/shared/DataTable';
import { SelectFilter, SearchInput } from '../../../components/shared/FilterField';
import { commonApi } from '../../../api/common';
import { AUTO_DATA_TYPE_OPTIONS } from '../../../constants/options';

const columns = [
  { key: 'productType', label: '자료종류' },
  { key: 'productName', label: '자료명' },
  { key: 'systemDate', label: '등록일' },
  { key: 'remarks', label: '비고' },
];

export default function BasicDataList() {
  const [data, setData] = useState<any[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [dataType, setDataType] = useState('');
  const [productName, setProductName] = useState('');

  const fetchData = () => {
    commonApi.getProducts({
      partnerCompanyCode: dataType,
      productName,
    }).then((res) => {
      setData(res.data);
      setTotalCount(res.data.length);
    });
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleSearch = () => {
    fetchData();
  };

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <SelectFilter label="자료종류" value={dataType} onChange={setDataType} options={AUTO_DATA_TYPE_OPTIONS} />
          <SearchInput placeholder="자료명" value={productName} onChange={setProductName} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="기초자료" totalCount={totalCount} />
    </div>
  );
}
