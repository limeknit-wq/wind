# Insaorg\SawonListF.xfdl

## API Calls (2)

**1. line 161** — callback: `fn_afterSearch`
- inDatasets: ds_input=ds_input
- outDatasets: ds_list=ds_output

**2. line 198** — callback: `fn_aftersavehist`
- args: `"사원코드="+gv_userId+" 구분="+sGB`

## DTOs (Datasets)

### `ds_input` (10 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| 점포코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 직책코드 | STRING | 256 |
| 조회일자구분 | STRING | 256 |
| 시작일자 | STRING | 256 |
| 종료일자 | STRING | 256 |
| 재직구분 | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |
| 고유번호 | STRING | 256 |

### `ds_list` (62 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 20 |
| 입사일자 | STRING | 15 |
| 해촉일자 | STRING | 50 |
| 퇴직일자 | STRING | 50 |
| 직책명 | STRING | 50 |
| 재직구분 | STRING | 50 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 50 |
| 휴대폰 | STRING | 50 |
| 이메일 | STRING | 50 |
| 현주소우편번호 | STRING | 10 |
| 자택상세주소 | STRING | 256 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 팀명 | STRING | 256 |
| 협회지점명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 협회등록여부 | STRING | 256 |
| 은행명 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 예금주 | STRING | 50 |
| 생보협회자격 | STRING | 256 |
| 손보협회자격 | STRING | 256 |
| 생보협회경력여부 | STRING | 256 |
| 손보협회경력여부 | STRING | 256 |
| 생보협회등록일자 | STRING | 256 |
| 생보협회말소일자 | STRING | 256 |
| 손보협회등록일자 | STRING | 256 |
| 손보협회말소일자 | STRING | 256 |
| 생보자격명 | STRING | 256 |
| 손보자격명 | STRING | 256 |
| 생보협회보험사명 | STRING | 256 |
| 손보협회보험사명 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 위촉일구분 | STRING | 256 |
| 영업게시일 | STRING | 256 |
| 비고 | STRING | 256 |
| 사원구분 | STRING | 50 |
| 변액유무 | STRING | 256 |
| 변액일자 | STRING | 256 |
| 변액번호 | STRING | 256 |
| 변액자격증 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 보수교육일자 | STRING | 256 |
| 생보교육종료일자 | STRING | 256 |
| 손보교육시작일자 | STRING | 256 |
| 손보교육종료일자 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 손보협회보험사 | STRING | 256 |
| 생보협회보험사 | STRING | 256 |
| 유치사원명 | STRING | 256 |
| 유치사원코드 | STRING | 256 |
| 조직권한명 | STRING | 256 |
| 사원명_영문 | STRING | 256 |

### `ds_list_csv` (58 cols)

| Column | Type | Size |
|---|---|---|
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 20 |
| 입사일자 | STRING | 15 |
| 해촉일자 | STRING | 50 |
| 퇴직일자 | STRING | 50 |
| 직책명 | STRING | 50 |
| 재직구분 | STRING | 50 |
| 생년월일 | STRING | 256 |
| 주민번호 | STRING | 50 |
| 휴대폰 | STRING | 50 |
| 이메일 | STRING | 50 |
| 현주소우편번호 | STRING | 10 |
| 자택상세주소 | STRING | 256 |
| 사업단명 | STRING | 50 |
| 본부명 | STRING | 50 |
| 지점명 | STRING | 50 |
| 센터명 | STRING | 50 |
| 팀명 | STRING | 256 |
| 협회지점명 | STRING | 256 |
| 협회고유번호 | STRING | 256 |
| 협회등록여부 | STRING | 256 |
| 은행명 | STRING | 256 |
| 계좌번호 | STRING | 256 |
| 예금주 | STRING | 50 |
| 생보협회경력여부 | STRING | 256 |
| 손보협회경력여부 | STRING | 256 |
| 생보협회등록일자 | STRING | 256 |
| 생보협회말소일자 | STRING | 256 |
| 손보협회등록일자 | STRING | 256 |
| 손보협회말소일자 | STRING | 256 |
| 생보자격명 | STRING | 256 |
| 손보자격명 | STRING | 256 |
| 생보협회보험사명 | STRING | 256 |
| 손보협회보험사명 | STRING | 256 |
| 위촉일 | STRING | 256 |
| 위촉일구분 | STRING | 256 |
| 영업게시일 | STRING | 256 |
| 비고 | STRING | 256 |
| 사원구분 | STRING | 50 |
| 변액유무 | STRING | 256 |
| 변액일자 | STRING | 256 |
| 변액번호 | STRING | 256 |
| 변액자격증 | STRING | 256 |
| 협회등록일 | STRING | 256 |
| 협회등록보험사 | STRING | 256 |
| 보수교육일자 | STRING | 256 |
| 생보교육종료일자 | STRING | 256 |
| 손보교육시작일자 | STRING | 256 |
| 손보교육종료일자 | STRING | 256 |
| 협회등록유무 | STRING | 256 |
| 협회지점번호 | STRING | 256 |
| 협회신고명 | STRING | 256 |
| 자격구분 | STRING | 256 |
| 경력구분 | STRING | 256 |
| 손보협회보험사 | STRING | 256 |
| 생보협회보험사 | STRING | 256 |
| 유치사원명 | STRING | 256 |
| 유치사원코드 | STRING | 256 |

