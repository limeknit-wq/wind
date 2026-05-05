# Insaorg\FpNewMember.xfdl

## API Calls (5)

**1. line 166** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output", ds_static=ds_output_static

**2. line 269** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input00
- outDatasets: ds_list=ds_output

**3. line 356** — callback: `fn_afterSaveSendSMS`
- inDatasets: ds_input=ds_input_sms:U

**4. line 415** — callback: `fn_afterSearch`
- args: `"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept`
- outDatasets: ds_list=ds_output

**5. line 463** — callback: `fn_afterSave`
- args: `GBN=J`
- inDatasets: ds_input=ds_master:U

## DTOs (Datasets)

### `ds_approve_his` (9 cols)

| Column | Type | Size |
|---|---|---|
| 신청일련번호 | STRING | 256 |
| 지점신청일 | STRING | 256 |
| 신청자 | STRING | 256 |
| 본부승인일 | STRING | 256 |
| 본부승인자 | STRING | 256 |
| 본사승인일 | STRING | 256 |
| 본사승인자 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |

### `ds_hGbn_excel` (2 cols)

| Column | Type | Size |
|---|---|---|
| 명칭 | STRING | 256 |
| 코드 | STRING | 256 |

### `ds_input` (15 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 조회시작일 | STRING | 256 |
| 조회종료일 | STRING | 256 |
| 직상점포 | STRING | 256 |
| 승인상태 | STRING | 256 |
| 멘토_사원코드 | STRING | 256 |
| 입사자_사원코드 | STRING | 256 |
| 위촉예정일 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 조회구분 | STRING | 256 |
| 사업단_진행상태 | STRING | 256 |
| 본사_진행상태 | STRING | 256 |
| 조회일자구분 | STRING | 256 |
| 본사승인제외여부 | STRING | 256 |

### `ds_input_sms` (3 cols)

| Column | Type | Size |
|---|---|---|
| 신청일자 | STRING | 256 |
| 일련번호 | STRING | 256 |
| 발송구분 | STRING | 256 |

### `ds_list` (58 cols)

| Column | Type | Size |
|---|---|---|
| 일련번호 | STRING | 256 |
| 신청일자 | STRING | 256 |
| 입사구분 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 경력 | STRING | 256 |
| 권한명 | STRING | 256 |
| 후보자 | STRING | 256 |
| 소개자 | STRING | 256 |
| 소개_사원코드 | STRING | 256 |
| 우편번호 | STRING | 256 |
| 주소 | STRING | 256 |
| 주소상세 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 이메일 | STRING | 256 |
| 신용리스크 | STRING | 256 |
| 보증보험 | STRING | 256 |
| 보험사이동 | STRING | 256 |
| 보험업법위반 | STRING | 256 |
| 승인상태 | STRING | 256 |
| 미결사유 | STRING | 256 |
| 위촉제한 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 신청사원명 | STRING | 256 |
| 본사_진행상태 | STRING | 256 |
| 본사_승인완료일 | STRING | 256 |
| 본사_미승인사유 | STRING | 256 |
| 사업단_진행상태 | STRING | 256 |
| 사업단_승인완료일 | STRING | 256 |
| 사업단_미승인사유 | STRING | 256 |
| 위촉서류 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 생보협회_신청여부 | STRING | 256 |
| 생보협회_자격 | STRING | 256 |
| 생보협회_등록일자 | STRING | 256 |
| 생보협회_경력여부 | STRING | 256 |
| 생보협회_보험사 | STRING | 256 |
| 손보협회_신청여부 | STRING | 256 |
| 손보협회_자격 | STRING | 256 |
| 손보협회_등록일자 | STRING | 256 |
| 손보협회_경력여부 | STRING | 256 |
| 손보협회_보험사 | STRING | 256 |
| 전자서명_완료여부 | STRING | 256 |
| 전자서명등록일시 | STRING | 256 |
| 전자서명문자발송여부 | STRING | 256 |
| 전자서명문자발송일시 | STRING | 256 |
| 위촉제한_여부 | STRING | 256 |
| 위촉제한_이적횟수초과 | STRING | 256 |
| 위촉제한_제재이력 | STRING | 256 |
| 위촉제한_보험사기 | STRING | 256 |
| 상벌사항_사고사항 | STRING | 256 |
| 상벌사항_유무 | STRING | 256 |
| 위촉제한_보증보험 | STRING | 256 |
| 위촉제한_이클린미제공 | STRING | 256 |

### `ds_static` (6 cols)

| Column | Type | Size |
|---|---|---|
| 신청 | STRING | 256 |
| 본사승인 | STRING | 256 |
| 본사반려 | STRING | 256 |
| 보완완료 | STRING | 256 |
| 거절 | STRING | 256 |
| 사업단승인 | STRING | 256 |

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

### Labels (27)
- `stc_00`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `stc_01`: 15
- `stc_40`: 15
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `stc_01`: 20
- `stc_03`: 15
- `sta_cdJobres00`: 신청일자
- `stc_05`: 15
- `stc_06`: 15
- `sta_cdJobres01`: 입사구분
- `sta_cdJobres02`: 승인상태
- `stc_02`: 15
- `stc_04`: 15
- `sta_recruitFP`: 사원
- `stc_07`: ※ 문자발송은 통신사 서버상태에 따라 최대 3시간까지 소요될 수 있습니다.
- `stc_03`: 15
- `Static00`: ▣ 위촉신청자 심사현황 ▶▶
- `Static01`: 신청
- `Static02`: 사업단 승인
- `Static03`: 본사 승인

