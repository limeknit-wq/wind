/********************************************************************************
 * Name			: SawonFPUpload.xfdl
 * Title		: FP 인사 업로드
 * Desc			: FP 인사 업로드
 * 작성자		: JM,Oh
 * 작성일		: 2016.04.11
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 4;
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

// 오늘날짜 셋팅 변수
var objDate, fv_sDate;

// Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DsTxt, fv_FspName;
var fv_cntTxt, fv_Grd, fv_saveBtn;
var fv_sampleDs, fv_sampleGrd, fv_sampleTitle;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	//gv_action = 'TEST_KGA_MAIN';
	
	
	// 오늘날짜 가져오기
	objDate = new Date();
	fv_sDate = objDate.toFormatString("%Y%m%d");

	gfn_loadForm(obj);
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	fv_Ds = ds_societyEntryErase;
	//fv_DsTxt = "ds_societyEntryErase";
	//fv_FspName = "SawonFPUpload_societyEntryErase";
	fv_DsTxt = "ds_societyEntryErase";
	fv_FspName = "SawonFPUpload_societyEntryErase";
	
	fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
	fv_Grd = Tab00.tabpage1.grd_list;
	//fv_saveBtn = Tab00.tabpage1.btn_saveDB;
	
	fv_sampleDs = ds_se_sample;
	fv_sampleGrd = Tab00.tabpage1.grd_list00;
	fv_sampleTitle = "협회등록양식";
	
	// 리스트 화면에서 받아온 아규먼트 정보
	try {
		fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	} catch(ex) {}
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search() {

	


	var sDeptCd = fn_ogranLastVal();

	ds_input.setColumn(0, "업적년월",		div_search.cp_monthCal.getData());
	ds_input.setColumn(0, "등록시작일자",	div_search.cp_periodWorkDate.getData()[0]);
	ds_input.setColumn(0, "등록종료일자",	div_search.cp_periodWorkDate.getData()[1]);
	ds_input.setColumn(0, "점포코드",		sDeptCd); // CD_DEPT 담기
	
	fsp_clear();
	fsp_addSearch("insaorg:" + fv_FspName + "_s", false);
	
	
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_DsTxt + "=ds_output"		// outDs
		, "등록사원코드=" + gv_userId	// args
		, "fn_afterSearch"
		, true
	);
	
	
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(fv_Ds)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
    // 밸리데이션 체크
    if(!comValid.isValid(fv_Grd)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		
//trace(fv_FspName);
		fsp_addSave(
			"insaorg:" + fv_FspName + "_u"		// insert
			, "insaorg:" + fv_FspName + "_u"	// update
			, "insaorg:" + fv_FspName + "_d"	// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, "" 
			, 0 
			, "N"								// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=" + fv_DsTxt + ":U"	// inDs
			, ""								// outDs
			, "등록사원코드=" + gv_userId		// args
			, "fn_afterSave"
			, false
		);
	}
}

/**
 * 출력 호출
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	/*var exFileName = "";
	exFileName = fv_ExFileName + " (" + div_search.cp_periodCal.getData()[0] + "~" + div_search.cp_periodCal.getData()[1] + ")";

	comSys.exportExcel(fv_ExGrd, exFileName, "Sheet1", false);*/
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
	//fv_saveBtn.enable = false;
}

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

/**
 * 업로드 대상 사원의 조직 조회 콜백
 */
function fn_afterSearchSawonOrg() {
	for(var i = 0; i < fv_Ds.rowcount; i++) {
		nRow = ds_sawonList.findRow("사원코드", fv_Ds.getColumn(i, "사원코드"));
		fv_Ds.setColumn(i, "본부명",	ds_sawonList.getColumn(nRow, "본부명"));
		fv_Ds.setColumn(i, "지사명",	ds_sawonList.getColumn(nRow, "지사명"));
		fv_Ds.setColumn(i, "지점명",	ds_sawonList.getColumn(nRow, "지점명"));
		fv_Ds.setColumn(i, "팀명",		ds_sawonList.getColumn(nRow, "팀명"));
		
		if(Tab00.tabindex == 1) {
			fv_Ds.setColumn(i, "재직여부",	ds_sawonList.getColumn(nRow, "재직여부"));
		}
	}
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		//div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
		fn_search();
	}
}

/**
 * 업로드 저장 콜백
 */
function fn_afterUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		//div_search.exOrg_dept.exFn_compoClear(); // 조직콤포넌트 초기화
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

// Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
function fn_allReset(tIdx) {
	switch(tIdx) {
		case 0 :	// 협회등록말소
			fv_Ds = ds_societyEntryErase;
			fv_DsTxt = "ds_societyEntryErase";
			fv_FspName = "SawonFPUpload_societyEntryErase";
			
			fv_cntTxt = Tab00.tabpage1.sta_gridListCnt;
			fv_Grd = Tab00.tabpage1.grd_list;
			//fv_saveBtn = Tab00.tabpage1.btn_saveDB;
			
			fv_sampleDs = ds_se_sample;
			fv_sampleGrd = Tab00.tabpage1.grd_list00;
			fv_sampleTitle = "협회등록말소양식";
			
			div_search.sta_monthCal.visible = false;
			div_search.cp_monthCal.visible = false;
			break;
			
		case 1 :	// 특별위촉
			fv_Ds = ds_specialAppoint;
			fv_DsTxt = "ds_specialAppoint";
			fv_FspName = "SawonFPUpload_specialAppoint";
			
			fv_cntTxt = Tab00.tabpage2.sta_gridListCnt;
			fv_Grd = Tab00.tabpage2.grd_list;
			//fv_saveBtn = Tab00.tabpage2.btn_saveDB;
			
			fv_sampleDs = ds_sa_sample;
			fv_sampleGrd = Tab00.tabpage2.grd_list00;
			fv_sampleTitle = "특별위촉대상양식";
			
			div_search.sta_monthCal.visible = true;
			div_search.cp_monthCal.visible = true;
			break;
			
		case 2 :	// FP자격증
			fv_Ds = ds_FPLicense;
			fv_DsTxt = "ds_FPLicense";
			fv_FspName = "SawonFPUpload_FPLicense";
			
			fv_cntTxt = Tab00.tabpage3.sta_gridListCnt;
			fv_Grd = Tab00.tabpage3.grd_list;
			//fv_saveBtn = Tab00.tabpage3.btn_saveDB;
			
			fv_sampleDs = ds_FPL_sample;
			fv_sampleGrd = Tab00.tabpage3.grd_list00;
			fv_sampleTitle = "FP자격증등록양식";
			
			div_search.sta_monthCal.visible = false;
			div_search.cp_monthCal.visible = false;
			break;
			
		case 3 :	// FP위촉계약서
			fv_Ds = ds_FPAppointContract;
			fv_DsTxt = "ds_FPAppointContract";
			fv_FspName = "SawonFPUpload_FPAppointContract";
			
			fv_cntTxt = Tab00.tabpage4.sta_gridListCnt;
			fv_Grd = Tab00.tabpage4.grd_list;
			//fv_saveBtn = Tab00.tabpage4.btn_saveDB;
			
			fv_sampleDs = ds_FPA_sample;
			fv_sampleGrd = Tab00.tabpage4.grd_list00;
			fv_sampleTitle = "FP위촉계약서양식";
			
			div_search.sta_monthCal.visible = false;
			div_search.cp_monthCal.visible = false;
			break;
			
		case 4 :	// 교육이수
			fv_Ds = ds_EDULicense;
			fv_DsTxt = "ds_EDULicense";
			fv_FspName = "SawonEDUUpload_EDULicense";
			
			fv_cntTxt = Tab00.tabpage5.sta_gridListCnt;
			fv_Grd = Tab00.tabpage5.grd_list;
			//fv_saveBtn = Tab00.tabpage3.btn_saveDB;
			
			fv_sampleDs = ds_EDU_sample;
			fv_sampleGrd = Tab00.tabpage5.grd_list00;
			fv_sampleTitle = "교육이수등록양식";
			
			div_search.sta_monthCal.visible = false;
			div_search.cp_monthCal.visible = false;
			break;
			
			
	}
}

// Excel Upload 함수
function fnc_exUpload() {
	fv_Ds.deleteAll();
	fv_Ds.clearData();
	ds_sawonList.deleteAll();
	ds_sawonList.clearData();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);

    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, fv_DsTxt, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc > -1) {
		fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);

		/*
		if(fv_Ds.rowcount > 0) {
			fv_saveBtn.enable = true;
		}
		*/

		// 대상 사원의 조직 가져오기
		fsp_clear();
		fsp_addSearch("insaorg:sawonOrg_s", false);
		// connect the server 
		fsp_callService(
			""
			, ""
			, "ds_input=" + fv_DsTxt	// inDs
			, "ds_sawonList=ds_output"	// outDs
			, ""						// args
			, "fn_afterSearchSawonOrg"
			, true
		);
	}
	
	this.setWaitCursor(false, true);
}



// Excel Upload 저장
function fnc_exUploadSave() {
    // 밸리데이션 체크
    if(!comValid.isValid(fv_Grd)) return;
   
    // 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addMulti("insaorg:" + fv_FspName + "_u", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=" + fv_DsTxt
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args 
			, "fn_afterUploadSave"
			, false
		);
	}
}

// 사원조회 팝업
function fn_searchSawon() {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		fv_Ds.setColumn(fv_Ds.rowposition, "사원코드",	rtn[0]);
		fv_Ds.setColumn(fv_Ds.rowposition, "사원명",	rtn[1]);
		
		fv_Ds.setColumn(fv_Ds.rowposition, "본부명",	rtn[6]);
		fv_Ds.setColumn(fv_Ds.rowposition, "지사명",	rtn[8]);
		fv_Ds.setColumn(fv_Ds.rowposition, "지점명",	rtn[10]);
		fv_Ds.setColumn(fv_Ds.rowposition, "팀명",		rtn[12]);
		
		if(Tab00.tabindex == 1) {
			fv_Ds.setColumn(fv_Ds.rowposition, "재직여부",	rtn[22]);
		}
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * Tabpage 변경 시 마다 Target Dataset, 조회결과 Text Obj, Grid, FspName 변경
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	fn_allReset(obj.tabindex);
}


