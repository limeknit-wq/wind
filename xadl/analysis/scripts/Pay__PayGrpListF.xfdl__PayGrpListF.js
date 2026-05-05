/********************************************************************************
 * Name			: PayGrpListF.xfdl
 * Title		: 급여명세서(조직)
 * Desc			: 급여명세서(조직)
 * 작성자		: O.J.M
 * 작성일		: 2017.09.08
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = gv_DeptCode;
var fv_deptLevel = gv_DeptCboCnt;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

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
	div_search.exOrg_dept.SetComboCnt = 5;//gv_DeptCboCnt; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = gv_DeptCode; //기본조직코드
	
	// 날짜 변수 셋팅
	today			= Base.date.getDate();											// 오늘날짜
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate		= bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	b2Today			= Base.date.addMonth(today, -2);								// 2개월 전

    
	// div_search.cal_sDate.setData([bToday, bToday]);							// 업적년월 값 초기 설정
	div_search.cal_sDate.setData([bToday, bToday]);							// 업적년월 값 초기 설정
	
	var org1 = comSys.getUserInfo("사업단");

	if(org1 == "0000000003"){
		exGrid00.formatid = "f_mega_rich";
	}else{
		exGrid00.formatid = "default";
	}
	
	
	fn_treeSearch("init");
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

 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점"));
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터"));
		var dept4 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"팀"));
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드"));
		
		ds_input.clearData();
		ds_input.addRow();
		ds_input.setColumn(0,"본부코드",dept0);
		ds_input.setColumn(0,"지사코드",dept1);
		ds_input.setColumn(0,"지점코드",dept2);
		ds_input.setColumn(0,"센터코드",dept3);
		ds_input.setColumn(0,"팀코드",dept4);
		ds_input.setColumn(0,"사원코드",noEmp);
		
		fn_dataSearch();
	}
}

/**
 * 조회
 */ 
function fn_search() {
	
	var nDeptCD = div_search.exOrg_dept.getData(); // 선택한 최종조직코드

	var empCode = comSys.transNullToEmpty(div_search.edt_sw_cd.value); // 사원코드
	
		
	if(nDeptCD[0].code == "" && Base.isEmpty(empCode)){
        comSys.showMsg("사업단을 선택해주세요.","E","");
        return;
	}
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0,"본부코드",nDeptCD[0].code);
	ds_input.setColumn(0,"지사코드",nDeptCD[1].code);
	ds_input.setColumn(0,"지점코드",nDeptCD[2].code);
	ds_input.setColumn(0,"센터코드",nDeptCD[3].code);
	ds_input.setColumn(0,"팀코드",nDeptCD[4].code);
	ds_input.setColumn(0,"사원코드",empCode);
	
	fn_dataSearch();
}

//데이터 조회
function fn_dataSearch()
{	
	var nSDate = div_search.cal_sDate.getData()[0];
	var nEate = div_search.cal_sDate.getData()[1];

	var nAuth = gv_orgAuth;

	ds_input.setColumn(0,"업적시작년월",nSDate);
	ds_input.setColumn(0,"업적종료년월",nEate);
	ds_input.setColumn(0,"재직여부",div_search.chk_jeGbn.value);
	
	fsp_clear();
	fsp_addSearch("pay:PayGrpListF_s2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"	// outDs
		, "" // args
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
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid       = "exGrid00";							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "급여명세내역";	// 파일명
	
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName,false);    
	}   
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
		
		/* 2020.06.23 손혜진 추가 -  미래라이프 사업단의 월보험료 항목은 지급액임 (과거에도 그렇게 썼음, 정확한 히스토리는 확인 안됨)
		   이러한 이유로 조경미 과장이 신전산부터는 명칭을 지급액으로 변경 요청함*/
		var cellIdx_n = exGrid00.getBindCellIndex("body","신계약보험료");
		var cellIdx_r = exGrid00.getBindCellIndex("body","유지계약보험료");
		if(ds_list.getColumn(0,"사업단코드") == '0000000008'){
			exGrid00.setCellProperty( "Head", cellIdx_n+10, "text", "지급액");
			exGrid00.setCellProperty( "Head", cellIdx_r+10, "text", "지급액");
		}else{
			exGrid00.setCellProperty( "Head", cellIdx_n+10, "text", "월보험료");
			exGrid00.setCellProperty( "Head", cellIdx_r+10, "text", "월보험료");
		}
		
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
		sDeptCd = fv_deptCode;  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 검색 월 설정
 */
function fn_setMonth(nMonth) {
	var setMonth = Base.date.addMonth(today, nMonth);
	
	div_search.cal_sDate.setData([setMonth, setMonth]);
}

/**
 * 사원찾기 팝업
 */
function fn_openEmpPop() {
	var oArgs = "";
	return comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 당월
function div_search_btn_thisM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(0);
}

// 전월
function div_search_btn_prevM_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-1);
}

// 전전월
function div_search_btn_prev2M_onclick(obj:Button,  e:ClickEventInfo) {
	fn_setMonth(-2);
}


// 수금사원 찾기
function div_search_btn_schSw_onclick(obj:Button,  e:ClickEventInfo) {
	var rtn = fn_openEmpPop();
	
	if(!Base.isEmpty()){
        return;
	}// End of if
	
	div_search.edt_sw_cd.value = rtn[0];
	div_search.edt_sw_nm.value = rtn[1];
}

// 수금사원 초기화
function div_search_btn_initSw_onclick(obj:Button,  e:ClickEventInfo) {
	div_search.edt_sw_cd.value = "";
	div_search.edt_sw_nm.value = "";
}


// 상세보기
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	var sDate = ds_list.getColumn(ds_list.rowposition,"업적년월");
	var empCode = ds_list.getColumn(ds_list.rowposition,"사원코드");
	
	// 트리추가에 의해 조건부수정, 최종 조회된 본부코드로 선택
	// var org = div_search.exOrg_dept.getData()[0].code; // 사업단
	var org = ds_list.getColumn(ds_list.rowposition,"사업단코드"); // 사업단
	
	if(gv_orgAuthCode <> '00'){
		org = gv_org1; //로그인사원 사업단코드
	}
	
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");

	if(tooltip == "상세보기"){
        var args = {popEmpCode:empCode, popS_Date:sDate, popOrgCode:org};
				
        //팝업 호출
		// var rtn = comSys.openPopup("Report::popReportViewerF.xfdl", "popReportViewerF", args, "modeless=true");
        var rtn = comSys.openPopup("Pay::popPayResultF.xfdl", "popPayResultF", args, "modeless=true");
	}
}
function chk_tree_YN_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch();
}

//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	//var   today		= Base.date.getDate();				// 오늘날짜
	var fileNm = form.titletext;
	
	if (gv_orgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_list_csv.copyData(ds_list);
			ds_list_csv.updatecontrol = false;
			ds_list_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list_csv);
			ds_list_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list);
		}
	}
}