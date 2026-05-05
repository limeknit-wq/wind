/********************************************************************************
 * Name			: NewReceiptionJisa.xfdl
 * Title		: 지사 신계약 업로드
 * Desc			: 지사 신계약 업로드
 * 작성자		: JM,Oh
 * 작성일		: 2017.09.18
 * 변경사항		: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

// 날짜 변수 설정
var today, firstDate, lastDate;
var bToday, bFirstDate, bLastDate;
var aToday;

// 계약업로드에 사용되는 전역변수 설정
// Tabpage 1 용 변수
var fv_fspName, fv_fspName_del, fv_fspName_app;
var fv_targetDs, fv_targetDsTxt, fv_outputGrd;
var fv_callBackfnc, fv_callBackfnc_del, fv_callBackfnc_app;

// Tabpage 2 용 변수
var fv_fspSchName;
var fv_schDs, fv_schDsTxt;

var fv_arg;

var fv_sCdDept = "";
var fv_deptLevel = 1;
var fv_deptCode  = '0000000000'; // 회사전체..코드

// DB에 분할 업로드를 위한 전역변수 설정
var fv_iDatsetCnt_org	= 0;
var fv_iDatsetCnt		= 0;
var fv_iRowDisplayCnt	= 0;
var fv_iProcCnt			= 1000;	// DB에 한번에 올리는 처리건수

// 보종 매칭 여부
var BJMatchDone = false;

// 공통으로 사용되는 전역변수 선언
var commArg;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

    var param = [
		{code:"IS01",	dsName:"ds_excel_insure",	targetObj:Tab00.tabpage1.Grid01}
		,{code:"IS01",	dsName:"ds_insure",			targetObj:""}
		,{code:"IS01",	dsName:"ds_IS01_2",  		targetObj:Tab00.tabpage1.exGrid_longNewCon,	bindcolumn:"보험사코드",edit:true}
		,{code:"IS01",	dsName:"ds_IS01_2",  		targetObj:Tab00.tabpage2.grd_conNewLongList,	bindcolumn:"보험사코드",edit:true}
		,{code:"IS39",	dsName:"ds_IS39_2",  		targetObj:Tab00.tabpage1.exGrid_longNewCon,	bindcolumn:"납입방법",edit:true}
		,{code:"IS62",	dsName:"ds_IS62_2",  		targetObj:Tab00.tabpage1.exGrid_longNewCon,	bindcolumn:"수금방법",edit:true}
		,{code:"IS139",	dsName:"ds_IS139_2",  		targetObj:Tab00.tabpage1.exGrid_longNewCon,	bindcolumn:"계약상태",edit:true}
		,{code:"IS139",	dsName:"ds_IS139_2",  		targetObj:Tab00.tabpage2.grd_conNewLongList,	bindcolumn:"계약상태",edit:false}
		,{code:"IS39",	dsName:"ds_IS39_2",  		targetObj:Tab00.tabpage2.grd_conNewLongList,	bindcolumn:"납입방법",edit:false}
		,{code:"IS62",	dsName:"ds_IS62_2",  		targetObj:Tab00.tabpage2.grd_conNewLongList,	bindcolumn:"수금방법",edit:false}
		,{code:"IS139",	dsName:"ds_IS139_2",  		targetObj:Tab00.tabpage4.exGrid00,	bindcolumn:"계약상태",edit:false}
		,{code:"IS39",	dsName:"ds_IS39_2",  		targetObj:Tab00.tabpage4.exGrid00,	bindcolumn:"납입방법",edit:false}
		,{code:"IS62",	dsName:"ds_IS62_2",  		targetObj:Tab00.tabpage4.exGrid00,	bindcolumn:"수금방법",edit:false}
	]
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:Tab00.tabpage2.div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..	
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	lastDate = today.substring(0, 6) + Base.date.getLastDayOfMonth(today);		// 오늘날짜 기준 마지막날
	
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	aToday = Base.date.addMonth(today, 1);										// 1개월 후

	// TAB - 업로드통계조회 작얼일자짜 셋팅
	Tab00.tabpage4.div_search.cp_periodConDate.setData([firstDate, today]);
	
	// 계약업로드에 사용되는 전역변수 초기 설정
	/*********************** Tabpage 1 ***********************/
// 	fv_fspName			= "ContractUpload_newLongJisa_i";
// 	fv_fspName_del		= "ContractUpload_newLongJisa_d";
// 	fv_fspName_app		= "ContractUpload_newLongJisa_a";
	fv_fspName			= "ContractUpload_newLongSadan_i";
	fv_fspName_del		= "ContractUpload_newLongSadan_d";
	fv_fspName_app		= "ContractUpload_newLongSadan_a";
	
	fv_targetDs			= ds_longNewCon;
	fv_targetDsTxt		= "ds_longNewCon";
	fv_outputGrd		= Tab00.tabpage1.exGrid_longNewCon;
	
	fv_callBackfnc 		= "fn_afterConSave";
	fv_callBackfnc_del	= "fn_afterConDelete";
	fv_callBackfnc_app	= "fn_afterConApply";
	
	Tab00.tabpage1.exGrid_basicNewCon.position2	= "absolute l:0 r:0 t:38 b:42";
	
	// 그리드 Validation 체크
// 	Tab00.tabpage1.exGrid_longNewCon.valid		= "보험사명|required^증권번호|required^사원코드|required^보종|required";
// 	Tab00.tabpage1.exGrid_basicNewCon.valid		= "보험사명|required^증권번호|required^사원코드|required^보종|required";
	
	/*********************** Tabpage 2 ***********************/
	//fv_fspSchName		= "ContractUpload_newLongJisa_s";
	fv_fspSchName		= "ContractUpload_newLongSadan_s";
	
	fv_schDs			= ds_conNewLongList;
	fv_schDsTxt			= "ds_conNewLongList";
	
//	Tab00.tabpage2.grd_conBasicList.position2	= "absolute l:0 r:0 t:97 b:0.37%";
	
	// 2017.12.21 K성적 항목 감춤
	//Tab00.tabpage2.grd_conNewLongList.setFormatColProperty(16, "size", 0);
	
	/*********************** Tabpage 4 ***********************/
// // 	fv_fspSchName		= "ContractUpload_newLongJisa_s";
// // 	
// // 	fv_schDs			= ds_conNewLongList;
// // 	fv_schDsTxt			= "ds_conNewLongList";
// // 	
// // 	Tab00.tabpage2.grd_conBasicList.position2	= "absolute l:0 r:0 t:97 b:0.37%";
	
	// 공통으로 사용되는 전역 변수 설정
	commArg = "등록사원코드=" + gv_userId;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
  * 조회
  */
function fn_search() {
	var nTabIndex = Tab00.tabindex;
	
	if(nTabIndex == 0) { // 업로드
		comSys.showMsg("업로드한 결과는 탭[업로드 결과] 에서 보실수있습니다.", "I");
		return;
	} else if(nTabIndex == 1) { // 업로드 결과
		Tab00.tabpage2.grd_conNewLongList.clear();
		fn_searchResult();
		
	} else { // 업로드 통계조회
		fn_statistics();
	}
}

/**
 * 저장 호출
 */
