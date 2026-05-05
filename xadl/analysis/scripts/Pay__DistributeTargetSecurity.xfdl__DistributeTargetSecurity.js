/********************************************************************************
 * Name			: DistributeTargetSecurity.xfdl
 * Title		: 분급대상 증권 등록
 * Desc			: 분급대상 증권 등록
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

var fv_Ds2, fv_DsTxt2;
var fv_cntTxt2, fv_Grd2;

// 날짜 변수
var thisDate, setThisDate;
var firstDate, lastDate;

var prevDate;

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
	prevDate = Base.date.addMonth(setThisDate, -1);
	
	// 이전 월의 첫날짜 및 마지막날짜 설정
	firstDate = Base.date.getFirstDate(prevDate);
	lastDate = Base.date.getLastDayOfMonth(prevDate);
	
	
	// 공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search2.cbo_insure} // 원수사
	];
		
	// 공통코드 가져오기
	gfn_comCode(param);
	
	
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
	Tab00.tabpage1.cp_monthCal.setData(setThisDate);
	div_search2.cp_periodCal.setData(["19000101", firstDate.substring(0,6) + lastDate]);
	
	
	// 초기 Dataset, 조회결과 Text Obj, Grid, FspName 설정
	fv_Ds = ds_payTarget;
	fv_DsTxt = "ds_payTarget";
	fv_FspName = "DistributeTargetSecurity_pay";
	
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
	fv_Grd = Tab00.tabpage1.grd_list;
	
	fv_Ds2 = ds_newContract;
	fv_DsTxt2 = "ds_newContract";
	
	fv_cntTxt2 = Tab01.tabpage1.sta_gridListCnt;
	fv_Grd2 = Tab01.tabpage1.grd_list;
	
	div_search2.cp_monthCal00.setData(gv_LastMonth);
	
	// 환수처리 버튼은 원 기능이 제대로 동작하지 않아 버튼 Enable False 처리
	//Tab00.tabpage2.btn_returnHis.enable = false;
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
	if(!comSys.isDsUpdateChk(fv_Ds) && !comSys.isDsUpdateChk(ds_payTarget_his)) {
		comSys.showMsg("I0010","I");
		return;
	}

    // 저장 확인 메세지
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:" + fv_FspName + "_u"		// insert
			, "pay:" + fv_FspName + "_u"	// update
			, "pay:" + fv_FspName + "_d"	// delete
			, ""							// flag column 명
			, ""							// key sql id
			, 0								// key 증가 값
			, "" 
			, 0 
			, "N"							// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=" + fv_DsTxt + ":U"	// inDs
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterSave"
			, false
		);
	}
}

function fn_hisSave() {
	fsp_clear();
	fsp_addSave(
		"pay:DistributeTargetSecurity_his_u"	// insert
		, "pay:DistributeTargetSecurity_his_u"	// update
		, "pay:DistributeTargetSecurity_his_d"	// delete
		, ""									// flag column 명
		, ""									// key sql id
		, 0										// key 증가 값
		, "" 
		, 0 
		, "N"									// 실행타입
	);
	// 서버 호출
	
	fsp_callService(
		""
		, ""
		, "ds_input=ds_payTarget_his:U"			// inDs
		, ""									// outDs
		, "등록사원코드="	+ gv_userId			// args
		, "fn_afterHisSave"
		, false
	);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	comSys.exportExcel2(fv_Grd, "", "Sheet1", false);
}
 
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
	fn_searchHis();
}

function fn_afterSearch2(ErrorCode, ErrorMsg) {
	fv_cntTxt2.text = comSys.getGridRowCntText(fv_Ds2);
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
	
	var sDeptCd = fn_ogranLastVal();
	fn_getOrgLv(sDeptCd);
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

function fn_afterHisSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		//div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
		fn_search();
	}
}

function fn_afterHisDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_searchHis();
	}
}

function fn_afterBatchProc(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("일괄 분할지급 자료가 생성되었습니다.", "I");
		fn_search();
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
 
/**
 * 선택된 조직 최종 레벨
 */
function fn_getOrgLv(sDeptCd) {
	fsp_clear();
	fsp_addSearch("insaorg:sel_org_lv", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="				// inDs
		, "ds_orgLv=ds_list"		// outDs
		, "점포코드=" + sDeptCd
		, ""
		, true
	);
}


// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
	ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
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
		
		btn_01.enable = true;
		btn_02.enable = true;
	} else if(tIdx == 1) {
		fv_Ds = ds_returnTarget;
		fv_DsTxt = "ds_returnTarget";
		fv_FspName = "DistributeTargetSecurity_return";
		
		fv_cntTxt = Tab00.tabpage2.sta_gridListCnt;
		fv_Grd = Tab00.tabpage2.grd_list;
		
		// 환수대상에 대해서는 분할지급이력에 전체추가 및 삭제 버튼의 원기능이 없는걸로 판단하여 Enable False 처리
		btn_01.enable = true;
		btn_02.enable = true;
	}
}

// 신계약 및 환수/부활 Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
function fn_setting2(tIdx) {
	if(tIdx == 0) {
		fv_Ds2 = ds_newContract;
		fv_DsTxt2 = "ds_newContract";
		
		fv_cntTxt2 = Tab01.tabpage1.sta_gridListCnt;
		fv_Grd2 = Tab01.tabpage1.grd_list;
	} else if(tIdx == 1) {
		fv_Ds2 = ds_returnResul;
		fv_DsTxt2 = "ds_returnResul";
		
		fv_cntTxt2 = Tab01.tabpage2.sta_gridListCnt;
		fv_Grd2 = Tab01.tabpage2.grd_list;
	}
}


// 일괄생성
function fn_batchProc() {
	var orgLv = ds_orgLv.getColumn(0, "점포레벨");
	var sDeptCd = fn_ogranLastVal();
	var createDate = Tab00.tabpage1.cp_monthCal00.getData();
	
	if(orgLv != "5") {
		comSys.showMsg("최소 지점을 선택하셔야 합니다.", "I");
		return;
	}
	
	// 확인 메세지
    if(comSys.showMsg(createDate.substring(0, 4) + "년 " + createDate.substring(4, 6) + "월 일괄 분할지급 자료를 생성하시겠습니까?","Q")) {
		
		
		fsp_clear();
		fsp_addSearch("pay:DistributeTargetSecurity_batch_i", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"" // outDs
			, "업적년월="			+ createDate
			  + " 점포코드="		+ sDeptCd
			  + " 등록사원코드="	+ gv_userId	// args
			, "fn_afterBatchProc"
			,true
			);
		/*	
		fsp_clear();	
		fsp_single("pay:DistributeTargetSecurity_batch_i", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, ""
			, ""								// outDs
			, "업적년월="			+ createDate
			  + " 점포코드="		+ sDeptCd
			  + " 등록사원코드="	+ gv_userId	// args
			, "fn_afterBatchProc"
			, false
		);*/
    }
}

// 해당 분할지급이력 선택한 월부터 제외처리
function fn_exceptHis() {
	var rowCount = ds_payTarget_his.rowcount;
	var exceptYearMonth = Tab00.tabpage1.cp_monthCal.getData();
	
	for(var i = 0; i < rowCount; i++) {
		if(ds_payTarget_his.getColumn(i, "분급지급년월") >= exceptYearMonth) {
			if(ds_payTarget_his.getColumn(i, "분할대상여부") == "T" && ds_payTarget_his.getColumn(i, "차감지급완료여부") == "F") {
				ds_payTarget_his.setColumn(i, "분할대상여부",		"F");
				ds_payTarget_his.setColumn(i, "차감지급완료여부",	"T");
				
				ds_payTarget_his.setColumn(i, "제외처리년월",		exceptYearMonth);
				ds_payTarget_his.setColumn(i, "제외처리사원코드",	gv_userId);
				ds_payTarget_his.setColumn(i, "제외대상처리일자",	setThisDate);
				ds_payTarget_his.setColumn(i, "제외처리사유",		"E");
			}
		}
	}
}

