# Pay\PayMasterF.xfdl

## API Calls (1)

**1. line 65** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (8 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 시작일자 | STRING | 10 |
| 종료일자 | STRING | 10 |
| 사업단코드 | STRING | 50 |
| 본부코드 | STRING | 50 |
| 지점코드 | STRING | 50 |
| 센터코드 | STRING | 50 |
| 팀코드 | STRING | 50 |
| 사원코드 | STRING | 10 |

### `ds_list` (45 cols)

| Column | Type | Size |
|---|---|---|
| 업적일자 | STRING | 10 |
| 지급일자 | STRING | 10 |
| 사원코드 | STRING | 15 |
| 사원명 | STRING | 40 |
| 사업단코드 | STRING | 15 |
| 사업단명 | STRING | 80 |
| 본부코드 | STRING | 15 |
| 본부명 | STRING | 80 |
| 지점코드 | STRING | 15 |
| 지점명 | STRING | 80 |
| 센터코드 | STRING | 15 |
| 센터명 | STRING | 80 |
| 팀코드 | STRING | 15 |
| 팀명 | STRING | 80 |
| 지급구분 | STRING | 20 |
| 신계약건수 | INT | 11 |
| 신계약보험료 | BIGDECIMAL | 20 |
| 유지계약건수 | INT | 11 |
| 유지계약보험료 | BIGDECIMAL | 20 |
| 해약건수 | INT | 11 |
| 지급수수료 | BIGDECIMAL | 20 |
| 기타지급세전 | BIGDECIMAL | 20 |
| 기타지급세전물품 | BIGDECIMAL | 20 |
| 기타공제세전 | BIGDECIMAL | 20 |
| 세전지급액 | BIGDECIMAL | 20 |
| 소득세 | BIGDECIMAL | 20 |
| 주민세 | BIGDECIMAL | 20 |
| 부가세 | BIGDECIMAL | 20 |
| 세후지급액 | BIGDECIMAL | 20 |
| 기타공제세후 | BIGDECIMAL | 20 |
| 기타지급세후 | BIGDECIMAL | 20 |
| 지급보류액 | BIGDECIMAL | 20 |
| 보류지급액 | BIGDECIMAL | 20 |
| 실지급액 | BIGDECIMAL | 20 |
| 전월미환수잔액 | BIGDECIMAL | 20 |
| 당월환수금액 | BIGDECIMAL | 20 |
| 당월미환수잔액 | BIGDECIMAL | 20 |
| 모집고 | STRING | 256 |
| OV | STRING | 256 |
| 기타수수료 | STRING | 256 |
| 당월적립액 | STRING | 256 |
| 당월환수액 | STRING | 256 |
| 수수료총계1 | STRING | 256 |
| 등록자 | STRING | 15 |
| 시스템일자 | DATETIME | 23 |

## UI Components

### Labels (15)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 기간
- `sta_sw`: 사원
- `stc_04`: 15
- `stc_05`: 15
- `stc_01`: 15
- `sta_dept`: 조직
- `stc_02`: 15
- `stc_01`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (2)
- **Edit** (2): edt_SawonCd, edt_SawonNm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지급일자 | 지급일자 |  |
| 2 | 사원코드 | 사원코드 |  |
| 3 | 사원명 | 사원명 |  |
| 4 | 사업단코드 | 사업단코드 |  |
| 5 | 사업단명 | 사업단명 |  |
| 6 | 본부코드 | 본부코드 |  |
| 7 | 본부명 | 본부명 |  |
| 8 | 지점코드 | 지점코드 |  |
| 9 | 지점명 | 지점명 |  |
| 10 | 센터(팀)코드 | 센터코드 |  |
| 11 | 센터(팀)명 | 센터명 |  |
| 12 | 팀코드 | 팀코드 |  |
| 13 | 팀명 | 팀명 |  |
| 14 | 지급구분 | 지급구분 |  |
| 15 | 신계약
 건수 | 신계약건수 |  |
| 16 | 신계약보험료 | 신계약보험료 |  |
| 17 | 유지계약
 건수 | 유지계약건수 |  |
| 18 | 유지계약보험료 | 유지계약보험료 |  |
| 19 | 해약
 건수 | 해약건수 |  |
| 20 | 모집고객관리
 수수료 | 모집고 |  |
| 21 | 오버라이드 | OV |  |
| 22 | 기타수수료 | 기타수수료 |  |
| 23 | 수수료총계(1) | 수수료총계1 |  |
| 24 | 기타지급세전
 (예외과표) | 기타지급세전 |  |
| 25 | 기타지급
 세전물품
 (예외과표) | 기타지급세전물품 |  |
| 26 | 기타공제세전
 (예외과표) | 기타공제세전 |  |
| 27 | 세전지급액
 (과표 합계) | 세전지급액 |  |
| 28 | 소득세 | 소득세 |  |
| 29 | 주민세 | 주민세 |  |
| 30 | 세후지급액 | 세후지급액 |  |
| 31 | 기타공제세후 | 기타공제세후 |  |
| 32 | 기타지급세후 | 기타지급세후 |  |
| 33 | 원천세기공제 | 기타공제세전 |  |
| 34 | 기지급공제 | 기타지급세전물품 |  |
| 35 | 미환수수수료
 당월환수액 | 당월환수금액 |  |
| 36 | 적립금
 당월적립액 | 당월적립액 |  |
| 37 | 지급보류액 | 지급보류액 |  |
| 38 | 보류지급액 | 보류지급액 |  |
| 39 | 실지급액 | 실지급액 |  |
| 40 | 당월예치액 | 당월예치액 |  |
| 41 | 전월미환수잔액 | 전월미환수잔액 |  |
| 42 | 당월환수금액 | 당월환수금액 |  |
| 43 | 당월미환수잔액 | 당월미환수잔액 |  |
|  | 업적일자 | 업적일자 | yyyy-MM |

### Buttons (7)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
