# Contract\NewReceiptionCalc.xfdl

## API Calls (1)

**1. line 108** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

## DTOs (Datasets)

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| NO_EMP | STRING | 256 |
| NM_EMP | STRING | 256 |

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 접수상태 | STRING | 256 |
| 계약시작일자 | STRING | 256 |
| 계약종료일자 | STRING | 256 |
| 보험사구분 | STRING | 256 |

### `ds_tab00` (119 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 재적 | STRING | 256 |
| 실적전체인원 | STRING | 256 |
| 실적전체율 | STRING | 256 |
| 실적장기인원 | STRING | 256 |
| 실적장기율 | STRING | 256 |
| 당일_전체_월납P | STRING | 256 |
| 당일_생보전체_월납P | STRING | 256 |
| 당일_손보전체_월납P | STRING | 256 |
| 전체_건수 | STRING | 256 |
| 전체_보험료 | STRING | 256 |
| 전체_월납P | STRING | 256 |
| 전체_월납환산P | STRING | 256 |
| 전체_환산성적 | STRING | 256 |
| 생보전체_건수 | STRING | 256 |
| 생보전체_보험료 | STRING | 256 |
| 생보전체_월납P | STRING | 256 |
| 생보전체_월납환산P | STRING | 256 |
| 생보전체_환산성적 | STRING | 256 |
| 생보전체_점유율 | STRING | 256 |
| 손보전체_건수 | STRING | 256 |
| 손보전체_보험료 | STRING | 256 |
| 손보전체_월납P | STRING | 256 |
| 손보전체_월납환산P | STRING | 256 |
| 손보전체_환산성적 | STRING | 256 |
| 손보전체_점유율 | STRING | 256 |
| 메트라이프생명_건수 | STRING | 256 |
| 메트라이프생명_보험료 | STRING | 256 |
| 메트라이프생명_월납P | STRING | 256 |
| 메트라이프생명_월납환산P | STRING | 256 |
| 메트라이프생명_환산성적 | STRING | 256 |
| 메트라이프생명_점유율 | STRING | 256 |
| 푸르덴셜생명_건수 | STRING | 256 |
| 푸르덴셜생명_보험료 | STRING | 256 |
| 푸르덴셜생명_월납P | STRING | 256 |
| 푸르덴셜생명_월납환산P | STRING | 256 |
| 푸르덴셜생명_환산성적 | STRING | 256 |
| 푸르덴셜생명_점유율 | STRING | 256 |
| 삼성생명_건수 | STRING | 256 |
| 삼성생명_보험료 | STRING | 256 |
| 삼성생명_월납P | STRING | 256 |
| 삼성생명_월납환산P | STRING | 256 |
| 삼성생명_환산성적 | STRING | 256 |
| 삼성생명_점유율 | STRING | 256 |
| 한화생명_건수 | STRING | 256 |
| 한화생명_보험료 | STRING | 256 |
| 한화생명_월납P | STRING | 256 |
| 한화생명_월납환산P | STRING | 256 |
| 한화생명_환산성적 | STRING | 256 |
| 한화생명_점유율 | STRING | 256 |
| 미래에셋_건수 | STRING | 256 |
| 미래에셋_보험료 | STRING | 256 |
| 미래에셋_월납P | STRING | 256 |
| 미래에셋_월납환산P | STRING | 256 |
| 미래에셋_환산성적 | STRING | 256 |
| 미래에셋_점유율 | STRING | 256 |
| 교보생명_건수 | STRING | 256 |
| 교보생명_보험료 | STRING | 256 |
| 교보생명_월납P | STRING | 256 |
| 교보생명_월납환산P | STRING | 256 |
| 교보생명_환산성적 | STRING | 256 |
| 교보생명_점유율 | STRING | 256 |
| 동양생명_건수 | STRING | 256 |
| 동양생명_보험료 | STRING | 256 |
| 동양생명_월납P | STRING | 256 |
| 동양생명_월납환산P | STRING | 256 |
| 동양생명_환산성적 | STRING | 256 |
| 동양생명_점유율 | STRING | 256 |
| KB손보_건수 | STRING | 256 |
| KB손보_보험료 | STRING | 256 |
| KB손보_월납P | STRING | 256 |
| KB손보_월납환산P | STRING | 256 |
| KB손보_환산성적 | STRING | 256 |
| KB손보_점유율 | STRING | 256 |
| DB손보_건수 | STRING | 256 |
| DB손보_보험료 | STRING | 256 |
| DB손보_월납P | STRING | 256 |
| DB손보_월납환산P | STRING | 256 |
| DB손보_환산성적 | STRING | 256 |
| DB손보_점유율 | STRING | 256 |
| 삼성화재_건수 | STRING | 256 |
| 삼성화재_보험료 | STRING | 256 |
| 삼성화재_월납P | STRING | 256 |
| 삼성화재_월납환산P | STRING | 256 |
| 삼성화재_환산성적 | STRING | 256 |
| 삼성화재_점유율 | STRING | 256 |
| 현대해상_건수 | STRING | 256 |
| 현대해상_보험료 | STRING | 256 |
| 현대해상_월납P | STRING | 256 |
| 현대해상_월납환산P | STRING | 256 |
| 현대해상_환산성적 | STRING | 256 |
| 현대해상_점유율 | STRING | 256 |
| 메리츠화재_건수 | STRING | 256 |
| 메리츠화재_보험료 | STRING | 256 |
| 메리츠화재_월납P | STRING | 256 |
| 메리츠화재_월납환산P | STRING | 256 |
| 메리츠화재_환산성적 | STRING | 256 |
| 메리츠화재_점유율 | STRING | 256 |
| 한화손보_건수 | STRING | 256 |
| 한화손보_보험료 | STRING | 256 |
| 한화손보_월납P | STRING | 256 |
| 한화손보_월납환산P | STRING | 256 |
| 한화손보_환산성적 | STRING | 256 |
| 한화손보_점유율 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| sup_사업단 | STRING | 256 |
| sup_본부 | STRING | 256 |
| sup_지사 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_팀 | STRING | 256 |

