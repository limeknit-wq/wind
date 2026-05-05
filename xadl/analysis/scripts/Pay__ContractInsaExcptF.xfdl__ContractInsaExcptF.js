/********************************************************************************
 * Name			: ContractInsaExcptF.xfdl
 * Title		: 수수료 인사관리
 * Desc			: 수수료 인사관리
 * 작성자		: O.J.M
 * 작성일		: 2017.09.07
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
// Target Dataset 및 Grid, Fsp, Callback 함수 설정
var fv_Dataset, fv_DatasetTxt, fv_Grid;
var fv_sDataset, fv_sDatasetTxt;
var fv_fspSearch, fv_fspSave, fv_fspDelete;
var fv_afterSearch, fv_afterSave, fv_afterDelete;
var fv_workGbn = "01";

// DB에 분할 업로드를 위한 전역변수 설정
var fv_iDatsetCnt_org	= 0;
var fv_iDatsetCnt		= 0;
var fv_iRowDisplayCnt	= 0;
var fv_iProcCnt			= 1000;	// DB에 한번에 올리는 처리건수

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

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
	
	// 공통코드 설정
	var param = [
		{code:"IS01",	dsName:"ds_insure",			selecttype:"",	targetObj:div_search.cbo_insure} // 보험사(검색영역)
		, {code:"IS01",	dsName:"ds_excel_insure",	selecttype:"",	targetObj:""}
	];
		
	// 공통코드 가져오기
	gfn_comCode2(param);
	
	// 보험사코드 구분 필터 처리
	ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == 'L'");
	ds_excel_insure.filter("STR_RELATION2 != ''");
	
	// 보험사정렬
	ds_insure.updateSortGroup("S:+NO_SORT");
	ds_excel_insure.updateSortGroup("S:+NO_SORT");
	
	// Target Dataset 및 Grid, Fsp, Callback 함수 초기 지정
	fv_Dataset		= ds_list;
	fv_DatasetTxt	= "ds_list";
	fv_Grid			= Tab00.tabpage1.exGrid00;
	
	fv_sDataset		= ds_list;
	fv_sDatasetTxt	= "ds_list";
	
	fv_fspSearch	= "ContractInsaExcptF_s";
	fv_fspSave		= "ContractInsaExcptF_i";
	fv_fspDelete	= "ContractInsaExcptF_d";
	
	fv_afterSearch	= "fn_afterSearch"; 
	fv_afterSave	= "fn_afterSave";
	fv_afterDelete	= "fn_afterDelete";
	
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today			= Base.date.addMonth(today, -2);								// 2개월 전

	
	// 공통으로 사용되는 전역 변수 설정
	commArg = "등록사원코드=" + gv_userId;

	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    ////////////////////////////////////////////////
    
    // 증권번호관리 마감월도 기본 설정
    Tab00.tabpage2.Div00.cp_monthCal.cal_from.value = '200001';
	Tab00.tabpage2.Div00.cp_monthCal.cal_to.value = '999912';
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	div_search.cbo_insure.index = 0;

	// 2018.01.18 생보전체, 손보전체 추가
	ds_insure.insertRow(1);
	ds_insure.setColumn(1, "CD_CODE", "ISR100");
	ds_insure.setColumn(1, "NM_CODE", "생보전체");
	ds_insure.setColumn(1, "STR_RELATION2", "L");
	
	ds_insure.insertRow(2);
	ds_insure.setColumn(2, "CD_CODE", "ISR200");
	ds_insure.setColumn(2, "NM_CODE", "손보전체");
	ds_insure.setColumn(2, "STR_RELATION2", "N");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 */ 
