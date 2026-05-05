/********************************************************************************
 * Name			: PayOVRateF_mirae.xfdl
 * Title		: 수수료OV조직등록(미래)
 * Desc			: 수수료OV조직등록(미래)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.19
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드
var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드


// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 공통코드 설정
	var param = [
			  {code:"IS01", dsName:"ds_IS01"	, selecttype:"A", targetObj:div_search.cbo_insCd}
			 ,{code:"IS01", dsName:"ds_IS01_G"	, targetObj:exGrid00, bindcolumn:"보험사코드"}
			
		];

	//공통코드 가져오기
	gfn_comCode(param);

	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	
	fn_comboSearch();
	
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	var nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","20000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","손보전체");
	
	nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","10000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","생보전체");
	
	nRow = ds_IS01_G.insertRow(0);
	ds_IS01_G.setColumn(nRow,"CD_CODE","00000");
	ds_IS01_G.setColumn(nRow,"NM_CODE","전체");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

}

function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "시작일자"	, (today.substring(0, 6))+"01");
	ds_list.setColumn(nRow, "종료일자"	, "99991231");
	
	
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "IS15_2") return;
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		fn_dataSearch("저장");
	}
}

/**
 * 규정전체삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		fn_dataSearch("저장");
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		fn_dataSearch("저장");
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


 /**
 * 상세구분 콤보 조회
 */
function fn_comboSearch()
{
	fsp_clear();
	fsp_addSearch("pay:PayOVRateF_COMMON_IS15_2_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_IS15_2=ds_out"	// outDs
		,""// args 
		,"fn_afterSearch"
		,false
		,false
		,false
		,"IS15_2"
		);
}
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 function fn_search()
 {
	fn_dataSearch("조회");
 }
 
 //조회
 function fn_dataSearch(gbn)
 {
	
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code) && gbn == "조회"){
		alert("조직을 선택하세요.");
		return;
	}
	
	var schGbn = comSys.transNullToEmpty(div_search.rdo_schGbn.value); 	//조회구분
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	var insGbn = comSys.transNullToEmpty(div_search.rdo_insGbn.value); 	//보험사구분
	var insCd = comSys.transNullToEmpty(div_search.cbo_insCd.value); 	//보험사코드
	var bjCd = comSys.transNullToEmpty(div_search.cbo_bojong.value); 	//보종코드
		
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"구분"	, schGbn);
	ds_input.setColumn(0,"사업단코드"	, sDeptCd[0].code);
	ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
	ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code); // = 센터
	ds_input.setColumn(0,"사원코드"	, noEmp);
	ds_input.setColumn(0,"보종"			, bjCd);
	ds_input.setColumn(0,"보험사코드"	, insCd);
	ds_input.setColumn(0,"보험사구분"	, insGbn);
	
	fsp_clear();
	fsp_addSearch("pay:PayOVRateF_COMMON_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		, true
	);
 }
 
// 저장
function fn_save(obj:Button,  e:ClickEventInfo) {

	// 저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayOVRateF_COMMON_i"			// insert
			, "pay:PayOVRateF_COMMON_i"		// update
			, ""							// delete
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
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""							// args
			, "fn_afterSave"
			, false
		);
	}
}

// 엑셀
function div_search_btn_excel_onclick(obj:Button,  e:ClickEventInfo) {
	var sGrid;								// 그리드명
	var sSheetName = "Sheet1";				// 시트명
	var sFileName = "사원지급율(표준)내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);
	}
}

/**
* 사원 찾기 팝업
**/
function fn_empSearchPop(noCol,nmCol){
	
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
	if(Base.isEmpty(rtn)) return;
	
	if(noCol == "조회"){
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}else{
		ds_list.setColumn(ds_list.rowposition,noCol,rtn[0]);
		ds_list.setColumn(ds_list.rowposition,nmCol,rtn[1]);
		
		if(noCol == "사원코드"){
			ds_list.setColumn(ds_list.rowposition,"본부코드",rtn[45]); 	//사업단
			ds_list.setColumn(ds_list.rowposition,"본부명",rtn[46]);	//사업단명
			ds_list.setColumn(ds_list.rowposition,"지사코드",rtn[5]);	//본부
			ds_list.setColumn(ds_list.rowposition,"지사명",rtn[6]);		//본부명
			ds_list.setColumn(ds_list.rowposition,"지점코드",rtn[9]);	
			ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);	
			ds_list.setColumn(ds_list.rowposition,"센터코드",rtn[61]);
			ds_list.setColumn(ds_list.rowposition,"센터명",rtn[62]);
			ds_list.setColumn(ds_list.rowposition,"팀코드",rtn[11]);
			ds_list.setColumn(ds_list.rowposition,"팀명",rtn[12]);
		}
	}
	
}


/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_empSearchPop("조회","");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기
function btn_baseRuleSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayOVRateF_mirae_p01.xfdl", "PayOVRateF_mirae_p01", oArgs);
}