function fn_save() {

	var confirmMSG;
	var BusinessCD = Tab00.tabpage1.div_search.exOrg_dept.getData()[0].code; //사업단 코드
	

	if(Tab00.tabindex == 0) { //업로드 TAB
		if(!comValid.isValid(fv_outputGrd)) return;
		
		var nDate	= Tab00.tabpage1.div_search.cp_dayCal.getData();
		var nDelChk	= Tab00.tabpage1.div_search.delChk.value;
		
		// 저장할(변경또는 추가) 데이터가 없으면 취소
		if(fv_targetDs.rowcount == 0) {
			comSys.showMsg("I0010","I");
			return;
		}
		
		confirmMSG = "데이터 업로드를 진행합니다.";
	
		if(nDelChk == "Y") {
			confirmMSG += "\n" + nDate.substring(0, 4) + "년 " + nDate.substring(4, 6) + "월";
			confirmMSG += " 자료 중에 업로드한 사원이 소속된 " + nLvlTxt.replace("레벨", "") + "의 자료만 삭제된 후 저장됩니다.";
		}
		
		confirmMSG += "\n\n계속하시겠습니까?";
		
		// 저장하시겠습니까 질의
		if(comSys.showMsg(confirmMSG, "Q")) {
			
			if(nDelChk == "Y") {
				fv_arg = "구분="			+ nLvlGbn + "D";
				fv_arg += " 작업일자="	+ nDate;
				fv_arg += " "			+ commArg;
				
				fsp_clear();
				fsp_addSingle("contract:" + fv_fspName_del, "", 0, "N");
				// 서버 호출 
				fsp_callService(
					""
					, ""
					, "ds_input="
					, ""					// outDs
					, fv_arg				// args 
					, fv_callBackfnc_del
					, false
				);
			} else {
				fv_arg = "구분=I";
// 	 			fv_arg += " 작업일자="	+ nDate;
// 	 			fv_arg += " 사업단="	+ BusinessCD;
				fv_arg += " "			+ commArg;
				
				fsp_clear();
				fsp_addSave(
					"contract:"+fv_fspName					// insert
					, "contract:"+fv_fspName				// update
					, ""									// delete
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
					, "ds_input="+fv_targetDsTxt+":A"					// inDs
					, ""									// outDs
					, fv_arg								// args 
					, fv_callBackfnc_del
					, false
				);
			}			
		}
	} else { // Tab00.tabindex == 1 //업로드결과 TAB
		
		// 저장할(변경또는 추가) 데이터가 없으면 취소
		if(!comSys.isDsUpdateChk(ds_conNewLongList)) {
			comSys.showMsg("I0010","I");
			return;
		}
		
		// 저장하시겠습니까 질의
		if(comSys.showMsg("C0001", "Q")) {
			fsp_clear();
			fsp_addSave(
				"contract:ContractUpload_conNewLongList_i"		// insert
				, "contract:ContractUpload_conNewLongList_i"	// update
				, ""									// delete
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
				, "ds_input=ds_conNewLongList:U"		// inDs
				, ""									// outDs
				, ""								// args 
				, "fn_afterSave"
				, false
			);
		}
	}
}

/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	var nTabIndex = Tab00.tabindex;
	
	if(nTabIndex == 0) { // 업로드
		
		comSys.showMsg("조회된 데이터가 없습니다. [업로드반영] 또는 [업로드 통계조회] 에서 받으십시오.","I");
		return;
		
	} else if(nTabIndex == 1) { // 업로드 반영
		
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")){
			comSys.exportExcel2(Tab00.tabpage2.grd_conNewLongList, "", "Sheet1", false);
			return;
		}
		
	} else { // 업로드 통계조회
		
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")){
			comSys.exportExcel2(Tab00.tabpage4.exGrid00, "", "Sheet1", false);
			return;
		}
	}
	
}


/* Tabpage 3 CALLBACK FUNCTION 영역 시작 */
// 조회 Callback
function fn_afterUploadSearch(ErrorCode, ErrorMsg) {
	fv_cntTxt.text = comSys.getGridRowCntText(fv_schDs);
	ds_uploadLog.rowposition = -1;
}

// 조직 선택 Callback
function fn_ogranEvent() {
	var aData = Tab00.tabpage3.div_search.exOrg_dept.getData();

	var sDsColIdPx = "CD_DEPT";
	var sDsCplId;
	var sColIdx = "";
	
	for(var i = 0; i < fv_deptLevel; i++) {
		sColIdx = (i < 10) ? "0" + (i + 1) : (i + 1);
		sDsCplId = sDsColIdPx + sColIdx;
		ds_input.setColumn(0, sDsCplId, aData[i].code);
	}
}

// 업로드결과조회 저장 Callback
function fn_afterUploadSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}
/* Tabpage 3 CALLBACK FUNCTION 영역 끝 */

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/* Tabpage 1 영역 시작 */
// 계약 업로드 삭제 Callback
function fn_afterConDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		ds_longNewCon.clearData();
		//fn_saveDB();
	}
}

// // // // // // 계약 업로드 저장 Callback
// // // // // function fn_afterConSave(strSvcId, nErrorCode, strErrorMsg) {
// // // // // 	if(nErrorCode < 0) {
// // // // // 		comSys.showMsg("E0002", "E", [strErrorMsg]);
// // // // // 		this.setWaitCursor(false, true);
// // // // // 			 
// // // // // 		for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
// // // // // 			strDsName = "dsRAW_" + i;
// // // // // 			var v_rtnObj = this.removeChild(strDsName);
// // // // // 		}
// // // // // 	} else {
// // // // // 		fv_iDatsetCnt = fv_iDatsetCnt - 1;				// 디비처리횟수 - 1
// // // // // 		var iDsSeq = fv_iDatsetCnt_org - fv_iDatsetCnt;	// 디비처리횟수(org) - (디비처리횟수 - 1)
// // // // // 		strDsName = "dsRAW_" + iDsSeq;					// dsRAW_1 부터시작, dsRAW_0 은 위에서 첫번째로 처리함.
// // // // // 		var oDs = this.objects[strDsName];
// // // // // 		var iCnt = 0;
// // // // // 		
// // // // // 		if(iDsSeq == 0) iDsSeq = 1;
// // // // // 		
// // // // // 		if(fv_iRowDisplayCnt < fv_iProcCnt) {
// // // // // 			iCnt = fv_targetDs.rowcount;
// // // // // 		} else {
// // // // // 			iCnt = (fv_iRowDisplayCnt * iDsSeq);
// // // // // 		}
// // // // // 		
// // // // // 		nRow = ds_result_txt.addRow();
// // // // // 		ds_result_txt.setColumn(nRow, "결과", iCnt + " 번째 자료 업로드 되었습니다");
// // // // // 		
// // // // // 		if(fv_iDatsetCnt < 0) { // 완료...
// // // // // 			Tab00.tabpage1.grd_Proc.visible = false;
// // // // // 			ds_result_txt.clearData();
// // // // // 			
// // // // // 			for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
// // // // // 				strDsName = "dsRAW_" + i;
// // // // // 				var v_rtnObj = this.removeChild(strDsName);
// // // // // 			}
// // // // // 			
// // // // // 			comSys.showMsg("업로드가 완료되었습니다.", "I");
// // // // // 			fn_init();
// // // // // 			//fn_applyDB(); // 20200114 잠시주석
// // // // // 			return;
// // // // // 		}
// // // // // 		
// // // // // 		// DB처리..  
// // // // // 		if(fv_iDatsetCnt >= 0) {		  
// // // // // 			fn_dbproc("", strDsName, oDs);
// // // // // 		}
// // // // // 	}
// // // // // }

