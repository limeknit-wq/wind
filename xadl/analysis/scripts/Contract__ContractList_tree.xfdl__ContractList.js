/********************************************************************************
 * Name			: ContractList.xfdl
 * Title		: 보유계약 조회/수정
 * Desc			: 보유계약 조회/수정
 * 작성자		: JM,Oh
 * 작성일		: 2016.02.22
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = "0000000000"; // 회사전체..코드 
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// Target
var fv_fspName;
var fv_schDs, fv_schDsTxt;
var fv_cntTxt, fv_outputGrd;
var fv_conGbn; 

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
		{code:"OG25",	dsName:"ds_org",			selecttype:"A", targetObj:div_search.cbo_cdAuthority}	// 조직
		//,{code:"IS01",	dsName:"ds_insure",			selecttype:"A", targetObj:div_search.cbo_insure}		// 원수사
		,{code:"IS39",	dsName:"ds_payKind",		selecttype:"A", targetObj:div_search.cbo_payKind}		// 납입방법
		,{code:"IS88",	dsName:"ds_recordStand",	selecttype:"A", targetObj:div_search.cbo_recordStand}	// 실적기준
		,{code:"IS139",	dsName:"ds_conState",		selecttype:"A", targetObj:div_search.cbo_conState}		// 계약상태
		,{code:"IS139",	dsName:"ds_conState2",		selecttype:"B", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"지사_계약상태", edit:true}		// 지점관리 계약상태
		//,{code:"IS139",	dsName:"ds_conState3",		selecttype:"B", targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"지사_계약상태", edit:true}		// 지점관리 계약상태
		,{code:"HU202", dsName:"ds_HU202",  selecttype:"A", inCd: ["100","101","102"],targetObj:div_search.work01}	//재직구분
		
		,{code:"IS37",dsName:"ds_IS37",selecttype:"",targetObj:""} // 납입기간
		,{code:"IS61",dsName:"ds_IS61",selecttype:"",targetObj:""} // 보험기간
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
    
    
    //공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
     
    
    
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	/*
	ds_insure.addRow();	
	ds_insure.setColumn(ds_insure.rowposition, "CD_CODE", "ISR100");
	ds_insure.setColumn(ds_insure.rowposition, "NM_CODE", "생보전체");
	ds_insure.setColumn(ds_insure.rowposition, "NO_SORT", "10");
	
	ds_insure.addRow();	
	ds_insure.setColumn(ds_insure.rowposition, "CD_CODE", "ISR200");
	ds_insure.setColumn(ds_insure.rowposition, "NM_CODE", "손보전체");
	ds_insure.setColumn(ds_insure.rowposition, "NO_SORT", "20");
	
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	*/
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 전역 변수 설정
	fv_fspName = "ContractList_s2";
	
	fv_schDs = ds_longList;
	fv_schDsTxt = "ds_longList";
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt1;
	fv_outputGrd = Tab00.tabpage1.exGrid00;
	
	fv_conGbn = div_search.Radio01.value; // "장기";
	
	// 조회 조건 셋팅
	div_search.rdo_mngGubun.index = 1;
	div_search.cbo_insure.index = 0;
	//div_search.cbo_payKind.index = 0;
	div_search.cbo_conState.index = 0;
	div_search.Combo00.index = 0;
	
	div_search.cp_periodConDate.setData(["20000101", today]);
	//div_search.cp_periodLastMonth.setBlank();
	
	// 계약일자 설정
	div_search.cp_periodConDate.setData([firstDate,today]); 
	
	// 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.Button00.visible = false; // 엑셀2 버튼 숨김 처리
		div_search.Button03.visible = false; // CSV   버튼 숨김 처리
	} // End of if
	
	// FP권한일 경우 검색 조건 고정
	if(fv_OrgAuthCode == "99") {
	//2017.04.10
	//FP팀장, FP는 수금인 정보만 셋팅
		//ds_input.setColumn(0, "RECSAWON_CD", fv_NO_EMP);
		//div_search.edt_recruitFP_nm.value = fv_NM_KORNAME;
		ds_input.setColumn(0, "COLSAWON_CD", fv_NO_EMP);
		div_search.edt_collectFP_nm.value = fv_NM_KORNAME;
		//ds_input.setColumn(0, "MNGSAWON_CD", fv_NO_EMP);
		//div_search.edt_conFP_nm.value = fv_NM_KORNAME;
		
		div_search.Button04.visible = false; // 조회 reset button 숨기기..
		div_search.btn_recruitFP.visible = false; //모집사원찾기
		div_search.Button01.visible = false;//모집사원초기화
		div_search.btn_collectFP.visible = false; // 수금사원 찾기
		div_search.Button02.visible = false;//수금사원 리셋
		
		//div_search.btn_conFP.visible = false;
		
		
		
		
	/*	div_search.edt_recruitFP_cd.position2 = "absolute l:116 w:58 t:36 h:21";
		div_search.edt_recruitFP_nm.position2 = "absolute l:176 w:56 t:36 h:21";
		
		div_search.edt_collectFP_cd.position2 = "absolute l:343 w:58 t:36 h:21";
		div_search.edt_collectFP_nm.position2 = "absolute l:403 w:56 t:36 h:21";
		
		div_search.edt_conFP_cd.position2 = "absolute l:570 w:58 t:36 h:21";
		div_search.edt_conFP_nm.position2 = "absolute l:630 w:56 t:36 h:21";
		*/
	}
    
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
	
	
// 	
// 	
// 	 trace("gv_Multi=>"+gv_Multi);
// 	 trace("gv_Multi_02=>"+gv_Multi_02);
// 	 trace("gv_Multi_04=>"+gv_Multi_04);
	 
	 
// 	 if (fv_btnYN_excel =='T'){
// 	     div_search.Button00.visible = true;
// 	 }
// 	 else {
// 	     div_search.Button00.visible = false;
// 	 }
	
	fn_treeSearch("init");


}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	//fn_search();
	
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
function fn_treeSearch(gbn){
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (Base.isEmpty(sCd_Dept) || sCd_Dept == gv_DeptCode || gbn == "init"){ 
		
		// 00:회사, 01:사업단, 02:본부, 03: , 04:지점, 05:센터, 06:팀, 99:FP
		switch(gv_orgAuthCode){
			case "00":
				sCd_Dept = Base.isEmpty(sCd_Dept) ? gv_DeptCode : sCd_Dept; // 선택이 없으면 기본 회사전체코드 넣어주기.
				break;
			case "01":
				sCd_Dept = comSys.getUserInfo("사업단");
				break;
			case "02":
				sCd_Dept = comSys.getUserInfo("본부");
				break;
			case "04":
				sCd_Dept = comSys.getUserInfo("지점");
				break;
			case "05":
				sCd_Dept = comSys.getUserInfo("센터");
				break;
			case "06":
				sCd_Dept = comSys.getUserInfo("팀");
				break;
			default:
				sCd_Dept = orgCode; // 직상점포
		}
	}
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn",chk_tree.value);
	
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,"tree"
	);
}

 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"점포코드"));
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드"));
		
		ds_input.setColumn(0,"SHOP_CD",dept0);
		ds_input.setColumn(0,"COLSAWON_CD",noEmp);
		
		fn_dataSearch();
	}
}

