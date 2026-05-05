# Company\CloseMaster_PAYConfirm.xfdl

## API Calls (5)

**1. line 65** — callback: ``
- args: `MOD=B`
- outDatasets: ds_insureCD=ds_output

**2. line 95** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**3. line 276** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**4. line 299** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**5. line 337** — callback: `fn_afterSave`
- args: `구분=i 조회년월=`
- inDatasets: ds_input_CMP=ds_closeAll:U

## DTOs (Datasets)

### `ds_input` (3 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 구분 | STRING | 20 |
| 점포코드 | STRING | 10 |
| 업적년월 | STRING | 6 |

### `ds_list` (75 cols)

| Column | Type | Size |
|---|---|---|
| 업적년월 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 주민번호 | STRING | 256 |
| 성별 | STRING | 256 |
| 직책 | STRING | 256 |
| 사원구분 | STRING | 256 |
| 입사일자 | STRING | 256 |
| 퇴직일자 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀명 | STRING | 256 |
| 직급코드 | STRING | 256 |
| 직급명 | STRING | 256 |
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |
| 조직권한코드 | STRING | 256 |
| 조직권한명 | STRING | 256 |
| 재직여부 | STRING | 256 |
| 재직구분명 | STRING | 256 |
| 퇴직여부 | STRING | 256 |
| 휴대폰 | STRING | 256 |
| 전화번호 | STRING | 256 |
| 주민등록지우편번호 | STRING | 256 |
| 주민등록지주소1 | STRING | 256 |
| 주민등록지주소2 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 수수료등급 | STRING | 256 |
| 자동차등급 | STRING | 256 |
| 일반등급 | STRING | 256 |
| 적립등급 | STRING | 256 |
| 유지등급 | STRING | 256 |
| 손보등급 | STRING | 256 |
| 손보유지등급 | STRING | 256 |
| 소속지점협회코드 | STRING | 256 |
| 생보사 | STRING | 256 |
| 생보사자격 | STRING | 256 |
| 손보사 | STRING | 256 |
| 손보사자격 | STRING | 256 |
| 제3보자격 | STRING | 256 |
| 변액자격 | STRING | 256 |
| 변액번호 | STRING | 256 |
| 변액일자 | STRING | 256 |
| 변액자격증종류 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 은행 | STRING | 256 |
| 예금주 | STRING | 256 |
| 계좌비고 | STRING | 256 |
| 협회등록상태 | STRING | 256 |
| 개명여부 | STRING | 256 |
| 개명전_사원명 | STRING | 256 |
| 소득구분_근로소득 | STRING | 256 |
| 소득구분_사업소득 | STRING | 256 |
| 소득구분_기타소득 | STRING | 256 |
| 소득구분_입력항목 | STRING | 256 |
| 생보협회경력여부 | STRING | 256 |
| 손보협회경력여부 | STRING | 256 |
| 생보협회등록일자 | STRING | 256 |
| 손보협회등록일자 | STRING | 256 |
| 생보협회말소일자 | STRING | 256 |
| 손보협회말소일자 | STRING | 256 |
| 생보자격구분 | STRING | 256 |
| 손보자격구분 | STRING | 256 |
| 생보협회보험사 | STRING | 256 |
| 손보협회보험사 | STRING | 256 |
| 생보교육이수여부 | STRING | 256 |
| 생보교육시작일자 | STRING | 256 |
| 생보교육종료일자 | STRING | 256 |
| 손보교육이수여부 | STRING | 256 |
| 손보교육시작일자 | STRING | 256 |
| 손보교육종료일자 | STRING | 256 |
| 등록사원코드 | STRING | 256 |
| 등록일자 | STRING | 256 |

## UI Components