// // // // // // 계약 업로드 반영 Callback
// // // // // function fn_afterConApply(ErrorCode, ErrorMsg) {
// // // // // 	if(ErrorCode > 0) {
// // // // // 		comSys.showMsg("업로드한 데이터를 계약에 적용을 실패하였습니다.", "W", ["저장"]);
// // // // // 	} else {
// // // // // 		comSys.showMsg("업로드한 데이터를 계약에 적용하였습니다.", "I");
// // // // // 		fn_init();
// // // // // 	}
// // // // // }


// // // // // // 찾는 사원이 1명이면, 사원코드 자동셋팅 그 외에는 사원명 조회 팝업 호출
// // // // // function fn_afterAutoSearch() {
// // // // // 	var nRow, nSawon;
// // // // // 
// // // // // 	if(ds_sawonSimple.rowcount == 1) {
// // // // // 		fv_targetDs.setColumn(fv_targetDs.rowposition, "사원코드", ds_sawonSimple.getColumn(0, "사원코드"));
// // // // // 	} else {
// // // // // 		nRow	= fv_targetDs.rowposition;
// // // // // 		nSawon	= fv_targetDs.getColumn(nRow, "사원명");
// // // // // 		nDeptCd	= fn_ogranLastVal();
// // // // // 
// // // // // 		fn_schSawon("T", nSawon, nDeptCd, fv_targetDs, "사원코드", "사원명");
// // // // // 	}
// // // // // }
/* Tabpage 1 영역 끝 */

/* Tabpage 2 영역 시작 */
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(fv_schDs);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {

	if(ErrorCode <> 0) { // 실패
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004","I");
		fn_search();
	}
}

// 반영할 항목 선택 옵션 저장 콜백
function fn_afterMatchUdate(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) { // 실패
		comSys.showMsg("E0002", "W", ["매칭저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		
		if(nMatchVal == "BJ") {
			BJMatchDone = true;
		}
		
		fn_searchMatch();
	}
}
/* Tabpage 2 영역 끝 */

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = Tab00.tabpage1.div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = gv_DeptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}


// 이전월 및 다음월
function fn_setMonth(nMonthVal) {
	var nSDate		= div_search.cp_periodCal.getData()[0];
	var nEDate		= div_search.cp_periodCal.getData()[1];
	
	var nConvDate	= Base.date.addMonth(String(nSDate), nMonthVal);
	var nConvSDate	= Base.date.getFirstDate(nConvDate);											// 해당 월의 첫째날
	var nConvEDate	= String(nConvDate).substring(0, 6) + Base.date.getLastDayOfMonth(nConvDate);	// 해당 월의 마지막날
	
	div_search.cp_periodCal.setData([nConvSDate, nConvEDate]);
	div_search.cp_monthDelCal.setData(nConvSDate);
}

/* Tabpage 1 영역 시작 */
function fn_init() {
	ds_longNewCon.clearData();
	ds_longNewCon.deleteAll();
	
	ds_basicNewCon.clearData();
	ds_basicNewCon.deleteAll();
	
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(fv_targetDs);
}

// Excel Upload 함수
function fnc_exUpload(workDate,BusinessCD) {
	// Dataset 초기화
	fn_init();
	
	var sPath = comSys.fileDialog("LOAD", "", "");	
	this.setWaitCursor(true, true);

	fv_outputGrd.redraw(false);
	fv_targetDs.enableevent = false;

	var bSucc = comSys.oExtComp.excelMultiImportByIndex(
		sPath
		,[0, fv_targetDs.name, 1, 1, 0, 3] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
	);

	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(fv_targetDs);
	
	var nRow	= fv_targetDs.rowposition;
	var nSawon	= "";
	var nInsure	= "";	
	
	if(fv_targetDs.rowcount > 0) {
		// 영수일자, 보험개시일자, 보험종기일자 날짜 유형은 특정문자 replace 처리
		for(var i = 0; i < fv_targetDs.rowcount; i++) {

// 			fv_targetDs.setColumn(i, "계약일자", String(fv_targetDs.getColumn(i, "계약일자")).replace(" ", ""));
// 			fv_targetDs.setColumn(i, "계약일자", String(fv_targetDs.getColumn(i, "계약일자")).replace("/", ""));
// 			fv_targetDs.setColumn(i, "계약일자", String(fv_targetDs.getColumn(i, "계약일자")).replace(".", ""));
// 			fv_targetDs.setColumn(i, "계약일자", String(fv_targetDs.getColumn(i, "계약일자")).replace("-", ""));
// 			fv_targetDs.setColumn(i, "증권번호", String(fv_targetDs.getColumn(i, "증권번호")).replace(" ", ""));
// 			fv_targetDs.setColumn(i, "증권번호", String(fv_targetDs.getColumn(i, "증권번호")).replace("/", ""));
// 			fv_targetDs.setColumn(i, "증권번호", String(fv_targetDs.getColumn(i, "증권번호")).replace(".", ""));
// 			fv_targetDs.setColumn(i, "증권번호", String(fv_targetDs.getColumn(i, "증권번호")).replace("-", ""));
			
			fv_targetDs.setColumn(i, "사업단",		BusinessCD);
			fv_targetDs.setColumn(i, "작업일자"	,	workDate);
			fv_targetDs.setColumn(i, "보험사코드", String(fv_targetDs.getColumn(i, "보험사코드")).replace(" ", ""));
			fv_targetDs.setColumn(i, "보험사코드", String(fv_targetDs.getColumn(i, "보험사코드")).replace("/", ""));
			fv_targetDs.setColumn(i, "보험사코드", String(fv_targetDs.getColumn(i, "보험사코드")).replace(".", ""));
			fv_targetDs.setColumn(i, "보험사코드", String(fv_targetDs.getColumn(i, "보험사코드")).replace("-", ""));
			
			var fRow1 = ds_IS01_2.findRow("NM_CODE", fv_targetDs.getColumn(i, "보험사코드"));
			var fRowGetCol1 = comSys.transNullToEmpty(ds_IS01_2.getColumn(fRow1, "CD_CODE"));
			
			var fRow2 = ds_IS39_2.findRow("NM_CODE", fv_targetDs.getColumn(i, "납입방법"));
			var fRowGetCol2 = comSys.transNullToEmpty(ds_IS39_2.getColumn(fRow2, "CD_CODE"));
				
			var fRow3 = ds_IS62_2.findRow("NM_CODE", fv_targetDs.getColumn(i, "수금방법"));
			var fRowGetCol3 = comSys.transNullToEmpty(ds_IS62_2.getColumn(fRow3, "CD_CODE"));
			
			var fRow4 = ds_IS139_2.findRow("NM_CODE", fv_targetDs.getColumn(i, "계약상태"));
			var fRowGetCol4 = comSys.transNullToEmpty(ds_IS139_2.getColumn(fRow4, "CD_CODE"));
			
			fv_targetDs.setColumn(i, "보험사코드", fRowGetCol1);
			fv_targetDs.setColumn(i, "납입방법", fRowGetCol2);
			fv_targetDs.setColumn(i, "수금방법", fRowGetCol3);
			fv_targetDs.setColumn(i, "계약상태", fRowGetCol4);
			fv_targetDs.setColumn(i, "업로드유무", "Y");
			
// // // // // 			if(div_search.Radio00.index == 1) {
// // // // // 				fv_targetDs.setColumn(i, "영수일", String(fv_targetDs.getColumn(i, "영수일")).replace("/", ""));
// // // // // 				fv_targetDs.setColumn(i, "영수일", String(fv_targetDs.getColumn(i, "영수일")).replace(".", ""));
// // // // // 				fv_targetDs.setColumn(i, "영수일", String(fv_targetDs.getColumn(i, "영수일")).replace("-", ""));
// // // // // 				
// // // // // 				fv_targetDs.setColumn(i, "보험만기일", String(fv_targetDs.getColumn(i, "보험만기일")).replace("/", ""));
// // // // // 				fv_targetDs.setColumn(i, "보험만기일", String(fv_targetDs.getColumn(i, "보험만기일")).replace(".", ""));
// // // // // 				fv_targetDs.setColumn(i, "보험만기일", String(fv_targetDs.getColumn(i, "보험만기일")).replace("-", ""));
// // // // // 			}
		}
	}

	fv_outputGrd.redraw(true);
	fv_targetDs.enableevent = true;

	this.setWaitCursor(false, true);
}
// // // // // 
// // // // // // DB에 데이터 저장
// // // // // // (설정 값 만큼)건 단위로 나눠서 업로드
// // // // // function fn_saveDB() {
// // // // // 	var iRowCnt = fv_outputGrd.rowcount; 
// // // // // 	var iDbGridCnt = parseInt(iRowCnt / fv_iProcCnt);    
// // // // // 	var sLastGbn = "";
// // // // // 	var iRowRealCnt = 0;
// // // // // 	
// // // // // 	fv_iRowDatsetCnt = 0;
// // // // //     fv_iDatsetCnt = iDbGridCnt;
// // // // //     fv_iDatsetCnt_org = iDbGridCnt;
// // // // //     
// // // // //     // 업로드 진행 상태 창 보이기
// // // // // 	Tab00.tabpage1.grd_Proc.visible = true;
// // // // // 	
// // // // // 	ds_tmp.enableevent = false;
// // // // // 	ds_tmp.clearData();
// // // // // 	ds_tmp.deleteAll();
// // // // // 	ds_tmp.copyData(fv_targetDs, true);
// // // // // 	ds_tmp.enableevent = true;
// // // // //     
// // // // // 	for(var k = 0; k <= iDbGridCnt; k++) {
// // // // // 		var cColumnID, cColumnType;
// // // // // 	
// // // // // 		fv_iRowDatsetCnt = 0;
// // // // // 		sLastGbn = "";
// // // // // 		strDsName = "dsRAW_" + k;
// // // // // 		objDataset = new Dataset();
// // // // // 		objDataset.name = strDsName;
// // // // // 		this.addChild(strDsName, objDataset);
// // // // // 		
// // // // // 		for(var tmp = 0; ds_tmp < ds_tmp.colcount; tmp++) {
// // // // // 			cColumnID = ds_tmp.getColID(tmp);
// // // // // 			cColumnType = ds_tmp.getColumnInfo(cColumnID).type;
// // // // // 		
// // // // // 			objDataset.addColumn(cColumnID, cColumnType, "256");
// // // // // 		}
// // // // // 		 
// // // // // 		var row		= objDataset.addRow();
// // // // // 		iRowCnt		= fv_iProcCnt * (k);
// // // // // 		iRowCnt2	= fv_iProcCnt * (k + 1);
// // // // // 		
// // // // // 		if(iDbGridCnt == 0) {
// // // // // 			ds_tmp.filter("currow < " + iRowCnt2);
// // // // // 			objDataset.copyData(ds_tmp, true);
// // // // // 			sLastGbn = "Y";
// // // // // 		} else {
// // // // // 			ds_tmp.filter("currow >= " + iRowCnt + " && currow < " + iRowCnt2);
// // // // // 			objDataset.copyData(ds_tmp, true);
// // // // // 			if(k == iDbGridCnt) sLastGbn = "Y";
// // // // // 		} 
// // // // // 	}
// // // // // 	
// // // // // 	// 기존 항목에 추가로 업로드시 체크
// // // // // 	fn_dbproc("N", "dsRAW_0", dsRAW_0);	// 첫번째 디비등록은 여기서 부터시작...
// // // // // 	
// // // // // 	Tab00.tabpage1.grd_Proc.visible = true;
// // // // // }

