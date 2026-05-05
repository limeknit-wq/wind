# Pay\PayEtcBnsUploadPgm.xfdl

## API Calls (4)

**1. line 86** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 129** — callback: `fn_afterSave`

**3. line 193** — callback: `fn_afterSave`
- args: `args`

**4. line 381** — callback: `fn_afterAllDelete`
- inDatasets: ds_input=ds_input

## DTOs (Datasets)

### `ds_input` (4 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 지급년월 | STRING | 8 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 50 |
| 등록사원코드 | STRING | 10 |

### `ds_insure` (1 cols)

| Column | Type | Size |
|---|---|---|
| NM_CODE | STRING | 256 |

### `ds_list` (60 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 기타 | BIGDECIMAL | 20 |
| 수금수당 | BIGDECIMAL | 20 |
| 경상비 | BIGDECIMAL | 20 |
| FPTC | BIGDECIMAL | 20 |
| 교육수당 | BIGDECIMAL | 20 |
| KB손보시책 | BIGDECIMAL | 20 |
| 동부화재시책 | BIGDECIMAL | 20 |
| 삼성화재시책 | BIGDECIMAL | 20 |
| 현대해상시책 | BIGDECIMAL | 20 |
| 메리츠화재시책 | BIGDECIMAL | 20 |
| 한화손보시책 | BIGDECIMAL | 20 |
| Mentor_조직_육성_AA | BIGDECIMAL | 20 |
| 복리후생 | BIGDECIMAL | 20 |
| 강사료 | BIGDECIMAL | 20 |
| FP추천수당 | BIGDECIMAL | 20 |
| Acting_MP_정착지원금 | BIGDECIMAL | 20 |
| 교보생명시책 | BIGDECIMAL | 20 |
| 푸르덴셜생명시책 | BIGDECIMAL | 20 |
| 한화생명시책 | BIGDECIMAL | 20 |
| 동양생명시책 | BIGDECIMAL | 20 |
| 삼성생명시책 | BIGDECIMAL | 20 |
| 미래에셋시책 | BIGDECIMAL | 20 |
| 손보수당조정 | BIGDECIMAL | 20 |
| GB | BIGDECIMAL | 20 |
| TA | BIGDECIMAL | 20 |
| CM_Initial_Payment | BIGDECIMAL | 20 |
| CM_Acting_Bonus | BIGDECIMAL | 20 |
| CM_Override | BIGDECIMAL | 20 |
| CM_최저활동비 | BIGDECIMAL | 20 |
| Acting_MP_Referral_Bonus | BIGDECIMAL | 20 |
| MP자격수당 | BIGDECIMAL | 20 |
| Special_Subsidy | BIGDECIMAL | 20 |
| 팀정착지원금 | BIGDECIMAL | 20 |
| 대체계약환수 | BIGDECIMAL | 20 |
| 대체계약환수_유지커미션 | BIGDECIMAL | 20 |
| 리쿠르팅프로모션지점경진 | BIGDECIMAL | 20 |
| 신인성과프로모션 | BIGDECIMAL | 20 |
| 미환수상환액 | BIGDECIMAL | 20 |
| 수당지급보류 | BIGDECIMAL | 20 |
| 시책비_환수 | BIGDECIMAL | 20 |
| MP활동지원비 | BIGDECIMAL | 20 |
| Mentor자격수당 | BIGDECIMAL | 20 |
| MB_분할환수 | BIGDECIMAL | 20 |
| 정착지원수수료 | BIGDECIMAL | 20 |
| 부임여비 | BIGDECIMAL | 20 |
| Mentoring_Bonus추가지급 | BIGDECIMAL | 20 |
| FP추천수당_분할환수 | BIGDECIMAL | 20 |
| MP후보자_정착지원금 | BIGDECIMAL | 20 |
| Special_Subsidy_Plus | BIGDECIMAL | 20 |
| 본부장활동비 | BIGDECIMAL | 20 |
| 동행월납Promotion | BIGDECIMAL | 20 |
| MP_Override2 | BIGDECIMAL | 20 |
| PB2추가지급 | BIGDECIMAL | 20 |
| 일련번호 | BIGDECIMAL | 20 |
| 지급년월 | STRING | 6 |
| 사원명 | STRING | 50 |
| 등록자 | STRING | 10 |
| 등록자명 | STRING | 50 |
| 등록일자 | STRING | 50 |

## UI Components