function fn_search() {
	
	
	
	var nDate	= div_search.cp_monthCal00.getData();
	var nDeptCD	= div_search.exOrg_dept.getData();
	var empNo = comSys.transNullToEmpty(div_search.edt_collectSw_cd.value);
	var insCd = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var cntrNo = comSys.transNullToEmpty(div_search.edt_insureNum.value);
	var matchYN = '';
	var workYN = '';
	
	// 2024.09.24 추가 : 정혜원 과장 요청, 업적년월 From - To 추가 (증권번호관리)
	var fromYYYYMM = '';
	var toYYYYMM = '';
	
	switch(Tab00.tabindex) {
		case 1 :
			fromYYYYMM = comSys.transNullToEmpty(Tab00.tabpage2.Div00.cp_monthCal.getData()[0]);
			toYYYYMM = comSys.transNullToEmpty(Tab00.tabpage2.Div00.cp_monthCal.getData()[1]);
			break;
		case 2 :
			matchYN = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cbo_matchYN.value);
			workYN = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cbo_workYN.value);
			break;
	}
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow,"구분",fv_workGbn);
	ds_input.setColumn(nRow,"작업구분","S");
	ds_input.setColumn(nRow,"마감일자",nDate);
	ds_input.setColumn(nRow,"사업단코드",nDeptCD[0].code);
	ds_input.setColumn(nRow,"본부코드",nDeptCD[1].code);
	ds_input.setColumn(nRow,"지점코드",nDeptCD[2].code);
	ds_input.setColumn(nRow,"센터코드",nDeptCD[3].code);
	ds_input.setColumn(nRow,"사원코드",empNo);
	ds_input.setColumn(nRow,"보험사코드",insCd);
	ds_input.setColumn(nRow,"증권번호",cntrNo);
	ds_input.setColumn(nRow,"정합성여부",matchYN);
	ds_input.setColumn(nRow,"작업완료여부",workYN);
	
	// 2024.09.24 추가
	ds_input.setColumn(nRow,"시작업적년월",fromYYYYMM);
	ds_input.setColumn(nRow,"종료업적년월",toYYYYMM);
	
	fsp_clear();
	fsp_addSearch("pay:" + fv_fspSearch, false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"				// inDs
		, fv_sDatasetTxt	+ "=ds_output"	// outDs
		, "업적년월="		+ nDate			// args
		  + " 점포코드="		+ nDeptCD
		, fv_afterSearch
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(fv_Dataset)) {
		comSys.showMsg("I0010","I");
		return;
	}
   
    var nData = div_search.cp_monthCal00.getData();

    switch(Tab00.tabindex) {
		case 0 :
			// 밸리데이션 체크
			if(!comValid.isValid(fv_Grid)) return;
			
			// 저장 확인 메세지
			if(comSys.showMsg("C0001","Q")) {
				fsp_clear();
				fsp_addSave(
					"pay:"   + fv_fspSave		// insert
					, "pay:" + fv_fspSave	// update
					, "pay:" + fv_fspDelete	// delete
					, ""					// flag column 명
					, ""					// key sql id
					, 0						// key 증가 값
					, "" 
					, 0 
					, "N"					// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, "ds_input=ds_list:U"	// inDs
					, ""					// outDs
					, ""					// args
					, fv_afterSave
					, false
				);
			}

			break;
		case 1 :
			// 밸리데이션 체크
			if(!comValid.isValid(fv_Grid)) return;

			// 2017.12.26 증권번호관리 업적년월 셋팅
			var nCnt = ds_list2.getCaseCount("chk == '1'");

			if(nCnt == 0) {	
				comSys.showMsg("I0039","W",["선택한"]);
				return;
			}

			
			// 저장 확인 메세지
			if(comSys.showMsg("업적년월: "+nData+" 저장하시겠습니까?","Q")) {
				fsp_clear();
				fsp_addSave(
					"pay:" + fv_fspSave		// insert
					, "pay:" + fv_fspSave	// update
					, "pay:" + fv_fspDelete	// delete
					, ""					// flag column 명
					, ""					// key sql id
					, 0						// key 증가 값
					, "" 
					, 0 
					, "N"					// 실행타입
				);
				// 서버 호출
				
				fsp_callService(
					""
					, ""
					, "ds_input=ds_list2:U"	// inDs
					, ""									// outDs
					, "업적년월i="+nData			// args
					, fv_afterSave
					, false
				);
			}

			break;
			
		case 2 :
			// 저장하시겠습니까 질의
			if(comSys.showMsg("업적년월: "+nData+" 저장하시겠습니까?","Q")) {
				fv_arg = "구분="			+ "d";
				fv_arg += " 업적년월="	+ nData;
				fv_arg += " "			+ commArg;
				
				fsp_clear();
				fsp_addSingle("pay:" + fv_fspDelete, "", 0, "N");
				// 서버 호출 
				fsp_callService(
					""
					, ""
					, "ds_input="
					, ""				// outDs
					, fv_arg			// args 
					, fv_afterDelete
					, false
				);
			}
			
			break;
	}
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid;					// 그리드명
	var sSheetName	= "Sheet1";	// 시트명
	var sFileName	= "";		// 파일명
	
	switch(Tab00.tabindex) {
		case 0 :
			sGrid		= Tab00.tabpage1.exGrid00;
			sFileName	= "매칭오류계약 내역";
			break;
		
		case 1 :
			sGrid		= Tab00.tabpage2.exGrid00;
			sFileName	= "증권번호관리 내역";
			break;
			
		case 2 :
			sGrid		= Tab00.tabpage3.exGrid00;
			sFileName	= "엑셀일괄업로드 내역";
			break;
	}
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(sGrid, sFileName, sSheetName);   
	}   
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/* "매칭오류계약" Tab Callback 영역 시작 */
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 인사예외처리 반영 콜백
function fn_afterProc(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("집계 작업이 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("집계 작업이 완료되었습니다.", "I");
	}
}
/* "매칭오류계약" Tab Callback 영역 끝 */


