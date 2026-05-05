# Mypage\MypageWithholding.xfdl

## API Calls (5)

**1. line 154** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 179** — callback: `fn_certificateSearch2`
- args: `"구분=REPORT_INFO 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode`
- outDatasets: ds_report2=ds_output

**3. line 204** — callback: `fn_afterSearch_report`
- args: `"구분=REPORT_LIST 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode`
- outDatasets: ds_report3=ds_output

**4. line 292** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_record:U

**5. line 332** — callback: `fn_afterSave_1`
- inDatasets: ds_input=ds_list:U

## DTOs (Datasets)

### `ds_input` (6 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 시작년월 | STRING | 256 |
| 종료년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 구분 | STRING | 256 |

### `ds_list` (12 cols)

| Column | Type | Size |
|---|---|---|
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 소득귀속년월 | STRING | 256 |
| 지급년월 | STRING | 256 |
| 과표 | STRING | 256 |
| 소득세 | STRING | 256 |
| 주민세 | STRING | 256 |
| 세액계 | STRING | 256 |

### `ds_record` (22 cols)

| Column | Type | Size |
|---|---|---|
| 증명서종류 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 신청자사번 | STRING | 256 |
| 발급대상사번 | STRING | 256 |
| 발급대상성명 | STRING | 256 |
| 발급대상주민번호 | STRING | 256 |
| 발급대상직책 | STRING | 256 |
| 발급대상입사일자 | STRING | 256 |
| 발급대상주소 | STRING | 256 |
| 발급대상퇴사일자 | STRING | 256 |
| 발급용도 | STRING | 256 |
| 발급수신처 | STRING | 256 |
| 신청및승인상태 | STRING | 256 |
| 승인_담당사번 | STRING | 256 |
| 승인일자 | STRING | 256 |
| 발행여부 | STRING | 256 |
| 발행일자 | STRING | 256 |
| 비고 | STRING | 256 |
| 삭제여부 | STRING | 256 |
| 삭제자사번 | STRING | 256 |
| 귀속시작년월 | STRING | 256 |
| 귀속종료년월 | STRING | 256 |

### `ds_report2` (16 cols)

| Column | Type | Size |
|---|---|---|
| 귀속년도 | STRING | 9 |
| 사업자등록번호 | STRING | 20 |
| 법인명 | STRING | 100 |
| 대표명 | STRING | 100 |
| 사업자주민번호 | STRING | 1 |
| 사업자주소 | STRING | 600 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 122 |
| 사원주민번호 | STRING | 27 |
| 주소 | STRING | 200 |
| 상세주소 | STRING | 200 |
| 지급일자 | STRING | 20 |
| 외국인여부 | STRING | 1 |
| 원천징수영수증 | STRING | 1 |
| 보관용여부 | STRING | 1 |
| 현재_년월일 | STRING | 20 |

### `ds_report3` (15 cols)

| Column | Type | Size |
|---|---|---|
| 지급_년 | STRING | 8 |
| 지급_월 | STRING | 4 |
| 지급_일 | STRING | 4 |
| 귀속_년 | STRING | 8 |
| 귀속_월 | STRING | 4 |
| 지급총액 | BIGDECIMAL | 15 |
| 세율 | STRING | 5 |
| 소득세 | BIGDECIMAL | 15 |
| 지방소득세 | BIGDECIMAL | 15 |
| 세액계 | BIGDECIMAL | 15 |
| 사원명 | STRING | 100 |
| 지급일자 | STRING | 20 |
| 법인명 | STRING | 100 |
| 대표명 | STRING | 100 |
| 현재_년월일 | STRING | 21 |

## UI Components

### Labels (19)
- `stc_40`: 15
- `st_STitle`: 사업소득신고
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `sta_dept`: 귀속년월
- `stc_09`: 20
- `stc_00`: 15
- `stc_01`: 10
- `stc_05`: 20
- `stc_06`: 10
- `sta_sw`: 사원
- `stc_07`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_dept01`: 조직
- `stc_11`: 20
- `stc_12`: 10
- `stc_00`: 15
- `stc_15`: 5

### Input Controls (2)
- **Edit** (2): edt_SawonNm, edt_SawonCd

### UI ↔ Dataset Bindings (2)
- `div_search.edt_SawonNm.value` ↔ `ds_input.사원명`
- `div_search.edt_SawonCd.value` ↔ `ds_input.사원코드`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 센터(팀) | 센터명 |  |
| 4 | 팀 | 팀명 |  |
| 5 | 사원코드 | 사원코드 |  |
| 6 | 사원명 | 사원명 |  |
| 7 | 귀속년월 | 소득귀속년월 | yyyy-MM |
| 8 | 과표 | 과표 |  |
| 9 | 소득세 | 소득세 |  |
| 10 | 지방세 | 주민세 |  |
| 11 | 세액계 | 세액계 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (8)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_resPrint`: **사업소득원천징수영수증 출력** → `div_search_btn_resPrint_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