// 해당 분할지급이력 환수처리
function fn_returnHis() {
	var rowCount = ds_payTarget_his.rowcount;
	var returnYearMonth = ds_returnTarget.getColumn(ds_returnTarget.rowposition, "환수처리분급년월");
	
	for(var i = 0; i < rowCount; i++) {
		if(ds_payTarget_his.getColumn(i, "분급지급년월") >= returnYearMonth) {
			if(ds_payTarget_his.getColumn(i, "분할대상여부") == "T" && ds_payTarget_his.getColumn(i, "차감지급완료여부") == "F") {
				ds_payTarget_his.setColumn(i, "분할대상여부",		"F");
				ds_payTarget_his.setColumn(i, "차감지급완료여부",	"T");
				
				ds_payTarget_his.setColumn(i, "제외처리년월",		returnYearMonth);
				ds_payTarget_his.setColumn(i, "제외처리사원코드",	gv_userId);
				ds_payTarget_his.setColumn(i, "제외대상처리일자",	setThisDate);
				ds_payTarget_his.setColumn(i, "제외처리사유",		"R");
			}
		}
	}
}


// 분할지급이력 추가
function fn_addHis() {
	var rowCount = ds_payTarget_his.rowcount;
	
	if(rowCount > 0) {
		comSys.showMsg("이미 등록된 지급 이력 데이터가 존재합니다.", "I");
		return;
	}
	
	var nRow = ds_payTarget.rowposition;
	var mRow;
	
	var orignInsCd			= ds_payTarget.getColumn(nRow, "보험사코드");
	var orignContCd			= ds_payTarget.getColumn(nRow, "증권번호");
	var orignWorkDate		= ds_payTarget.getColumn(nRow, "업적년월");
	var orignDeptCd			= ds_payTarget.getColumn(nRow, "점포코드");
	var orignSawonCd		= ds_payTarget.getColumn(nRow, "사원코드");
	
	var orignDivPayTotal	= ds_payTarget.getColumn(nRow, "분급총수수료");
	var orignDivPay			= Math.round(orignDivPayTotal / 12);
	var orignPayDefer		= orignDivPayTotal - orignDivPay;
	var orignDivPayDeduct	= 0;
	
	for(var i = 1; i <= 12; i++) {
		if(i == 1) {
			orignDivPayDeduct = orignDivPayTotal;
		} else {
			orignDivPayDeduct = 0;
		}
	
		mRow = ds_payTarget_his.addRow();
		ds_payTarget_his.setColumn(mRow, "보험사코드",			orignInsCd);
		ds_payTarget_his.setColumn(mRow, "증권번호",			orignContCd);
		ds_payTarget_his.setColumn(mRow, "분급지급년월",		Base.date.addMonth(orignWorkDate + "01", i));
		ds_payTarget_his.setColumn(mRow, "점포코드",			orignDeptCd);
		ds_payTarget_his.setColumn(mRow, "사원코드",			orignSawonCd);
		ds_payTarget_his.setColumn(mRow, "업적년월",			orignWorkDate);
		
		ds_payTarget_his.setColumn(mRow, "분급수수료총액",	orignDivPayTotal);
		ds_payTarget_his.setColumn(mRow, "분급액",				orignDivPay);
		ds_payTarget_his.setColumn(mRow, "지급보류액",			orignPayDefer);
		ds_payTarget_his.setColumn(mRow, "분할지급차감액",	orignDivPayDeduct);
		ds_payTarget_his.setColumn(mRow, "분할지급액",			orignDivPay - orignDivPayDeduct);
		
		ds_payTarget_his.setColumn(mRow, "분할지급회차",		i);
		ds_payTarget_his.setColumn(mRow, "분할대상여부",		"T");
		ds_payTarget_his.setColumn(mRow, "차감지급완료여부",	"F");
		
		orignPayDefer = orignPayDefer - orignDivPay;
	}
}

// 분할지급이력 전체삭제
function fn_hisAllDel() {
	var insureCode		= ds_payTarget.getColumn(ds_payTarget.rowposition, "보험사코드");
	var contractCode	= ds_payTarget.getColumn(ds_payTarget.rowposition, "증권번호");
	
	// 지급완료건이 있는지 체크
	if(ds_payTarget_his.rowcount == 0) {
		comSys.showMsg("삭제할 이력이 없습니다.", "I");
		return;
	}
	
	var chkDel = true;
	
	for(var i = 0; i < ds_payTarget_his.rowcount; i++) {
		if(ds_payTarget_his.getColumn(i, "차감지급완료여부") == "T") {
			chkDel = false;
		}
	}
	
	if(!chkDel) {
		comSys.showMsg("이미 지급 완료된 건이 존재해 삭제할 수 없습니다.", "I");
		return;
	}

	// 저장 확인 메세지
    if(comSys.showMsg("전체이력을 삭제하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addMulti("pay:DistributeTargetSecurity_his_ad", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_payTarget_his"
			, ""								// outDs
			, "보험사코드="	+ insureCode
			  + " 증권번호="	+ contractCode	// args
			, "fn_afterHisDelete"
			, false
		);
	}
}