// // // // // // 처리Row건수, 당월삭제여부(첫번째건),마지막건여부,데이터셋명
// // // // // function fn_dbproc(sLastGbn, strDsName, objDataSet) {
// // // // // 	var totCnt			= objDataSet.rowcount;
// // // // // 	var BusinessCD		= Tab00.tabpage1.div_search.exOrg_dept.getData()[0].code; //사업단 코드
// // // // // 	var nDate			= Tab00.tabpage1.div_search.cp_dayCal.getData();
// // // // // 	fv_iRowDisplayCnt	= totCnt;
// // // // // 	
// // // // // 	trace("fv_fspName == "+fv_fspName);
// // // // // 	trace("strDsName == "+strDsName);
// // // // // 	trace("사업단 == "+BusinessCD);
// // // // // 	trace("작업일자 == "+nDate);
// // // // // 	trace("fv_callBackfnc == "+fv_callBackfnc);
// // // // // 	
// // // // // 	fsp_clear();
// // // // // 	fsp_addMulti("contract:" + fv_fspName, "", 0, "", "B");
// // // // // 	// 서버 호출 
// // // // // 	fsp_callService(
// // // // // 		""
// // // // // 		, ""
// // // // // 		, "ds_input=" + strDsName
// // // // // 		, ""						// outDs
// // // // // 		, "사업단="	+ BusinessCD + " 작업일자="+nDate				// args 
// // // // // 		, fv_callBackfnc
// // // // // 		, false
// // // // // 	);
// // // // // }

// // // // // // 실제 데이터에 반영
// // // // // function fn_applyDB() {
// // // // // 	var nDate = Tab00.tabpage1.div_search.cp_dayCal.getData();
// // // // // 
// // // // // 	fv_arg = "작업일자="	+ nDate;
// // // // // 	fv_arg += " "		+ commArg;
// // // // // 	
// // // // // 	fsp_clear();
// // // // // 	fsp_addSingle("contract:" + fv_fspName_app, "", 0, "N");
// // // // // 	// 서버 호출 
// // // // // 	fsp_callService(
// // // // // 		""
// // // // // 		, ""
// // // // // 		, "ds_input=" + fv_targetDsTxt
// // // // // 		, ""							// outDs
// // // // // 		, fv_arg						// args 
// // // // // 		, fv_callBackfnc_app
// // // // // 		, false
// // // // // 	);
// // // // //}


// // // // // // 사원명으로 사원코드 조회
// // // // // function fn_autoSawonSet(nSawonNM) {
// // // // // 	fsp_clear();
// // // // // 	fsp_addSearch("insaorg:SawonSimple_s", false);
// // // // // 	// connect the server 
// // // // // 	fsp_callService(
// // // // // 		""
// // // // // 		, ""
// // // // // 		, "ds_input="					// inDs
// // // // // 		, "ds_sawonSimple=ds_output"	// outDs
// // // // // 		, "사원명="		+ nSawonNM		// args
// // // // // 		, "fn_afterAutoSearch"
// // // // // 		, true
// // // // // 	);
// // // // // }