### `innerdataset` (4 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (26)
- `stc_00`: 10
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 사원
- `stc_01`: 15
- `stc_08`: 15
- `stc_10`: 15
- `sta_ynRetire00`: 전화번호
- `stc_12`: 5
- `stc_14`: 15
- `stc_18`: 20
- `sta_cdAuthority00`: 직급
- `stc_05`: 15
- `sta_cdJobres00`: 재직구분
- `stc_11`: 15
- `stc_03`: 15
- `stc_13`: 15
- `sta_gNum`: 고유번호
- `stc_02`: 15
- `st_STitle`: 사원현황
- `stc_40`: 10
- `sta_gridListCnt`: [총 <b v='true'>0</b> 건]

### Input Controls (11)
- **Edit** (5): edt_nmKorname00, edt_nmJumpo, edt_gNum, edt_sawon_cd, edt_sawon_nm
- **Combo** (6): cbo_cdJobres, cbo_cdAuthority, Combo01, Combo00, Radio00, cbo_hiden7

### Combo/Radio Options
- **Combo00** (Combo): 입사일자=입사일자 | 퇴사일자=퇴사일자
- **Radio00** (Combo): T=유지조직사원 | F=폐쇄조직사원 | A=전체

### Grid Columns

**`exGrid00` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 고유번호 | 협회고유번호 |  |
| 4 | 입사일자 | 입사일자 |  |
| 5 | 퇴사일자 | 퇴직일자 |  |
| 6 | 사원구분 | 사원구분 |  |
| 7 | 재직
 구분 | 재직구분 |  |
| 8 | 직급명 | 직책명 |  |
| 9 | 핸드폰 | 휴대폰 | ###-####-#### |
| 10 | 사업단 | 사업단명 |  |
| 11 | 본부명 | 본부명 |  |
| 12 | 지점명 | 지점명 |  |
| 13 | 센터(팀) | 센터명 |  |
| 14 | 팀명 | 팀명 |  |
| 15 | 협회지점명 | 협회신고명 |  |
| 16 | 협회코드 | 협회지점번호 |  |
| 17 | 생보협회자격 | 생보협회자격 |  |
| 18 | 생보등록일 | 생보협회등록일자 |  |
| 19 | 생보말소일 | 생보협회말소일자 |  |
| 20 | 손보협회자격 | 손보협회자격 |  |
| 21 | 손보등록일 | 손보협회등록일자 |  |
| 22 | 손보말소일 | 손보협회말소일자 |  |
| 23 | 변액
 유무 | 변액유무 |  |
| 24 | 영업게시일 | 영업게시일 |  |
| 25 | 유치사원명 | 유치사원명 |  |
| 26 | 유치사원코드 | 유치사원코드 |  |
| 27 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

**`exGrid01` (format=`default`)**

| Col | Header | Bound | Mask |
|---|---|---|---|
| 1 | 사원명 | 사원명 |  |
| 2 | 생년월일 | 생년월일 |  |
| 3 | 고유번호 | 협회고유번호 |  |
| 4 | 입사일자 | 입사일자 |  |
| 5 | 위촉일 | 위촉일 |  |
| 6 | 생보보험사 | 생보협회보험사 |  |
| 7 | 생보협회자격 | 생보협회자격 |  |
| 8 | 경력구분 | 생보협회경력여부 |  |
| 9 | 생보등록일 | 생보협회등록일자 |  |
| 10 | 생보말소일 | 생보협회말소일자 |  |
| 11 | 손보보험사 | 손보협회보험사 |  |
| 12 | 손보협회자격 | 손보협회자격 |  |
| 13 | 경력구분 | 손보협회경력여부 |  |
| 14 | 손보등록일 | 손보협회등록일자 |  |
| 15 | 손보말소일 | 손보협회말소일자 |  |
| 16 | 퇴사일자 | 퇴직일자 |  |
| 17 | 직급명 | 직책명 |  |
| 18 | 재직
 구분 | 재직구분 |  |
| 19 | 사원구분 | 사원구분 |  |
| 20 | 핸드폰 | 휴대폰 | ###-####-#### |
| 21 | 이메일 | 이메일 |  |
| 22 | 은행 | 은행 |  |
| 23 | 은행명 | 은행명 |  |
| 24 | 예금주 | 예금주 |  |
| 25 | 계좌번호 | 계좌번호 |  |
| 26 | 자택우편번호 | 현주소우편번호 |  |
| 27 | 자택상세주소 | 자택상세주소 |  |
| 28 | 변액
 유무 | 변액유무 |  |
| 29 | 변액취득일 | 변액일자 |  |
| 30 | 변액자격증번호 | 변액번호 |  |
| 31 | 변액자격종류 | 변액자격증 |  |
| 32 | 사업단 | 사업단명 |  |
| 33 | 본부명 | 본부명 |  |
| 34 | 지점명 | 지점명 |  |
| 35 | 센터명 | 센터명 |  |
| 36 | 팀명 | 팀명 |  |
| 37 | 협회지점명 | 협회신고명 |  |
| 38 | 협회코드 | 협회지점번호 |  |
| 39 | 보수교육 이수기간 | 보수교육일자 |  |
| 40 | 주민번호 | 주민번호 |  |
| 41 | 영업게시일 | 영업게시일 |  |
| 42 | 유치사원명 | 유치사원명 |  |
| 43 | 유치사원코드 | 유치사원코드 |  |
| 44 | 조직권한 | 조직권한명 |  |
| 45 | 비고 | 비고 |  |
|  | 사원코드 | 사원코드 |  |

### Buttons (9)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_01`: **CSV** → `div_search_btn_CSV_onclick`
- `Button00`: **엑셀2** → `div_search_Button00_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (1)

- **[range]** `nLy < 1841 \|\| nLy > 2043` → 범위를 벗어났습니다