// 조회 호출
function fn_search2() {  // 
	var sDeptCd = fn_ogranLastVal2();
    var sDate   = div_search2.cp_monthCal00.getData();
	ds_input2.setColumn(0, "조회구분",			Tab01.tabindex);
	ds_input2.setColumn(0, "점포코드",			sDeptCd); // CD_DEPT 담기
	ds_input2.setColumn(0, "업적년월",			sDate);  
	ds_input2.setColumn(0, "보험사코드",		div_search2.cbo_insure.value);
	ds_input2.setColumn(0, "계약시작일자",	div_search2.cp_periodCal.getData()[0]);
	ds_input2.setColumn(0, "계약종료일자",	div_search2.cp_periodCal.getData()[1]);
	 
	 
	fsp_clear();
	fsp_addSearch("pay:DistributeTargetSecurity_s2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"		// inDs
		, fv_DsTxt2 + "=ds_output3"	// outDs
		, ""						// args
		, "fn_afterSearch2"
		, true
	);
}


// 지급대상등록
function fn_addPayTarget() {
	var nRow;
	var regiYN = "N";
	
	for(var i = 0; i < ds_newContract.rowcount; i++) {
		if(ds_newContract.getColumn(i, "분급대상") == "1") {
			for(var j = 0; j < ds_payTarget.rowcount; j++) {
				if(ds_payTarget.getColumn(j, "보험사코드") == ds_newContract.getColumn(i, "보험사코드")
					&& ds_payTarget.getColumn(j, "증권번호") == ds_newContract.getColumn(i, "증권번호")) {
					regiYN = "Y";
				}
			}
			
			if(regiYN == "N") {
				nRow = ds_payTarget.addRow();
				ds_payTarget.setColumn(nRow, "보험사코드",		ds_newContract.getColumn(i, "보험사코드"));
				ds_payTarget.setColumn(nRow, "보험사명",		ds_newContract.getColumn(i, "보험사명"));
				ds_payTarget.setColumn(nRow, "증권번호",		ds_newContract.getColumn(i, "증권번호"));
				ds_payTarget.setColumn(nRow, "업적년월",		ds_newContract.getColumn(i, "업적년월"));
				ds_payTarget.setColumn(nRow, "점포코드",		ds_newContract.getColumn(i, "점포코드"));
				ds_payTarget.setColumn(nRow, "지점명",			ds_newContract.getColumn(i, "지점명"));
				ds_payTarget.setColumn(nRow, "사원코드",		ds_newContract.getColumn(i, "모집인사원코드"));
				ds_payTarget.setColumn(nRow, "사원명",			ds_newContract.getColumn(i, "모집인사원명"));
				ds_payTarget.setColumn(nRow, "계약일자",		ds_newContract.getColumn(i, "계약일자"));
				ds_payTarget.setColumn(nRow, "납입방법",		ds_newContract.getColumn(i, "납입방법"));
				ds_payTarget.setColumn(nRow, "월보험료",		ds_newContract.getColumn(i, "합계보험료"));
				ds_payTarget.setColumn(nRow, "환산보험료",		ds_newContract.getColumn(i, "환산성적"));
				ds_payTarget.setColumn(nRow, "분급총수수료",	ds_newContract.getColumn(i, "수수료합계") - ds_newContract.getColumn(i, "미임차수수료"));
				ds_payTarget.setColumn(nRow, "대상여부",		"T");
			}
		}
	}
}

