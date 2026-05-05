/********************************************************************************
 * Name			: RMSResultF.xfdl
 * Title		: RMS 결과 조회
 * Desc			: RMS 결과 조회
 * 작성자		: JM,Oh
 * 작성일		: 2017.11.27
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

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
// 화면 온로드 이벤트
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	
	var param = [
			 {code:"Mrm007", dsName:"ds_rank", selecttype:"", targetObj:null} //평가등급		
		];

	//공통코드 가져오기
	gfn_comCode(param);
	
	if(gv_orgAuthCode != "00"){
		var cell = grd_list.getBindCellIndex("body",colName);
		 grd_list.setCellProperty("body",cell,"displaytype","text");
		 grd_list.setCellProperty("body",cell,"edittype","none");
		 ds_list.filter("전월집중관리대상 != '공문제외'");
	}
	
	var idx = ds_rank.addRow();
	ds_rank.setColumn(idx,"CD_CODE","00005");
	ds_rank.setColumn(idx,"STR_RELATION1","공문제외");
	
	// 평가등급 코드 조회
	fn_searchCode();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
// 조회 호출
function fn_search() {
	var nDate	= div_search.cp_monthCal.getData();
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드

	fsp_clear();
	fsp_addSearch("risk:RMSResultF_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, "적용년월="		+ nDate
		  + " 점포코드="		+ nDeptCD	// args
		, "fn_afterSearch"
		, true
	);
}

// 저장 호출
function fn_save() {
	fsp_clear();
	fsp_addSave(
		""	// insert
		, "risk:RMSResultF_u"	// update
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
		,"ds_input=ds_list:U"	// inDs
		,""	// outDs
		,""	// args 
		,"fn_afterSave"
		,false
	);
}

// 출력 호출
function fn_print() {
	this.print(false);
}

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(grd_list, "", "Sheet1", false);
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

// 코드 조회 콜백
function fn_afterSearchCode(ErrorCode, ErrorMsg) {
	div_search.cbo_gubun.index = 0;
}

function fn_afterSave(ErrorCode, ErrorMsg) {
	fn_search();
}

// 산출 콜백
function fn_afterCal(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("데이터 산출에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("데이터 산출이 완료되었습니다.", "I");
		fn_search();
	}
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 평가등급 코드 조회
function fn_searchCode() {
	fsp_clear();
	fsp_addSearch("risk:RMSResultF_code_s", false);
	
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input="			// inDs
		, "ds_gubun=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearchCode"
		, true
	);
}
  
// 선택된 조직 최종값
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	if(sDeptCd == "") {
		sDeptCd = "0000000000";  /// 회사전체...
	}
	
	return sDeptCd;
}
 
// 사원찾기 / 초기화
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 산출
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	var nData	= div_search.cp_monthCal.getData();
	var nMsg	= nData.substring(0, 4) + "년 " + nData.substring(4, 6) + "월 ";
	
	nMsg += "기준으로 RMS 데이터를 산출하시겠습니까?";
	
	// 저장 확인 메세지
	if(comSys.showMsg(nMsg, "Q")) {
		fsp_clear();
		fsp_addSingle("risk:RMSResultF_cal", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="
			, ""							// outDs
			, "적용년월="		+ nData
			  + " 등록사원코드="	+ gv_userId	// args 
			, "fn_afterCal"
			, false
		);
	}
}


// 사원 찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}