/* "증권번호관리" Tab Callback 영역 시작 */
// 조회 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) {
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list2);
}

// 저장 콜백
function fn_afterSave2(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 삭제 콜백
function fn_afterDelete2(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("I0005", "I");
		fn_search();
	}
}
/* "증권번호관리" Tab Callback 영역 끝 */


/* "엑셀일괄업로드" Tab Callback 영역 시작 */
// 조회 콜백
function fn_afterSearch3(ErrorCode, ErrorMsg) {
	Tab00.tabpage3.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list3_1);
}

// 저장 콜백
function fn_afterSave3(strSvcId, nErrorCode, strErrorMsg) {
	if(nErrorCode < 0) {
		comSys.showMsg("E0002", "E", [strErrorMsg]);
		this.setWaitCursor(false, true);
			 
		for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
			strDsName = "dsRAW_" + i;
			var v_rtnObj = this.removeChild(strDsName);
		}
	} else {
		fv_iDatsetCnt = fv_iDatsetCnt - 1;				// 디비처리횟수 - 1
		var iDsSeq = fv_iDatsetCnt_org - fv_iDatsetCnt;	// 디비처리횟수(org) - (디비처리횟수 - 1)
		strDsName = "dsRAW_" + iDsSeq;					// dsRAW_1 부터시작, dsRAW_0 은 위에서 첫번째로 처리함.
		var oDs = this.objects[strDsName];
		var iCnt = 0;
		
		if(iDsSeq == 0) iDsSeq = 1;
		
		if(fv_iRowDisplayCnt < fv_iProcCnt) {
			iCnt = fv_Dataset.rowcount;
		} else {
			iCnt = (fv_iRowDisplayCnt * iDsSeq);
		}
		
		nRow = ds_result_txt.addRow();
		ds_result_txt.setColumn(nRow, "결과", iCnt + " 번째 자료 업로드 되었습니다");
		
		if(fv_iDatsetCnt < 0) { // 완료...
			Tab00.tabpage3.grd_Proc.visible = false;
			ds_result_txt.clearData();
			
			for(var i = 0; i <= fv_iDatsetCnt_org; i++) {
				strDsName = "dsRAW_" + i;
				var v_rtnObj = this.removeChild(strDsName);
			}
			
			comSys.showMsg("업로드가 완료되었습니다.", "I");
			fn_init(Tab00.tabpage3.sta_gridListCnt, fv_Dataset);
			fn_search();
			return;
		}
		
		// DB처리..  
		if(fv_iDatsetCnt >= 0) {		  
			fn_dbproc("", strDsName, oDs);
		}
	}


	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}

// 삭제 콜백
function fn_afterDelete3(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		fn_saveDB();
	}
}
/* "엑셀일괄업로드" Tab Callback 영역 시작 */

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


/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    }else if(nActType == "S") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_collectSw_cd.value = rtn[0];
			div_search.edt_collectSw_nm.value = rtn[1];
		}
    }else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}


// Dataset 초기화
function fn_init(nCntTxt, nDataSet:Dataset) {
	nDataSet.clearData();
	nCntTxt.text = comSys.getGridRowCntText(nDataSet);
}


/* "매칭오류계약" Tab User Function 영역 시작 */

// 변경 사원찾기 / 초기화
function fn_schSetSawon(nActType, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
	var nRow = ds_list.rowposition;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			ds_list.setColumn(nRow, "사원코드",	rtn[0]);
			ds_list.setColumn(nRow, "사원명",	rtn[1]);
			ds_list.setColumn(nRow, "본부코드",	rtn[5]);
			ds_list.setColumn(nRow, "본부명",	rtn[6]);
			ds_list.setColumn(nRow, "지사코드",	rtn[7]);
			ds_list.setColumn(nRow, "지사명",	rtn[8]);
			ds_list.setColumn(nRow, "지점코드",	rtn[9]);
			ds_list.setColumn(nRow, "지점명",	rtn[10]);
			ds_list.setColumn(nRow, "팀코드",	rtn[11]);
			ds_list.setColumn(nRow, "팀명",		rtn[12]);
		}
	} else {
		ds_list.setColumn(nRow, "사원코드",	"");
		ds_list.setColumn(nRow, "사원명",	"");
		ds_list.setColumn(nRow, "본부코드",	"");
		ds_list.setColumn(nRow, "본부명",	"");
		ds_list.setColumn(nRow, "지사코드",	"");
		ds_list.setColumn(nRow, "지사명",	"");
		ds_list.setColumn(nRow, "지점코드",	"");
		ds_list.setColumn(nRow, "지점명",	"");
		ds_list.setColumn(nRow, "팀코드",	"");
		ds_list.setColumn(nRow, "팀명",		"");
	}
}
/* "매칭오류계약" Tab User Function 영역 끝 */