// 환수대상등록
function fn_addReturnTarget() {
	var nRow;
	var regiYN = "N";
	 
	
	for(var i = 0; i < ds_returnResul.rowcount; i++) {
		if(ds_returnResul.getColumn(i, "분급대상") == "1") {
			for(var j = 0; j < ds_returnTarget.rowcount; j++) {
				if(ds_returnTarget.getColumn(j, "보험사코드") == ds_returnResul.getColumn(i, "보험사코드")
					&& ds_returnTarget.getColumn(j, "증권번호") == ds_returnResul.getColumn(i, "증권번호")) {
					regiYN = "Y";
				} else {
					regiYN = "N";
				}
			}
			
			if(regiYN == "N") {
				nRow = ds_returnTarget.addRow();
				ds_returnTarget.setColumn(nRow, "보험사코드",		ds_returnResul.getColumn(i, "보험사코드"));
				ds_returnTarget.setColumn(nRow, "보험사명",			ds_returnResul.getColumn(i, "보험사명"));
				ds_returnTarget.setColumn(nRow, "증권번호",			ds_returnResul.getColumn(i, "증권번호"));
				
				ds_returnTarget.setColumn(nRow, "환수처리분급년월",	ds_returnResul.getColumn(i, "업적년월"));
				
				ds_returnTarget.setColumn(nRow, "점포코드",			ds_returnResul.getColumn(i, "점포코드"));
				ds_returnTarget.setColumn(nRow, "지점명",			ds_returnResul.getColumn(i, "지점명"));
				ds_returnTarget.setColumn(nRow, "사원코드",			ds_returnResul.getColumn(i, "모집인사원코드"));
				ds_returnTarget.setColumn(nRow, "사원명",			ds_returnResul.getColumn(i, "모집인사원명"));
				ds_returnTarget.setColumn(nRow, "계약일자",			"");
				ds_returnTarget.setColumn(nRow, "납입방법",			"");
				ds_returnTarget.setColumn(nRow, "월보험료",			"0");
				ds_returnTarget.setColumn(nRow, "환산보험료",		"0");
				ds_returnTarget.setColumn(nRow, "환산총수수료",		"0");
			}
		}		
	}
	alert(" 환수대상에, [환수처리분급월]을 업적년월 + 1개월로 수정해주세요 ! ");
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원조회 팝업 호출
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("사원코드", "사원명");
}

// 사원조회란 삭제
function div_search_btn_clearSawon_onclick(obj:Button,  e:ClickEventInfo) {
	ds_input.setColumn(0, "사원코드", "");
	ds_input.setColumn(0, "사원명", "");
}


// 분할지급 이력 조회 호출
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	fn_searchHis();
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	fn_setting(obj.tabindex);
}


// 일괄생성
function Tab00_tabpage1_btn_batchCreate_onclick(obj:Button,  e:ClickEventInfo) {
	fn_batchProc();
}

// 제외처리 호출
function Tab00_tabpage1_btn_exceptHis_onclick(obj:Button,  e:ClickEventInfo) {
	fn_exceptHis();
}

// 환수처리 호출
function Tab00_tabpage2_btn_returnHis_onclick(obj:Button,  e:ClickEventInfo){
	fn_returnHis();
}

// 행삭제
function Tab00_tabpage1_btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	if(fv_Ds.rowcount == 0) return;
	
	if(ds_payTarget_his.rowcount > 0) {
		comSys.showMsg("이미 등록된 분할 지급 이력 자료가 존재합니다.\n\n분할지급이력 자료를 먼저 삭제하세요!", "I");
		return;
	}
	
	fv_Ds.enableevent = false;
	fv_Ds.deleteRow(fv_Ds.rowposition);
	fv_Ds.enableevent = true;
	
	fn_searchHis();
}


// 이력 전체추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	fn_addHis();
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_payTarget_his);
}

// 이력 전체삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	fn_hisAllDel();
}


// 신계약 및 환수/부활 조회
function div_search2_btn_select_onclick(obj:Button,  e:ClickEventInfo) {
	fn_search2();
}


// 탭 변경
function Tab01_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	fn_setting2(obj.tabindex);
}


// 지급대상등록
function div_search2_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	if(Tab01.tabindex == 0) {
	    ds_payTarget.enableevent = false; // 트랜젝션중복방지..
		fn_addPayTarget();
		ds_payTarget.enableevent = true;
	} else if(Tab01.tabindex == 1) {
	    ds_returnTarget.enableevent=false;
		fn_addReturnTarget();
		ds_returnTarget.enableevent=true;
	}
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