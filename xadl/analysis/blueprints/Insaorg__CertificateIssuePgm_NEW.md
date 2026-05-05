# Insaorg\CertificateIssuePgm_NEW.xfdl

## API Calls (7)

**1. line 210** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 242** — callback: `fn_afterSearch_report`
- args: `"증명서코드="+certificateCD+" 문서번호="+documentNum+" 주민번호="+juminNum`
- outDatasets: ds_report=ds_output2, ds_career=ds_output3

**3. line 255** — callback: `fn_certificateSearch2`
- args: `"구분=REPORT_INFO 시작년월="+sDateS+" 종료년월="+sDateE+" 사원코드="+empCode`
- outDatasets: ds_report2=ds_output

**4. line 287** — callback: `fn_afterSearch_report`
- args: `args`
- outDatasets: ds_report3=ds_output

**5. line 449** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**6. line 480** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**7. line 622** — callback: ``
- args: `구분=s1 구분2=s2`
- outDatasets: ds_syAuth=ds_output", ds_orgAuth=ds_output2

## DTOs (Datasets)

### `ds_Issuing` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_career` (5 cols)

| Column | Type | Size |
|---|---|---|
| 재직기간년월 | STRING | 200 |
| 재직기간년월_영문 | STRING | 200 |
| 발급사원소속 | STRING | 163 |
| 발급사원사업단 | STRING | 80 |
| 발급사원지점 | STRING | 80 |

### `ds_info` (2 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 30 |

### `ds_input` (7 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 10 |
| 시작일자 | STRING | 8 |
| 종료일자 | STRING | 8 |
| 증명서종류 | STRING | 10 |
| 발급대상사번 | STRING | 10 |
| 신청및승인상태 | STRING | 10 |
| 발행여부 | STRING | 10 |

### `ds_list` (31 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | BIGDECIMAL | 20 |
| 증명서종류 | STRING | 20 |
| 증명서명 | STRING | 40 |
| 문서번호 | STRING | 12 |
| 신청일자 | STRING | 8 |
| 신청자사번 | STRING | 10 |
| 신청자사원명 | STRING | 40 |
| 발급대상자소속 | STRING | 276 |
| 발급대상사번 | STRING | 10 |
| 발급대상성명 | STRING | 30 |
| 발급대상주민번호 | STRING | 13 |
| 발급대상직책 | STRING | 10 |
| 발급대상입사일자 | STRING | 8 |
| 발급대상주소 | STRING | 100 |
| 발급대상퇴사일자 | STRING | 8 |
| 발급용도 | STRING | 50 |
| 발급수신처 | STRING | 50 |
| 신청및승인상태 | STRING | 10 |
| 승인_담당사번 | STRING | 10 |
| 승인_담당사원명 | STRING | 40 |
| 승인일자 | STRING | 8 |
| 발행여부 | STRING | 1 |
| 발행일자 | DATETIME | 23 |
| 비고 | STRING | 50 |
| 삭제여부 | STRING | 1 |
| 삭제자사번 | STRING | 10 |
| 삭제자사원명 | STRING | 40 |
| 발급대상자사원구분 | STRING | 10 |
| 귀속시작년월 | STRING | 6 |
| 귀속종료년월 | STRING | 6 |
| 원천징수소득여부 | STRING | 1 |

### `ds_orgAuth` (3 cols)

| Column | Type | Size |
|---|---|---|
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `ds_report` (46 cols)

| Column | Type | Size |
|---|---|---|
| 발급대상사번 | STRING | 10 |
| 발급대상성명 | STRING | 30 |
| 발급대상성명_영문 | STRING | 60 |
| 발급대상주민번호 | STRING | 20 |
| 사업단명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 센터명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 협회지점번호 | STRING | 50 |
| 협회신고명 | STRING | 200 |
| 소속 | STRING | 163 |
| 소속영문명 | STRING | 80 |
| 직급 | STRING | 100 |
| 직급_영문명 | STRING | 165 |
| 입사일자 | STRING | 8 |
| 퇴직일자 | STRING | 8 |
| 재직기간년 | STRING | 8 |
| 재직기간월 | STRING | 8 |
| 재직기간년월 | STRING | 200 |
| 재직기간년월_영문 | STRING | 200 |
| 발급용도 | STRING | 50 |
| 제출처 | STRING | 50 |
| 사업자등록번호 | STRING | 50 |
| 법인명 | STRING | 50 |
| 법인명_영문 | STRING | 50 |
| 대표명 | STRING | 50 |
| 대표명_영문 | STRING | 50 |
| 소재지주소 | STRING | 100 |
| 소재지주소_영문 | STRING | 100 |
| 대표전화 | STRING | 50 |
| 대표전화_영문 | STRING | 50 |
| FAX | STRING | 50 |
| 도메인 | STRING | 100 |
| 담당자번호 | STRING | 15 |
| 현재_년월일 | STRING | 23 |
| 현재_년월일_영문 | STRING | 16 |
| 사고명 | STRING | 80 |
| 사고시작일 | STRING | 8 |
| 사고종료일 | STRING | 8 |
| 사고기간 | STRING | 51 |
| 제재사항 | STRING | 40 |
| 제재일자 | STRING | 8 |
| 비고 | STRING | 200 |
| 문서번호 | STRING | 20 |
| 생년월일 | STRING | 69 |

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

