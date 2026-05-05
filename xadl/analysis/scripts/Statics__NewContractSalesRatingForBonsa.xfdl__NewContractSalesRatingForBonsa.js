/********************************************************************************
 * Name			: NewContractSalesRating.xfdl
 * Title		: 신계약 순위(속보)
 * Desc			: 신계약 순위(속보)
 * 작성자		: JM,Oh
 * 작성일		: 2016.08.23
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode = "0000000001"; // 회사전체..코드
  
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

var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;
 
var fv_Ds, fv_DsTxt, fv_Fsp;
var fv_Rank, fv_GrdJisa, fv_GrdJijum, fv_GrdFP;
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	today = Base.date.getDate();
	firstDate = Base.date.getFirstDate(today);

	bToday = Base.date.addMonth(today, -1);
	bFirstDate = Base.date.getFirstDate(bToday);
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);
	
	aToday = Base.date.addMonth(today, 1);
	
	//공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.rdo_unitGbn.index = 0;
	div_search.cbo_insure.index = 0;
	div_search.cp_periodconDate.setData([bFirstDate, bLastDate]);
	div_search.cbo_type.index = 0;
	
	fv_Ds = ds_tab00;
	fv_DsTxt = "ds_tab00";
	fv_Fsp = "NewContractSalesRatingForBonsa_long";
	fv_Rank = div_search.rdo_long_rankGbn;
	fv_GrdJisa = Tab00.tabpage1.exGrid00;
	fv_GrdJijum = Tab00.tabpage1.exGrid01;
	fv_GrdFP = Tab00.tabpage1.exGrid02;
	
	div_search.rdo_car_rankGbn.position2 = "absolute l:110 w:168 t:36 h:21";
	
	Tab00.tabpage1.exGrid01.position2 = "absolute l:0 r:0 t:-1 b:0.37%";
	Tab00.tabpage1.exGrid02.position2 = "absolute l:0 r:0 t:-1 b:0.37%";
	Tab00.tabpage2.exGrid01.position2 = "absolute l:0 r:0 t:-1 b:0.37%";
	Tab00.tabpage2.exGrid02.position2 = "absolute l:0 r:0 t:-1 b:0.37%";
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 // 조회
function fn_search() {
	var sDate = div_search.cp_periodconDate.getData()[0];
	var eDate = div_search.cp_periodconDate.getData()[1];
	 
	ds_input.setColumn(0, "조회시작일자",	sDate);			// FROM_DATE 담기
	ds_input.setColumn(0, "조회종료일자",	eDate);			// TO_DATE 담기
	ds_input.setColumn(0, "순위구분",		fv_Rank.value);	// 순위구분 담기
	
	fsp_clear();
	fsp_addSearch("statics:" + fv_Fsp + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, fv_DsTxt + "=ds_list"	// outDs
		, ""					// args 
		, "fn_afterSearch"
		, true
	);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(fv_GrdJisa, pv_menuTitle, pv_menuTitle, false);   
	}
}

 /**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_changeUI() {
	var unitGbn = div_search.rdo_unitGbn.index;

	fv_Ds.clearData();
	fv_Ds.deleteAll();

	switch(unitGbn) {
		case 0 :
			fv_GrdJisa.visible = true;
			fv_GrdJijum.visible = false;
			fv_GrdFP.visible = false;
			break;
		
		case 1 :
			fv_GrdJisa.visible = false;
			fv_GrdJijum.visible = true;
			fv_GrdFP.visible = false;
			break;
			
		case 2 :
			fv_GrdJisa.visible = false;
			fv_GrdJijum.visible = false;
			fv_GrdFP.visible = true;
			break;
	}
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 0 :
			fv_Ds = ds_tab00;
			fv_DsTxt = "ds_tab00";
			fv_Fsp = "NewContractSalesRatingForBonsa_long";
			fv_Rank = div_search.rdo_long_rankGbn;
			fv_GrdJisa = Tab00.tabpage1.exGrid00;
			fv_GrdJijum = Tab00.tabpage1.exGrid01;
			fv_GrdFP = Tab00.tabpage1.exGrid02;
			
			div_search.rdo_long_rankGbn.visible = true;
			div_search.rdo_car_rankGbn.visible = false;
			div_search.sta_type.visible = true;
			div_search.cbo_type.visible = true;
			break;
			
		case 1 :
			fv_Ds = ds_tab01;
			fv_DsTxt = "ds_tab01";
			fv_Fsp = "NewContractSalesRatingForBonsa_car";
			fv_Rank = div_search.rdo_car_rankGbn;
			fv_GrdJisa = Tab00.tabpage2.exGrid00;
			fv_GrdJijum = Tab00.tabpage2.exGrid01;
			fv_GrdFP = Tab00.tabpage2.exGrid02;
			
			div_search.rdo_long_rankGbn.visible = false;
			div_search.rdo_car_rankGbn.visible = true;
			div_search.sta_type.visible = false;
			div_search.cbo_type.visible = false;
			break;
	}
	
	fn_changeUI();
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}

function div_search_rdo_unitGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_changeUI();
}