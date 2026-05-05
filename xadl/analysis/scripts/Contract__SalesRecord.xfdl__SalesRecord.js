/********************************************************************************
 * Name			: SalesRecord.xfdl
 * Title		: 월별 영업실적현황
 * Desc			: 월별 영업실적현황
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.17
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept		= "";
var fv_deptLevel	= 3;
var fv_deptCode		= "0000000001"; // 회사전체..코드

var fv_Ds, fv_DsTxt, fv_Fsp, fv_Grd;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);

// 	//공통코드 설정
	var param = [
		{code:"IS88", dsName:"ds_newCtRcvStatus", targetObj:div_search.cbo_type} // 신계약 접수상태
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 전역 변수 설정
	fv_Ds = ds_list;
	fv_DsTxt = "ds_list";
	fv_Fsp = "long";
	fv_Fsp2 = "long_lastWork";
	fv_Grd = exGrid00;
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 // 조회
function fn_search() {
	var nDeptCd	= fn_ogranLastVal();					// 선택한 최종조직코드
	if(Base.isEmpty(nDeptCd)) nDeptCd = fv_deptCode;	// 선택이 없으면 기본 회사전체코드 넣어주기
	
	//조회년월
	var nSDate	= div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0,"조회년월",nSDate);
	ds_input.setColumn(0,"점포코드",nDeptCd);
	
	fsp_clear();
	fsp_addSearch("10.metlife/contract:SalesRecord_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", pv_menuTitle, false);   
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/ 
// 조회 콜백
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	fn_setFilter(div_search.Radio00.index);
	ds_list.rowposition = -1;
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/


// 조직 선택 Callback
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(Base.isEmpty(sDeptCd)) {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i,"sup_본부",tSupChk);
		ds_list.setColumn(i,"sup_지점",tSupChk);
		ds_list.setColumn(i,"sup_팀",tSupChk);
	}

}

// 조회기준 Filter Set
function fn_setFilter(idx) {
    fnc_SupChk();

	switch(idx) {
		case 0 : // 본부별
			fv_Ds.filterstr = "순서4 <= 1";
			break;
			
		case 1 : // 지점별 
			fv_Ds.filterstr = "순서4 <= 2";
			break;
			
		case 2 :  // 팀별 
			fv_Ds.filterstr = "순서4 <= 3";
			break;
			
		case 3 :  // 팀별 
			fv_Ds.filterstr = "순서4 <= 4";
			break;
			
		default :
			fv_Ds.filterstr = "";
			break;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
	ds_list.rowposition=-1;
}


/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
/**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){

	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    
    
	if(!Base.isEmpty(rtn))
	{
			ds_input.setColumn(0,"사원코드",rtn[0]);
			ds_input.setColumn(0,"사원명",rtn[1]);
	}
			
} 

function div_search_btn_sawonReset_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_input.setColumn(0,"사원코드","");
	ds_input.setColumn(0,"사원명","");
}

// 조회기준 선택
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

function div_search_Radio00_onitemclick(obj:Radio, e:RadioMouseEventInfo) {
	fn_setFilter(obj.index);
}

// 조직명포함 체크 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
	fnc_SupChk();
}

// 엑셀2 클릭 시
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	var GridNam;
	var sheetNam;

	GridNam = exGrid00;

	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		gfn_exportHtmlEx(GridNam, "Sheet1", true);//엑셀 내려받기는 대용량 받기 가능, 엑셀 뷰어 불가
    }
}

// 엑셀3 클릭 시
function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam;
	var sheetNam;

	GridNam = exGrid00;

	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		gfn_exportLIBXL(GridNam, "Sheet1");//엑셀 내려받기는 대용량 받기 불가, 엑셀 뷰어 가능
    }
}
