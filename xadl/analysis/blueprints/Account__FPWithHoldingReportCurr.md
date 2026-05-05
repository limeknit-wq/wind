# Account\FPWithHoldingReportCurr.xfdl

## API Calls (5)

**1. line 89** — callback: `fn_afterSearch`
- args: `"TABINDEX="+sTabGbn+" 시작년월="+sDataS+" 종료년월="+sDataE`
- inDatasets: ds_input=ds_input

**2. line 139** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**3. line 285** — callback: `fn_afterMagam`
- args: `"TAB_ID=tabpage4_magam 시작날짜="+sDataS+" 종료날짜="+sDataE`
- outDatasets: ds_chk_magam=ds_output_CMP

**4. line 346** — callback: ``
- outDatasets: ds_excel=ds_output_excel

**5. line 522** — callback: `fn_after_proc`
- args: `"업적년월="+sDate+" 점포코드="+sDeptCd`

## DTOs (Datasets)

### `ds_YN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 1 |
| 코드명 | STRING | 4 |

### `ds_chk_magam` (1 cols)

| Column | Type | Size |
|---|---|---|
| 마감여부 | STRING | 1 |

### `ds_excel` (6 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |
| 주민번호 | STRING | 13 |
| 점포코드 | STRING | 10 |
| 점포명 | STRING | 50 |
| DZ_CODE | STRING | 30 |

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 20 |
| 업적년월 | STRING | 12 |
| 사원명 | STRING | 30 |
| 업적년월종료 | STRING | 10 |

### `ds_list` (28 cols)

| Column | Type | Size |
|---|---|---|
| ACCYYMM | STRING | 256 |
| NM_REGISTER | STRING | 256 |
| NO_EMP | STRING | 256 |
| NM_EMP | STRING | 256 |
| NO_RES | STRING | 256 |
| RISKSUF_AMOUNT | FLOAT | 256 |
| TOTALAMT | BIGDECIMAL | 20 |
| CD_COMPANY | STRING | 256 |
| 지점명 | STRING | 256 |
| SEQNO | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지사 | STRING | 256 |
| 지사명 | STRING | 256 |
| CD_BRANCH | STRING | 256 |
| NM_BRANCH | STRING | 256 |
| 퇴직여부 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 직책 | STRING | 256 |
| 등록여부 | STRING | 256 |
| 협회최소한번등록여부 | STRING | 256 |
| FIX_AMOUNT | BIGDECIMAL | 20 |
| 소득세 | FLOAT | 256 |
| 지방소득세 | FLOAT | 256 |
| ETC_MEMO | STRING | 256 |
| DZ_CODE | STRING | 256 |
| DATACOUNT | STRING | 256 |
| 상이여부 | STRING | 1 |

### `ds_tab01` (24 cols)

| Column | Type | Size |
|---|---|---|
| CD_DEPT | STRING | 10 |
| 본부 | STRING | 10 |
| 본부명 | STRING | 50 |
| 지사 | STRING | 10 |
| 지사명 | STRING | 50 |
| 지점 | STRING | 10 |
| 지점명 | STRING | 50 |
| J_TCNT | BIGDECIMAL | 20 |
| J_GCNT | BIGDECIMAL | 20 |
| J_JCNT | BIGDECIMAL | 20 |
| J_MCNT | BIGDECIMAL | 20 |
| PAYT_AMT | BIGDECIMAL | 20 |
| NOTI_AMT | BIGDECIMAL | 20 |
| S_TCNT | BIGDECIMAL | 20 |
| S_GCNT | BIGDECIMAL | 20 |
| S_JCNT | BIGDECIMAL | 20 |
| S_MCNT | BIGDECIMAL | 20 |
| S_ECNT | BIGDECIMAL | 20 |
| S_TAMT | BIGDECIMAL | 20 |
| S_GAMT | BIGDECIMAL | 20 |
| S_JAMT | BIGDECIMAL | 20 |
| S_MAMT | BIGDECIMAL | 20 |
| S_EAMT | BIGDECIMAL | 20 |
| BIGO | STRING | 100 |

