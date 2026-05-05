/********************************************************************************
 * Name			: ApplicableKeepRatePer.xfdl
 * Title		: 응당 유지율
 * Desc			: 응당 유지율
 * 작성자		: JM,Oh
 * 작성일		: 2019.04.26
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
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

// 날짜 변수 설정
var today, bToday, aToday, firstDate;
var bFirstDate, bLastDate;

// 로그인한 사원코드, 사원명
var fv_NO_EMP      = gv_userId;
var fv_NM_KORNAME  = gv_userName;

// 조직권한코드
var fv_OrgAuthCode = comSys.getUserInfo("조직권한코드");

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	// 기준년월(달력) 날짜 지정
	div_search.cp_monthCal.setData(today);
	
	// 공통코드 설정
	var param = [
		{code:"HU212", dsName:"ds_jobGbn", selecttype:"A", targetObj:div_search.cbo_jobGbn} // 재직구분
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);
	
	ds_jobGbn.filter("CD_CODE == '' || CD_CODE == '101' || CD_CODE == '103' || CD_CODE == '104' || CD_CODE == '105'");
	
	// 기존 인트라 재직구분대로 정렬
	ds_jobGbn.updateSortGroup("S:+STR_RELATION5");
	
	// 설계사 권한일 때 FP 조건에 강제 셋팅
	if(fv_OrgAuthCode == "99") {
		div_search.edt_recruitFP_cd.value = fv_NO_EMP;
		div_search.edt_recruitFP_nm.value = fv_NM_KORNAME;
		
		div_search.btn_schRecruitFP.visible = false;
		div_search.btn_initRecruitFP.visible = false;
	}
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search() {
	var nCdDept		= "";
	var nSawonCd	= div_search.edt_recruitFP_cd.value;
	var nDate		= div_search.cp_monthCal.getData();
	var nJobGbn		= div_search.cbo_jobGbn.value;
	var	nMentee12	= div_search.chk_mentee12m.value;

	nCdDept = fn_ogranLastVal();						// 선택한 최종조직코드
	if(Base.isEmpty(nCdDept)) nCdDept = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기.

	ds_input.setColumn(0, "점포코드", 	nCdDept);
	ds_input.setColumn(0, "사원코드", 	nSawonCd);
	ds_input.setColumn(0, "기준년월", 	nDate);
	ds_input.setColumn(0, "멘티12차월",	nMentee12);
	ds_input.setColumn(0, "재직구분",	nJobGbn);
	
	fn_setGridConTerm("INIT");
	ds_list.clearData();
	ds_conTerm.clearData();

	fsp_clear();
	fsp_addSearch("10.metlife/contract:ApplicableKeepRatePer_s", false);
	fsp_addSearch("10.metlife/contract:ContractKeepRatePer_term_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"		// inDs
		,"ds_list=ds_output"
		+ " ds_conTerm=ds_output2"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
}

/**
 * 신규 호출
 */
function fn_new() {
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
	comSys.exportExcel2(grd_list, "응당유지율", "Sheet1", false);
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	fn_setGridConTerm("SET");
	
	fn_setFilter(div_search.rdo_caseGbn.index);
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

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
function fn_searchSawon(nMode) {
	var oArgs	= "";
	var rtn		= null;
    
    if(nMode == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_recruitFP_cd.value = rtn[0];
			div_search.edt_recruitFP_nm.value = rtn[1];
		}
	} else {
		div_search.edt_recruitFP_cd.value = "";
		div_search.edt_recruitFP_nm.value = "";
	}
}

// 조회기준 Filter Set
function fn_setFilter(nIdx) {
	switch(nIdx) {
		case 0 :
			ds_list.filterstr = "순서4 <= 1";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 0);
			grd_list.setFormatColProperty(2, "size", 0);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 1 :
			ds_list.filterstr = "순서4 <= 2";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 0);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 2 :
			ds_list.filterstr = "순서4 <= 3";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 100);
			grd_list.setFormatColProperty(3, "size", 0);
			grd_list.setFormatColProperty(4, "size", 0);
			*/
			break;
			
		case 3 :
			ds_list.filterstr = "순서4 <= 10";
			
			/*
			grd_list.setFormatColProperty(0, "size", 90);
			grd_list.setFormatColProperty(1, "size", 150);
			grd_list.setFormatColProperty(2, "size", 100);
			grd_list.setFormatColProperty(3, "size", 80);
			grd_list.setFormatColProperty(4, "size", 80);
			*/
			break;
	}
}