/**
 * 사용자정보 조회
 */ 
function fn_search() {
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio00.value);
	var insureNm	= comSys.transNullToEmpty(div_search.cbo_insure.value);

	if (insureGbn != "" && insureNm == "") {
		comSys.showMsg("보험사를 선택해주세요","I");
		return false;
	}
	
	ds_input.setColumn(0, "SHOP_CD", sCd_Dept);
	
	fn_dataSearch();
}
 
/**
 * 사용자정보 조회
 */ 
function fn_dataSearch() {
	
	
	var conName	= comSys.transNullToEmpty(div_search.edt_conName.value);
	
	ds_input.setColumn(0, "CON_SDATE", div_search.cp_periodConDate.getData()[0]); // FROM_DATE 담기
	ds_input.setColumn(0, "CON_EDATE", div_search.cp_periodConDate.getData()[1]); // TO_DATE 담기
	var work = comSys.transNullToEmpty(div_search.work01.value); // 재직구분
	
	ds_input.setColumn(0, "CON_GUBUN",div_search.Radio01.value);
	ds_input.setColumn(0, "CON_NAME",conName);
	ds_input.setColumn(0, "JJ_GBN",div_search.work01.value);
	
	trace("@@@ == "+fv_fspName);
	fsp_clear();
	fsp_addSearch("contract:" + fv_fspName, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, fv_schDsTxt + "=ds_list"	// outDs
		, ""
		, "fn_afterSearch"
		, true
	);
}

/**
 * 신규 호출
 */
function fn_new(){
    var rtn = comSys.openPopup(
        "Contract::ContractReg_p01.xfdl"
        ,"ContractReg_p01"
        ,{pv_mode:"i",pv_insuCode:"",pv_conNo:""}
    );
}