## UI Components

### Labels (17)
- `stc_35`: 10
- `stc_18`: 20
- `stc_01`: 15
- `sta_wonsusa`: 업적년월
- `stc_05`: 10
- `stc_00`: 15
- `sta_wonsusa00`: 조직
- `stc_02`: 15
- `stc_23`: 5
- `stc_03`: 15
- `sta_FP`: 사원이름
- `stc_23`: 5
- `st_STitle`: 신고자료내역
- `stc_40`: 15
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: 업적년월

### Input Controls (1)
- **Edit** (1): edt_FPnm

### Grid Columns

**`Grid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 지사코드 |  |  |
| 2 | 지점 |  |  |
| 3 | 사원번호 |  |  |
| 4 | 이름 |  |  |
| 5 | 주민번호 |  |  |
| 6 | 총계 |  |  |
|  | 업적년월 |  |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 업적년월 | 본부명 |  |
| 1 | 본부 | 본부명 |  |
| 2 | 신고요청 | 지사명 |  |
| 2 | 신고점포명 | 지사명 |  |
| 2 | 지사 | 지사명 |  |
| 3 | 원소속 | 지점명 |  |
| 3 | 코드 | 지점명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 명 | J_TCNT |  |
| 4 | 재적 | J_TCNT |  |
| 4 | 계 | J_TCNT |  |
| 5 | 인원 | J_GCNT |  |
| 5 | 관리자 | J_GCNT |  |
| 6 | 사원코드 | J_JCNT |  |
| 6 | FP | J_JCNT |  |
| 6 | 등록 | J_JCNT |  |
| 7 | 성명 | J_MCNT |  |
| 7 | 무등록 | J_MCNT |  |
| 8 | 직책 | PAYT_AMT |  |
| 8 | 수수료 | PAYT_AMT |  |
| 8 | 총액 | PAYT_AMT |  |
| 9 | 퇴직여부 | NOTI_AMT |  |
| 9 | 신고금액 | NOTI_AMT |  |
| 10 | 퇴직일자 | S_TCNT |  |
| 10 | 신고인원 | S_TCNT |  |
| 10 | 계 | S_TCNT |  |
| 11 | 과거협회등록 | S_GCNT |  |
| 11 | 관리자 | S_GCNT |  |
| 12 | 협회등록 | S_JCNT |  |
| 12 | FP | S_JCNT |  |
| 12 | 등록 | S_JCNT |  |
| 13 | 주민번호 | S_MCNT |  |
| 13 | 무등록 | S_MCNT |  |
| 14 | 더존코드 | S_ECNT |  |
| 14 | 기타 | S_ECNT |  |
| 15 | 위험충당금 | S_TAMT |  |
| 15 | 신고금액 | S_TAMT |  |
| 15 | 계 | S_TAMT |  |
| 16 | 총계 | S_GAMT |  |
| 16 | 관리자 | S_GAMT |  |
| 17 | 확정금액 | S_JAMT |  |
| 17 | FP | S_JAMT |  |
| 17 | 등록 | S_JAMT |  |
| 18 | 소득세 | S_MAMT |  |
| 18 | 무등록 | S_MAMT |  |
| 19 | 지방소득세 | S_EAMT |  |
| 19 | 기타 | S_EAMT |  |
| 20 | 비고(입력가능) | BIGO |  |
| 20 | 비고 | BIGO |  |
|  | No |  |  |
|  | No |  |  |

### Buttons (10)
- `btn_02`: **신고자료 엑셀 업로드** → `btn_ExcelUP_onclick`
- `btn_03`: **엑셀양식 다운로드** → `btn_ExcelFormDown_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_01`: **행삭제** → `btn_02_onclick`
- `btn_04`: **위험충당금 생성** → `btn_04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