// // // // // // 사원찾기 / 초기화
// // // // // function fn_schSawon(nActType, nArgSawon, nArgDeptCD, nDataset:Dataset, nSawonCD, nSawonNM) {
// // // // // 	var oArgs, rtn;
// // // // // 	
// // // // // 	if(nArgSawon <> "") {
// // // // // 		oArgs = {
// // // // // 			pv_sAutoSch		: nActType
// // // // // 			, pv_sDeptCD	: nArgDeptCD
// // // // // 			, pv_sNoEmp		: ""
// // // // // 			, pv_sNoEmpNm	: nArgSawon
// // // // // 		};
// // // // // 	}
// // // // //     
// // // // //     if(nActType == "T") {
// // // // // 		rtn = comSys.openPopup("Insaorg::SawonList_p02.xfdl", "SawonList_p02", oArgs);
// // // // //     
// // // // // 		if(!Base.isEmpty(rtn)) {
// // // // // 			nDataset.setColumn(nDataset.rowposition, nSawonCD, rtn[0]);
// // // // // 			nDataset.setColumn(nDataset.rowposition, nSawonNM, rtn[1]);
// // // // // 		}
// // // // //     } else {
// // // // // 		nDataset.setColumn(nDataset.rowposition, nSawonCD, "");
// // // // // 		nDataset.setColumn(nDataset.rowposition, nSawonNM, "");
// // // // //     }
// // // // // }

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}   
		
    } else if(nActType == "contSawon") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "모집사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "모집사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "수금사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "수금사원명"	, rtn[1]);
		}
		
    } else if(nActType == "sugeumSawon") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			
			nDataset.setColumn(nRow, "수금사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "수금사원명"	, rtn[1]);
		}
		
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

// 상품조회
function fn_schPrdName(nActType, nInsure, nDataset:Dataset, nPrdNM, nPrdKnd) {
	var oArgs, rtn;
	
	oArgs = {
		pv_sObjNM		: nInsure
		, pv_sInsureCD	: ""
		, pv_sInsureNM	: ""
	};

	if(nActType == "I") {
		rtn = comSys.openPopup("com::ProductList_p02.xfdl", "ProductList_p02", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nDataset.rowposition, nPrdNM, rtn[1]);
			nDataset.setColumn(nDataset.rowposition, nPrdKnd, rtn[2]);
		}
    } else {
		nDataset.setColumn(nDataset.rowposition, nPrdNM, "");
		nDataset.setColumn(nDataset.rowposition, nPrdKnd, "");
    }
}

/* Tabpage 1 영역 끝 */

/* Tabpage 2 영역 시작 */
// 조회
function fn_searchResult(nMatchVal) {

	var BusinessCD	= Tab00.tabpage2.div_search.exOrg_dept.getData()[0].code; //사업단 코드
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var nDate		= Tab00.tabpage2.div_search.cp_dayCal.getData();
	var sawonCD		= comSys.transNullToEmpty(Tab00.tabpage2.div_search.edt_recruitFP_cd.value);
	var insuranceCD	= comSys.transNullToEmpty(Tab00.tabpage2.div_search.cbo_insure.value);
	var stockCD		= comSys.transNullToEmpty(Tab00.tabpage2.div_search.edt_insureNum.value);
	var nMatchVal	= comSys.transNullToEmpty(nMatchVal);
	
	ds_input.setColumn(0, "사업단",			sCd_Dept);
	ds_input.setColumn(0, "작업일자",		nDate);
	ds_input.setColumn(0, "모집인사원코드",	sawonCD);
	ds_input.setColumn(0, "제휴사",			insuranceCD);
	ds_input.setColumn(0, "증권번호",		stockCD);
	
	fv_schArg = "";
	
	if(nMatchVal <> "") {
		fv_schArg += " SCHMATCHED=" + nMatchVal;
	}

	fsp_clear();
	fsp_addSearch("contract:" + fv_fspSchName, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_schDsTxt + "=ds_output"	// outDs
		, fv_schArg						// args
		, "fn_afterSearch"
		, true
	);
}

// 비매칭항목 조회
function fn_searchMatch() {
	var nMatchVal = comSys.transNullToEmpty(Tab00.tabpage2.div_search00.cbo_match.value);
	fn_searchResult(nMatchVal);
}
/* Tabpage 2 영역 끝 */

/* Tabpage 3 영역 시작 */
// 조회
function fn_statistics() {
// 			uSchGubun = Tab00.tabpage4.div_search.cbo_conGubun.value;
// 			cSchGubun = Tab00.tabpage4.div_search.rdo_conGubun2.value;
	
	sDate = Tab00.tabpage4.div_search.cp_periodConDate.getData()[0];
	eDate = Tab00.tabpage4.div_search.cp_periodConDate.getData()[1];
	//tDateS = Tab00.tabpage4.div_search.cp_workDate1.getData()[0];
	//tDateE = Tab00.tabpage4.div_search.cp_workDate1.getData()[1];
	
	fspSchName = "ContractUpload_log_sadan_s";
	fv_schDs = ds_uploadLog;
	fv_schDsTxt = "ds_uploadLog";
	
	fv_schArg = "CONT_SDATE="		+ sDate;
	fv_schArg += " CONT_EDATE=" 	+ eDate;
	fv_schArg += " INSURE_GBN="		+ comSys.transNullToEmpty(Tab00.tabpage4.div_search.Radio00.value);
	fv_schArg += " INSURE_CD="		+ comSys.transNullToEmpty(Tab00.tabpage4.div_search.cbo_insure.value);
	
	fv_schDs.clearData();
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:" + fspSchName, false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, fv_schDsTxt + "=ds_list"	// outDs
		, fv_schArg
		, "fn_afterUploadSearch"
		, true
	);
}
/* Tabpage 3 영역 끝 */
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/ 
// 기자료삭제 날짜가 제대로 되어지기 위해 기자료삭제 날짜 값 강제 변경(장기, 일반)
function div_search_cp_periodCal_onkillfocus(obj:cp_periodCal, e:KillFocusEventInfo) {
	var nDelPosDate = div_search.cp_periodCal.getData()[0];
	nDelPosDate = String(nDelPosDate).substring(0, 6);
	
	div_search.cp_monthDelCal.setData(nDelPosDate);
}


// 이전월
function Tab00_tabpage1_div_search_btn_minus_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-1);
}

// 다음월
function Tab00_tabpage1_div_search_btn_plus_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(1);
}


