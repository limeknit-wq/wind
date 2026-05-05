# Insaorg\NewFPCodeUpload.xfdl

## API Calls (4)

**1. line 73** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 134** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 237** — callback: ``
- args: `구분=F1`
- outDatasets: ds_org=ds_output

**4. line 254** — callback: ``
- outDatasets: ds_excel=ds_output_excel

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 명칭 | STRING | 256 |

### `ds_excel` (6 cols)

| Column | Type | Size |
|---|---|---|
| 주민번호 | STRING | 20 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 본부명 | STRING | 100 |
| 지사명 | STRING | 100 |
| 지점명 | STRING | 256 |

### `ds_excel_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_input` (2 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 업로드_등록일자 | STRING | 256 |

### `ds_list` (16 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 보험사명 | STRING | 256 |
| 대표코드여부 | STRING | 256 |
| 사용인코드 | STRING | 256 |
| 위촉일자 | STRING | 256 |
| 해촉일자 | STRING | 256 |
| 손보협회등록일 | STRING | 256 |
| 손보제3등록일 | STRING | 256 |
| 비고 | STRING | 256 |
| 검증 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 보험사코드 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_org` (2 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |

## UI Components

### Labels (14)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_04`: 10
- `stc_01`: 10
- `stc_02`: 20
- `sta_dept00`: 업로드 등록일자
- `stc_03`: 15
- `stc_00`: 3
- `stc_40`: 15
- `st_STitle`: 신규 FP코드 리스트
- `stc_23`: 5
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 보험사명 |  |  |
| 3 | 대표원수사여부(Y/N) |  |  |
| 4 | 사용인코드 | 교보생명사용인코드 |  |
| 5 | 위촉일자 | 교보생명위촉일자 |  |
| 6 | 해촉일자 |  |  |
| 7 | 손보협회등록일 |  |  |
| 8 | 손보제3등록일 |  |  |
| 9 | 비고 | 농협손보사용인코드 |  |
|  | 사원코드 | 주민번호 |  |

**`Grid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
|  | 보험사명 | NM_CODE |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 |  |  |  |
| 3 | 사용인 원수사 코드정보 | 보험사코드 |  |
| 3 | 보험사명 | 보험사코드 |  |
| 4 | 대표원수사 | 대표코드여부 |  |
| 5 | 사용인코드 | 사용인코드 |  |
| 6 | 위촉일자 | 위촉일자 |  |
| 7 | 해촉일자 | 해촉일자 |  |
| 8 | 손보협회등록일 | 손보협회등록일 |  |
| 9 | 손보제3등록일 | 손보제3등록일 |  |
| 10 | 비고 | 비고 |  |
| 11 | 소속정보 | 본부명 |  |
| 11 | 본부 | 본부명 |  |
| 12 | 지점 | 지점명 |  |
| 13 | 팀 | 팀명 |  |
| 14 | 보험사코드 | 보험사코드 |  |
|  | 사원정보 | 사원코드 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (10)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_ExcelUP`: **신규 FP코드 엑셀파일 업로드** → `btn_ExcelUP_onclick`
- `btn_ExcelFormDown`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[required]** `Base.isEmpty(sInsuCode)` → 보험사코드 미매칭건이 있습니다!, 확인하세요
