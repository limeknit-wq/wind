
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import BasicTable from '../../../../components/shared/BasicTable';
import { DateRangeFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { RMS_STATUS_OPTIONS } from '../../../../constants/options';

const columns = [
  { key: 'uploadDate', label: '업로드일' },
  { key: 'fileName', label: '파일명' },
  { key: 'uploader', label: '업로드자' },
  { key: 'count', label: '건수' },
  { key: 'status', label: '상태' },
];

export default function DataUpload() {
  const handleSearch = () => {};

  return (
    <div className="page-content">
      <FilterArea onSearch={handleSearch} showExcel>
        <FilterRow>
          <DateRangeFilter label="업로드기간" />
          <SelectFilter label="상태" options={RMS_STATUS_OPTIONS} />
        </FilterRow>
      </FilterArea>
      <BasicTable columns={columns} data={[]} title="데이터업로드" totalCount={0} />
    </div>
  );
}