// 구분 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
// // // // // 	switch(obj.index) {
// // // // // 		case 0 :
// // // // // 			// div_searh
// // // // // 			div_search.sta_date.text		= "계약일자";
// // // // // 			div_search.cp_periodCal.visible	= true;
// // // // // 			
// // // // // 			div_search.btn_minus.position2	= "absolute l:310 w:18 t:36 h:21";
// // // // // 			div_search.btn_plus.position2	= "absolute l:329 w:18 t:36 h:21";
// // // // // 		
// // // // // 			// Tabpage 1
// // // // // 			fv_fspName			= "ContractUpload_newLongJisa_i";
// // // // // 			fv_fspName_del		= "ContractUpload_newLongJisa_d";
// // // // // 			fv_fspName_app		= "ContractUpload_newLongJisa_a";
// // // // // 			
// // // // // 			fv_targetDs			= ds_longNewCon;
// // // // // 			fv_targetDsTxt		= "ds_longNewCon";
// // // // // 			fv_outputGrd		= Tab00.tabpage1.exGrid_longNewCon;
// // // // // 			
// // // // // 			fv_callBackfnc		= "fn_afterConSave";
// // // // // 			fv_callBackfnc_del	= "fn_afterConDelete";
// // // // // 			fv_callBackfnc_app	= "fn_afterConApply";
// // // // // 			
// // // // // 			Tab00.tabpage1.exGrid_longNewCon.visible	= true;
// // // // // 			Tab00.tabpage1.exGrid_basicNewCon.visible	= false;
// // // // // 			
// // // // // 			// Tabpage 2
// // // // // 			fv_fspSchName		= "ContractUpload_newLongJisa_s";
// // // // // 	
// // // // // 			fv_schDs			= ds_conNewLongList;
// // // // // 			fv_schDsTxt			= "ds_conNewLongList";
// // // // // 			
// // // // // 			Tab00.tabpage2.grd_conNewLongList.visible	= true;
// // // // // 			Tab00.tabpage2.grd_conBasicList.visible		= false;
// // // // // 			break;
// // // // // 			
// // // // // 		case 1 :
// // // // // 			// div_searh
// // // // // 			div_search.sta_date.text		= "영수일자";
// // // // // 			div_search.cp_periodCal.visible	= true;
// // // // // 			
// // // // // 			div_search.btn_minus.position2	= "absolute l:310 w:18 t:36 h:21";
// // // // // 			div_search.btn_plus.position2	= "absolute l:329 w:18 t:36 h:21";
// // // // // 		
// // // // // 			// Tabpage 1
// // // // // 			fv_fspName			= "ContractUpload_newBasicJisa_i";
// // // // // 			fv_fspName_del		= "ContractUpload_newBasicJisa_d";
// // // // // 			fv_fspName_app		= "ContractUpload_newBasicJisa_a";
// // // // // 			
// // // // // 			fv_targetDs			= ds_basicNewCon;
// // // // // 			fv_targetDsTxt		= "ds_basicNewCon";
// // // // // 			fv_outputGrd		= Tab00.tabpage1.exGrid_basicNewCon;
// // // // // 			
// // // // // 			fv_callBackfnc		= "fn_afterConSave";
// // // // // 			fv_callBackfnc_del	= "fn_afterConDelete";
// // // // // 			fv_callBackfnc_app	= "fn_afterConApply";
// // // // // 			
// // // // // 			Tab00.tabpage1.exGrid_longNewCon.visible	= false;
// // // // // 			Tab00.tabpage1.exGrid_basicNewCon.visible	= true;
// // // // // 			
// // // // // 			// Tabpage 2
// // // // // 			fv_fspSchName		= "ContractUpload_newBasicJisa_s";
// // // // // 	
// // // // // 			fv_schDs			= ds_conNewBasicList;
// // // // // 			fv_schDsTxt			= "ds_conNewBasicList";
// // // // // 			
// // // // // 			Tab00.tabpage2.grd_conNewLongList.visible	= false;
// // // // // 			Tab00.tabpage2.grd_conBasicList.visible		= true;
// // // // // 			break;
// // // // // 	}
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
// 	if(obj.tabindex == 0) {
// // 		div_search.sta_dept02.visible = false;
// // 		div_search.Radio01.visible = false;
// // 		div_search.cp_monthDelCal.visible = true;
// // 		div_search.delChk.visible = true;
// 	} else {
// // 		div_search.sta_dept02.visible = false;
// // 		div_search.Radio01.visible = false;
// // 		div_search.cp_monthDelCal.visible = false;
// // 		div_search.delChk.visible = false;
// 	}
	if(obj.tabindex == 0) {
		
		fv_cntTxt = Tab00.tabpage1.sta_upGridListCnt;
	} else if(obj.tabindex == 1) {
		
		fv_cntTxt = Tab00.tabpage2.sta_gridListCnt1;
		
	} else if(obj.tabindex == 2) {
		
		fv_cntTxt = Tab00.tabpage4.sta_gridListCnt1;
	}
}


/* Tabpage 1 영역 시작 */
// 행추가
function Tab00_tabpage1_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	
	
	var BusinessCD	= Tab00.tabpage1.div_search.exOrg_dept.getData()[0].code; //사업단 코드
	var nDate		= Tab00.tabpage1.div_search.cp_dayCal.getData();
	
	trace("BusinessCD == "+ BusinessCD);
	if (BusinessCD == "") {
		comSys.showMsg("사업단을 선택 후 업로드 하셔야합니다.", "I");
		return;
	}
	
	var nRow		= fv_targetDs.addRow();
	ds_longNewCon.setColumn(nRow, "작업일자", nDate);
	ds_longNewCon.setColumn(nRow, "사업단", BusinessCD);
	ds_longNewCon.setColumn(nRow, "계약상태", "C01");
	ds_longNewCon.setColumn(nRow, "계약일자", today);
	ds_longNewCon.setColumn(nRow, "보험시작일자", today);
	ds_longNewCon.setColumn(nRow, "업로드유무", "N");
	
}

// 행삭제
function Tab00_tabpage1_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	fv_targetDs.deleteRow(fv_targetDs.rowposition);
}

// 엑셀 업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	
	var BusinessCD	= Tab00.tabpage1.div_search.exOrg_dept.getData()[0].code; //사업단 코드
	var workDate = Tab00.tabpage1.div_search.cp_dayCal.getData();
	trace("BusinessCD =="+BusinessCD);
	trace("workDate =="+workDate);
	
	if (BusinessCD == "") {
		comSys.showMsg("사업단을 선택 후 업로드 하셔야합니다.", "I");
		return;
	}
	
	fnc_exUpload(workDate,BusinessCD);
}

// 엑셀 양식받기
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo) {
	
	Tab00.tabpage1.exGrid_longFormat.setCellProperty( "Head", 0, "text", "보험사명");
	comSys.ExportMultSheet("신계약업로드_양식", "Tab00.tabpage1.exGrid_longFormat::신계약업로드폼::TITLE1,Tab00.tabpage1.grd_insure::(참고)보험사명::TITLE2"); //Sheet1 여러개일 때
	//comSys.ExportMultSheet("보험사해촉신청"	, "exGrid01::해촉대상자::TITLE1,exGrid02::수금이관계약목록::TITLE2"); //Sheet1 여러개일 때
}
/* Tabpage 1 영역 끝 */

/* Tabpage 2 영역 시작 */
// 비매칭항목 선택 시
function Tab00_tabpage2_div_search_cbo_match_onitemchanged(obj:Combo, e:ItemChangeEventInfo) {
	var nMatchVal = obj.value;
	
	if(nMatchVal == "BJ") {
		Tab00.tabpage2.div_search00.btn_openBJ.enable = true;
	} else {
		Tab00.tabpage2.div_search00.btn_openBJ.enable = false;
	}
}

// 매칭 조회
function Tab00_tabpage2_div_search_btn_searchMatch_onclick(obj:Button,  e:ClickEventInfo) {

	fn_searchMatch();
}