/* "증권번호관리" Tab User Function 영역 시작 */
// 변경 사원찾기 / 초기화
// 사용자 선택 으로 변경 181002 박희찬부장요청
function fn_schChgSawon(nActType, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		/*rtn = comSys.openPopup("Insaorg::SawonFPList_p01.xfdl", "SawonFPList_p01", oArgs);		
		
		if(!Base.isEmpty(rtn)) {
			ds_inputSawon.setColumn(0, nSawonCD,	rtn[1]);
			ds_inputSawon.setColumn(0, nSawonNM,	rtn[2]);
			
			ds_inputSawon.setColumn(0, "본부명",		rtn[3]);
			ds_inputSawon.setColumn(0, "지사명",		rtn[4]);
			ds_inputSawon.setColumn(0, "지점명",		rtn[5]);
		
			for(var i = 0; i < ds_list2.getRowCount(); i++) {
				if(ds_list2.getColumn(i, "chk") == "1") {
					ds_list2.setColumn(i, "사용인코드",	rtn[0]);
					ds_list2.setColumn(i, "사원코드",	rtn[1]);
					ds_list2.setColumn(i, "사원명",		rtn[2]);
					
					ds_list2.setColumn(i, "본부코드",	rtn[7]);
					ds_list2.setColumn(i, "본부명",		rtn[3]);
					ds_list2.setColumn(i, "지사코드",	rtn[8]);
					ds_list2.setColumn(i, "지사명",		rtn[4]);
					ds_list2.setColumn(i, "지점코드",	rtn[9]);
					ds_list2.setColumn(i, "지점명",		rtn[5]);
					ds_list2.setColumn(i, "팀코드",		rtn[10]);
					ds_list2.setColumn(i, "팀명",		rtn[6]);
				}
			}
			*/
			
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
       
		if(!Base.isEmpty(rtn)) {		
			ds_inputSawon.setColumn(0, nSawonCD,	rtn[0]);
			ds_inputSawon.setColumn(0, nSawonNM,	rtn[1]);
			
			ds_inputSawon.setColumn(0, "본부명",		rtn[6]);
			ds_inputSawon.setColumn(0, "지사명",		rtn[8]);
			ds_inputSawon.setColumn(0, "지점명",		rtn[10]);
			
			for(var i = 0; i < ds_list2.getRowCount(); i++) {
				if(ds_list2.getColumn(i, "chk") == "1") {
					ds_list2.setColumn(i, "사원코드",	rtn[0]);
					ds_list2.setColumn(i, "사원명",	rtn[1]);
					
					ds_list2.setColumn(i, "본부코드",	rtn[5]);
					ds_list2.setColumn(i, "본부명",	rtn[6]);
					ds_list2.setColumn(i, "지사코드",	rtn[7]);
					ds_list2.setColumn(i, "지사명",	rtn[8]);
					ds_list2.setColumn(i, "지점코드",	rtn[9]);
					ds_list2.setColumn(i, "지점명",	rtn[10]);
					//ds_list2.setColumn(i, "팀코드",	rtn[11]);
					//ds_list2.setColumn(i, "팀명",		rtn[12]);
				}
			}
		}
		
	} else {
		ds_inputSawon.setColumn(0, nSawonCD, "");
		ds_inputSawon.setColumn(0, nSawonNM, "");
	}
}
/* "증권번호관리" Tab User Function 영역 끝 */