### `ds_state` (3 cols)

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 256 |
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_state00` (3 cols)

| Column | Type | Size |
|---|---|---|
| gbn | STRING | 256 |
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_syAuth` (5 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 권한분류 | STRING | 256 |
| 조직권한 | STRING | 256 |
| 조직권한레벨 | STRING | 256 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (27)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_date`: 신청일자
- `stc_03`: 15
- `stc_04`: 10
- `sta_FP`: 발급인
- `stc_05`: 15
- `sta_type`: 증명서종류
- `stc_01`: 15
- `sta_state`: 신청상태
- `stc_02`: 15
- `stc_07`: 15
- `sta_issue`: 발행여부
- `stc_06`: 15
- `stc_08`: 15
- `stc_10`: 15
- `stc_11`: 20
- `stc_12`: 20
- `stc_40`: 15
- `stc_23`: 5
- `st_STitle`: 증명서 신청 및 발행 내역
- `stc_00`: 3
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `Static00`: ※ 본인 원천징수영수증은 My메가 > 마이페이지 > FC소득신고출력 메뉴에서 귀속년월기준 조회 후 출력 가능합니다.

### Input Controls (5)
- **Edit** (2): edt_FPnm, edt_FPcd
- **Combo** (3): cbo_type, cbo_state, cbo_issue

### Combo/Radio Options
- **cbo_issue** (Combo): - 전체 - | F=미발행 | T=기발행

### UI ↔ Dataset Bindings (2)
- `div_search.edt_FPcd.value` ↔ `ds_info.사원코드`
- `div_search.edt_FPnm.value` ↔ `ds_info.사원명`

### Grid Columns

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 문서번호 | 문서번호 |  |
| 2 | 증명서종류 | 증명서종류 |  |
| 3 | 발급 대상자 | 발급대상자소속 |  |
| 3 | 소속 | 발급대상자소속 |  |
| 4 | 사원코드 | 발급대상사번 |  |
| 5 | 사원명 | 발급대상성명 |  |
| 6 | 주민번호 | 발급대상주민번호 | ######-{#######} |
| 7 | 직책 | 발급대상직책 |  |
| 8 | 입사일자 | 발급대상입사일자 |  |
| 9 | 퇴사일자 | 발급대상퇴사일자 |  |
| 10 | 주소 | 발급대상주소 |  |
| 11 | 발급용도 | 발급용도 |  |
| 12 | 제출처 | 발급수신처 |  |
| 13 | 신청상태 | 신청및승인상태 |  |
| 14 | 비고 | 비고 |  |
| 15 | 승인자 | 본사승인자코드 |  |
| 15 | 사원코드 | 본사승인자코드 |  |
| 16 | 사원명 | 본사승인자명 |  |
| 17 | 확인일자 | 본사승인일자 |  |
| 18 | 신청자 | 신청자사번 |  |
| 18 | 사원번호 | 신청자사번 |  |
| 19 | 사원명 | 신청자명 |  |
|  | 신청일자 | 신청일자 |  |

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 문서번호 | 문서번호 |  |
| 2 | 발급 대상자 | 발급대상자소속 |  |
| 2 | 소속 | 발급대상자소속 |  |
| 3 | 사원코드 | 발급대상사번 |  |
| 4 | 사원명 | 발급대상성명 |  |
| 6 | 주민번호 | 발급대상주민번호 | ######-{#######} |
| 7 | 직급 | 발급대상직책 |  |
| 8 | 입사일자 | 발급대상입사일자 |  |
| 9 | 퇴사일자 | 발급대상퇴사일자 |  |
| 10 | 사원구분 | 발급대상자사원구분 |  |
| 11 | 증명서종류 | 증명서종류 |  |
| 12 | 소득
 여부 | 원천징수소득여부 |  |
| 13 | 귀속년월 | 귀속시작년월 | yyyy-MM |
| 13 | From | 귀속시작년월 | yyyy-MM |
| 14 | To | 귀속종료년월 | yyyy-MM |
| 15 | 발급용도 | 발급용도 |  |
| 16 | 제출처 | 발급수신처 |  |
| 17 | 비고 | 비고 |  |
| 18 | 승인여부 | 신청및승인상태 |  |
| 19 | 출력 | 출력 |  |
| 20 | 승인자 | 승인_담당사번 |  |
| 20 | 사원코드 | 승인_담당사번 |  |
| 21 | 사원명 | 승인_담당사원명 |  |
| 22 | 승인일자 | 승인일자 |  |
| 23 | 신청자 | 신청자사번 |  |
| 23 | 사원코드 | 신청자사번 |  |
| 24 | 사원명 | 신청자사원명 |  |
| 25 | 발행
 여부 | 발행여부 |  |
| 26 | 발행일자 | 발행일자 |  |
| 27 | 재출력
 승인 | (expr) |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (9)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **행추가** → `btn_01_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `!comValid.isValid(exGrid00)) return; var fRow = ds_list.findRowExpr("(comSys.tra` → 발급용도와 제출처는 필수 입력값 입니다.