// 사원코드 중복체크
function btn_chkSaCode_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_Ds.getRowCount();
	var sTmp = "";
	var sameVal = "N";
	var chkVal = "0";
	var chkCnt = 0;
	var chkCan = false;
	
	var schTxt = fv_Grd.getCellProperty("Head", 4, "text");
	
	fv_Grd.redraw(false);
	fv_Ds.enableevent = false;
	
	if(schTxt.indexOf("▲") > -1 || schTxt.indexOf("▼") > -1) {
		chkCan = true;
	}
	
	/*if(!chkCan) {
		comSys.showMsg("사번을 먼저 정렬해주세요.", "I");
		return;
	}*/
	
	for(var i = 0; i < icnt; i++) {
		if(sTmp == fv_Ds.getColumn(i, "사원코드")) {
			sameVal = "Y";
			
			fv_Ds.setColumn(i - 1, "사원코드중복여부", sameVal);
			
			chkCnt = chkCnt + 1;
		} else {
			sameVal = "N";
		}
		
		
		sTmp = fv_Ds.getColumn(i, "사원코드");
		fv_Ds.setColumn(i, "사원코드중복여부", sameVal);
	}
	
	if(chkCnt == 0) {
		comSys.showMsg("중복된 사번이 없습니다.", "I");
	} else {
		comSys.showMsg("중복된 사번이 " + chkCnt + "건 발견되었습니다.", "I");
	}
	
	fv_Grd.redraw(true);
	fv_Ds.enableevent = true;
}

// 사원코드 중복표시 제거
function btn_chkSaCodeDel_onclick(obj:Button,  e:ClickEventInfo) {
	var icnt = fv_Ds.getRowCount();
	
	fv_Grd.redraw(false);
	fv_Ds.enableevent = false;
	
	for(var i = 0; i < icnt; i++) {
		fv_Ds.setColumn(i, "사원코드중복여부", "N");
	}
	
	fv_Grd.redraw(true);
	fv_Ds.enableevent = true;
}


/**
 * 엑셀 양식받기
 */
function btn_exSample_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.exportExcel2(fv_sampleGrd, fv_sampleTitle, "Sheet1", false);
}

/**
 * 엑셀 업로드
 */
function btn_loadFile_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_exUpload();
}

/**
 * 업로드 저장
 */
function btn_saveDB_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_exUploadSave();
}


// 행추가
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	fv_Ds.addRow();
}

// 행삭제
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	fv_Ds.deleteRow(fv_Ds.rowposition);
}


// 그리드 클릭
function grd_list_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var nRow = fv_Ds.getRowType(fv_Ds.rowposition);
	
	if(e.col == 5 && nRow == 2) {
		fn_searchSawon();
	}
}

/**
* 엑셀
**/

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabindex == 0){
		
		var dts = ds_list1;
	} else {
		
		var dts = ds_list2;
	}
	fnc_exUpload();
}

//양식다운로드
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabindex == 0){
		
		var nmGrid = "Tab00.tabpage1.grd_list00";
		var Grid = Tab00.tabpage1.grd_list00;
	} else {
		
		var nmGrid = "Tab00.tabpage2.grd_list";
		var Grid = Tab00.tabpage2.grd_list;
	}
	//comSys.ExportMultSheet("인사관련업로드_", nmGrid+"::업로드폼::TITLE1,Tab00.tabpage1.grd_list00::(참고)보험사명::TITLE2"); //Sheet1 여러개일 때
	comSys.exportExcel2(Grid, "", "인사관련업로드_", false);

}

// Excel Upload 함수

// Excel Upload 함수
function fnc_exUpload() {
	ds_list1_excelUp.deleteAll();
	ds_list1_excelUp.clearData();
	ds_list1.deleteAll();
	ds_list1.clearData();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    //this.setWaitCursor(true, true);

    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, "ds_list1_excelUp", 1, 1, 0,4] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc > -1) {
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list1_excelUp);

 		for(var i = 0; i < ds_list1_excelUp.rowcount; i++) {
 			var sCode = ds_list1_excelUp.getColumn(i, '협회고유번호');
 			var nRow = ds_list1.addRow(); //ds_list에 생성
 			ds_list1.copyRow(nRow, ds_list1_excelUp, i);
 		}
// 			
// 			// 대상 사원의 조직 가져오기
// 			fsp_clear();
// 			fsp_addSearch("10.metlife/insaorg:sawonOrg_s2", false);
// 			// connect the server 
// 			fsp_callService(
// 				""
// 				, ""
// 				, ""  	// inDs
// 				, "ds_sawonList=ds_output"	// outDs
// 				, "협회고유번호="+sCode+" 순서="+i						// args
// 				, "fn_afterSearchSawonOrg"
// 				, true
// 				, ''
// 				, true
// 			);
// 		
// 		}
	
		
	}
	
	//this.setWaitCursor(false, true);
}