/* "엑셀일괄업로드" Tab User Function 영역 시작 */
// 엑셀자료 업로드
function fn_uploadExcel(gbn, nDataSet:Dataset) {
	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	fv_Grid.redraw(false);
	nDataSet.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, nDataSet.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(nDataSet);
	
	if(nDataSet.rowcount > 0) {
		for(var i = 0; i < nDataSet.rowcount; i++) {
			nDataSet.setRowType(i, 2);
		}
	}
	
	fv_Grid.redraw(true);	 
	nDataSet.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

// DB에 데이터 저장
// (설정 값 만큼)건 단위로 나눠서 업로드
function fn_saveDB() {
	var iRowCnt = fv_Grid.rowcount; 
	var iDbGridCnt = parseInt(iRowCnt / fv_iProcCnt);    
	var sLastGbn = "";
	var iRowRealCnt = 0;
	
	fv_iRowDatsetCnt = 0;
    fv_iDatsetCnt = iDbGridCnt;
    fv_iDatsetCnt_org = iDbGridCnt;
    
    // 업로드 진행 상태 창 보이기
	Tab00.tabpage3.grd_Proc.visible = true;
	
	ds_tmp.enableevent = false;
	ds_tmp.clearData();
	ds_tmp.deleteAll();
	ds_tmp.copyData(fv_Dataset, true);
	ds_tmp.enableevent = true;
    
	for(var k = 0; k <= iDbGridCnt; k++) {
		var cColumnID, cColumnType;
	
		fv_iRowDatsetCnt = 0;
		sLastGbn = "";
		strDsName = "dsRAW_" + k;
		objDataset = new Dataset();
		objDataset.name = strDsName;
		this.addChild(strDsName, objDataset);
		
		for(var tmp = 0; ds_tmp < ds_tmp.colcount; tmp++) {
			cColumnID = ds_tmp.getColID(tmp);
			cColumnType = ds_tmp.getColumnInfo(cColumnID).type;
		
			objDataset.addColumn(cColumnID, cColumnType, "256");
		}
		 
		var row		= objDataset.addRow();
		iRowCnt		= fv_iProcCnt * (k);
		iRowCnt2	= fv_iProcCnt * (k + 1);
		
		if(iDbGridCnt == 0) {
			ds_tmp.filter("currow < " + iRowCnt2);
			objDataset.copyData(ds_tmp, true);
			sLastGbn = "Y";
		} else {
			ds_tmp.filter("currow >= " + iRowCnt + " && currow < " + iRowCnt2);
			objDataset.copyData(ds_tmp, true);
			if(k == iDbGridCnt) sLastGbn = "Y";
		} 
	}
	
	// 기존 항목에 추가로 업로드시 체크
	fn_dbproc("N", "dsRAW_0", dsRAW_0);	// 첫번째 디비등록은 여기서 부터시작...
	
	Tab00.tabpage3.grd_Proc.visible = true;
}

// 처리Row건수, 당월삭제여부(첫번째건),마지막건여부,데이터셋명
function fn_dbproc(sLastGbn, strDsName, objDataSet) {
	var nData			= div_search.cp_monthCal00.getData();
	var totCnt			= objDataSet.rowcount;
	fv_iRowDisplayCnt	= totCnt;

	fsp_clear();
	fsp_addMulti("pay:" + fv_fspSave, "", 0, "", "B");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="	+ strDsName
		, ""					// outDs
		, commArg
		  + " 업적년월i="	+ nData	// args 
		, fv_afterSave
		, false
	);
}
/* "엑셀일괄업로드" Tab User Function 영역 끝 */