// 매칭 작업
function Tab00_tabpage2_div_search_btn_openMatch_onclick(obj:Button,  e:ClickEventInfo) {
	var nMatchVal	= Tab00.tabpage2.div_search00.cbo_match.value;
	var nWorkSDate	= Tab00.tabpage2.div_search.cp_dayCal.getData();
	//var nWorkSDate	= div_search.cp_workDate.getData()[0];
	var nWorkEDate	= div_search.cp_workDate.getData()[1];
	var nConSDate	= div_search.cp_periodCal.getData()[0];
	var nConEDate	= div_search.cp_periodCal.getData()[1];
	var nConGbn		= div_search.Radio00.value;
	var nConGbnVal	= "";
	var nConfirmMsg	= "";
	var nFspMatchNM	= "";
	var oArgs;
	
	if(nConGbn == "장기") {
		nConGbnVal = "0";
	} else {
		nConGbnVal = "2";
	}
	
	if(nMatchVal <> "") {
		switch(nMatchVal) {
			case "BJ" :	// 보종 매칭
				nConfirmMsg	= "보종";
				nFspMatchNM = "ContractUpload_match_Sadan_00_u";
				break;
				
			case "HU" :	// 모집사원코드 매칭
				nConfirmMsg	= "사원";
				nFspMatchNM = "ContractUpload_match_Sadan_01_u";
				break;
				
// 			case "NB" :	// 납입방법 매칭
// 				nConfirmMsg	= "납입방법";
// 				nFspMatchNM = "ContractUpload_match_02_u";
// 				break;
				
// 			case "CT" :	// 계약상태 매칭
// 				nConfirmMsg	= "계약상태";
// 				nFspMatchNM = "ContractUpload_match_03_u";
// 				break;
		}
		
		if(fv_schDs.rowcount > 0) {
			if(comSys.showMsg(nConfirmMsg + " 매칭 처리를 하시겠습니까?","Q")) {
				oArgs = "구분="				+ rdoVal;
				oArgs += " 시작일자="		+ nWorkSDate;
				oArgs += " 종료일자="		+ nWorkEDate;
				oArgs += " 계약시작일자="	+ nConSDate;
				oArgs += " 계약종료일자="	+ nConEDate;
				oArgs += " 업로드구분="		+ "신계약";
				oArgs += " 계약구분="		+ nConGbnVal;
				oArgs += " 등록사원코드="	+ gv_userId;
				
				fsp_clear();
				fsp_addSearch("10.metlife/contract:" + nFspMatchNM, false);
				// 서버 호출 
				fsp_callService(
					""
					, ""
					, ""
					, ""	// outDs
					, oArgs	// args 
					, "fn_afterMatchUdate"
					, false
				);
			}
		} else {
			comSys.showMsg("데이터가 없습니다. 먼저 조회를 해주세요.", "I");
			return;
		}
	} else {
		comSys.showMsg("비매칭항목에서 매칭 처리할 항목을 선택해주세요.", "I");
		return;
	}
}

// 보종작업
function Tab00_tabpage2_div_search_btn_openBJ_onclick(obj:Button,  e:ClickEventInfo) {
	var oArgs, rtn, fpGbn;
	var nMatchVal	= Tab00.tabpage2.div_search00.cbo_match.value;
//	var nConGbn		= div_search.Radio00.value;
	var nConGbnVal	= "";
	var nCheck		= false;
	
// 	if(nConGbn == "장기") {
// 		nConGbnVal = "0";
// 	} else {
// 		nConGbnVal = "2";
// 	}
			
	if(BJMatchDone == false) {
		if(comSys.showMsg("보종 매칭 작업이 안되었습니다. 매칭을 한 후 보종작업을 진행하세요!\n\n" +
			"매칭작업을 하지 않고 보종작업을 하는 경우 [상품보종관리] 의 값이 여기서 작업한 값으로 변경됩니다!! \n\n" +
			"그래도 보종작업을 하시겠습니까?","Q")) {
			nCheck = true;
		}
	} else if(BJMatchDone == true) {
		nCheck = true;
	}
	
	if(nCheck == true) {
		oArgs = {
			pv_sDataSet:fv_schDs
			, pv_sInsuCd:""
			, pv_sConGbn:nConGbnVal
			, pv_sFPGbn:fpGbn
		};
							
		rtn = comSys.openPopup("Contract::ContractUpload_BojongMatch.xfdl", "ContractUpload_BojongMatch", oArgs);
	}
}

// 사원조회 팝업
function fnc_searchSawon(inputCD, inputNM) {
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    ds_input.setColumn(ds_input.rowposition, inputCD, rtn[0]);
	ds_input.setColumn(ds_input.rowposition, inputNM, rtn[1]);
}

// 사원조회 입력창 초기화
function fn_initSawon(inputCD, inputNM) {
	ds_input.setColumn(ds_input.rowposition, inputCD, "");
	ds_input.setColumn(ds_input.rowposition, inputNM, "");
}

// 모집인 조회
function div_search_btn_09_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("모집인사원코드", "모집인사원명");
}

// 모집인 조회 입력 초기화
function Tab00_tabpage3_div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo) {
	fn_initSawon("모집인사원코드", "모집인사원명");
}


function fn_setDay(nMonthVal) {
	var nTabObj		= Tab00.tabindex;
	var nTabPgObj;
	
	switch(nTabObj) {
		case 0 :
			nTabPgObj 	= Tab00.tabpage1;
			break;
			
		case 1 :
			nTabPgObj = Tab00.tabpage2;
			break;
			
		case 2 :
			nTabPgObj = Tab00.tabpage4;
			break;
	}
	
	if(nTabObj == 0 || nTabObj == 1) {
		var nSDate		= nTabPgObj.div_search.cp_dayCal.getData() 
		var nConvDate	= Base.date.addDate(String(nSDate), nMonthVal);
		
		nTabPgObj.div_search.cp_dayCal.setData(nConvDate);
		
	} else {
		var nSDate		= nTabPgObj.div_search.cp_periodConDate.getData()[0];
		var nEDate		= nTabPgObj.div_search.cp_periodConDate.getData()[1];
		
		var nConvDate	= Base.date.addMonth(String(nSDate), nMonthVal);
		var nConvSDate	= Base.date.getFirstDate(nConvDate);									// 해당 월의 첫째날
		var nConvEDate	= String(nConvDate).substring(0, 6) + Base.date.getLastDayOfMonth(nConvDate);	// 해당 월의 마지막날
		
		nTabPgObj.div_search.cp_periodConDate.setData([nConvSDate, nConvEDate]);
	}
} 

//다음월
function fn_monthIncrease(obj:Button,  e:ClickEventInfo)
{
	fn_setDay(1);
}

//이전월
function fn_monthDecrease(obj:Button,  e:ClickEventInfo)
{
	fn_setDay(-1);
}
/* Tabpage 2 영역 끝 */