// 사원규정복사 - 창 열기
function btn_empRuleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayOVRateF_mirae_p02.xfdl", "PayOVRateF_mirae_p02", oArgs);
}

// 조직규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayOVRateF_mirae_p03.xfdl", "PayOVRateF_mirae_p03", oArgs);
}


// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {

	if(ds_list.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }
    
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	var orgData = div_search.exOrg_dept.getData();
	
	var strBonbuName = orgData[0].data;
	var strJisaName = orgData[1].data;
	var strJijumName = orgData[2].data;
	var strCenterName = orgData[3].data;
	var strTeamName = orgData[4].data;
	
	strJisaName = (strJisaName == "" || strJisaName == "전체") ? "" : " - " + strJisaName;
	strJijumName = (strJijumName == "" || strJijumName == "전체") ? "" : " - " + strJijumName;
	strCenterName = (strCenterName == "" || strCenterName == "전체") ? "" : " - " + strCenterName;
	//strTeamName = (strTeamName == "" || strTeamName == "전체") ? "" : " - " + strTeamName;
	
	if(!Base.isEmpty(strTeamName)){
		alert("센터까지 선택 가능합니다.");
		return;
	}

	if(comSys.showMsg("선택하신 조직[" + strBonbuName + strJisaName + strJijumName+ strCenterName + "]의 전체 규정을 삭제하시겠습니까?", "Q")) {
		ds_in_del.clearData();
		
		var nRow = ds_in_del.addRow();
		ds_in_del.setColumn(nRow,"작업구분","AllD");
		ds_in_del.setColumn(nRow,"본부코드",orgData[0].code);
		ds_in_del.setColumn(nRow,"지사코드",orgData[1].code);
		ds_in_del.setColumn(nRow,"지점코드",orgData[2].code);
		ds_in_del.setColumn(nRow,"팀코드",orgData[3].code); // = 센터
        
		fsp_clear();
		fsp_addMulti("pay:PayOVRateF_COMMON_d", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input=ds_in_del:U"	// inDs
			, ""			// outDs
			, ""	// args
			, "fn_afterDelete"
			, false
		);
	}
}


// 규정삭제
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {

	if(e.col == 0 && ds_list.getRowType(e.row) <> Dataset.ROWTYPE_INSERT) {
		var nRow			= ds_list.rowposition;
        var strStartDate	= ds_list.getColumn(nRow, "시작일자");
        var strEndDate		= ds_list.getColumn(nRow, "종료일자");
        var strEmpCode		= ds_list.getColumn(nRow, "사원코드");
        
		strStartDate		= strStartDate.substring(0, 4) + "-" + strStartDate.substring(4, 6);
		strEndDate			= strEndDate.substring(0, 4) + "-" + strEndDate.substring(4, 6);
        
        var strMsg = "선택하신 규정[사원코드 : " + strEmpCode;
        strMsg += ", 적용기간 : " + strStartDate + "~" + strEndDate+"]을 삭제하시겠습니까?";
        
        if(comSys.showMsg(strMsg, "Q")) {
			
			ds_in_del.clearData();
		
			var seq	 = ds_list.getColumn(nRow, "SEQ");
			var nRow = ds_in_del.addRow();
			ds_in_del.setColumn(nRow,"작업구분","D");
			ds_in_del.setColumn(nRow,"SEQ",seq);
			ds_in_del.setColumn(nRow,"사원코드",strEmpCode);
        
			fsp_clear();
			fsp_addMulti("pay:PayOVRateF_COMMON_d", "", 0, "", "N");
			// 서버 호출 
			fsp_callService(
				""
				, ""
				, "ds_input=ds_in_del:U"	// inDs
				, ""			// outDs
				, ""	// args
				, "fn_afterDelete"
				, false
			);
        }
    }
    
    var tooltipText = exGrid00.getCellProperty("body",e.cell,"tooltiptext");
	switch(tooltipText){
		case "사원찾기":
			fn_empSearchPop("사원코드","사원명");
			break;
		case "관리자1찾기":
			fn_empSearchPop("관리자코드1","관리자명1");
			break;
		case "관리자2찾기":
			fn_empSearchPop("관리자코드2","관리자명2");
			break;
		case "관리자3찾기":
			fn_empSearchPop("관리자코드3","관리자명3");
			break;
		case "관리자4찾기":
			fn_empSearchPop("관리자코드4","관리자명4");
			break;
		case "관리자5찾기":
			fn_empSearchPop("관리자코드5","관리자명5");
			break;
		case "관리자6찾기":
			fn_empSearchPop("관리자코드6","관리자명6");
			break;
	}  
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

/**
* 보험사구분 제어
**/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue)){
		ds_IS01.filter("");
	}else{
		ds_IS01.filter(" CD_CODE == '' || STR_RELATION2 == '"+e.postvalue+"'");
	}
}