### Labels (14)
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `sta_cdAuthority`: 지급년월
- `stc_02`: 15
- `sta_collectSw`: 사원
- `stc_03`: 15
- `stc_01`: 15
- `stc_40`: 10
- `st_STitle`: 예외처리[기타수수료] 내역
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_00`: 10
- `Static01`: ※ 등록사원 자료만 저장/삭제 가능 [관리자 승인/취소시 마감상태 자동 변경]
- `stc_01`: 10

### Input Controls (2)
- **Edit** (2): edt_sw_cd, edt_collectSw_nm

### UI ↔ Dataset Bindings (2)
- `div_search.edt_sw_cd.value` ↔ `ds_input.사원코드`
- `div_search.edt_collectSw_nm.value` ↔ `ds_input.사원명`

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 기타 | 기타 |  |
| 4 | 수금수당 | 수금수당 |  |
| 5 | 경상비 | 경상비 |  |
| 6 | FPTC | FPTC |  |
| 7 | 교육수당 | 교육수당 |  |
| 8 | KB손보
 시책 | KB손보시책 |  |
| 9 | 동부화재
 시책 | 동부화재시책 |  |
| 10 | 삼성화재
 시책 | 삼성화재시책 |  |
| 11 | 현대해상
 시책 | 현대해상시책 |  |
| 12 | 메리츠화재
 시책 | 메리츠화재시책 |  |
| 13 | 한화손보
 시책 | 한화손보시책 |  |
| 14 | Mentor
 조직육성AA | Mentor_조직_육성_AA |  |
| 15 | 복리후생 | 복리후생 |  |
| 16 | 강사료 | 강사료 |  |
| 17 | FP추천수당 | FP추천수당 |  |
| 18 | Acting MP
 정착지원금 | Acting_MP_정착지원금 |  |
| 19 | 교보생명
 시책 | 교보생명시책 |  |
| 20 | 푸르덴셜생명
 시책 | 푸르덴셜생명시책 |  |
| 21 | 한화생명
 시책 | 한화생명시책 |  |
| 22 | 동양생명
 시책 | 동양생명시책 |  |
| 23 | 삼성생명
 시책 | 삼성생명시책 |  |
| 24 | 미래에셋
 시책 | 미래에셋시책 |  |
| 25 | 손보수당
 조정 | 손보수당조정 |  |
| 26 | GB | GB |  |
| 27 | TA | TA |  |
| 28 | CM 
 Initial Payment | CM_Initial_Payment |  |
| 29 | CM
 Acting Bonus | CM_Acting_Bonus |  |
| 30 | CM
 Override | CM_Override |  |
| 31 | CM
 최저활동비 | CM_최저활동비 |  |
| 32 | Acting MP
 Referral Bonus | Acting_MP_Referral_Bonus |  |
| 33 | MP
 자격수당 | MP자격수당 |  |
| 34 | Special
 Subsidy | Special_Subsidy |  |
| 35 | 팀
 정착지원금 | 팀정착지원금 |  |
| 36 | 대체계약환수 | 대체계약환수 |  |
| 37 | 대체계약환수
 유지커미션 | 대체계약환수_유지커미션 |  |
| 38 | 리쿠르팅프로모션
 지점경진 | 리쿠르팅프로모션지점경진 |  |
| 39 | 신인성과
 프로모션 | 신인성과프로모션 |  |
| 40 | 미환수
 상환액 | 미환수상환액 |  |
| 41 | 수당지급보류 | 수당지급보류 |  |
| 42 | 시책비
 환수 | 시책비_환수 |  |
| 43 | MP
 활동지원비 | MP활동지원비 |  |
| 44 | Mentor
 자격수당 | Mentor자격수당 |  |
| 45 | MB
 분할환수 | MB_분할환수 |  |
| 46 | 정착지원
 수수료 | 정착지원수수료 |  |
| 47 | 부임여비 | 부임여비 |  |
| 48 | Mentoring Bonus
 추가지급 | Mentoring_Bonus추가지급 |  |
| 49 | FP추천수당
 분할환수 | FP추천수당_분할환수 |  |
| 50 | MP후보자
 정착지원금 | MP후보자_정착지원금 |  |
| 51 | Special
 Subsidy Plus | Special_Subsidy_Plus |  |
| 52 | 본부장
 활동비 | 본부장활동비 |  |
| 53 | 동행월납
 Promotion | 동행월납Promotion |  |
| 54 | MP 
 Override2 | MP_Override2 |  |
| 55 | PB2
 추가지급 | PB2추가지급 |  |
| 56 | 등록
 사원명 | 등록자명 |  |
| 57 | 등록
 일자 | 등록일자 |  |
|  | 지급년월 | 지급년월 |  |

**`exGrid_sample` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 기타 | 기타 |  |
| 2 | 수금수당 | 수금수당 |  |
| 3 | 경상비 | 경상비 |  |
| 4 | FPTC | FPTC |  |
| 5 | 교육수당 | 교육수당 |  |
| 6 | KB손보
 시책 | KB손보시책 |  |
| 7 | 동부화재
 시책 | 동부화재시책 |  |
| 8 | 삼성화재
 시책 | 삼성화재시책 |  |
| 9 | 현대해상
 시책 | 현대해상시책 |  |
| 10 | 메리츠화재
 시책 | 메리츠화재시책 |  |
| 11 | 한화손보
 시책 | 한화손보시책 |  |
| 12 | Mentor
 조직육성AA | Mentor_조직_육성_AA |  |
| 13 | 복리후생 | 복리후생 |  |
| 14 | 강사료 | 강사료 |  |
| 15 | FP추천수당 | FP추천수당 |  |
| 16 | Acting MP
 정착지원금 | Acting_MP_정착지원금 |  |
| 17 | 교보생명
 시책 | 교보생명시책 |  |
| 18 | 푸르덴셜생명
 시책 | 푸르덴셜생명시책 |  |
| 19 | 한화생명
 시책 | 한화생명시책 |  |
| 20 | 동양생명
 시책 | 동양생명시책 |  |
| 21 | 삼성생명
 시책 | 삼성생명시책 |  |
| 22 | 미래에셋
 시책 | 미래에셋시책 |  |
| 23 | 손보수당
 조정 | 손보수당조정 |  |
| 24 | GB | GB |  |
| 25 | TA | TA |  |
| 26 | CM 
 Initial Payment | CM_Initial_Payment |  |
| 27 | CM
 Acting Bonus | CM_Acting_Bonus |  |
| 28 | CM
 Override | CM_Override |  |
| 29 | CM
 최저활동비 | CM_최저활동비 |  |
| 30 | Acting MP
 Referral Bonus | Acting_MP_Referral_Bonus |  |
| 31 | MP
 자격수당 | MP자격수당 |  |
| 32 | Special
 Subsidy | Special_Subsidy |  |
| 33 | 팀
 정착지원금 | 팀정착지원금 |  |
| 34 | 대체계약환수 | 대체계약환수 |  |
| 35 | 대체계약환수
 유지커미션 | 대체계약환수_유지커미션 |  |
| 36 | 리쿠르팅프로모션
 지점경진 | 리쿠르팅프로모션지점경진 |  |
| 37 | 신인성과
 프로모션 | 신인성과프로모션 |  |
| 38 | 미환수
 상환액 | 미환수상환액 |  |
| 39 | 수당지급보류 | 수당지급보류 |  |
| 40 | 시책비
 환수 | 시책비_환수 |  |
| 41 | MP
 활동지원비 | MP활동지원비 |  |
| 42 | Mentor
 자격수당 | Mentor자격수당 |  |
| 43 | MB
 분할환수 | MB_분할환수 |  |
| 44 | 정착지원
 수수료 | 정착지원수수료 |  |
| 45 | 부임여비 | 부임여비 |  |
| 46 | Mentoring Bonus
 추가지급 | Mentoring_Bonus추가지급 |  |
| 47 | FP추천수당
 분할환수 | FP추천수당_분할환수 |  |
| 48 | MP후보자
 정착지원금 | MP후보자_정착지원금 |  |
| 49 | Special
 Subsidy Plus | Special_Subsidy_Plus |  |
| 50 | 본부장
 활동비 | 본부장활동비 |  |
| 51 | 동행월납
 Promotion |  |  |
| 52 | MP
 Override 2 |  |  |
| 53 | PB2
 추가지급 |  |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (14)
- `btn_initCollectSw`: **..** → `div_search_btn_initCollectSw_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `btn_uploadExcel`: **예외처리(기타수수료) 엑셀자료 업로드** → `btn_uploadExcel_onclick`
- `btn_downExcel`: **엑셀양식 다운로드** → `btn_downExcel_onclick`
- `btn_add`: **행추가** → `btn_add_onclick`
- `btn_del`: **행삭제** → `btn_del_onclick`
- `btn_allDel`: **일괄삭제** → `btn_allDel_onclick`
- `btn_01`: **관리자 승인** → `fn_confirm`
- `btn_02`: **관리자 취소** → `fn_confirm`

### Popups (1)
- `pdp_commonBtn`: url=``
