import { useState } from 'react';
import FilterArea from '../../../../components/shared/FilterArea';
import FilterRow from '../../../../components/shared/FilterRow';
import { DateFilter, SelectFilter } from '../../../../components/shared/FilterField';
import { contractApi } from '../../../../api/3_contract';
import { INSURANCE_NAME_MAP } from '../../../../constants/options';

/** 한글→영어 순 정렬 */
function koFirstCompare(a: string, b: string): number {
  const aKo = /^[가-힣(]/.test(a);
  const bKo = /^[가-힣(]/.test(b);
  if (aKo && !bKo) return -1;
  if (!aKo && bKo) return 1;
  return a.localeCompare(b, 'ko');
}

/** YYYYMMDD → YYYY-MM-DD */
function formatDateStr(v: string): string {
  if (!v || v.length !== 8) return v;
  return `${v.slice(0, 4)}-${v.slice(4, 6)}-${v.slice(6, 8)}`;
}

interface UploadRow {
  insuranceCompanyCode: string;
  insuranceCompanyName: string;
  insuranceType: string;
  dateValue: string;
  retentionStandard: string;
  retentionUploadDateValue: string;
  remarks: string;
  modifyDate: string;
}

export default function DataUpload() {
  const [writeDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [dateCycle, setDateCycle] = useState('15');
  const [data, setData] = useState<UploadRow[]>([]);

  const fetchData = () => {
    contractApi.getUploadStatus().then((res) => {
      const content = res.data?.content ?? res.data ?? [];
      const list = Array.isArray(content) ? content : [];
      const enriched: UploadRow[] = list
        .map((row: any) => ({
          insuranceCompanyCode: row.insuranceCompanyCode || '',
          insuranceCompanyName: row.insuranceCompanyName || INSURANCE_NAME_MAP[row.insuranceCompanyCode] || row.insuranceCompanyCode || '',
          insuranceType: row.insuranceCompanyCode?.startsWith('ISR1') ? '생보' : '손보',
          dateValue: row.dateValue || '',
          retentionStandard: row.retentionStandard || '',
          retentionUploadDateValue: row.retentionUploadDateValue || '',
          remarks: row.remarks || '',
          modifyDate: row.modifyDate || '',
        }))
        .sort((a, b) => {
          const aLife = a.insuranceType === '생보' ? 0 : 1;
          const bLife = b.insuranceType === '생보' ? 0 : 1;
          if (aLife !== bLife) return aLife - bLife;
          return koFirstCompare(a.insuranceCompanyName, b.insuranceCompanyName);
        });
      setData(enriched);
    });
  };

  // 생보/손보 그룹 분리
  const lifeRows = data.filter((r) => r.insuranceType === '생보');
  const nonLifeRows = data.filter((r) => r.insuranceType === '손보');

  const renderGroupRows = (rows: UploadRow[], groupLabel: string, isLife: boolean) => {
    if (rows.length === 0) return null;
    const rowClass = isLife ? 'row-life' : 'row-nonlife';
    return rows.map((row, idx) => (
      <tr key={row.insuranceCompanyCode} className={rowClass}>
        {idx === 0 && (
          <td rowSpan={rows.length} className={`cell-group ${isLife ? 'cell-group-life' : 'cell-group-nonlife'}`}>
            {groupLabel}
          </td>
        )}
        <td>{row.insuranceCompanyName}</td>
        <td>{row.modifyDate}</td>
        <td>{row.dateValue}</td>
        <td>{row.modifyDate}</td>
        <td>{row.retentionStandard}</td>
        <td>{formatDateStr(row.retentionUploadDateValue)}</td>
        <td className="cell-left">{row.remarks}</td>
      </tr>
    ));
  };

  return (
    <div className="page-content">
      <FilterArea
        onSearch={fetchData}
        extraButtons={
          <>
            <button type="button" className="btn btn-outline-primary">
              수금반영일자 일괄 적용
            </button>
            <button type="button" className="btn btn-outline-primary">
              반영기준일 일괄 적용
            </button>
            <button type="button" className="btn btn-outline-primary">
              보유 업로드 작업일자 일괄 적용
            </button>
          </>
        }
      >
        <FilterRow>
          <DateFilter label="작성일자" value={writeDate} onChange={() => {}} disabled />
          <SelectFilter
            label="15일자"
            value={dateCycle}
            onChange={setDateCycle}
            options={[
              { label: '15일차', value: '15' },
              { label: '20일차', value: '20' },
              { label: '25일차', value: '25' },
              { label: '말일차', value: '末' },
            ]}
          />
        </FilterRow>
      </FilterArea>

      <div className="info-text">
        ※ 메가넷 본사DATA 업로드 일정은 [필독]사용방법 버튼을 누르시면 월 업로드 일정이 첨부되어있습니다. 해당 일정 참고 하시기바랍니다
      </div>
      <div className="info-text" style={{ color: 'var(--color-danger)' }}>
        ※ 수금데이터 반영 일정은 원수사 사정에 의하여 일부 변동 및 반영시점이 변경 될 수 있습니다.
      </div>
      <div className="info-text">
        ※ 수금데이터 업로드는 15일, 20일, 25일, 말일자 를 기준으로 업로드가 진행됩니다.
      </div>
      <div className="info-text">
        ※ 동양생명, DB생명, 라이나생명, 삼성생명, DB손보,메리츠화재, MG손보 의 경우 원수사 최종 수금 반영 시점이 D+3일 입니다.
      </div>

      <div className="table-header-bar">
        <span className="table-title">메가넷업로드현황</span>
        <span className="table-count">
          [총 <b>{data.length}</b> 건]
        </span>
      </div>

      <div className="data-table-wrapper">
        <table className="data-table">
          <thead>
            <tr>
              <th rowSpan={2} style={{ width: 60 }}>구분</th>
              <th rowSpan={2} style={{ width: 120 }}>보험사명</th>
              <th rowSpan={2} style={{ width: 140 }}>신계약<br />업로드작업일자</th>
              <th colSpan={2}>수금</th>
              <th colSpan={2}>보유</th>
              <th rowSpan={2} style={{ width: 200 }}>비고</th>
            </tr>
            <tr>
              <th style={{ width: 110 }}>수금반영일자</th>
              <th style={{ width: 140 }}>업로드작업일자</th>
              <th style={{ width: 110 }}>반영기준월</th>
              <th style={{ width: 140 }}>업로드작업일자</th>
            </tr>
          </thead>
          <tbody>
            {data.length === 0 ? (
              <tr>
                <td colSpan={8} className="no-data">조회된 데이터가 없습니다.</td>
              </tr>
            ) : (
              <>
                {renderGroupRows(lifeRows, '생보', true)}
                {renderGroupRows(nonLifeRows, '손보', false)}
              </>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
