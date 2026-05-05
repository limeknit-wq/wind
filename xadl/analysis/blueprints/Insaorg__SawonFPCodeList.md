# Insaorg\SawonFPCodeList.xfdl

## API Calls (1)

**1. line 104** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

## DTOs (Datasets)

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 코드구분 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 위해촉구분 | STRING | 256 |
| 위촉시작일자 | STRING | 256 |
| 위촉종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 일자구분 | STRING | 256 |
| 사용인코드 | STRING | 256 |

### `ds_list` (95 cols)

| Column | Type | Size |
|---|---|---|
| NM_BUSINESS | STRING | 256 |
| CD_BUSINESS | STRING | 256 |
| NM_REGION | STRING | 256 |
| CD_REGION | STRING | 256 |
| NM_DIVISION | STRING | 256 |
| CD_DIVISION | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_TEAM | STRING | 256 |
| CD_TEAM | STRING | 256 |
| NO_EMP | STRING | 256 |
| NM_KORNAME | STRING | 256 |
| 주민번호 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| CD_JOBRES | STRING | 256 |
| NM_JOBRES | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 대표원수사명 | STRING | 256 |
| 대표원수사명_손보 | STRING | 256 |
| ISR101_CODE | STRING | 256 |
| ISR101_DATE | STRING | 256 |
| ISR102_CODE | STRING | 256 |
| ISR102_DATE | STRING | 256 |
| ISR103_CODE | STRING | 256 |
| ISR103_DATE | STRING | 256 |
| ISR104_CODE | STRING | 256 |
| ISR104_DATE | STRING | 256 |
| ISR105_CODE | STRING | 256 |
| ISR105_DATE | STRING | 256 |
| ISR106_CODE | STRING | 256 |
| ISR106_DATE | STRING | 256 |
| ISR107_CODE | STRING | 256 |
| ISR107_DATE | STRING | 256 |
| ISR108_CODE | STRING | 256 |
| ISR108_DATE | STRING | 256 |
| ISR109_CODE | STRING | 256 |
| ISR109_DATE | STRING | 256 |
| ISR110_CODE | STRING | 256 |
| ISR110_DATE | STRING | 256 |
| ISR111_CODE | STRING | 256 |
| ISR111_DATE | STRING | 256 |
| ISR112_CODE | STRING | 256 |
| ISR112_DATE | STRING | 256 |
| ISR113_CODE | STRING | 256 |
| ISR113_DATE | STRING | 256 |
| ISR114_CODE | STRING | 256 |
| ISR114_DATE | STRING | 256 |
| ISR115_CODE | STRING | 256 |
| ISR115_DATE | STRING | 256 |
| ISR116_CODE | STRING | 256 |
| ISR116_DATE | STRING | 256 |
| ISR117_CODE | STRING | 256 |
| ISR117_DATE | STRING | 256 |
| ISR118_CODE | STRING | 256 |
| ISR118_DATE | STRING | 256 |
| ISR119_CODE | STRING | 256 |
| ISR119_DATE | STRING | 256 |
| ISR120_CODE | STRING | 256 |
| ISR120_DATE | STRING | 256 |
| ISR121_CODE | STRING | 256 |
| ISR121_DATE | STRING | 256 |
| ISR122_CODE | STRING | 256 |
| ISR122_DATE | STRING | 256 |
| ISR124_CODE | STRING | 256 |
| ISR124_DATE | STRING | 256 |
| ISR201_CODE | STRING | 256 |
| ISR201_DATE | STRING | 256 |
| ISR202_CODE | STRING | 256 |
| ISR202_DATE | STRING | 256 |
| ISR203_CODE | STRING | 256 |
| ISR203_DATE | STRING | 256 |
| ISR204_CODE | STRING | 256 |
| ISR204_DATE | STRING | 256 |
| ISR205_CODE | STRING | 256 |
| ISR205_DATE | STRING | 256 |
| ISR206_CODE | STRING | 256 |
| ISR206_DATE | STRING | 256 |
| ISR207_CODE | STRING | 256 |
| ISR207_DATE | STRING | 256 |
| ISR208_CODE | STRING | 256 |
| ISR208_DATE | STRING | 256 |
| ISR209_CODE | STRING | 256 |
| ISR209_DATE | STRING | 256 |
| ISR210_CODE | STRING | 256 |
| ISR210_DATE | STRING | 256 |
| ISR211_CODE | STRING | 256 |
| ISR211_DATE | STRING | 256 |
| ISR212_CODE | STRING | 256 |
| ISR212_DATE | STRING | 256 |
| 휴대폰 | STRING | 50 |
| 주소 | STRING | 500 |
| 현우편번호 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (20)
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_11`: 20
- `stc_01`: 15
- `sta_recruitFP`: 사원
- `sta_recruitFP00`: 위해촉구분
- `stc_04`: 5
- `stc_05`: 20
- `stc_06`: 15
- `sta_FP01`: 조직
- `sta_state`: 사용인코드
- `stc_02`: 15
- `sta_state00`: 코드구분
- `stc_03`: 15
- `st_STitle`: 사용인코드현황
- `stc_00`: 10

### Input Controls (5)
- **Edit** (3): edt_sawon_cd, edt_sawon_nm, edt_FPcd
- **Combo** (1): Combo00
- **Radio** (1): rdo_codeGbn

### Combo/Radio Options
- **Combo00** (Combo): - 전체 - | F=위촉 | T=해촉
- **rdo_codeGbn** (Radio): B=신코드(위촉코드) | A=구코드(해촉코드)

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | NM_REGION |  |
| 2 | 지점 | NM_DIVISION |  |
| 3 | 센터 | NM_BRANCH |  |
| 4 | 팀 | NM_TEAM |  |
| 5 | 사번 | NO_EMP |  |
| 6 | 성명 | NM_KORNAME |  |
| 7 | 직책 | NM_JOBRES |  |
| 8 | 재직 | 재직구분명 |  |
| 9 | 입사일 | 입사일자 |  |
| 10 | 위촉일 | 위촉일자 |  |
| 11 | 해촉일 | 해촉일자 |  |
| 12 | 퇴사일 | 퇴직일자 |  |
| 13 | 교보생명 | ISR101_CODE |  |
| 14 | 동양생명 | ISR103_CODE |  |
| 15 | 라이나생명 | ISR114_CODE |  |
| 16 | 메트라이프 | ISR112_CODE |  |
| 17 | 미래에셋생명 | ISR106_CODE |  |
| 18 | 삼성생명 | ISR108_CODE |  |
| 19 | (구)신한생명 | ISR111_CODE |  |
| 20 | 신한라이프 | ISR118_CODE |  |
| 21 | 처브라이프 | ISR120_CODE |  |
| 22 | 카디프생명 | ISR124_CODE |  |
| 23 | 푸르덴셜생명 | ISR121_CODE |  |
| 24 | 푸본현대생명 | ISR117_CODE |  |
| 25 | 한화생명 | ISR107_CODE |  |
| 26 | 휴먼라이프 | ISR125_CODE |  |
| 27 | 흥국생명 | ISR104_CODE |  |
| 28 | ABL생명 | ISR110_CODE |  |
| 29 | AIA생명 | ISR109_CODE |  |
| 30 | DB생명 | ISR102_CODE |  |
| 31 | iM라이프 | ISR113_CODE |  |
| 32 | KB생명 | ISR119_CODE |  |
| 33 | IBK연금 | ISR122_CODE |  |
| 34 | KDB생명 | ISR105_CODE |  |
| 35 | NH생명 | ISR116_CODE |  |
| 36 | 하나생명 | ISR126_CODE |  |
| 37 | 농협손보 | ISR212_CODE |  |
| 38 | 롯데손보 | ISR209_CODE |  |
| 39 | 메리츠화재 | ISR205_CODE |  |
| 40 | 삼성화재 | ISR210_CODE |  |
| 41 | 라이나손보 | ISR213_CODE |  |
| 42 | 한화손보 | ISR206_CODE |  |
| 43 | 현대해상 | ISR207_CODE |  |
| 44 | 흥국화재 | ISR208_CODE |  |
| 45 | AIG손보 | ISR204_CODE |  |
| 46 | DB손보 | ISR202_CODE |  |
| 47 | KB손보 | ISR201_CODE |  |
| 48 | MG손보 | ISR203_CODE |  |
| 49 | 하나손보 | ISR211_CODE |  |
|  | 사업단 | NM_BUSINESS |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
