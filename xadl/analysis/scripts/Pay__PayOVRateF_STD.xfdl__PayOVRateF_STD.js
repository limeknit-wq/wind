/********************************************************************************
 * Name			: PayOVRateF_STD.xfdl
 * Title		: 수수료OV조직등록(표준)
 * Desc			: 수수료OV조직등록(표준)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.06
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCboCnt; // 회사전체..코드
var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드

var orgCode = comSys.getUserInfo("직상점포");
var orgAuth = comSys.getUserInfo("조직권한코드");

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
	
	div_search.exOrg_dept.exFn_compoClear();
	div_search.exOrg_dept.SetComboCnt = gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 공통코드 설정
	var param = [
			 {code:"IS10", dsName:"ds_jikgub", selecttype:"A", targetObj:div_search.cbo_rank}
			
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
	
}  

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	ds_jikgub.filter("CD_CODE == '' || STR_RELATION4 > '00'");
	fn_treeSearch("init");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 
function fn_treeSearch(gbn){
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (Base.isEmpty(sCd_Dept) || gbn == "init"){ 
		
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
	
	var sYNRetire = chk_tree_YN.value; 
	
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn",sYNRetire);
	
  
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

function fn_search()
 {
	var sDeptCd	= div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(sDeptCd[0].code) && gbn == "조회"){
		alert("조직을 선택하세요.");
		return;
	}

	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"사업단코드"	, sDeptCd[0].code);
	ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
	ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
	ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
	ds_input.setColumn(0,"사원코드"	, noEmp);
 
	fn_dataSearch();
 }
 
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점"));
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터"));
		//var dept4 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"팀"));
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드"));
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"사업단코드",dept0);
		ds_input.setColumn(0,"본부코드",dept1);
		ds_input.setColumn(0,"지점코드",dept2);
		ds_input.setColumn(0,"팀코드",dept3);
		ds_input.setColumn(0,"사원코드",noEmp);
		
		fn_dataSearch();
	}
	
	
}
 
 //조회
 function fn_dataSearch()
 {
	var schGbn = comSys.transNullToEmpty(div_search.rdo_schGbn.value); 	//조회구분
	var rankCd = comSys.transNullToEmpty(div_search.cbo_rank.value); 	// 직책코드
		
	ds_input.setColumn(0,"구분"	, schGbn);
	ds_input.setColumn(0,"직급코드"	, rankCd);
	
	fsp_clear();
	fsp_addSearch("pay:PayOVRateF_STD_s", false);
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
			"pay:PayOVRateF_STD_i"			// insert
			, "pay:PayOVRateF_STD_i"		// update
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

/**
* 조직트리 폐쇄,해촉자 포함
**/
function CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch();
}

 
function fn_excel(){

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false);   

}

function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	var empNo = div_search.edt_empNo.value;
	if(Base.isEmpty(empNo)){
		alert("상단에서 사원을 선택하세요.");
		return;
	}
	
	var empNm = div_search.edt_empNm.value;
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "입력일자"	,today);
	ds_list.setColumn(nRow, "사원코드"	,empNo);
	ds_list.setColumn(nRow, "사원명"	,empNm);
	ds_list.setColumn(nRow, "시작일자"	, today.substring(0, 6));
	ds_list.setColumn(nRow, "종료일자"	, "999912");
	
	
}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "tree"){
		grd_tree.treeinitstatus = "collapse,null"; 
		grd_tree.setTreeStatus(0,true);
		sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	}else{
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	}
	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		
		var sDeptCd	= div_search.exOrg_dept.getData();
		var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"사업단코드"	, sDeptCd[0].code);
		ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
		ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
		ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
		ds_input.setColumn(0,"사원코드"	, noEmp);
		fn_dataSearch();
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
		
		var sDeptCd	= div_search.exOrg_dept.getData();
		var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"사업단코드"	, sDeptCd[0].code);
		ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
		ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
		ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
		ds_input.setColumn(0,"사원코드"	, noEmp);
		fn_dataSearch();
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
		
		var sDeptCd	= div_search.exOrg_dept.getData();
		var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"사업단코드"	, sDeptCd[0].code);
		ds_input.setColumn(0,"본부코드"	, sDeptCd[1].code);
		ds_input.setColumn(0,"지점코드"	, sDeptCd[2].code);
		ds_input.setColumn(0,"팀코드"	, sDeptCd[3].code);
		ds_input.setColumn(0,"사원코드"	, noEmp);
		fn_dataSearch();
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
		sDeptCd = gv_DeptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(actType, inputDs:Dataset, inputCD, inputNM) {
	var oArgs = "";
	var rtn;
    
    if(actType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_empNo.value = rtn[0];
			div_search.edt_empNm.value = rtn[1];
			
		}
    } else {
		div_search.edt_empNo.value = "";
		div_search.edt_empNm.value = "";
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 
 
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
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		div_search.edt_empNo.value = rtn[0];
		div_search.edt_empNm.value = rtn[1];
	}
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_empNo.value = "";
	div_search.edt_empNm.value = "";
}


// 기초설정 - 창 열기
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {

	var oArgs = ""; 
	             
	var rtn = comSys.openPopup("Pay::PayEmpRateF_STD_p01.xfdl", "PayEmpRateF_STD_p01", oArgs);
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = "";
	var rtn = comSys.openPopup("Pay::PayOVRateF_STD_p01.xfdl", "PayOVRateF_STD_p01", oArgs);
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	var orgData = div_search.exOrg_dept.getData();
	
	var strBonbuName = orgData[0].data;
	var strJisaName = orgData[1].data;
	var strJijumName = orgData[2].data;
	var strTeamName = orgData[3].data;
	
	strJisaName = (strJisaName == "" || strJisaName == "전체") ? "" : " - " + strJisaName;
	strJijumName = (strJijumName == "" || strJijumName == "전체") ? "" : " - " + strJijumName;
	strTeamName = (strTeamName == "" || strTeamName == "전체") ? "" : " - " + strTeamName;
	
	if(ds_list.rowcount == 0) {
		comSys.showMsg("삭제할 데이터가 존재하지 않습니다.", "W");
        return;
    }

	if(comSys.showMsg("선택하신 조직[" + strBonbuName + strJisaName + strJijumName + strTeamName + "]의 전체 규정을 삭제하시겠습니까?", "Q")) {
		ds_in_del.clearData();
		
		var nRow = ds_in_del.addRow();
		ds_in_del.setColumn(nRow,"작업구분","AD");
		ds_in_del.setColumn(nRow,"사업단코드",orgData[0].code);
		ds_in_del.setColumn(nRow,"본부코드",orgData[1].code);
		ds_in_del.setColumn(nRow,"지점코드",orgData[2].code);
		ds_in_del.setColumn(nRow,"팀코드",orgData[3].code);
        
		fsp_clear();
		fsp_addMulti("pay:PayOVRateF_STD_d", "", 0, "", "N");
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

	if(e.col == 0) {
		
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
        
			fsp_clear();
			fsp_addMulti("pay:PayOVRateF_STD_d", "", 0, "", "N");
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
}


// 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}


