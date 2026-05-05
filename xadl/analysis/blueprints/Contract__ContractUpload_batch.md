# Contract\ContractUpload_batch.xfdl

## API Calls (7)

**1. line 59** — callback: `fn_upload`
- outDatasets: ds_upload_num=ds_output

**2. line 77** — callback: `Tab01_fn_last_upload`
- args: `"업로드번호="+upload_num`
- inDatasets: ds_input=ds_list:A

**3. line 95** — callback: `fn_callback_upload`
- args: `"업로드번호="+upload_num+" 작업일자="+today`

**4. line 117** — callback: `fn_callback_upload`
- args: `"업로드번호="+upload_num+" 작업일자="+upload_date`

**5. line 146** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input_search
- outDatasets: ds_statistics=ds_output

**6. line 166** — callback: `fn_afterSearch_detail`
- args: `"업로드번호="+upload_num+" 작업일자="+work_date`
- outDatasets: ds_statistics_detail=ds_output

**7. line 185** — callback: `fn_after_reset`
- args: `"업로드번호="+upload_num+" 작업일자="+work_date`

## DTOs (Datasets)

### `ds_input_search` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 업로드시작일자 | STRING | 256 |
| 업로드종료일자 | STRING | 256 |
| 보험사코드 | STRING | 256 |

### `ds_input_upload` (3 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 업로드번호 | STRING | 256 |

### `ds_list` (24 cols)

| Column | Type | Size |
|---|---|---|
| 보험사코드 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 보험사상품코드 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 이차년환산 | STRING | 256 |
| 삼차년환산 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 최종회차 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 비고 | STRING | 256 |
| 이관여부 | STRING | 256 |
| 전출일 | STRING | 256 |
| 전입일 | STRING | 256 |

### `ds_statistics` (4 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 업로드번호 | STRING | 256 |
| 계약반영 | STRING | 256 |
| 처리건수 | STRING | 256 |

### `ds_statistics_detail` (23 cols)

| Column | Type | Size |
|---|---|---|
| 작업일자 | STRING | 256 |
| 업로드번호 | STRING | 256 |
| 계약반영여부 | STRING | 256 |
| 보험사 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 계약일자 | STRING | 256 |
| 계약자 | STRING | 256 |
| 피보험자 | STRING | 256 |
| 상품명 | STRING | 256 |
| 납입보험료 | STRING | 256 |
| 납입방법 | STRING | 256 |
| 납입기간 | STRING | 256 |
| 수금방법 | STRING | 256 |
| 최종회차 | STRING | 256 |
| 최종월도 | STRING | 256 |
| 최종납입일 | STRING | 256 |
| 이체일자 | STRING | 256 |
| 소멸일자 | STRING | 256 |
| 생년월일 | STRING | 256 |
| 비고 | STRING | 256 |
| 환산보험료 | STRING | 256 |
| 이차년환산 | STRING | 256 |
| 삼차년환산 | STRING | 256 |

### `ds_upload_num` (2 cols)

| Column | Type | Size |
|---|---|---|
| rtnNum | STRING | 256 |
| 작업일자 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (17)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_05`: ※ 해당 컬럼에 '공란' 으로 업로드 되면 값이 공백으로 바뀝니다.
- `stc_01`: 15
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `sta_ynRetire01`: 업로드일자
- `sta_conGubun01`: 보험사
- `stc_08`: 15
- `stc_00`: 10
- `st_STitle`: 작업내용
- `stc_15`: 10
- `st_STitle00`: 처리 상세
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_gridListCnt00`: [총 <b v='true'>0</b> 건]

### Input Controls (2)
- **Combo** (1): cbo_insure
- **Radio** (1): rdo_insureGbn

### Combo/Radio Options
- **rdo_insureGbn** (Radio): 전체 | L=생보 | N=손보

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 증권번호 | 업로드번호 |  |
| 1 | 업로드번호 | 업로드번호 |  |
| 2 | 계약일자 | 계약반영여부 |  |
| 2 | 계약반영여부 | 계약반영여부 |  |
| 3 | 계약자 | 보험사 |  |
| 3 | 계약정보 | 보험사 |  |
| 3 | 보험사명 | 보험사 |  |
| 4 | 피보험자 | 증권번호 |  |
| 4 | 증권번호 | 증권번호 |  |
| 5 | 보험사상품코드 | 계약일자 |  |
| 5 | 계약일자 | 계약일자 |  |
| 6 | 상품명 | 계약자 |  |
| 6 | 계약자 | 계약자 |  |
| 7 | 납입보험료 | 피보험자 |  |
| 7 | 피보험자 | 피보험자 |  |
| 8 | 환산보험료 | 상품명 |  |
| 8 | 상품명 | 상품명 |  |
| 9 | 2차년환산 | 납입보험료 |  |
| 9 | 납입보험료 | 납입보험료 |  |
| 10 | 3차년환산 | 납입방법 |  |
| 10 | 납입방법 | 납입방법 |  |
| 11 | 납입방법 | 납입기간 |  |
| 11 | 납입기간 | 납입기간 |  |
| 12 | 납입기간 | 수금방법 |  |
| 12 | 수금방법 | 수금방법 |  |
| 13 | 수금방법 | 최종회차 |  |
| 13 | 최종회차 | 최종회차 |  |
| 14 | 최종회차 | 최종월도 |  |
| 14 | 최종월도 | 최종월도 |  |
| 15 | 최종월도 | 최종납입일 |  |
| 15 | 최종납입일 | 최종납입일 |  |
| 16 | 최종납입일 | 이체일자 |  |
| 16 | 이체일자 | 이체일자 |  |
| 17 | 이체일자 | 소멸일자 |  |
| 17 | 소멸일자 | 소멸일자 |  |
| 18 | 소멸일자 | 생년월일 |  |
| 18 | 생년월일 | 생년월일 |  |
| 19 | 생년월일 | 비고 |  |
| 19 | 비고 | 비고 |  |
| 20 | 비고 | 비고 |  |
| 21 | 이관여부 | 이관여부 |  |
| 22 | 전출일 | 전출일 |  |
| 23 | 전입일 | 전입일 |  |
|  | 보험사 | 작업일자 |  |
|  | 업로드 작업 | 작업일자 |  |
|  | 작업일자 | 작업일자 |  |

**`grd_conLongList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업로드번호 | 업로드번호 |  |
| 2 | 업로드 처리 작업 | 계약반영 |  |
| 2 | 계약반영 | 계약반영 |  |
| 3 | 처리건수 | 처리건수 |  |
| 4 | DB반영 | DB반영 |  |
| 5 | 초기화 | 삭제->초기화 |  |
|  | 작업일자 | 작업일자 |  |

### Buttons (9)
- `btn_loadFile`: ** 파일 업로드** → `Tab00_tabpage1_div_search00_btn_loadFile_onclick`
- `btn_resetClick`: **업로드 초기화** → `Tab00_tabpage1_btn_resetClick_onclick`
- `btn_upload`: **업로드 저장** → `Tab00_tabpage1_btn_upload_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``
