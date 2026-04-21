import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import DataTable from '../../../../components/shared/DataTable';
import { SelectFilter, TextFilter } from '../../../../components/shared/FilterField';
import { FC_HR_FORM_TYPE_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'no', label: 'NO', width: 40 },
  { key: 'category', label: '구분', width: 80 },
  { key: 'formName', label: '양식명', width: 250 },
  { key: 'description', label: '설명', width: 200 },
  { key: 'registrationDate', label: '등록일', width: 90 },
  { key: 'modifiedDate', label: '수정일', width: 90 },
  { key: 'download', label: '다운로드', width: 80 },
];

export default function FcHrForm() {
  const [data] = useState<any[]>([]);
  const [category, setCategory] = useState('');
  const [searchValue, setSearchValue] = useState('');

  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch}>
        <FilterRow>
          <SelectFilter label="구분" value={category} onChange={setCategory} options={FC_HR_FORM_TYPE_OPTIONS} width={80} />
          <TextFilter label="양식명" value={searchValue} onChange={setSearchValue} width={200} />
        </FilterRow>
      </FilterArea>
      <DataTable columns={columns} data={data} title="FC인사양식" totalCount={0} />
    </div>
  );
}
