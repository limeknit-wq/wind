# Pay\JisaEtcDeduct.xfdl

## API Calls (7)

**1. line 119** — callback: `fn_afterSearch`
- inDatasets: ds_input_JED=ds_input
- outDatasets: "=ds_output_JED"

**2. line 159** — callback: `fn_afterSave`
- inDatasets: ds_input="

**3. line 323** — callback: `fn_afterSawonSearch`
- args: `"사원코드="+sNo_Emp+       
					 " 업적년월="+sInDate`
- outDatasets: ds_sawon_info=ds_output1

**4. line 393** — callback: `fn_afterExcel`
- args: `구분=G`
- outDatasets: ds_excel=ds_output

**5. line 646** — callback: `fn_afterObjSearch`
- inDatasets: ds_input=
- outDatasets: ds_obj=ds_output

**6. line 662** — callback: `fn_afterOrgAssoSearch`
- args: `"점포코드=" + sDeptCd`
- inDatasets: ds_input=
- outDatasets: ds_org=ds_output

**7. line 877** — callback: `fn_afterdel`
- args: `"업적년월="+sDate`

## DTOs (Datasets)

### `ds_Etc` (17 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 10 |
| 항목구분 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 적요 | STRING | 256 |
| 공제액 | BIGDECIMAL | 20 |
| 비고 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정일자 | STRING | 256 |
| 일련번호 | STRING | 256 |

