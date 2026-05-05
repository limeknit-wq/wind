# Insaorg\FPSuretyInsuranceList.xfdl

## API Calls (1)

**1. line 55** — callback: `fn_afterSearch`
- args: `"점포코드="+sDeptCd+" 조회년월="+sYYMM+" 구분값="+sGbn+" 등록시작일="+sRegStart+" 등록종료일="+sRegEnd+" 재직구분="+sRetireYN`
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_list` (35 cols)

| Column | Type | Size |
|---|---|---|
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 팀 | STRING | 10 |
| 팀명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 연령대 | STRING | 10 |
| 입사년차 | STRING | 20 |
| 위촉차월 | STRING | 20 |
| 협회등록일자 | STRING | 20 |
| 영업유무 | STRING | 10 |
| 재적 | INT | 11 |
| 특별위촉재적 | INT | 11 |
| 보증보험 | INT | 11 |
| 보증보험_금액 | BIGDECIMAL | 20 |
| 어음공증 | INT | 11 |
| 어음공증_금액 | BIGDECIMAL | 20 |
| 근저당설정 | INT | 11 |
| 근저당설정_금액 | BIGDECIMAL | 20 |
| 질권설정 | INT | 11 |
| 질권설정_금액 | BIGDECIMAL | 20 |
| 현금예치 | INT | 11 |
| 현금예치_금액 | BIGDECIMAL | 20 |
| 기타 | INT | 11 |
| 기타_금액 | BIGDECIMAL | 20 |
| FP입보현황계 | INT | 11 |
| FP입보현황계_금액 | BIGDECIMAL | 20 |
| 미입보 | STRING | 11 |
| 입보율 | BIGDECIMAL | 20 |
| 순서 | BIGDECIMAL | 20 |
| 레벨 | INT | 11 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (21)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_ynRetire`: 조회년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_06`: 15
- `sta_ynRetire03`: 조회기준
- `stc_14`: 15
- `stc_02`: 10
- `stc_01`: 15
- `sta_YYYY`: 입사년차
- `stc_03`: 15
- `sta_ynRetire00`: 협회등록일
- `stc_05`: 15
- `stc_00`: 10
- `st_STitle`: 조회건수
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10

### Input Controls (3)
- **Combo** (1): cbo_YYYY
- **Radio** (1): rdo_gbn
- **CheckBox** (1): CheckBox00

### Combo/Radio Options
- **cbo_YYYY** (Combo): A=- 전체 - | 1=1년차이내 | 2=2년차이내 | 3=3년차이내 | 4=4년차이내 | 5=5년차이내 | B=5년차이상
- **rdo_gbn** (Radio): 1=본부별 | 3=지점별 | 4=팀별 | 5=FP별

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지점 | 지점명 |  |
| 2 | 팀 | 팀명 |  |
| 3 | 사번 | 사원코드 |  |
| 4 | 성명 | 사원명 |  |
| 5 | 연령대 | 연령대 |  |
| 6 | 입사
 년차 | 입사년차 |  |
| 7 | 위촉
 차월 | 위촉차월 |  |
| 8 | 레벨 | 레벨 |  |
| 9 | 재적 | 재적 |  |
| 10 | FP입보내역 | FP입보현황계 |  |
| 10 | 계 | FP입보현황계 |  |
| 10 | 명 | FP입보현황계 |  |
| 11 | 금액 | FP입보현황계_금액 |  |
| 12 | 보증보험 | 보증보험 |  |
| 12 | 명 | 보증보험 |  |
| 13 | 금액 | 보증보험_금액 |  |
| 14 | 인보증 | 어음공증 |  |
| 14 | 명 | 어음공증 |  |
| 15 | 금액 | 어음공증_금액 |  |
| 16 | 질권(부동산) | 근저당설정 |  |
| 16 | 명 | 근저당설정 |  |
| 17 | 금액 | 근저당설정_금액 |  |
| 18 | 질권(보험) | 질권설정 |  |
| 18 | 명 | 질권설정 |  |
| 19 | 금액 | 질권설정_금액 |  |
| 20 | 질권(예금) | 현금예치 |  |
| 20 | 명 | 현금예치 |  |
| 21 | 금액 | 현금예치_금액 |  |
| 22 | 점포입보 | 기타 |  |
| 22 | 명 | 기타 |  |
| 23 | 금액 | 기타_금액 |  |
| 24 | 미입보 | 미입보 |  |
| 25 | 입보
 % | 입보율 | 0.00 |
|  | 소속 | 본부명 |  |
|  | 본부 | 본부명 |  |

### Buttons (6)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