// Grid 검색한 산출년월 및 월마감기준에 따라 대상계약월 표시
function fn_setGridConTerm(nGbn) {
	// Grid에 산출년월 기준으로 계약대상월 표시
	for(var i = 27; i < 47; i++) {
		if(nGbn == "SET") {
			grd_list.setCellProperty("head", i, "text", ds_conTerm.getColumn(ds_conTerm.findRow("유지구분", "2~" + (i - 21)), "계약기간"));
		} else {
			grd_list.setCellProperty("head", i, "text", "");
		}
	}
}

// 유지율 상세 조회
function fn_viewDetail(nOrgCd, nSawonCd, nDate, nEndGbn, nSTerm, nETerm) {
	var oArgs	= {
		pv_OrgCd	: nOrgCd
		,pv_SawonCd	: nSawonCd
		,pv_Date	: nDate
		,pv_EndGbn	: nEndGbn
		,pv_STerm	: nSTerm
		,pv_ETerm	: nETerm
	};
	
	var rtn		= comSys.openPopup("Contract::ContractKeepRatePer_p01.xfdl", "ContractKeepRatePer_p01", oArgs);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 조회 Dataset 상태 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


// 모집인(FP) 검색
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("I");
}

// 모집인(FP) 조회 입력 초기화
function div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_searchSawon("D");
}

// 조회기준 변경 시
function div_search_rdo_caseGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}


// 해당 유지율 클릭 시
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nCol = e.col;

	if(nCol >= 9 && nCol % 3 == 0) {
		var nRow		= ds_list.rowposition;
		var nOrgCd		= "";
		var nBonbuCd	= ds_list.getColumn(nRow, "본부코드");
		var nJijumCd	= ds_list.getColumn(nRow, "지점코드");
		var nTeamCd		= ds_list.getColumn(nRow, "팀코드");
		var nSawonCd	= ds_list.getColumn(nRow, "사원코드");
		var nDate		= ds_input.getColumn(0, "기준년월");
		var nEndGbn		= "응당";
		var nSTerm		= "";
		var nETerm		= "";
		
		if(!Base.isEmpty(nBonbuCd)
			&& Base.isEmpty(nJijumCd)
			&& Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nBonbuCd;
		} else if(!Base.isEmpty(nBonbuCd)
			&& !Base.isEmpty(nJijumCd)
			&& Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nJijumCd;
		} else if(!Base.isEmpty(nBonbuCd)
			&& !Base.isEmpty(nJijumCd)
			&& !Base.isEmpty(nTeamCd)
		) {
			nOrgCd = nTeamCd;
		}
		
		switch(nCol) {
			case 9 :
				nSTerm = 2;
				nETerm = 6;
				break;
				
			case 12 :
				nSTerm = 2;
				nETerm = 7;
				break;
				
			case 15 :
				nSTerm = 2;
				nETerm = 8;
				break;
				
			case 18 :
				nSTerm = 2;
				nETerm = 9;
				break;
				
			case 21 :
				nSTerm = 2;
				nETerm = 10;
				break;
				
			case 24 :
				nSTerm = 2;
				nETerm = 11;
				break;
				
			case 27 :
				nSTerm = 2;
				nETerm = 12;
				break;
				
			case 30 :
				nSTerm = 2;
				nETerm = 13;
				break;
				
			case 33 :
				nSTerm = 2;
				nETerm = 14;
				break;
				
			case 36 :
				nSTerm = 2;
				nETerm = 15;
				break;
				
			case 39 :
				nSTerm = 2;
				nETerm = 16;
				break;
				
			case 42 :
				nSTerm = 2;
				nETerm = 17;
				break;
				
			case 45 :
				nSTerm = 2;
				nETerm = 18;
				break;
				
			case 48 :
				nSTerm = 2;
				nETerm = 19;
				break;
				
			case 51 :
				nSTerm = 2;
				nETerm = 20;
				break;
				
			case 54 :
				nSTerm = 2;
				nETerm = 21;
				break;
				
			case 57 :
				nSTerm = 2;
				nETerm = 22;
				break;
				
			case 60 :
				nSTerm = 2;
				nETerm = 23;
				break;
				
			case 63 :
				nSTerm = 2;
				nETerm = 24;
				break;
				
			case 66 :
				nSTerm = 2;
				nETerm = 25;
				break;
		}
		
		// 설계사로 접속했을 때.. 전체는 상세 조회 불가하게 설정
		if(fv_OrgAuthCode == "99" && Base.isEmpty(nOrgCd)) {
			return;
		}
		
		fn_viewDetail(nOrgCd, nSawonCd, nDate, nEndGbn, nSTerm, nETerm);
	}
}