/**
 * 그리드내용 CSV로 내려받기
 * @param sheetName 생성되는 기본파일명
 * @param grd CSV로 내려받을 그리드 객체
 * @param isDsForm true:데이터셋 레이아웃으로,false:그리드레이아웃으로, 기본값 : false
 * @return 내려받기성공여부 true:성공,false:실패
*/
function fn_exportGrid2CSV(sheetName,grd,isDsForm){
    var isSuc = false;
    var fileName = sheetName+".csv";
    var fileFullName = ""; // 파일 - 경로 + 파일
    var csv = null; // 내용을 쓸 파일객체
    var data = null; // csv에 들어갈 내용
    var parentForm = null; // 그리드객체를 가지고 있는 Form 객체, 프로그래스바 및 데이터셋 객체를 찾기 위해 필요
    var whileLimit = 0; // parentForm 을 찾을때 무한루프 방지용
    var ds = null; // 그리드에 바인딩된 데이터셋 객체
    var oldFilter = ""; // 데이터셋의 기존 필터조건
    var splitCnt = 10000; // 분할기준 건수
    var filterInfo = null; // 분할정보를 기지고 있는 객체배열
    var isDsLayout = false; // 데이터셋 레이아웃으로 CSV 생성여부
    
    // 데이터셋형식으로 내려받는 경우 처리
    if(comSys.transNullToEmpty(isDsForm) != ""){
        if(isDsForm){
            isDsLayout = true;
        } // End of if
    } // End of if

    // 1. 그리드에 바인딩된 데이터셋 객체찾기 시작 ---------------------------------
    parentForm = grd.parent;
    while(true){
        ds = parentForm[grd.binddataset];
        
        if(ds instanceof Dataset) break; // 데이터셋을 찾으면 반복종료
        
        parentForm = parentForm.parent;
        
        if(whileLimit == 100) break; // 무한루프방지 100번안에 못찾으면 강제종료
    } // End of if
    
    if(!(ds instanceof Dataset)){
        trace("export error : csv - Dataset net found");
        return isSuc;
    }
    oldFilter = new String(ds.filterstr); // 기존 필터조건 임시저장
    // 1. 그리드에 바인딩된 데이터셋 객체찾기 종료 ---------------------------------

    // 2. CSV파일 생성 시작 -------------------------------------------------------
    var fd = new FileDialog();
    var vf =  fd.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    
    if(vf == null || vf == "undefined" || vf == ""){
        return isSuc;
    } // End of if
    // 2. CSV파일 생성 종료- ------------------------------------------------------
    
    // 3. 내용을 쓸 CSV파일 불러오기 시작 -----------------------------------------
    fileFullName = vf.fullpath;
    
    // 윈도우에서 확장자 숨기기가 설정된 경우 확장자가 없어지는 현상 수정
    if(fileFullName.search(".csv") < 0){
        fileFullName = fileFullName+".csv";
    } // End of if
    
    csv = new VirtualFile(fileFullName, VirtualFile.openWrite | VirtualFile.openText);
    // 3. 내용을 쓸 CSV파일 불러오기 종료 -----------------------------------------
    
    // 4. CSV 타이틀 생성 시작 -------------------------------------------------------
    data = new Array();
    
    // 그리드형식 또는 데이터셋형식에 따른 헤더정보 세팅
    if(isDsLayout){
        for(var i=0; i < ds.getColCount(); i++){
            data.push("\""+ds.getColID(i)+"\"");
        } // End of for
    }else{
        for(var i=0; i < grd.getCellCount("Head"); i++){
            data.push("\""+grd.getCellText(-1,i)+"\"");
        } // End of for
    } // End of if-else
    
    csv.write(data.join(",")); // 타이틀
    data = null;
    // 4. CSV 헤더생성 종료 -------------------------------------------------------

    // 5. 필터조건생싱 시작 -------------------------------------------------------
    // 파일을 나눠서 쓰기 위한 필터조건 생성
    filterInfo = new Array();
    for(var i = 0, j = 0, startCurrow = 0; i < ds.rowcount; i++, j++){
        if(i == (ds.rowcount-1) && j < splitCnt){
            filterInfo.push("currow >= "+startCurrow+" && currow <= "+i); // 분할조건추가
            
            j = 0;
        } // End of if
    
        if(j == splitCnt){
            filterInfo.push("currow >= "+startCurrow+" && currow <= "+i); // 분할조건추가
            
            j = 0;
            startCurrow = i+1;
        } // End of if
    } // End of for
    // 5. 필터조건생싱 종료 -------------------------------------------------------
    
    // 6. CSV 데이터생성 시작 -----------------------------------------------------
    ds.enanbleevent = false;
    grd.enableevent = false;
    grd.enableredraw = false;
    // this.setWaitCursor(true);
    
    try{
        // 필터조건을 적용하여 나눠서 CSV파일에 내용 입력
        for(var i = 0; i < filterInfo.length; i++){
            this.setWaitCursor(true);
            ds.filter(filterInfo[i]);
            
            if(isDsLayout){
                var rowData = ds.saveCSV().split("\n");
                
                // 데이터셋명,인코딩방식,데이터타입포함된헤더 삭제
                // 데이터 마지막 케리지리턴 제거
                rowData.shift();
                rowData.shift();
                rowData.shift();
                rowData.pop();
                rowData.pop();
                
                csv.write("\r\n"+rowData.join("\n")); // 데이터         
                rowData = null;
            }else{
                csv.write("\n" + grd.getCsvData()); // 데이터
            } // End of if-else
            
            this.setWaitCursor(false);
        } // End of for
        
        ds.filter(oldFilter);
        
        // /* 메모리 가비지 정리 */
        var ext = null;
        ext = new ExtCommon();
        ext.EmptyWorkingSet();
        ext = null;
        ext = new ExtCommon();
        ext.SetProcessWorkingSetSize(); 
        ext = null;
        
        isSuc = true;
    }catch(error){
        trace("export error : csv");
    }finally{
        ds.enanbleevent = true;
        grd.enableevent = true;
        grd.enableredraw = true;
        this.setWaitCursor(false);
    } // End of try-catch-finally
    // 6. CSV 데이터생성 종료 -----------------------------------------------------

    // 7. 자원정리 시작 -----------------------------------------------------------
    filterInfo = null;
    csv.close();
    csv = null;
    vf.close();
    vf = null;
    fd = null;
    data = null;
    ds = null;
    // 7. 자원정리 종료 -----------------------------------------------------------
    
    return isSuc;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("S", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_collectSw_cd.value = "";
	div_search.edt_collectSw_nm.value = "";
}


// 보험사 구분 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + obj.value + "'");
}