### `ds_tab01` (121 cols)

| Column | Type | Size |
|---|---|---|
| 사업단코드 | STRING | 256 |
| 본부코드 | STRING | 256 |
| 지사코드 | STRING | 256 |
| 지점코드 | STRING | 256 |
| 팀코드 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 재적 | STRING | 256 |
| 실적전체인원 | STRING | 256 |
| 실적전체율 | STRING | 256 |
| 실적장기인원 | STRING | 256 |
| 실적장기율 | STRING | 256 |
| 당일_전체_월납P | STRING | 256 |
| 당일_생보전체_월납P | STRING | 256 |
| 당일_손보전체_월납P | STRING | 256 |
| 전체_건수 | STRING | 256 |
| 전체_보험료 | STRING | 256 |
| 전체_월납P | STRING | 256 |
| 전체_월납환산P | STRING | 256 |
| 전체_환산성적 | STRING | 256 |
| 생보전체_건수 | STRING | 256 |
| 생보전체_보험료 | STRING | 256 |
| 생보전체_월납P | STRING | 256 |
| 생보전체_월납환산P | STRING | 256 |
| 생보전체_환산성적 | STRING | 256 |
| 생보전체_점유율 | STRING | 256 |
| 손보전체_건수 | STRING | 256 |
| 손보전체_보험료 | STRING | 256 |
| 손보전체_월납P | STRING | 256 |
| 손보전체_월납환산P | STRING | 256 |
| 손보전체_환산성적 | STRING | 256 |
| 손보전체_점유율 | STRING | 256 |
| 메트라이프생명_건수 | STRING | 256 |
| 메트라이프생명_보험료 | STRING | 256 |
| 메트라이프생명_월납P | STRING | 256 |
| 메트라이프생명_월납환산P | STRING | 256 |
| 메트라이프생명_환산성적 | STRING | 256 |
| 메트라이프생명_점유율 | STRING | 256 |
| 푸르덴셜생명_건수 | STRING | 256 |
| 푸르덴셜생명_보험료 | STRING | 256 |
| 푸르덴셜생명_월납P | STRING | 256 |
| 푸르덴셜생명_월납환산P | STRING | 256 |
| 푸르덴셜생명_환산성적 | STRING | 256 |
| 푸르덴셜생명_점유율 | STRING | 256 |
| 삼성생명_건수 | STRING | 256 |
| 삼성생명_보험료 | STRING | 256 |
| 삼성생명_월납P | STRING | 256 |
| 삼성생명_월납환산P | STRING | 256 |
| 삼성생명_환산성적 | STRING | 256 |
| 삼성생명_점유율 | STRING | 256 |
| 한화생명_건수 | STRING | 256 |
| 한화생명_보험료 | STRING | 256 |
| 한화생명_월납P | STRING | 256 |
| 한화생명_월납환산P | STRING | 256 |
| 한화생명_환산성적 | STRING | 256 |
| 한화생명_점유율 | STRING | 256 |
| 미래에셋_건수 | STRING | 256 |
| 미래에셋_보험료 | STRING | 256 |
| 미래에셋_월납P | STRING | 256 |
| 미래에셋_월납환산P | STRING | 256 |
| 미래에셋_환산성적 | STRING | 256 |
| 미래에셋_점유율 | STRING | 256 |
| 교보생명_건수 | STRING | 256 |
| 교보생명_보험료 | STRING | 256 |
| 교보생명_월납P | STRING | 256 |
| 교보생명_월납환산P | STRING | 256 |
| 교보생명_환산성적 | STRING | 256 |
| 교보생명_점유율 | STRING | 256 |
| 동양생명_건수 | STRING | 256 |
| 동양생명_보험료 | STRING | 256 |
| 동양생명_월납P | STRING | 256 |
| 동양생명_월납환산P | STRING | 256 |
| 동양생명_환산성적 | STRING | 256 |
| 동양생명_점유율 | STRING | 256 |
| KB손보_건수 | STRING | 256 |
| KB손보_보험료 | STRING | 256 |
| KB손보_월납P | STRING | 256 |
| KB손보_월납환산P | STRING | 256 |
| KB손보_환산성적 | STRING | 256 |
| KB손보_점유율 | STRING | 256 |
| DB손보_건수 | STRING | 256 |
| DB손보_보험료 | STRING | 256 |
| DB손보_월납P | STRING | 256 |
| DB손보_월납환산P | STRING | 256 |
| DB손보_환산성적 | STRING | 256 |
| DB손보_점유율 | STRING | 256 |
| 삼성화재_건수 | STRING | 256 |
| 삼성화재_보험료 | STRING | 256 |
| 삼성화재_월납P | STRING | 256 |
| 삼성화재_월납환산P | STRING | 256 |
| 삼성화재_환산성적 | STRING | 256 |
| 삼성화재_점유율 | STRING | 256 |
| 현대해상_건수 | STRING | 256 |
| 현대해상_보험료 | STRING | 256 |
| 현대해상_월납P | STRING | 256 |
| 현대해상_월납환산P | STRING | 256 |
| 현대해상_환산성적 | STRING | 256 |
| 현대해상_점유율 | STRING | 256 |
| 메리츠화재_건수 | STRING | 256 |
| 메리츠화재_보험료 | STRING | 256 |
| 메리츠화재_월납P | STRING | 256 |
| 메리츠화재_월납환산P | STRING | 256 |
| 메리츠화재_환산성적 | STRING | 256 |
| 메리츠화재_점유율 | STRING | 256 |
| 한화손보_건수 | STRING | 256 |
| 한화손보_보험료 | STRING | 256 |
| 한화손보_월납P | STRING | 256 |
| 한화손보_월납환산P | STRING | 256 |
| 한화손보_환산성적 | STRING | 256 |
| 한화손보_점유율 | STRING | 256 |
| 순서3 | STRING | 256 |
| 순서4 | STRING | 256 |
| sup_사업단 | STRING | 256 |
| sup_본부 | STRING | 256 |
| sup_지사 | STRING | 256 |
| sup_지점 | STRING | 256 |
| sup_팀 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 계약일자
- `stc_10`: 15
- `stc_18`: 20
- `stc_01`: 5
- `stc_06`: 15
- `sta_ynRetire02`: 조회기준
- `stc_07`: 15
- `stc_11`: 20
- `stc_02`: 10
- `stc_03`: 15
- `sta_type`: 실적기준
- `stc_14`: 15

