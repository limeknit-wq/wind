# Insaorg\ResignationApplicationPgm.xfdl

## API Calls (5)

**1. line 193** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 217** — callback: `fn_afterSearch_DT`
- args: `"구분=S2 해촉일련번호="+choice`
- outDatasets: ds_detail=ds_output

**3. line 248** — callback: ``

**4. line 392** — callback: `fn_afterSave`
- inDatasets: ds_input=ds_list:U

**5. line 447** — callback: `fn_afterSave_DT`
- inDatasets: ds_input=ds_detail:A

## DTOs (Datasets)

### `ds_allYN` (2 cols)

| Column | Type | Size |
|---|---|---|
| 코드 | STRING | 256 |
| 코드명 | STRING | 256 |

### `ds_detail` (20 cols)

| Column | Type | Size |
|---|---|---|
| 해촉일련번호 | INT | 11 |
| 해촉사원코드 | STRING | 10 |
| 보험사코드 | STRING | 10 |
| 보험사명 | STRING | 40 |
| 사용인코드 | STRING | 30 |
| 위촉일자 | STRING | 8 |
| 해촉일자 | STRING | 8 |
| 수금이관_계약건수 | INT | 11 |
| 수금이관대상자_사원코드 | STRING | 10 |
| 수금이관대상자_사원명 | STRING | 40 |
| 수금이관대상자_사용인코드 | STRING | 50 |
| 본사_승인여부 | STRING | 1 |
| 사업단_승인여부 | STRING | 1 |
| 협회등록보험사 | STRING | 10 |
| 협회등록자격 | STRING | 10 |
| 변액자격 | STRING | 10 |
| 수금인변액자격 | STRING | 10 |
| 수금이관대상자_초기여부 | STRING | 256 |
| 전권이관여부 | STRING | 256 |
| 보험사별수금방법 | STRING | 60 |

### `ds_in_report` (5 cols)

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 해촉요청일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 처리상태 | STRING | 256 |

### `ds_input` (13 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 256 |
| 점포코드 | STRING | 256 |
| 해촉요청시작일자 | STRING | 256 |
| 해촉요청종료일자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 해촉일련번호 | STRING | 256 |
| 처리상태 | STRING | 256 |
| 조회일자구분 | STRING | 256 |
| 사원구분 | STRING | 256 |
| 사업단처리상태 | STRING | 256 |
| 본사처리상태 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 해촉구분 | STRING | 256 |

### `ds_list` (45 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 해촉일련번호 | INT | 11 |
| 채널명 | STRING | 80 |
| 본부명 | STRING | 80 |
| 지사명 | STRING | 80 |
| 지점명 | STRING | 80 |
| 팀명 | STRING | 80 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직급코드 | STRING | 10 |
| 직급명 | STRING | 100 |
| 해촉신청일 | STRING | 8 |
| 해촉요청일 | STRING | 8 |
| 최종해촉일 | STRING | 8 |
| 해촉사유 | STRING | 500 |
| 해촉서류_파일명 | STRING | 100 |
| 해촉서류_파일경로 | STRING | 200 |
| 생보수금사원코드 | STRING | 10 |
| 생보수금사원명 | STRING | 40 |
| 손보수금사원코드 | STRING | 10 |
| 손보수금사원명 | STRING | 40 |
| 사업단_처리상태 | STRING | 3 |
| 사업단_승인사원코드 | STRING | 10 |
| 사업단_처리사유 | STRING | 500 |
| 사업단_승인사원명 | STRING | 40 |
| 사업단_승인일자 | STRING | 8 |
| 본사_처리상태 | STRING | 3 |
| 본사_승인사원코드 | STRING | 10 |
| 본사_승인사원명 | STRING | 40 |
| 본사_승인일자 | STRING | 8 |
| 본사_처리사유 | STRING | 500 |
| 변액자격 | STRING | 10 |
| 계약건수 | BIGDECIMAL | 20 |
| 사원구분 | STRING | 10 |
| 직책코드 | STRING | 10 |
| 해촉구분 | STRING | 3 |
| 해촉상세구분 | STRING | 3 |
| 해촉신청서제출여부 | STRING | 1 |
| 내용증명제출여부 | STRING | 1 |
| 임직원원본여부 | STRING | 1 |
| 순서3 | BIGDECIMAL | 20 |
| 협회생보사말소일자 | STRING | 8 |
| 협회손보사말소일자 | STRING | 8 |
| 비고 | STRING | 500 |
| 신청사원명 | STRING | 256 |