// 탭 변경 시
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	var nVisible = false;

	switch(obj.tabindex) {
		case 0 :
			nVisible		= true;
		
			fv_Dataset		= ds_list;
			fv_DatasetTxt	= "ds_list";
			fv_Grid			= Tab00.tabpage1.exGrid00;
			
			fv_sDataset		= ds_list;
			fv_sDatasetTxt	= "ds_list";
			
			fv_fspSearch	= "ContractInsaExcptF_s";
			fv_fspSave		= "ContractInsaExcptF_i";
			fv_fspDelete	= "ContractInsaExcptF_d";
			
			fv_afterSearch	= "fn_afterSearch";
			fv_afterSave	= "fn_afterSave";
			fv_afterDelete	= "fn_afterDelete";
			fv_workGbn		= "01";
			break;
		
		case 1 :			
			nVisible		= false;
		
			fv_Dataset		= ds_list2;
			fv_DatasetTxt	= "ds_list2";
			fv_Grid			= Tab00.tabpage2.exGrid00;
			
			fv_sDataset		= ds_list2;
			fv_sDatasetTxt	= "ds_list2";
			
			fv_fspSearch	= "ContractInsaExcptF_s2";
			fv_fspSave		= "ContractInsaExcptF_i2";
			fv_fspDelete	= "ContractInsaExcptF_d2";
			
			fv_afterSearch	= "fn_afterSearch2";
			fv_afterSave	= "fn_afterSave2";
			fv_afterDelete	= "fn_afterDelete2";
			fv_workGbn		= "02";
			break;
			
		case 2 :
			nVisible		= false;
		
			fv_Dataset		= ds_list3;
			fv_DatasetTxt	= "ds_list3";
			fv_Grid			= Tab00.tabpage3.exGrid00;
			
			fv_sDataset		= ds_list3_1;
			fv_sDatasetTxt	= "ds_list3_1";
			
			fv_fspSearch	= "ContractInsaExcptF_s3";
			fv_fspSave		= "ContractInsaExcptF_i3";
			fv_fspDelete	= "ContractInsaExcptF_d3";
			
			fv_afterSearch	= "fn_afterSearch3";
			fv_afterSave	= "fn_afterSave3";
			fv_afterDelete	= "fn_afterDelete3";
			fv_workGbn		= "03";
			break;
			
		default :
			break;
	}
	
	/*
	div_search.stc_payKind.visible = nVisible;
	div_search.cp_monthCal01.visible = nVisible;
	div_search.btn_proc.visible = nVisible;
	*/
}


/* "매칭오류계약" Tab Event 영역 시작 */
// Dataset 조회 시
function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// 변경사원 찾기
function Tab00_tabpage1_Div00_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(ds_list.rowposition == -1){
		alert("리스트에서 사원을 선택하세요.");
		return;
	}
	
	fn_schSetSawon("I", ds_inputSawon, ds_list, "사원코드", "사원명");
}

// 변경사원 초기화
function Tab00_tabpage1_Div00_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSetSawon("D", ds_inputSawon, ds_list, "사원코드", "사원명");
}


// 인사예외처리 반영
function div_search_btn_proc_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(ds_list3.rowcount <> 0){
		alert("엑셀일괄업로드 자료가 있습니다. 저장 후 인사예외처리 DB 반영하세요.");
		return;
	}
	
	var nData	= div_search.cp_monthCal00.getData();
	var nMsg	= nData.substring(0, 4) + "년 " + nData.substring(4, 6) + "월 ";
	
	nMsg += "기준으로 인사예외처리 반영을 하시겠습니까?\n\n※엑셀 업로드 전이라면 엑셀올리고 저장한 뒤 진행하세요.";
	
	// 저장 확인 메세지
	if(comSys.showMsg(nMsg,"Q")) {
		fsp_clear();
		fsp_addMulti("pay:ContractInsaExcptF_proc", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_input"
			, ""					// outDs
			, commArg
			  + " 업적년월i="	+ nData	// args 
			, "fn_afterProc"
			, false
		);
	}
}
/* "매칭오류계약" Tab Event 영역 끝 */


/* "증권번호관리" Tab Event 영역 시작 */
// Dataset 조회 시
function ds_list2_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

// Dataset 레코드 변경 시
function ds_list2_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


// 변경사원 찾기
function Tab00_tabpage2_Div00_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	
	//if(ds_list2.findRow("chk",1) < 0){
	//	alert("리스트에서 체크된 사원이 없습니다.");
	//	return;
	//}
	
	fn_schChgSawon("I", "사원코드", "사원명");
}

// 변경사원 초기화
function Tab00_tabpage2_Div00_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schChgSawon("D", "사원코드", "사원명");
}


