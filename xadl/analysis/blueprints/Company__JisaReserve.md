# Company\JisaReserve.xfdl

## API Calls (4)

**1. line 99** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: "=ds_output"

**2. line 139** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: "ds_input="

**3. line 171** — callback: `fn_afterSave`
- args: `"등록사원코드=" + gv_userId`
- inDatasets: ds_input="

**4. line 286** — callback: `fn_afterSearchOrg`
- inDatasets: ds_input=ds_inputOrg
- outDatasets: ds_org=ds_output

## DTOs (Datasets)

### `ds_input` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 조회구분 | STRING | 256 |
| 조회상세구분 | STRING | 256 |
| 점포코드 | string | 32 |
| 업적시작년월 | STRING | 256 |
| 업적종료년월 | STRING | 256 |

### `ds_inputOrg` (5 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 직할여부 | STRING | 1 |
| 지역 | STRING | 3 |
| 주소 | STRING | 100 |
| 기준년월 | STRING | 6 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |

### `ds_reserve` (29 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 지급차수 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 출금일자 | STRING | 256 |
| 총수수료 | STRING | 256 |
| 비례율 | STRING | 256 |
| 비례금액 | STRING | 256 |
| 자본적립율 | STRING | 256 |
| 자본적립금액 | STRING | 256 |
| 위험충당율 | STRING | 256 |
| 위험충당금액 | STRING | 256 |
| 위험충당율2 | STRING | 256 |
| 위험충당금액2 | STRING | 256 |
| 배출금액 | STRING | 256 |
| 세금율 | STRING | 256 |
| 세금 | STRING | 256 |
| 본사운영경비 | STRING | 256 |
| 전산운영비 | STRING | 256 |
| 지사경비 | STRING | 256 |
| 기타공제1 | STRING | 256 |
| 기타공제2 | STRING | 256 |
| 차입금이자율 | STRING | 256 |
| 차입금이자 | STRING | 256 |
| 보낸돈 | STRING | 256 |
| 적립금합계 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 은행명 | STRING | 256 |
| 예금주 | STRING | 256 |

### `ds_reserveAccu` (14 cols)

| Column | Type | Size |
|---|---|---|
| 본부명 | STRING | 256 |
| 점포명 | STRING | 256 |
| m1 | STRING | 256 |
| m2 | STRING | 256 |
| m3 | STRING | 256 |
| m4 | STRING | 256 |
| m5 | STRING | 256 |
| m6 | STRING | 256 |
| m7 | STRING | 256 |
| m8 | STRING | 256 |
| m9 | STRING | 256 |
| m10 | STRING | 256 |
| m11 | STRING | 256 |
| m12 | STRING | 256 |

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
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_appDate`: 업적년월
- `stc_10`: 15
- `stc_18`: 20
- `stc_02`: 15
- `stc_01`: 15
- `sta_schGubun`: 조회구분
- `stc_03`: 15
- `stc_04`: 15
- `sta_schGubun2`: 조회상세구분
- `stc_15`: 10
- `st_STitle`: 지사 원수사별 출금내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Radio** (2): rdo_schGubun, rdo_schGubun2

### Combo/Radio Options
- **rdo_schGubun** (Radio): 조회=조회 | 누적조회=누적조회 | 자동계산=자동계산
- **rdo_schGubun2** (Radio): 세로누적=세로누적 | 가로누적=가로누적

### Grid Columns

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 지사명 | 점포명 |  |
| 3 | 출금일자 | 출금일자 |  |
| 4 | 총수수료 | 총수수료 |  |
| 5 | 위험충당(I) | 위험충당율 | 0.00 |
| 5 | 비율(%) | 위험충당율 | 0.00 |
| 6 | 금액 | 위험충당금액 |  |
| 7 | 위험충당(II) | 위험충당율2 | 0.00 |
| 7 | 비율(%) | 위험충당율2 | 0.00 |
| 8 | 금액 | 위험충당금액2 |  |
| 9 | 적립금합계 | 적립금합계 |  |
| 10 | 계좌번호 | 계좌번호 |  |
| 11 | 은행명 | 은행명 |  |
| 12 | 예금주 | 예금주 |  |
|  | No |  |  |

**`grd_list2` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 | yyyy-MM |
| 2 | 지사명 | 점포명 |  |
| 3 | 출금일자 | 출금일자 |  |
| 4 | 총수수료 | 총수수료 |  |
| 5 | 자본적립(0.5%) | 자본적립율 | 0.00 |
| 5 | 비율(%) | 자본적립율 | 0.00 |
| 6 | 금액 | 자본적립금액 |  |
| 7 | 위험충당(I) | 위험충당율 | 0.00 |
| 7 | 비율(%) | 위험충당율 | 0.00 |
| 8 | 금액 | 위험충당금액 |  |
| 9 | 위험충당(II) | 위험충당율2 | 0.00 |
| 9 | 비율(%) | 위험충당율2 | 0.00 |
| 10 | 금액 | 위험충당금액2 |  |
| 11 | 적립금합계 | 적립금합계 |  |
| 12 | 계좌번호 | 계좌번호 |  |
| 13 | 은행명 | 은행명 |  |
| 14 | 예금주 | 예금주 |  |
|  | No |  |  |

**`grd_list3` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부명 | 본부명 |  |
| 2 | 지사명 | 점포명 |  |
| 3 | 1월 | m1 |  |
| 4 | 2월 | m2 |  |
| 5 | 3월 | m3 |  |
| 6 | 4월 | m4 |  |
| 7 | 5월 | m5 |  |
| 8 | 6월 | m6 |  |
| 9 | 7월 | m7 |  |
| 10 | 8월 | m8 |  |
| 11 | 9월 | m9 |  |
| 12 | 10월 | m10 |  |
| 13 | 11월 | m11 |  |
| 14 | 12월 | m12 |  |
|  | No |  |  |

### Buttons (9)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `!Base.isEmpty(aData[0].code)&&Base.isEmpty(aData[2].code)` → 조회할 지점을 선택하세요