### `ds_report` (28 cols)

| Column | Type | Size |
|---|---|---|
| 선택 | STRING | 1 |
| 해촉일련번호 | INT | 11 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 사용인코드 | STRING | 20 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| 직책 | STRING | 50 |
| 위촉일자 | STRING | 8 |
| 해촉사유 | STRING | 3 |
| 해촉신청일 | STRING | 8 |
| 해촉요청일 | STRING | 8 |
| 최종해촉일 | STRING | 8 |
| 처리상태 | STRING | 3 |
| 승인사원코드 | STRING | 10 |
| 해촉서류_파일명 | STRING | 100 |
| 해촉서류_파일경로 | STRING | 200 |
| 미환수금액 | BIGDECIMAL | 15 |
| MLK지사코드 | STRING | 50 |
| 생년월일 | STRING | 12 |
| 위촉차월수 | INT | 11 |
| Mentor사번 | STRING | 10 |
| Mentor명 | STRING | 40 |
| Mentor사용인코드 | STRING | 20 |
| 해촉사유명 | STRING | 40 |
| 비고 | STRING | 1 |
| 최저업적미달여부 | STRING | 1 |
| 현재_년월일 | STRING | 17 |

### `innerdataset` (6 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (41)
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_04`: 10
- `sta_FP`: 사원
- `stc_05`: 15
- `stc_02`: 15
- `stc_01`: 20
- `stc_03`: 15
- `stc_07`: 20
- `stc_10`: 5
- `sta_cdJobres00`: 사원구분
- `stc_11`: 15
- `stc_06`: 15
- `sta_cdJobres01`: 사업단처리상태
- `stc_08`: 15
- `stc_12`: 15
- `sta_cdJobres02`: 본사처리상태
- `stc_13`: 15
- `stc_14`: 15
- `sta_cdJobres03`: 협회고유번호
- `stc_15`: 15
- `stc_16`: 15
- `sta_cdJobres04`: 퇴사구분
- `stc_17`: 15
- `stc_40`: 15
- `stc_15`: 10
- `stc_16`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `stc_01`: 10
- `sta_gridListCnt2`: [총 <b v='true'>0</b> 건]
- `st_STitle00`: 퇴사자 보험사별 계약 목록
- `stc_02`: 15
- `stc_03`: 15
- `stc_04`: 10
- `stc_05`: 15
- `stc_06`: 15
- _... and 1 more_

### Input Controls (10)
- **Edit** (3): edt_SawonCd, edt_SawonNm, Edit00
- **Combo** (7): Combo01, Combo02, Combo04, Combo05, Combo00, Combo00, Combo01

### Combo/Radio Options
- **Combo01** (Combo): A=퇴사요청일 | B=퇴사신청일 | C=최종퇴사일

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | No | (expr) |  |
| 2 | 퇴사
 신청일 | 해촉신청일 |  |
| 3 | 퇴사
 구분 | 해촉구분 |  |
| 4 | 퇴사
 상세구분 | 해촉상세구분 |  |
| 5 | 사원정보 | 사업단명 |  |
| 5 | 사업단명 | 사업단명 |  |
| 6 | 본부명 | 본부명 |  |
| 7 | 지점명 | 지점명 |  |
| 8 | 사원코드 | 사원코드 |  |
| 9 | 사원명 | 사원명 |  |
| 10 | 사원
 구분 | 사원구분 |  |
| 11 | 직급 | 직책코드 |  |
| 12 | 퇴사
 요청일 | 해촉요청일 |  |
| 13 | 수금
 계약
 건수 | 계약건수 |  |
| 14 | 생보 수금이관자 | 생보수금사원코드 |  |
| 14 | 사원코드 | 생보수금사원코드 |  |
| 15 | 사원명 | 생보수금사원명 |  |
| 16 | 최종
 퇴사일 | 최종해촉일 |  |
| 17 | 사업단 승인 | 사업단_처리상태 |  |
| 17 | 처리상태 | 사업단_처리상태 |  |
| 18 | 일자 | 사업단_승인일자 |  |
| 19 | 본사 승인 | 본사_처리상태 |  |
| 19 | 처리상태 | 본사_처리상태 |  |
| 20 | 일자 | 본사_승인일자 |  |
| 21 | 신청사원 | 신청사원명 |  |
|  |  | 선택 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 설계사코드 | 사용인코드 |  |
| 2 | 위촉일자 | 위촉일자 |  |
| 3 | 해촉일자 | 해촉일자 |  |
| 4 | 협회등록
 보험사 | 협회등록보험사 |  |
| 5 | 협회등록
 자격 | 협회등록자격 |  |
| 6 | 변액
 자격 | 변액자격 |  |
| 7 | 계약건수 | 수금이관_계약건수 |  |
| 8 | 전권
 이관
 여부 | 전권이관여부 |  |
| 9 | 수금이관 대상자 | 수금이관대상자_사원코드 |  |
| 9 | 사원코드 | 수금이관대상자_사원코드 |  |
| 10 | 사원명 | 수금이관대상자_사원명 |  |
| 12 | 설계사코드 | 수금이관대상자_사용인코드 |  |
| 13 | 변액
 자격 | 수금인변액자격 |  |
| 14 | 보험사별 수금이관처리방법 | 보험사별수금방법 |  |
|  | 퇴사 대상 협약사 | 보험사명 |  |
|  | 보험사명 | 보험사명 |  |

**`exGrid02` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 퇴사
 신청일 | 해촉신청일 |  |
| 2 | 퇴사
 구분 | 해촉구분 |  |
| 3 | 퇴사
 상세구분 | 해촉상세구분 |  |
| 4 | 사원정보 | 사업단명 |  |
| 4 | 사업단명 | 사업단명 |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 지점명 | 지점명 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 사원
 구분 | 사원구분 |  |
| 10 | 직급 | 직책코드 |  |
| 11 | 퇴사
 요청일 | 해촉요청일 |  |
| 12 | 수금
 계약
 건수 | 계약건수 |  |
| 13 | 생보 수금이관자 | 생보수금사원코드 |  |
| 13 | 사원코드 | 생보수금사원코드 |  |
| 14 | 사원명 | 생보수금사원명 |  |
| 15 | 손보 수금이관자 | 손보수금사원코드 |  |
| 15 | 사원코드 | 손보수금사원코드 |  |
| 16 | 사원명 | 손보수금사원명 |  |
| 17 | 최종
 퇴사일 | 최종해촉일 |  |
| 18 | 사업단 승인 | 사업단_승인사원코드 |  |
| 18 | 사원코드 | 사업단_승인사원코드 |  |
| 19 | 사원명 | 사업단_승인사원명 |  |
| 20 | 처리상태 | 사업단_처리상태 |  |
| 21 | 일자 | 사업단_승인일자 |  |
| 22 | 본사 승인 | 본사_승인사원코드 |  |
| 22 | 사원코드 | 본사_승인사원코드 |  |
| 23 | 사원명 | 본사_승인사원명 |  |
| 24 | 처리상태 | 본사_처리상태 |  |
| 25 | 일자 | 본사_승인일자 |  |
|  | No | (expr) |  |

**`exGrid03` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 퇴사
 신청일 | 해촉신청일 |  |
| 2 | 퇴사
 구분 | 해촉구분 |  |
| 3 | 퇴사
 상세구분 | 해촉상세구분 |  |
| 4 | 사원정보 | 사업단명 |  |
| 4 | 사업단명 | 사업단명 |  |
| 5 | 본부명 | 본부명 |  |
| 6 | 지점명 | 지점명 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 사원명 | 사원명 |  |
| 9 | 사원
 구분 | 사원구분 |  |
| 10 | 직급 | 직책코드 |  |
| 11 | 퇴사
 요청일 | 해촉요청일 |  |
| 12 | 수금
 계약
 건수 | 계약건수 |  |
| 13 | 생보 수금이관자 | 생보수금사원코드 |  |
| 13 | 사원코드 | 생보수금사원코드 |  |
| 14 | 사원명 | 생보수금사원명 |  |
| 15 | 첨부파일명 | 해촉서류_파일명 |  |
| 16 | 최종
 퇴사일 | 최종해촉일 |  |
| 17 | 사업단 승인 | 해촉신청서제출여부 |  |
| 17 | 제출서류체크 | 해촉신청서제출여부 |  |
| 17 | 퇴사
 신청서 | 해촉신청서제출여부 |  |
| 18 | 내용
 증명 | 내용증명제출여부 |  |
| 19 | 임직원
 원본
 발송 | 임직원원본여부 |  |
| 20 | 사원코드 | 사업단_승인사원코드 |  |
| 21 | 사원명 | 사업단_승인사원명 |  |
| 22 | 처리상태 | 사업단_처리상태 |  |
| 23 | 일자 | 사업단_승인일자 |  |
| 24 | 본사 승인 | 본사_승인사원코드 |  |
| 24 | 사원코드 | 본사_승인사원코드 |  |
| 25 | 사원명 | 본사_승인사원명 |  |
| 26 | 처리상태 | 본사_처리상태 |  |
| 27 | 일자 | 본사_승인일자 |  |
|  | No | (expr) |  |

**`exGrid04` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 본부 | 본부명 |  |
| 2 | 지점 | 지점명 |  |
| 3 | 사원코드 | 해촉사원코드 |  |
| 4 | 사원명 | 해촉사원명 |  |
| 5 | 퇴사 대상 협약사 | 보험사명 |  |
| 5 | 보험사명 | 보험사명 |  |
| 6 | 설계사코드 | 사용인코드 |  |
| 7 | 위촉일자 | 위촉일자 |  |
| 8 | 해촉일자 | 해촉일자 |  |
| 9 | 협회등록
 보험사 | 협회등록보험사 |  |
| 10 | 협회등록
 자격 | 협회등록자격 |  |
| 11 | 변액
 자격 | 변액자격 |  |
| 12 | 계약건수 | 수금이관_계약건수 |  |
| 13 | 전권
 이관
 여부 | 전권이관여부 |  |
| 14 | 수금이관 대상자 | 수금이관대상자_사원코드 |  |
| 14 | 사원코드 | 수금이관대상자_사원코드 |  |
| 15 | 사원명 | 수금이관대상자_사원명 |  |
| 17 | 설계사코드 | 수금이관대상자_사용인코드 |  |
| 18 | 변액
 자격 | 수금인변액자격 |  |
| 19 | 보험사별 수금이관처리방법 | 보험사별수금방법 |  |
|  | 해촉사원 | 사업단명 |  |
|  | 사업단 | 사업단명 |  |

### Buttons (15)
- `btn_reset`: **...** → `div_search_btn_reset_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_04`: **저장** → `btn_04_onclick`
- `btn_03`: **엑셀** → `fn_excel`
- `btn_uploadExcel`: **예외처리(기타수수료) 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_01`: **퇴사사원 신청** → `btn_01_onclick`
- `btn_11`: **사업단 상태일괄변경** → `btn_state_onclick`
- `btn_12`: **본사 처리상태변경** → `btn_state_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `retVal > 0` → The date format is not.
