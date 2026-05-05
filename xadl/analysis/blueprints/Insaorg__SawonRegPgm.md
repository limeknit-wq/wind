# Insaorg\SawonRegPgm.xfdl

## API Calls (31)

**1. line 213** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

**2. line 377** — callback: `fn_afterSearchName`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree_sawon=ds_output

**3. line 393** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept+" sGbn="+sGbn`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

**4. line 417** — callback: `fn_afterSearchBCE`
- outDatasets: _ds_B00=ds_output, _ds_C00=ds_output1, _ds_E00=ds_output2

**5. line 437** — callback: `fn_afterSearchMnu`
- args: `"NO_EMP="+sNoEmp`
- outDatasets: ds_list=ds_output

**6. line 456** — callback: ``
- outDatasets: ds_AuthCode=ds_out_AuthCode

**7. line 2404** — callback: `fn_afterPersonCalendar()`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_person_mst=ds_output

**8. line 2420** — callback: `fn_afterPersonHis`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_person_his=ds_output

**9. line 2436** — callback: `fn_afterPersonDetail1`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_person_detail1=ds_output

**10. line 2451** — callback: `fn_afterPersonDetail2`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_person_detail2=ds_output

**11. line 2468** — callback: `fn_afterLatestKLNIA`
- args: `"사원코드="+sNoEmp`
- outDatasets: _ds_lstKLNIA=ds_output

**12. line 2485** — callback: `fn_afterLatestKLNIAEdu`
- args: `"사원코드="+sNoEmp`
- outDatasets: _ds_lstKLNIAEdu=ds_output

**13. line 2501** — callback: `fn_afterKLNIA`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_KLNIA=ds_output

**14. line 2517** — callback: `fn_afterKLNIAEdu`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_KLNIAEdu=ds_output

**15. line 2533** — callback: `fn_afterEntrust`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_entrust=ds_output

**16. line 2549** — callback: `fn_afterFP`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_FP=ds_output

**17. line 2565** — callback: `fn_afterFamily`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_family=ds_output

**18. line 2581** — callback: `fn_afterCerti`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_certi=ds_output

**19. line 2597** — callback: `fn_afterFPip`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_FPip=ds_output

**20. line 2613** — callback: `fn_afterAccount`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_account=ds_output

**21. line 2629** — callback: `fn_afterJustice`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_justice=ds_output

**22. line 2647** — callback: `fn_afterJobTitleHis`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_JobTitleHis=ds_output

**23. line 2662** — callback: `fn_afterSawonList`
- outDatasets: _ds_Sawon=ds_output

**24. line 2677** — callback: `fn_aftergetFile`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_file=ds_output

**25. line 2692** — callback: `fn_aftergetFPSactionHis`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_FPSanctionHis=ds_output

**26. line 2707** — callback: `fn_aftergetFPCompMgt`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_FPCompMgt=ds_output

**27. line 2722** — callback: `fn_aftergetVOC`
- args: `"사원코드="+sNoEmp`
- outDatasets: ds_VOC=ds_output

**28. line 2769** — callback: `fn_afterSaveKLNIABosu`
- args: `"MOD="+status`
- inDatasets: ds_input=_ds_lstKLNIAEdu:U

**29. line 2796** — callback: `fn_afterSaveKLNIABosu()`
- args: `MOD=U`
- inDatasets: ds_input=_ds_lstKLNIAEdu:U

**30. line 3045** — callback: `fn_afterSave`
- args: `GBN=P`
- inDatasets: ds_input=ds_person_mst:U

**31. line 3699** — callback: `fn_afterSearch`
- args: `"CD_DEPT="+sCd_Dept+" sGbn="+gbn`
- inDatasets: ds_input=ds_input
- outDatasets: ds_tree=ds_output

## DTOs (Datasets)

### `ds_AuthCode` (2 cols)

| Column | Type | Size |
|---|---|---|
| 권한코드 | STRING | 256 |
| 권한명 | STRING | 256 |

### `ds_input` (28 cols) ★ used in transaction

| Column | Type | Size |
|---|---|---|
| NM_KORNAME | string | 32 |
| NO_EMP | string | 32 |
| CD_DEPT01 | string | 32 |
| CD_DEPT02 | string | 32 |
| CD_DEPT03 | string | 32 |
| CD_DEPT04 | string | 32 |
| CD_DEPT05 | STRING | 256 |
| CD_DEPT06 | STRING | 256 |
| CD_DEPT07 | STRING | 256 |
| CD_DEPT08 | STRING | 256 |
| CD_DEPT09 | STRING | 256 |
| CD_DEPT10 | STRING | 256 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |
| YN_RETIRE | string | 1 |
| CD_ORG | STRING | 256 |
| DT_IPSA1 | STRING | 256 |
| DT_IPSA2 | STRING | 256 |
| YN_CI | STRING | 1 |
| YN_REGISTER | STRING | 1 |
| YN_SUSPEND | STRING | 10 |
| YN_ENTRUST | STRING | 1 |
| DT_ENT1 | STRING | 256 |
| DT_ENT2 | STRING | 256 |
| NO_PHONE | STRING | 256 |
| NM_DEPT | STRING | 256 |
| 폐쇄조직포함 | STRING | 256 |
| 고유번호 | STRING | 256 |

### `ds_list` (58 cols)

| Column | Type | Size |
|---|---|---|
| CD_PROGRAM | STRING | 15 |
| NM_PROGRAM | STRING | 100 |
| CD_PARENT | STRING | 15 |
| NO_LEVEL | BIGDECIMAL | 20 |
| CD_PROGRAMGBN | STRING | 50 |
| YN_USE | STRING | 1 |
| URL | STRING | 300 |
| NO_DISPLAY | BIGDECIMAL | 20 |
| BTN_SAVE | STRING | 1 |
| BTN_NEW | STRING | 1 |
| BTN_DEL | STRING | 1 |
| BTN_VIEW | STRING | 1 |
| BTN_PRT | STRING | 1 |
| BTN_EXCEL | STRING | 1 |
| BTN_NAM_01 | STRING | 50 |
| BTN_YN_01 | STRING | 1 |
| BTN_NAM_02 | STRING | 50 |
| BTN_YN_02 | STRING | 1 |
| BTN_NAM_03 | STRING | 50 |
| BTN_YN_03 | STRING | 1 |
| BTN_NAM_04 | STRING | 50 |
| BTN_YN_04 | STRING | 1 |
| BTN_NAM_05 | STRING | 50 |
| BTN_YN_05 | STRING | 1 |
| BTN_NAM_06 | STRING | 50 |
| BTN_YN_06 | STRING | 1 |
| BTN_NAM_07 | STRING | 50 |
| BTN_YN_07 | STRING | 1 |
| BTN_NAM_08 | STRING | 50 |
| BTN_YN_08 | STRING | 1 |
| BTN_NAM_09 | STRING | 50 |
| BTN_YN_09 | STRING | 1 |
| BTN_NAM_10 | STRING | 50 |
| BTN_YN_10 | STRING | 1 |
| BTN_NAM_11 | STRING | 50 |
| BTN_YN_11 | STRING | 1 |
| BTN_NAM_12 | STRING | 50 |
| BTN_YN_12 | STRING | 1 |
| BTN_NAM_13 | STRING | 50 |
| BTN_YN_13 | STRING | 1 |
| BTN_NAM_14 | STRING | 50 |
| BTN_YN_14 | STRING | 1 |
| BTN_NAM_15 | STRING | 50 |
| BTN_YN_15 | STRING | 1 |
| BTN_NAM_16 | STRING | 50 |
| BTN_YN_16 | STRING | 1 |
| BTN_NAM_17 | STRING | 50 |
| BTN_YN_17 | STRING | 1 |
| BTN_NAM_18 | STRING | 50 |
| BTN_YN_18 | STRING | 1 |
| BTN_NAM_19 | STRING | 50 |
| BTN_YN_19 | STRING | 1 |
| BTN_NAM_20 | STRING | 50 |
| BTN_YN_20 | STRING | 1 |
| REG_NOEMP | STRING | 10 |
| REG_DATE | DATETIME | 23 |
| EDT_NOEMP | STRING | 10 |
| EDT_DATE | DATETIME | 23 |

### `ds_tree` (7 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 11 |
| 점포코드 | STRING | 50 |
| 점포명 | STRING | 50 |
| 사원코드 | STRING | 10 |
| 사원명 | STRING | 40 |
| NM_CODE | STRING | 40 |
| 퇴직색상 | STRING | 30 |

### `ds_tree_sawon` (17 cols)

| Column | Type | Size |
|---|---|---|
| lvl | INT | 256 |
| 점포코드 | STRING | 256 |
| 점포명 | STRING | 256 |
| 사원코드 | STRING | 256 |
| 사원명 | STRING | 256 |
| 회사코드 | STRING | 256 |
| 회사명 | STRING | 256 |
| 사업단 | STRING | 256 |
| 사업단명 | STRING | 256 |
| 본부 | STRING | 256 |
| 본부명 | STRING | 256 |
| 지점 | STRING | 256 |
| 지점명 | STRING | 256 |
| 센터 | STRING | 256 |
| 센터명 | STRING | 256 |
| 팀 | STRING | 256 |
| 팀명 | STRING | 256 |

### `ds_userList` (5 cols)

| Column | Type | Size |
|---|---|---|
| ID_USER | string | 32 |
| NO_EMP | string | 32 |
| NM_KORNAME | string | 32 |
| CD_JOBRES | string | 32 |
| CD_AUTHORITY | string | 32 |

### `innerdataset` (2 cols)

| Column | Type | Size |
|---|---|---|
| codecolumn |  | 256 |
| datacolumn |  | 256 |

## UI Components

### Labels (34)
- `st_STitle`: 조직
- `sta_dept`: 조직
- `stc_09`: 20
- `stc_15`: 10
- `stc_35`: 10
- `stc_00`: 15
- `stc_23`: 5
- `sta_cdAuthority`: 사원
- `stc_01`: 15
- `stc_06`: 15
- `sta_cdJobres`: 사번
- `stc_07`: 15
- `stc_08`: 15
- `sta_ynRetire00`: 핸드폰
- `stc_12`: 5
- `stc_13`: 15
- `sta_ynRetire01`: 모집정지 대상
- `stc_14`: 15
- `stc_18`: 20
- `stc_20`: 15
- `stc_21`: 15
- `sta_cdAuthority00`: 직급
- `stc_05`: 15
- `stc_04`: 15
- `sta_cdJobres00`: 직책
- `stc_11`: 15
- `stc_22`: 15
- `sta_Search02`: 고유번호
- `stc_02`: 15
- `stc_03`: 15
- `stc_40`: 15
- `stc_00`: 15
- `sta_gridListCnt1`: [총 <b v='true'>0</b> 건]
- `sta_Search02`: 점포명

### Input Controls (10)
- **Edit** (5): edt_nmKorname00, edt_nmKorname01, edt_nmKorname02, edt_nmJumpo, edt_pkNo
- **Combo** (3): Combo00, cbo_cdJobres, cbo_cdAuthority
- **CheckBox** (2): CheckBox01, CheckBox00

### Combo/Radio Options
- **Combo00** (Combo): - 선택 - | 99=둘다 | 01=생보 | 02=손보

### UI ↔ Dataset Bindings (7)
- `div_search.edt_nmKorname01.value` ↔ `ds_input.NM_KORNAME`
- `div_search.edt_nmKorname02.value` ↔ `ds_input.NO_EMP`
- `div_search.cbo_cdJobres.value` ↔ `ds_input.CD_JOBRES`
- `div_search.cbo_cdAuthority.value` ↔ `ds_input.CD_AUTHORITY`
- `div_search.CheckBox01.value` ↔ `ds_input.YN_RETIRE`
- `div_search.edt_nmKorname00.value` ↔ `ds_input.`
- `div_search.edt_nmJumpo.value` ↔ `ds_input.NM_DEPT`

### Buttons (9)
- `btn_initSawon`: **..** → `div_search_btn_initSawon_onclick`
- `btn_expend`: **>** → `btn_expend_onclick`
- `btn_excel`: **엑셀** → `fn_excel`
- `btn_print`: **출력** → `fn_print`
- `btn_search`: **조회** → `fn_search`
- `btn_delete`: **삭제** → `fn_delete`
- `btn_new`: **신규** → `fn_new`
- `btn_save`: **저장** → `fn_save`
- `Button00`: **화면 크게(+)** → `Button00_onclick`

### Popups (1)
- `pdp_commonBtn`: url=``

## Validations (2)

- **[business]** `` → 삭제
- **[business]** `bindlist[i] == "[object Dataset]"` → 엑셀