/**
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel() {

	//comSys.exportExcel(fv_outputGrd, fv_conGbn + "_보유계약리스트", "Sheet1", false);
	
	var GridNam0;
	var GridNam1;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam0 = Tab00.tabpage1.exGrid00;
	    GridNam1 = Tab00.tabpage1.exGrid01;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00; 
	}

	if (fv_OrgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(GridNam0, "","계약리스트("+today+")",false);   
		}
	} else {
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			  comSys.exportExcel2(GridNam1, "","계약리스트("+today+")",false);   
		}
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
}

// function fn_ogranEvent() {
// 	var aData = div_search.exOrg_dept.getData();
// 
// 	var sDsColIdPx = "CD_DEPT";
// 	var sDsCplId;
// 	var sColIdx = "";
// 	
// 	for(var i = 0; i < fv_deptLevel; i++) {
// 		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
// 		sDsCplId = sDsColIdPx + sColIdx;
// 		ds_input.setColumn(0, sDsCplId, aData[i].code);
// 	}
// }

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
	
	return sDeptCd;
}

// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		ds_input.setColumn(0, inputCD, rtn[0]);
		
		if ( inputNM == 'RECSAWON_NM') {
			div_search.edt_recruitFP_nm.value = rtn[1];
		} else if ( inputNM == 'COLSAWON_NM') {
			div_search.edt_collectFP_nm.value = rtn[1];
		} else if ( inputNM == 'MNGSAWON_NM') {
			div_search.edt_conFP_nm.value = rtn[1];
		}
	} else {
		ds_input.setColumn(0, inputCD, '');
		
		if ( inputNM == 'RECSAWON_NM') {
			div_search.edt_recruitFP_nm.value = '';
		} else if ( inputNM == 'COLSAWON_NM') {
			div_search.edt_collectFP_nm.value = '';
		} else if ( inputNM == 'MNGSAWON_NM') {
			div_search.edt_conFP_nm.value = '';
		}
	}
}

// 계약상세
function openContractDetail(vInsureCD, vInsureNum) {
	// var oArgs = {pv_sInsureCD:vInsureCD, pv_sInsureNum:vInsureNum};
	var oArgs = {pv_insuCode:vInsureCD, pv_conNo:vInsureNum};
	var pOption = "modeless=true";
	
	var rtn = comSys.openPopup("Contract::ContractReg_p01.xfdl", "ContractReg_p01", oArgs,pOption);
	
	// 신규,삭제 후 다시 조회
	if(rtn == "reload"){
        fn_search();
        return;
	} // End of if
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 모집자 조회
function div_search_btn_recruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("RECSAWON_CD", "RECSAWON_NM");
}

// 수금자 조회
function div_search_btn_collectFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("COLSAWON_CD", "COLSAWON_NM");
}

// 계약관리자 조회
function div_search_btn_conFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("MNGSAWON_CD", "MNGSAWON_NM");
}


// Tab 변경 직전
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo) {
	if(e.postindex == 1) {
		comSys.showMsg("자동차 보유계약 조회는 \"자동차 > 자동차계약 > 계약등록현황\" 메뉴를 이용하시기 바랍니다.","I");
		return false;
	}
}

// Tab change
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 0 :
			// 전역 변수 설정
			fv_fspName = "ContractList_s2";
			
			fv_schDs = ds_longList;
			fv_schDsTxt = "ds_longList";
			fv_cntTxt = Tab00.tabpage1.sta_gridListCnt1;
			fv_outputGrd = Tab00.tabpage1.exGrid00;
			
			fv_conGbn = "장기";
			
			// 검색조건 UI 위치 조정
			// div, Tab 위치 조정
			div_search.position2 = "absolute l:0 r:0 t:0 h:173";
			Tab00.position2 = "absolute l:0 w:100% t:181 b:0%";
			
			// 계약일자
			div_search.sta_conDate.text = "계약일자";
			
			// 계약자
			div_search.sta_cdAuthority06.position2 = "absolute l:248 w:95 t:88 h:21";
			div_search.edt_conName.position2 = "absolute l:343 w:117 t:88 h:21";
			
			// 피보험자
			div_search.sta_cdAuthority07.position2 = "absolute l:475 w:95 t:88 h:21";
			div_search.edt_insurantName.position2 = "absolute l:570 w:117 t:88 h:21";
			
			// 차량번호
			div_search.sta_carTxt.visible = false; 
			div_search.edt_carNum.visible = false;
			
			// 주민번호
			div_search.sta_cdAuthority05.visible = true;
			div_search.edt_jumin.visible = true;
			
			// 최종월도
			div_search.sta_ynRetire00.visible = true;
			div_search.cp_periodLastMonth.visible = true;
			
			// 납방
			div_search.sta_cdJobres00.visible = true;
			div_search.cbo_payKind.visible = true;
			
			// 계약상태
			div_search.sta_cdJobres02.visible = true;
			div_search.cbo_conState.visible = true;
			
			// 계약상태명
			div_search.sta_statename.visible = true;
			div_search.Combo00.visible = true;

			break;
			
		case 1 :
			// 전역 변수 설정
			fv_fspName = "ContractCarList_s";
			
			fv_schDs = ds_carList;
			fv_schDsTxt = "ds_carList";
			fv_cntTxt = Tab00.tabpage2.sta_gridListCnt1;
			fv_outputGrd = Tab00.tabpage2.exGrid00;
			
			fv_conGbn = "자동차";
		
			// 검색조건 UI 위치 조정
			// div, Tab 위치 조정
			div_search.position2 = "absolute l:0 r:0 t:0 h:120";
			Tab00.position2 = "absolute l:0 w:100% t:128 b:0%";
			
			// 계약일자
			div_search.sta_conDate.text = "영수일자";
			
			// 계약자
			div_search.sta_cdAuthority06.position2 = "absolute l:20 w:95 t:88 h:21";
			div_search.edt_conName.position2 = "absolute l:116 w:117 t:88 h:21";
			
			// 피보험자
			div_search.sta_cdAuthority07.position2 = "absolute l:248 w:95 t:88 h:21";
			div_search.edt_insurantName.position2 = "absolute l:343 w:117 t:88 h:21";
			
			// 차량번호
			div_search.sta_carTxt.visible = true; 
			div_search.edt_carNum.visible = true;
			
			// 주민번호
			div_search.sta_cdAuthority05.visible = false;
			div_search.edt_jumin.visible = false;
			
			// 최종월도
			div_search.sta_ynRetire00.visible = false;
			div_search.cp_periodLastMonth.visible = false;
			
			// 납방
			div_search.sta_cdJobres00.visible = false;
			div_search.cbo_payKind.visible = false;
			
			// 계약상태
			div_search.sta_cdJobres02.visible = false;
			div_search.cbo_conState.visible = false;
			
			// 계약상태명
			div_search.sta_statename.visible = false;
			div_search.Combo00.visible = false;
			break;
			
		case 2 :
			// 전역 변수 설정
			fv_fspName = "ContractList_s2";
			
			fv_schDs = ds_basicList;
			fv_schDsTxt = "ds_basicList";
			fv_cntTxt = Tab00.tabpage3.sta_gridListCnt1;
			fv_outputGrd = Tab00.tabpage3.exGrid00;
			
			fv_conGbn = "일반";
			
			// 검색조건 UI 위치 조정
			div_search.position2 = "absolute l:0 r:0 t:0 h:173";
			Tab00.position2 = "absolute l:0 w:100% t:181 b:0%";
			
			// 계약일자
			div_search.sta_conDate.text = "계약일자";
			
			// 계약자
			div_search.sta_cdAuthority06.position2 = "absolute l:248 w:95 t:88 h:21";
			div_search.edt_conName.position2 = "absolute l:343 w:117 t:88 h:21";
			
			// 피보험자
			div_search.sta_cdAuthority07.position2 = "absolute l:475 w:95 t:88 h:21";
			div_search.edt_insurantName.position2 = "absolute l:570 w:117 t:88 h:21";
			
			// 차량번호
			div_search.sta_carTxt.visible = false; 
			div_search.edt_carNum.visible = false;
			
			// 주민번호
			div_search.sta_cdAuthority05.visible = true;
			div_search.edt_jumin.visible = true;
			
			// 최종월도
			div_search.sta_ynRetire00.visible = true;
			div_search.cp_periodLastMonth.visible = true;
			
			// 납방
			div_search.sta_cdJobres00.visible = true;
			div_search.cbo_payKind.visible = true;
			
			// 계약상태
			div_search.sta_cdJobres02.visible = true;
			div_search.cbo_conState.visible = true;
			
			// 계약상태명
			div_search.sta_statename.visible = true;
			div_search.Combo00.visible = true;
			break;
	}
}


// 계약 상세보기
function grd_tree_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	
	//if(gv_orgAuthCode <> '00') return;
	
	var vInsureCD	= fv_schDs.getColumn(e.row, "보험사코드");
	var vInsureNum	= fv_schDs.getColumn(e.row, "증권번호");
	
	openContractDetail(vInsureCD, vInsureNum);
}

// 자동차 계약 상세보기(외부 URL 사용)
function Tab00_tabpage2_grd_tree_oncelldblclick(obj:Grid, e:GridClickEventInfo) {
	var sInsuCd = fv_schDs.getColumn(fv_schDs.rowposition, "보험사코드");
	var sConNum = fv_schDs.getColumn(fv_schDs.rowposition, "증권번호");

	var oArgs = {pv_sInsuCd:sInsuCd, pv_sConNum:sConNum};
	var rtn = null;
	
	 rtn = comSys.openPopup("Car::CarEstimateCompare.xfdl", "CarEstimateCompare", oArgs);
	 /*
	trace(gv_userId);
	 switch(gv_userId){
		case "219841":
		case "221077":
			var rtn = comSys.openPopup("Car::CarEstimateCompare.xfdl", "CarEstimateCompare", oArgs);
			break;
		default:
			var rtn = comSys.openPopup("Contract::ContractCarReg_p01.xfdl", "ContractCarReg_p01", oArgs);
			break;
	 }
	 */
}