### `ds_FireInsurance` (22 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 10 |
| 일련번호 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장사원명 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험료공제액 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_InsuredFile` (18 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 10 |
| 일련번호 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 구매사원코드 | STRING | 256 |
| 구매사원명 | STRING | 256 |
| 적요 | STRING | 256 |
| 적립금사용액 | STRING | 256 |
| 비고 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_MutualGoods` (21 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 10 |
| 일련번호 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 접수사원코드 | STRING | 256 |
| 접수사원명 | STRING | 256 |
| 받는사원코드 | STRING | 256 |
| 받는사원명 | STRING | 256 |
| 장소 | STRING | 256 |
| 상조용품금액 | FLOAT | 256 |
| 배송료 | FLOAT | 256 |
| 공제대상금액 | FLOAT | 256 |
| 등록사원코드 | STRING | 256 |
| 등록사원명 | STRING | 256 |
| 수정사원코드 | STRING | 256 |
| 수정사원명 | STRING | 256 |
| 등록일자 | STRING | 256 |
| 수정일자 | STRING | 256 |

### `ds_excel` (4 cols)

| Column | Type | Size |
|---|---|---|
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| TABINDEX | INT | 4 |
| 점포코드 | string | 10 |
| 항목 | STRING | 10 |
| 신청시작일자 | STRING | 8 |
| 신청종료일자 | STRING | 8 |
| 업적년월 | STRING | 10 |

### `ds_obj` (2 cols)

| Column | Type | Size |
|---|---|---|
| 공제항목코드 | STRING | 10 |
| 공제항목명 | STRING | 50 |

### `ds_org` (6 cols)

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회지점번호 | STRING | 256 |

### `ds_sawon_info` (21 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직책 | STRING | 100 |
| 직책코드 | STRING | 256 |
| 재직여부 | STRING | 20 |
| 퇴직일자 | STRING | 8 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀 | STRING | 256 |
| 팀명 | STRING | 256 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 256 |
| 소속조직명 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 협회신고일 | STRING | 256 |
| 협회지점번호 | STRING | 256 |

### `ds_tab1` (10 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 받는분사번 | STRING | 256 |
| 받는분사원명 | STRING | 256 |
| 접수자사번 | STRING | 256 |
| 접수사원명 | STRING | 256 |
| 장소 | STRING | 256 |
| 상조용품 | FLOAT | 256 |
| 배송료 | FLOAT | 256 |
| 공제대상금액 | FLOAT | 256 |

### `ds_tab2` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 주문일자 | STRING | 256 |
| 구매사원코드 | STRING | 256 |
| 구매사원명 | STRING | 256 |
| 적요 | STRING | 256 |
| 적립금사용액 | FLOAT | 256 |
| 비고 | STRING | 256 |

### `ds_tab3` (7 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장사원명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험료공제액 | FLOAT | 256 |
| 비고 | STRING | 256 |

### `ds_tab4` (8 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 항목 | STRING | 256 |
| 지점장코드 | STRING | 256 |
| 지점장사원명 | STRING | 256 |
| 증권번호 | STRING | 256 |
| 보험료공제액 | FLOAT | 256 |
| 비고 | STRING | 256 |

## UI Components

### Labels (26)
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
- `sta_schObj`: 항목
- `stc_01`: 15
- `stc_23`: 5
- `Static02`: 기타공제(상조용품) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `stc_40`: 15
- `Static02`: 기타공제(증권파일) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `Static02`: 기타공제(화재보험) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_40`: 15
- `Static02`: 기타공제(기타) 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (1)
- **Combo** (1): cbo_obj

### UI ↔ Dataset Bindings (1)
- `div_search.cbo_obj.value` ↔ `ds_input.항목`

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 신청일자 |  |  |
| 1 | 주문일자 |  |  |
| 1 | 업적년월 |  |  |
| 1 | 업적년월 |  |  |
| 2 | 받는분사번 |  |  |
| 2 | 구매사원코드 |  |  |
| 2 | 신청일자 |  |  |
| 2 | 신청일자 |  |  |
| 3 | 받는분사원명 |  |  |
| 3 | 구매사원명 |  |  |
| 3 | 지점장코드 |  |  |
| 3 | 항목 |  |  |
| 4 | 접수자사번 | 점포코드 |  |
| 4 | 적요 | 점포코드 |  |
| 4 | 지점장사원명 | 점포코드 |  |
| 4 | 지점코드 | 점포코드 |  |
| 5 | 접수사원명 | 점포명 |  |
| 5 | 적립금사용액 | 점포명 |  |
| 5 | 증권번호 | 점포명 |  |
| 5 | 지점명 | 점포명 |  |
| 6 | 장소 |  |  |
| 6 | 비고 |  |  |
| 6 | 보험료공제액 |  |  |
| 6 | 적요 |  |  |
| 7 | 상조용품 |  |  |
| 7 | 비고 |  |  |
| 7 | 금액 |  |  |
| 8 | 배송료 |  |  |
| 8 | 비고 |  |  |
| 9 | 공제대상금액 | 공제대상금액 |  |
|  | 업적년월 |  |  |
|  | 업적년월 |  |  |
|  | No |  |  |
|  | No |  |  |

**`grd_list` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 1 | 업적년월 | 업적년월 |  |
| 2 | 신청일자 | 신청일자 |  |
| 2 | 신청일자 | 신청일자 |  |
| 2 | 신청일자 | 신청일자 |  |
| 2 | 신청일자 | 신청일자 |  |
| 3 | 지사명 | 항목구분 |  |
| 3 | 지사명 | 항목구분 |  |
| 3 | 지사명 | 항목구분 |  |
| 3 | 항목 | 항목구분 |  |
| 4 | 지점명 | 지사명 |  |
| 4 | 지점명 | 지사명 |  |
| 4 | 지점명 | 지사명 |  |
| 4 | 지사명 | 지사명 |  |
| 5 | 받는사원코드 | 지점명 |  |
| 5 | 구매사원코드 | 지점명 |  |
| 5 | 지점장코드 | 지점명 |  |
| 5 | 지점명 | 지점명 |  |
| 6 | 받는사원명 |  |  |
| 6 | 구매사원명 |  |  |
| 6 | 지점장사원명 |  |  |
| 7 | 적요 | 적요 |  |
| 8 | 접수사원코드 | 공제액 | #,### |
| 8 | 적요 | 공제액 | #,### |
| 8 | 우편번호 | 공제액 | #,### |
| 8 | 금액 | 공제액 | #,### |
| 9 | 접수사원명 | 비고 |  |
| 9 | 적립금사용액 | 비고 |  |
| 9 | 주소 | 비고 |  |
| 9 | 전송건수 | 비고 |  |
| 10 | 비고 | 등록사원명 |  |
| 10 | 협회신고일 | 등록사원명 |  |
| 10 | 등록사원명 | 등록사원명 |  |
| 11 | 장소 | 협회지점번호 |  |
| 11 | 등록사원 | 협회지점번호 |  |
| 11 | 협회지점번호 | 협회지점번호 |  |
| 12 | 상조용품금액 | 증권번호 |  |
| 12 | 증권번호 | 증권번호 |  |
| 13 | 배송료 | 보험료공제액 | #,### |
| 13 | 보험료공제액 | 보험료공제액 | #,### |
| 14 | 공제대상금액 | 비고 |  |
| 14 | 비고 | 비고 |  |
| 15 | 등록사원 | 등록사원명 |  |
| 15 | 등록사원 | 등록사원명 |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |
|  | No |  |  |

### Buttons (18)
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_04`: **전체삭제** → `Tab00_tabpage3_btn_04_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `Button00`: **파일 업로드** → `Button00_onclick`
- `Button01`: **양식 다운로드** → `Button01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[required]** `Base.isEmpty(ds_sawon_info.getColumn(0,"지점")) \|\| Base.isEmpty(ds_sawon_info.getC` → 사원정보가 맞지 않습니다..!!, 확인후 다시 올려주세요!!
- **[range]** `ErrorCode > -1` → 삭제 오류발생, 전산실문의!