### Input Controls (3)
- **Combo** (1): cbo_type
- **Radio** (1): Radio00
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_type** (Combo): 접수=접수 | 정산=정산
- **Radio00** (Radio): A=사업단 | C=본부 | D=지점

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_type.value` ↔ `ds_input.접수상태`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 소속 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 1 | 소속 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 재적 | 재적 |  |
| 4 | 재적 | 재적 |  |
| 5 | 유실적(율) | 실적전체인원 |  |
| 5 | 전체인원 | 실적전체인원 |  |
| 5 | 유실적(율) | 실적전체인원 |  |
| 5 | 전체인원 | 실적전체인원 |  |
| 6 | 전체(%) | 실적전체율 | 0.0 |
| 6 | 전체(%) | 실적전체율 | 0.0 |
| 7 | 인당
 생산성
 (유실적) | 인당생산성 |  |
| 7 | 인당
 생산성
 (유실적) | 인당생산성 |  |
| 8 | 총계 | 전체_건수 |  |
| 8 | 건 | 전체_건수 |  |
| 8 | 총계 | 전체_건수 |  |
| 8 | 건 | 전체_건수 |  |
| 9 | 월납P | 전체_월납P |  |
| 9 | 월납P | 전체_월납P |  |
| 10 | 메트라이프생명 | KB손보_건수 |  |
| 10 | 건 | KB손보_건수 |  |
| 10 | KB손보 | KB손보_건수 |  |
| 10 | 건 | KB손보_건수 |  |
| 11 | 월납P | KB손보_월납P |  |
| 11 | 월납P | KB손보_월납P |  |
| 12 | 점유율(%) | KB손보_점유율 | 0.0 |
| 12 | 점유율(%) | KB손보_점유율 | 0.0 |
| 13 | 푸르덴셜생명 | DB손보_건수 |  |
| 13 | 건 | DB손보_건수 |  |
| 13 | DB손보 | DB손보_건수 |  |
| 13 | 건 | DB손보_건수 |  |
| 14 | 월납P | DB손보_월납P |  |
| 14 | 월납P | DB손보_월납P |  |
| 15 | 점유율(%) | DB손보_점유율 | 0.0 |
| 15 | 점유율(%) | DB손보_점유율 | 0.0 |
| 16 | 삼성생명 | 삼성화재_건수 |  |
| 16 | 건 | 삼성화재_건수 |  |
| 16 | 삼성화재 | 삼성화재_건수 |  |
| 16 | 건 | 삼성화재_건수 |  |
| 17 | 월납P | 삼성화재_월납P |  |
| 17 | 월납P | 삼성화재_월납P |  |
| 18 | 점유율(%) | 삼성화재_점유율 | 0.0 |
| 18 | 점유율(%) | 삼성화재_점유율 | 0.0 |
| 19 | 한화생명 | 현대해상_건수 |  |
| 19 | 건 | 현대해상_건수 |  |
| 19 | 현대해상 | 현대해상_건수 |  |
| 19 | 건 | 현대해상_건수 |  |
| 20 | 월납P | 현대해상_월납P |  |
| 20 | 월납P | 현대해상_월납P |  |
| 21 | 점유율(%) | 현대해상_점유율 | 0.0 |
| 21 | 점유율(%) | 현대해상_점유율 | 0.0 |
| 22 | 미래에셋 | 메리츠화재_건수 |  |
| 22 | 건 | 메리츠화재_건수 |  |
| 22 | 메리츠화재 | 메리츠화재_건수 |  |
| 22 | 건 | 메리츠화재_건수 |  |
| 23 | 월납P | 메리츠화재_월납P |  |
| 23 | 월납P | 메리츠화재_월납P |  |
| 24 | 점유율(%) | 메리츠화재_점유율 | 0.0 |
| 24 | 점유율(%) | 메리츠화재_점유율 | 0.0 |
| 25 | 교보생명 | 한화손보_건수 |  |
| 25 | 건 | 한화손보_건수 |  |
| 25 | 한화손보 | 한화손보_건수 |  |
| 25 | 건 | 한화손보_건수 |  |
| 26 | 월납P | 한화손보_월납P |  |
| 26 | 월납P | 한화손보_월납P |  |
| 27 | 점유율(%) | 한화손보_점유율 | 0.0 |
| 27 | 점유율(%) | 한화손보_점유율 | 0.0 |
| 28 | 동양생명 | 동양생명_건수 |  |
| 28 | 건 | 동양생명_건수 |  |
| 29 | 월납P | 동양생명_월납P |  |
| 30 | 점유율(%) | 동양생명_점유율 | 0.0 |
|  | No |  |  |
|  | No |  |  |

### Buttons (7)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