// 증권번호관리 내역 개별 삭제
function Tab00_tabpage2_btn_del_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_list2.rowposition;
	var nSeq = ds_list2.getColumn(nRow, "SEQ");

	// 삭제 확인 메세지
	if(comSys.showMsg("선택한 항목을 삭제하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSingle("pay:ContractInsaExcptF_d2", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="
			, ""				// outDs
			, "SEQ=" + nSeq
				+ " " + commArg	// args 
			, "fn_afterDelete2"
			, false
		);
	}
	
	/*
	var nCnt = ds_list2.getCaseCount("chk == '1'");
	
	if(nCnt == 0) {	
		comSys.showMsg("I0039","W",["선택한"]);
		return;
	}
	
	ds_list2.deleteRow(nRow);
	*/
}
/* "증권번호관리" Tab Event 영역 끝 */


/* "엑셀일괄업로드" Tab Event 영역 시작 */
// Dataset 조회 시
function ds_list3_1_onload(obj:Dataset, e:DSLoadEventInfo) {
	Tab00.tabpage3.sta_gridListCnt00.text = comSys.getGridRowCntText(obj);
}


// 엑셀자료 업로드
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	
	ds_list3.clearData();
	
	var nData	= div_search.cp_monthCal00.getData();
	var nMsg	= nData.substring(0, 4) + "년 " + nData.substring(4, 6) + "월 ";
	
	nMsg += "기준으로 엑셀업로드 하시겠습니까?";
	
	// 저장 확인 메세지
	if(!comSys.showMsg(nMsg,"Q")) return;
	
	fn_uploadExcel("예외처리", ds_list3);
}

// 엑셀양식 다운로드
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo) {
	comSys.ExportMultSheet("예외처리_양식", "Tab00.tabpage3.Grid00::엑셀일괄업로드폼::TITLE1,Tab00.tabpage3.grd_insure::(참고)보험사명::TITLE2", 0); //Sheet1 여러개일 때
}
/* "엑셀일괄업로드" Tab Event 영역 끝 */

// CSV다운로드
function Tab00_tabpage2_btn_tpg2CSV_onclick(obj:Button,  e:ClickEventInfo)
{
	if(!comSys.showMsg(" CSV Export 작업을 진행하시겠습니까?","Q")){ 
        return;
	}

    gfn_excel_down_csv("수수료인사관리_증권번호관리",ds_list2);
}

function Tab00_tabpage2_btn_tpg2CSV2_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_exportGrid2CSV("수수료인사관리_증권번호관리",Tab00.tabpage2.exGrid00,false);
}

function Tab00_tabpage2_Div00_btn_proc_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 검색,,,변경한사원 , 변경기간...반영.
	var nSDate		= Tab00.tabpage2.Div00.cp_periodCal.getData()[0];	//시작일자
	var nEDate		= Tab00.tabpage2.Div00.cp_periodCal.getData()[1];	//종료일자 
	var empNo = comSys.transNullToEmpty(Tab00.tabpage2.Div00.edt_chgSw_cd.value); 
	// 2024.09.24 추가
	var fromYYYYMM = comSys.transNullToEmpty(Tab00.tabpage2.Div00.cp_monthCal.getData()[0]);
	var toYYYYMM = comSys.transNullToEmpty(Tab00.tabpage2.Div00.cp_monthCal.getData()[1]);
	
	ds_input2.clearData();
	var nRow = ds_input2.addRow();
	
	ds_input2.setColumn(nRow,"구분",'02'); 
	ds_input2.setColumn(nRow,"작업구분",'S2'); 
	ds_input2.setColumn(nRow,"변경사원코드",empNo);
	ds_input2.setColumn(nRow,"변경시작일자",nSDate);
	ds_input2.setColumn(nRow,"변경종료일자",nEDate);
	ds_input2.setColumn(nRow,"변경종료일자",nEDate);
	ds_input2.setColumn(nRow,"변경종료일자",nEDate);	
	
	//2024.09.24 추가
	ds_input2.setColumn(nRow,"시작업적년월",fromYYYYMM);
	ds_input2.setColumn(nRow,"종료업적년월",toYYYYMM);
	
	
	fsp_clear();
	fsp_addSearch("pay:ContractInsaExcptF_s2_tab2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input2"				// inDs
		, fv_sDatasetTxt	+ "=ds_output"	// outDs
		, ""
		, fv_afterSearch
		, true
	);
} 



function Tab00_tabpage3_btn_ExcelDown_onclick(obj:Button,  e:ClickEventInfo)
{
	var sGrid;					// 그리드명
	var sSheetName	= "Sheet1";	// 시트명
	var sFileName	= "";		// 파일명
	
	switch(Tab00.tabindex) {
		
		case 2 :
			sGrid		= Tab00.tabpage3.exGrid01;
			sFileName	= "엑셀업로드 결과  내역";
			break;
	}
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(sGrid, sFileName, sSheetName);   
	}   
}