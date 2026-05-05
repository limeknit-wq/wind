/********************************************************************************
 * Name			: DistributeTargetSecurity_jisa.xfdl
 * Title		: 지사수수료 분급이력
 * Desc			: 지사수수료 분급이력
 * 작성자		: JM,Oh
 * 작성일		: 2016.04.19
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

// Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DsTxt, fv_FspName;
var fv_cntTxt, fv_Grd;

// 오늘날짜 변수
var thisDate, setThisDate;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 오늘날짜 가져오기
	thisDate = new Date();
	setThisDate = thisDate.toFormatString("%Y%m%d");
	
	// 이전월 설정
	var prevDate = Base.date.addMonth(setThisDate, -1);
	
	// 이전 월의 첫날짜 및 마지막날짜 설정
	var firstDate = Base.date.getFirstDate(prevDate);
	var lastDate = Base.date.getLastDayOfMonth(prevDate);
	
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search2.exOrg_dept2.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search2.exOrg_dept2.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search2.exOrg_dept2.exFn_compoClear();			// 조직콤포넌트 초기화
	
	
	// 날짜지정
	div_search.cp_periodMonthCal.setData([prevDate, setThisDate]);
	
	
	// 초기 Dataset, 조회결과 Text Obj, Grid, FspName 설정
	fv_Ds = ds_payTarget;
	fv_DsTxt = "ds_payTarget";
	fv_FspName = "DistributeTargetSecurity_pay";
	
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
	fv_Grd = Tab00.tabpage1.grd_list;
	
// 	//Excel2받기 권한설정
// 	 if (fv_btnYN_excel =='T'){
// 	     div_search.Button00.visible = true;
// 	 }
// 	 else {
// 	     div_search.Button00.visible = false;
// 	 }
}
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search() {
	var sDeptCd = fn_ogranLastVal();

	ds_input.setColumn(0, "조회구분",		Tab00.tabindex);
	ds_input.setColumn(0, "점포코드",		sDeptCd); // CD_DEPT 담기
	ds_input.setColumn(0, "업적시작년월",	div_search.cp_periodMonthCal.getData()[0]);
	ds_input.setColumn(0, "업적종료년월",	div_search.cp_periodMonthCal.getData()[1]);
	
	fsp_clear();
	fsp_addSearch("pay:DistributeTargetSecurity_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, fv_DsTxt + "=ds_output"	// outDs
		, ""						// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	var TabGbn = Tab00.tabindex; 
	
	switch(TabGbn){
		case 0:
			sGbn = Tab00.tabpage1.grd_list;
			sGbn1= grd_list;
			sGbn2= grd_list00;
			break;
		case 1:
			sGbn = Tab00.tabpage2.grd_list;
			sGbn1= grd_list;
			sGbn2= grd_list00;
			break;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
     comSys.ExportMultSheet("지사수수료분급이력", "sGbn::조회건수::TITLE1,sGbn1::분할지급이력::TITLE2,sGbn2::지급월별분할지급총액::TITLE3"); //Sheet1 여러개일 때
     
	}

}
 
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
	
	if(Tab00.tabindex == 0) {
		fn_searchHis();
	}
}

function fn_afterSearch2(ErrorCode, ErrorMsg) {
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_payTotal);
}

function fn_afterHisSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_payTarget_his);
}


/**
 * 조직선택 콜백
 */
function fn_ogranEvent() {
	var aData = div_search.exOrg_dept.getData();

	var sDsColIdPx = "점포코드";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

function fn_ogranEvent2() {
	var aData = div_search2.exOrg_dept2.getData();

	var sDsColIdPx = "점포코드";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input2.setColumn(0, sDsCplId, aData[i].code);
	}
}


/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		fn_hisSave();
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

function fn_ogranLastVal2() {
	var aData = div_search2.exOrg_dept2.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}