// 장기 보유계약 조회 리스트 Loading 시
function ds_longList_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage1.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 자동차 보유계약 조회 리스트 Loading 시
function ds_carList_onload(obj:Dataset, e:DSLoadEventInfo) {
	//Tab00.tabpage2.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

// 일반 보유계약 조회 리스트 Loading 시
function ds_basicList_onload(obj:Dataset, e:DSLoadEventInfo) {
//	Tab00.tabpage3.sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

function grd_copy_paste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	//복사(Ctrl + C), 붙여넣기(Ctrl + V) 키입력처리 공통함수 호출
	utlf_grdCopy_Paste(obj, e);
}


/**
* Grid/Excel간 Copy & Paste
* @param : obj	- Grid Object
* @param e		- Event Info
* @return : N/A
* @example : utlf_grdCopy_Paste(obj, e)
*/
function utlf_grdCopy_Paste(obj, e) {
	
	if(e.ctrlKey){
		if(e.keycode == 67){
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			
			var v_clip = "";
			var strSeperate = "	";
			for (var i=obj.selectstartrow;i<=obj.selectendrow;i++) {
				for (var j=obj.selectstartcol;j<=obj.selectendcol;j++) {
					if (j < obj.selectendcol) {
						v_clip += obj.getCellValue(i,j) + strSeperate;						
					} else {
						v_clip += obj.getCellValue(i,j);
					}
				}
				if (i < obj.selectendrow) {
					v_clip += "\r\n";
				}
			}
			v_clip += "\r\n";
			system.clearClipboard();
			system.setClipboard("CF_UNICODETEXT",v_clip);	
		}else if(e.keycode == 86){
			var bAddrow = true;
			if (!utlf_IsNull(utlf_grdCopy_Paste.arguments[2])) {
				bAddrow = utlf_grdCopy_Paste.arguments[2];
			}
			//Grid Binddataset
			var strGrdDsNm = obj.binddataset;
			//cell count
			var nGrdCellCnt = obj.getCellCount("body");
			//cell position
			var nGrdCellPos = obj.getCellPos();			
			//row position
			var nRowPos = eval(strGrdDsNm).rowposition;
			//arrText2 index
			var k = 0;
			//Dataset rowcount
			var nDsRowCnt = eval(strGrdDsNm).getRowCount();		

			
			var t_clip = system.getClipboard("CF_UNICODETEXT");
			var strText = new String(t_clip);
			var arrText = new Array();
			var arrText2 = new Array();
			arrText = strText.split("\r\n");
			if (nDsRowCnt < (arrText.length + nRowPos -1)) {
				if (bAddrow) {
					
				} else {
					return false;
				}			
			}			
			//복사한 Row만큼
			for (var i=0;i<arrText.length;i++) {
				if (utlf_IsNull(arrText[i])) {
					return;
				}
				arrText2 = arrText[i].split("	");

				//기존 dataset갯수보다 많은 경우
				if ( nDsRowCnt <= nRowPos) {
					var nAddrow = eval(strGrdDsNm).addRow();
				}
				
				var nLoopCnt = (nGrdCellPos + arrText2.length);
				if (nLoopCnt > nGrdCellCnt) {
					nLoopCnt = nGrdCellCnt;
				}
				//Dataset setcolumn
				for (var j=nGrdCellPos;j<nLoopCnt;j++) {	
					obj.setCellPos(j);
					obj.showEditor(true);
					obj.setEditText(arrText2[k]);
					k++;
					obj.showEditor(false);
				}				
				nRowPos++;
				eval(strGrdDsNm).rowposition = nRowPos;
				k = 0;
			}
			return true;
		}
	}
}

/**
* Null에 해당하는 값 체크.
* @param : sValue - Null 확인 밗
* @return : true/false
* @example : utlf_IsNull(sValue);
*/
function utlf_IsNull(sValue)
{
	if( new String(sValue).valueOf() == "undefined") 
		return true;
	if( sValue == null )
		return true;
	if( ("x"+sValue == "xNaN") && ( new String(sValue.length).valueOf() == "undefined" ) )
		return true;
	if( sValue.length == 0 )
		return true;
	return false;
}


function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00;
	}
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function fn_save(obj:Button,  e:ClickEventInfo)
{
	
	var sTabIndex; 
	var sTargetDs;
	var sTargetDstxt;
	var sTargetFsp;
	
	sTabIndex = Tab00.tabindex;
	
	switch(sTabIndex) {
		case 0 :
			sTargetDs    = ds_longList;  // 장기건..처리.
			sTargetDstxt = "ds_longList";  
			sTargetFsp = "ContractList_u";
			break;
		case 1 :
			sTargetDs = ds_carList; 
			sTargetDstxt = "ds_carList";
			sTargetFsp = "ContractCarList_u";
			break;
		case 2 :
			sTargetDs = ds_basicList;
			sTargetDstxt = "ds_basicList";   
			sTargetFsp = "ContractList_u";
			break;
	}
	 
     //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(sTargetDs))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
   //if(!comValid.isValid(exGrid00)) return;
  
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		 
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "contract:"+sTargetFsp	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input="+sTargetDstxt+":U"	// inDs
			,""	  // outDs
			,""    	// args 
			,"fn_afterSave"
			,false
		);
	}
}
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		 
	}
}