### Labels (18)
- `stc_40`: 15
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]
- `stc_15`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_03`: 5
- `stc_01`: 15
- `stc_02`: 15
- `sta_ynRetire01`: 마감년월
- `stc_05`: 15
- `stc_16`: 15
- `stc_27`: 15
- `stc_04`: 20
- `stc_21`: 15
- `sta_FP`: 추가대상추출 기준년월

### Grid Columns

**`grd_payList` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원코드 | 사원코드 |  |
| 2 | 사원명 | 사원명 |  |
| 3 | 주민번호 | 주민번호 |  |
| 4 | 직책 | 직책 |  |
| 5 | 사원구분 | 사원구분 |  |
| 6 | 입사일자 | 입사일자 |  |
| 7 | 퇴직일자 | 퇴직일자 |  |
| 8 | 사업단명 | 사업단명 |  |
| 9 | 본부명 | 본부명 |  |
| 10 | 지점명 | 지점명 |  |
| 11 | 센터명 | 센터명 |  |
| 12 | 팀명 | 팀명 |  |
| 13 | 직급명 | 직급명 |  |
| 14 | 권한명 | 권한명 |  |
| 15 | 조직권한명 | 조직권한명 |  |
| 16 | 재직여부 | 재직여부 |  |
| 17 | 재직구분명 | 재직구분명 |  |
| 18 | 퇴직여부 | 퇴직여부 |  |
| 19 | 휴대폰 | 휴대폰 |  |
| 20 | 전화번호 | 전화번호 |  |
| 21 | 주민등록지우편번호 | 주민등록지우편번호 |  |
| 22 | 주민등록지주소1 | 주민등록지주소1 |  |
| 23 | 주민등록지주소2 | 주민등록지주소2 |  |
| 24 | 협회고유번호 | 협회고유번호 |  |
| 25 | 소속지점협회코드 | 소속지점협회코드 |  |
| 26 | 생보사 | 생보사 |  |
| 27 | 생보사자격 | 생보사자격 |  |
| 28 | 손보사 | 손보사 |  |
| 29 | 손보사자격 | 손보사자격 |  |
| 30 | 제3보자격 | 제3보자격 |  |
| 31 | 변액자격 | 변액자격 |  |
| 32 | 변액번호 | 변액번호 |  |
| 33 | 변액일자 | 변액일자 |  |
| 34 | 변액자격증종류 | 변액자격증종류 |  |
| 35 | 계좌번호 | 계좌번호 |  |
| 36 | 은행 | 은행 |  |
| 37 | 예금주 | 예금주 |  |
| 38 | 계좌비고 | 계좌비고 |  |
| 39 | 협회등록상태 | 협회등록상태 |  |
| 40 | 개명여부 | 개명여부 |  |
| 41 | 개명전_사원명 | 개명전_사원명 |  |
| 42 | 생보협회경력여부 | 생보협회경력여부 |  |
| 43 | 손보협회경력여부 | 손보협회경력여부 |  |
| 44 | 생보협회등록일자 | 생보협회등록일자 |  |
| 45 | 손보협회등록일자 | 손보협회등록일자 |  |
| 46 | 생보협회말소일자 | 생보협회말소일자 |  |
| 47 | 손보협회말소일자 | 손보협회말소일자 |  |
| 48 | 생보자격구분 | 생보자격구분 |  |
| 49 | 손보자격구분 | 손보자격구분 |  |
| 50 | 생보협회보험사 | 생보협회보험사 |  |
| 51 | 손보협회보험사 | 손보협회보험사 |  |
| 52 | 생보교육이수여부 | 생보교육이수여부 |  |
| 53 | 생보교육시작일자 | 생보교육시작일자 |  |
| 54 | 생보교육종료일자 | 생보교육종료일자 |  |
| 55 | 손보교육이수여부 | 손보교육이수여부 |  |
| 56 | 손보교육시작일자 | 손보교육시작일자 |  |
| 57 | 손보교육종료일자 | 손보교육종료일자 |  |
| 58 | 등록사원코드 | 등록사원코드 |  |
| 59 | 등록일자 | 등록일자 |  |
|  | 업적년월 | 업적년월 |  |

### Buttons (11)
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `Button03`: **CSV** → `div_search_Button03_onclick`
- `Button01`: **당월 신입사원 추가 지급대상자 추출** → `div_search_Button01_onclick`
- `Button02`: **인사마감조회** → `div_search_Button02_onclick`
- `Button04`: **지급대상자확정** → `div_search_Button04_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``