// 사원조회 팝업
function fnc_searchSawon(targetDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    targetDs.setColumn(targetDs.rowposition, inputCD, rtn[0]);
	targetDs.setColumn(targetDs.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력란 삭제
function fnc_searchSawonClear(targetDs:Dataset) {
	targetDs.setColumn(0, "사원코드", "");
	targetDs.setColumn(0, "사원명", "");
}


// 분할지급 이력 조회
function fn_searchHis() {
	var insureCode = fv_Ds.getColumn(fv_Ds.rowposition, "보험사코드");
	var contractCode = fv_Ds.getColumn(fv_Ds.rowposition, "증권번호");

	fsp_clear();
	fsp_addSearch("pay:DistributeTargetSecurity_his_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""						// inDs
		, "ds_payTarget_his=ds_output2"		// outDs
		, "보험사코드=" + insureCode
		  + " 증권번호=" +	contractCode	// args
		, "fn_afterHisSearch"
		, true
	);
}


// 지급대상 및 환수대상 Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
function fn_setting(tIdx) {
	if(tIdx == 0) {
		fv_Ds = ds_payTarget;
		fv_DsTxt = "ds_payTarget";
		fv_FspName = "DistributeTargetSecurity_pay";
		
		fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
		fv_Grd = Tab00.tabpage1.grd_list;
	} else if(tIdx == 1) {
		fv_Ds = ds_returnTarget;
		fv_DsTxt = "ds_returnTarget";
		fv_FspName = "DistributeTargetSecurity_return";
		
		fv_cntTxt = Tab00.tabpage2.sta_gridListCnt;
		fv_Grd = Tab00.tabpage2.grd_list;
	}
}


// 조회 호출
function fn_search2() {
	var sDeptCd = fn_ogranLastVal2();

	ds_input2.setColumn(0, "점포코드",	sDeptCd); // CD_DEPT 담기
	ds_input2.setColumn(0, "지급년월",	div_search2.cp_monthCal.getData());
	
	fsp_clear();
	fsp_addSearch("pay:DistributeTargetSecurity_jisa_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"		// inDs
		, "ds_payTotal=ds_output"	// outDs
		, ""						// args
		, "fn_afterSearch2"
		, true
	);
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원조회 팝업 호출
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon(ds_input, "사원코드", "사원명");
}

// 사원조회 팝업 호출
function div_search2_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon(ds_input2, "사원코드", "사원명");
}

// 사원조회란 삭제
function div_search_btn_clearSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawonClear(ds_input);
}

// 사원조회란 삭제
function div_search2_btn_clearSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawonClear(ds_input2);
}


// 분할지급 이력 조회 호출
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchHis();
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	fn_setting(obj.tabindex);
}


// 신계약 및 환수/부활 조회
function div_search2_btn_select_onclick(obj:Button,  e:ClickEventInfo) {
	fn_search2();
}


// 지급대상 position 변경 시
function ds_payTarget_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchHis();
}

// 지급대상 데이터 사항 변경 시
function ds_payTarget_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
}

// 환수대상 position 변경 시
function ds_returnTarget_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	fn_searchHis();
}

// 환수대상 데이터 사항 변경 시
function ds_returnTarget_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
}

//Excel 2 
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex; 
	
	switch(TabGbn){
		case 0:
			sGbn = Tab00.tabpage1.grd_list;
			sGbn1= grd_list;
			sGbn2= grd_list00;
			break;
		case 1:
			sGbn = Tab00.tabpage2.grd_list;
			sGbn1= grd_list;
			sGbn2= grd_list00;
			break;
	}

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		if (TabGbn==0) {
		comSys.exportExcel3(sGbn, "", "조회건수", false);
		comSys.exportExcel3(sGbn1, "", "분할지급이력", false);
		comSys.exportExcel3(sGbn2, "", "지급월별분할지급총액", false);
		}
		if (TabGbn==1) {
		comSys.exportExcel3(sGbn, "", "조회건수", false);
		comSys.exportExcel3(sGbn1, "", "분할지급이력", false);
		comSys.exportExcel3(sGbn2, "", "지급월별분할지급총액", false);
		}
		
    }

}