/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
	
}

function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{   // 모집사원초기화
	div_search.edt_recruitFP_cd.value="";
	div_search.edt_recruitFP_nm.value="";
}

function div_search_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	// 수금사원초기화
	div_search.edt_collectFP_cd.value="";
	div_search.edt_collectFP_nm.value="";
}

function div_search_Button04_onclick(obj:Button,  e:ClickEventInfo)
{
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 전역 변수 설정
	fv_fspName = "ContractList_s2";
	
	fv_schDs = ds_longList;
	fv_schDsTxt = "ds_longList";
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt1;
	fv_outputGrd = Tab00.tabpage1.exGrid00;
	
	fv_conGbn = div_search.Radio01.value; // "장기";
	
	// 조회 조건 셋팅
	div_search.rdo_mngGubun.index = 1;
	div_search.cbo_insure.index = 0; 
	div_search.cbo_conState.index = 0;
	div_search.Combo00.index = 0;
	div_search.Radio00.index = 0;  // 보험사
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"


	div_search.Radio01.index = 0;  // 계약구분
	 
	div_search.edt_insureNum.value = "";  // 증번
	div_search.edt_conName.value = "";  // 계약자.
	div_search.edt_insurantName.value ="" // 피보험자
	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	div_search.cp_periodConDate.setData(["20000101", today]); 
	
	// 계약일자 설정
	div_search.cp_periodConDate.setData([firstDate,today]); 
	
	// 모집사원초기화
	div_search.edt_recruitFP_cd.value="";
	div_search.edt_recruitFP_nm.value="";
	// 수금사원초기화
	div_search.edt_collectFP_cd.value="";
	div_search.edt_collectFP_nm.value="";
	 
}

function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	if (fv_OrgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_longList_csv.copyData(ds_longList);
			ds_longList_csv.updatecontrol = false;
			ds_longList_csv.updatecontrol = true;
			gfn_excel_down_csv("계약리스트("+today+")",ds_longList_csv);
			ds_longList_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv("계약리스트("+today+")",ds_longList);
		}
	}
}

function chk_tree_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch();
}

function fn_edt_onkeyup(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode <> 13) return;
	div_search.Button03.setFocus();
	fn_search();
}

function div_search_cp_periodConDate_onkeyup(obj:cp_periodCal_btn, e:KeyEventInfo)
{
	if(e.keycode <> 13) return;
	div_search.Button03.setFocus();
	fn_search();
}