### Input Controls (9)
- **Edit** (5): edt_sawon_cd, edt_sawon_nm, Edit00, Edit01, Edit02
- **Combo** (3): Combo00, Combo01, Combo02
- **CheckBox** (1): chk_bonsaYN

### Combo/Radio Options
- **Combo01** (Combo): -전체- | 0=신규 | 1=재위촉

### UI ↔ Dataset Bindings (3)
- `Edit00.value` ↔ `ds_static.신청`
- `Edit01.value` ↔ `ds_static.사업단승인`
- `Edit02.value` ↔ `ds_static.본사승인`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  후보자 기본정보 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 후보자명 | 사원명 |  |
| 7 | 지점 | 사원코드 |  |
| 8 | 주민번호 | 주민번호 |  |
| 9 | 직급 | 직급코드 |  |
| 10 | 재직구분 | 재직구분 |  |
| 11 | 문자발송 | 발송 |  |
| 11 | 전자서명 | 발송 |  |
| 12 | 발송여부 | 전자서명문자발송여부 |  |
| 13 | 발송일시 | 전자서명문자발송일시 |  |
| 14 | 필수첨부파일 | 발송 |  |
| 15 | 전자서명
 여부 | 전자서명_완료여부 |  |
| 16 | 전자서명
 완료일시 | 전자서명등록일시 |  |
| 17 | 위촉서류 |  |  |
| 17 | 확인 |  |  |
| 18 | 건수 | 위촉서류건수 |  |
| 19 | 위촉계약서
 발행 | 출력하기 |  |
| 20 | 위촉계약서
 추가처리 | 수기생성 |  |
| 21 | 위촉제한 | 위촉제한_여부 |  |
| 22 | 이적횟수
 초과 | 위촉제한_이적횟수초과 |  |
| 23 | 제재이력 | 위촉제한_제재이력 |  |
| 24 | 보험사기 | 위촉제한_보험사기 |  |
| 25 | 불완전판매 | 상벌사항_사고사항 |  |
| 26 | 수당환수 | 상벌사항_유무 |  |
| 27 | 보증보험 | 위촉제한_보증보험 |  |
| 28 | 이클린미제공 | 위촉제한_이클린미제공 |  |
| 29 | 사업단 승인 | 사업단_승인완료일 |  |
| 29 | 처리일자 | 사업단_승인완료일 |  |
| 30 | 승인결과 | 사업단_진행상태 |  |
| 31 | 미결사유 | 사업단_미승인사유 |  |
| 32 | 본사 승인 | 본사_승인완료일 |  |
| 32 | 처리일자 | 본사_승인완료일 |  |
| 33 | 승인결과 | 본사_진행상태 |  |
| 34 | 미결사유 | 본사_미승인사유 |  |
| 35 | 신청사원 | 신청사원명 |  |
|  | 신청일자 | 신청일자 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 |  후보자 기본정보 | 사업단명 |  |
| 1 | 사업단 | 사업단명 |  |
| 2 | 본부 | 본부명 |  |
| 3 | 지점 | 지점명 |  |
| 4 | 센터 | 센터명 |  |
| 5 | 팀 | 팀명 |  |
| 6 | 후보자명 | 사원명 |  |
| 7 | 사원코드 | 사원코드 |  |
| 8 | 주민번호 | 주민번호 |  |
| 9 | 핸드폰 | 휴대폰 |  |
| 10 | 우편번호 | 우편번호 |  |
| 11 | 주소 | 주소 |  |
| 12 | 직급 | 직급코드 |  |
| 13 | 재직구분 | 재직구분 |  |
| 14 | 후보자 생보협회신고사항 | 생보협회_신청여부 |  |
| 14 | 신청여부 | 생보협회_신청여부 |  |
| 15 | 자격 | 생보협회_자격 |  |
| 16 | 경력여부 | 생보협회_경력여부 |  |
| 17 | 보험사 | 생보협회_보험사 |  |
| 18 | 등록(예정)일 | 생보협회_등록일자 |  |
| 19 | 후보자 손보 협회신고사항 | 손보협회_신청여부 |  |
| 19 | 신청여부 | 손보협회_신청여부 |  |
| 20 | 자격 | 손보협회_자격 |  |
| 21 | 경력여부 | 손보협회_경력여부 |  |
| 22 | 보험사 | 손보협회_보험사 |  |
| 23 | 등록(예정)일 | 손보협회_등록일자 |  |
| 24 | 위촉제한 | 위촉제한_여부 |  |
| 25 | 이적횟수초과 | 위촉제한_이적횟수초과 |  |
| 26 | 제재이력 | 위촉제한_제재이력 |  |
| 27 | 보험사기 | 위촉제한_보험사기 |  |
| 28 | 불완전판매 | 상벌사항_사고사항 |  |
| 29 | 수당환수 | 상벌사항_유무 |  |
| 30 | 보증보험 | 위촉제한_보증보험 |  |
| 31 | 이클린미제공 | 위촉제한_이클린미제공 |  |
| 32 | 사업단 승인 | 사업단_승인완료일 |  |
| 32 | 처리일자 | 사업단_승인완료일 |  |
| 33 | 승인결과 | 사업단_진행상태 |  |
| 34 | 미결사유 | 사업단_미승인사유 |  |
| 35 | 본사 승인 | 본사_승인완료일 |  |
| 35 | 처리일자 | 본사_승인완료일 |  |
| 36 | 승인결과 | 본사_진행상태 |  |
| 37 | 미결사유 | 본사_미승인사유 |  |
| 38 | 신청사원 | 신청사원명 |  |
|  | 신청일자 | 신청일자 |  |

### Buttons (9)
- `btn_02`: **행삭제** → `btn_02_onclick`
- `btn_01`: **후보자 등록** → `btn_01_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