/* Tabpage 3 영역 시작 */
function Tab00_tabpage4_grd_conLongList_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var wrkDate  = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"기준일자");
//	var upGbn    = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분");
	//var chGbn    = Tab00.tabpage4.div_search.rdo_conGubun2.value;  // 접수상태
	//var conYN    = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"계약반영여부");
	var insureCD = ds_uploadLog.getColumn(ds_uploadLog.rowposition,"보험사코드");
	var tooltip		= obj.getCellProperty("body",obj.getCellPos(),"tooltiptext");
 	
	if (e.col == 5){ // 초기화로직
// 	    if(ds_uploadLog.getColumn(ds_uploadLog.rowposition,"업로드구분")!="신계약") { 
// 			// 초기화...
// 			if(comSys.showMsg(" 업로드된 계약을  초기화(삭제) 하시겠습니까?", "Q")) { 
// 				
// 				ds_tab4_dtl.clearData();
// 				
// 				fv_arg = "구분=d";	 
// 				fv_arg += " 작업일자="		+ wrkDate;
// 				fv_arg += " 업로드구분="	+ upGbn;
// 				//fv_arg += " 접수상태="		+ chGbn;
// 				fv_arg += " 계약반영여부="	+ conYN;
// 				fv_arg += " 보험사코드="	+ insureCD;
// 				
// 				fsp_clear();
// 				fsp_addSingle("10.metlife/contract:ContractUpload_log_sadan_d", "", 0, "N");
// 				// 서버 호출 
// 				fsp_callService(
// 				""
// 				, ""
// 				, "ds_input="
// 				, ""		// outDs
// 				, fv_arg 
// 				, "fn_afterSearchTab4_del"
// 				, false
// 				);
// 			}
// 	    }
	} else if (tooltip == "대상건수") { // 업로드 상세리스트 불러오기...
		
		ds_tab4_dtl.clearData(); 
		
		fv_arg = "구분=s";	 
		fv_arg += " 작업일자="		+ wrkDate;
		//fv_arg += " 업로드구분="	+ upGbn;
		//fv_arg += " 접수상태="		+ chGbn;
		//fv_arg += " 계약반영여부=Y"	//+ conYN;
		fv_arg += " 보험사코드="	+ insureCD;
		fv_arg += " 상세조회구분=A"
		
		fn_uploadDetailSearch(fv_arg);
		
	} else if (tooltip == "처리건수") { // 업로드 상세리스트 불러오기...
		
		ds_tab4_dtl.clearData(); 
		
		fv_arg = "구분=s";	 
		fv_arg += " 작업일자="		+ wrkDate;
		//fv_arg += " 업로드구분="	+ upGbn;
		//fv_arg += " 접수상태="		+ chGbn;
		//fv_arg += " 계약반영여부=N"	//+ conYN;
		fv_arg += " 보험사코드="	+ insureCD;
		fv_arg += " 상세조회구분=B"	
		
		fn_uploadDetailSearch(fv_arg);
	}
}

function fn_uploadDetailSearch(fv_arg) {
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:ContractUpload_log_sadan_s2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="						// inDs
		, "ds_tab4_dtl=ds_output"				// outDs
		, fv_arg 
		, "fn_afterSearchTab4"			    // callback
		, false
		, false
		, false 
	);
}

/* Tabpage 3 영역 시작 */
function fn_afterSearchTab4(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab4_dtl);
	ds_tab4_dtl.rowposition = -1;
}

function fn_afterSearchTab4_del(ErrorCode, ErrorMsg) {
	Tab00.tabpage4.sta_gridListCnt00.text = 0
	
	if(ErrorCode > 0) {
		comSys.showMsg(" 계약 삭제(초기화)시 오류가 발생 되었습니다 !", "W", ["저장"]);
	} else {
		comSys.showMsg("요청하신 계약이 삭제(초기화) 되었습니다 !", "I");
		fn_search();
	}
	
}

// 업로드통계조회 Dataset 변경 시
function ds_uploadLog_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	fv_cntTxt.text = comSys.getGridRowCntText(obj);
}


//사원검색 그리드 엔터키 입력시 검색(퀵뷰)
function Tab00_tabpage1_exGrid_longNewCon_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	var n 			= e.keycode;
	var nameComp	= obj;
	var tooltip		= obj.getCellProperty("body",obj.getCellPos(),"tooltiptext");
	var uploadYN	= ds_longNewCon.getColumn(ds_longNewCon.rowposition, "업로드유무");
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	if (n == 13 && uploadYN == "N" && (tooltip == "계약사원" || tooltip == "수금사원")) {
		
		if (tooltip == "계약사원") { 
			ds_longNewCon.setColumn(ds_longNewCon.rowposition,"모집사원코드","");
		}
		if (tooltip == "수금사원") {
			ds_longNewCon.setColumn(ds_longNewCon.rowposition,"수금사원코드","");
		}
			
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if (tooltip == "계약사원") {  
					if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "모집사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "모집사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
					}
						return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
				} 
				
				if (tooltip == "수금사원") {  
					if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원명", comSys.transNullToEmpty(ds.getColumn(0,"사원명")));
						ds_longNewCon.setColumn(ds_longNewCon.rowposition, "수금사원코드", comSys.transNullToEmpty(ds.getColumn(0,"사원코드")));
					}
						return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
				}
			}
		});
	}
}

//상품명 검색
function Tab00_tabpage1_exGrid_longNewCon_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	var uploadYN	= ds_longNewCon.getColumn(ds_longNewCon.rowposition, "업로드유무");

	if (tooltip == "상품명" && uploadYN == "N") {
		
		var nRow	= ds_longNewCon.rowposition;
		var nSawon	= "";
		var nInsure	= "";
		
		var fRow = ds_IS01_2.findRow("CD_CODE", ds_longNewCon.getColumn(nRow, "보험사코드"));
		var fRowGetCol = comSys.transNullToEmpty(ds_IS01_2.getColumn(fRow, "NM_CODE"));
		
		if (fRowGetCol == "") {
			comSys.showMsg("보험사 입력후에 가능합니다.", "I");
			return;
		}
		
		fn_schPrdName("I", fRowGetCol, ds_longNewCon, "상품명", "보종코드");
	}
	
	if (tooltip == "계약사원버튼" && uploadYN == "N") {
		fn_schSawon("contSawon", ds_longNewCon, "", "");
	}
	
	if (tooltip == "수금사원버튼" && uploadYN == "N") {
		fn_schSawon("sugeumSawon", ds_longNewCon, "", "");
	}
}

/**
* TAB2 조회조건 보험사구분 설정
*/
function Tab00_tabpage2_div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		ds_insureCode00.filter("STR_RELATION2 == 'L'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR100" ));
		
	} else { // if (obj.value == "N")
		
		ds_insureCode00.filter("STR_RELATION2 == 'N'");	//생보만 필터
		ds_insureCode00.deleteRow(ds_insureCode00.findRow("CD_CODE", "ISR200" ));
		
	}
}

/**
* 체크반영
*/
function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	//var BusinessCD	= Tab00.tabpage2.div_search.exOrg_dept.getData()[0].code; //사업단코드
	var workDate 	= Tab00.tabpage2.div_search.cp_dayCal.getData();
	var contCont 	= ds_conNewLongList.getCaseCount("체크 == '1'");
		
	if (contCont == 0) {
		comSys.showMsg("체크된 계약이 없습니다.", "E");
		return;
	}
		
	if(comSys.showMsg(	"■ 작업일자          : [ "   + workDate			+" ]\r\n\r\n"
						+"■ 계약반영건수    : [ "   + contCont		+" 건 ]\r\n\r\n"
						+"체크한 계약을 반영 하시겠습니까?"			+"\r\n\r\n"
						+"※반영 후 '저장' 필수!!", "Q")){ 
					
		var chkYN = 0;
		var state = "";
		
		for(var i = 0; i < ds_conNewLongList.getRowCount(); i++){
			state = ds_conNewLongList.getColumn(i,"계약반영여부");
			chkYN = ds_conNewLongList.getColumn(i,"체크");
			
			if (chkYN == 1 && state == "Y" ) {
				comSys.showMsg("선택된 계약중에 이미 '계약반영' 된 계약이 있습니다.", "E");
				return;
			} else {
				ds_conNewLongList.setColumn(i,"계약반영여부", "Y");
			}
		}
	}
}

