/********************************************************************************
 * Name			: NewReceiptionCalcLowData.xfdl
 * Title		: 신계약 접수/정산(건별)
 * Desc			: 신계약 접수/정산(건별)
 * 작성자		: IC,Kim
 * 작성일		: 2016.05.09
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
//include "lib::Lib_GaSupport.xjs";
 

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;

var fv_Ds, fv_DsTxt, fv_Fsp, fv_Fsp2, fv_Grd;

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');

 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	 
	// 조직(지점) 불러오기
	div_search.exOrg_dept.exFn_compoClear();

	 //공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_Insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	 
	
	// 전역 변수 설정
	fv_Ds = ds_tab00;
	fv_DsTxt = "ds_tab00";
	
	fv_Fsp = "NewReceiptionCalcLowData_long_MaxDate_s";
	fv_Fsp2 = "NewReceiptionCalcLowData_long_s";
	fv_Grd = Tab00.tabpage1.exGrid00;

	// 컴포넌트 기본 설정
	div_search.cp_periodCal00.setData([firstDate, today]);
	div_search.cp_monthCal00.setData(today);
	
	div_search.cbo_type.index = 0;
	 
	if(gv_level_code == "99") {
		ds_info.setColumn(0, "NO_EMP", gv_EmpCode);
		ds_info.setColumn(0, "NM_EMP", gv_EmpName);
		
		div_search.edt_FPcd.value = gv_EmpCode;
		div_search.edt_FPnm.value = gv_EmpName;
		
		div_search.btn_schFP.visible = false;
		div_search.btn_initFP.visible = false;
	}
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
// 조회
function fn_search() {
	var sDeptCd		= gfn_divOgranLastVal(div_search);	// 선택한 최종조직코드
	var fv_TabIndex	= Tab00.tabindex;
	var sInsuCode	= div_search.cbo_Insure.value;
	var sSawon		= div_search.edt_FPcd.value;
	var sPinam		= div_search.Edit01.value;
	
	//trace(gv_team_code);
	//trace(div_search.cb_Team.value);
	//trace(sDeptCd);
	
	ds_input.setColumn(0, "GBN",		fv_TabIndex);
	ds_input.setColumn(0, "점포코드",	sDeptCd);									// CD_DEPT 담기
	ds_input.setColumn(0, "계약시작일",	div_search.cp_periodCal00.getData()[0]);	// FROM_DATE 담기
	ds_input.setColumn(0, "계약종료일",	div_search.cp_periodCal00.getData()[1]);	// TO_DATE 담기
	ds_input.setColumn(0, "사원코드",	sSawon);
	ds_input.setColumn(0, "피보험자",	sPinam);
	ds_input.setColumn(0, "업적년월",	div_search.cp_monthCal00.getData());		// 자동차(업적월)
	
	fsp_clear();
	fsp_addSearch("4.wplan/contract:" + fv_Fsp,		false);
	fsp_addSearch("4.wplan/contract:" + fv_Fsp2,	false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, fv_DsTxt + "=ds_output"
		  + " ds_maxDate=ds_outputDate"	// outDs
		, ""							// args
		, "fn_afterSearch"
		, true
	);   	 
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

    var fv_menuTitle = gds_OpenMenu.getColumn(gds_OpenMenu.rowposition,"MENU_NM");
    var sGrid;
    var tIdx = Tab00.tabindex;
    switch(tIdx) {
		case 0 : // 장기
		 sGrid = Tab00.tabpage1.exGrid00;
		 break;
		case 1 : // 손보
		 sGrid = Tab00.tabpage4.exGrid00;
		 break;
		case 2 : // 일반
	     sGrid = Tab00.tabpage3.exGrid00;
		 break;	
		case 3 : // 자동차
	     sGrid = Tab00.tabpage2.exGrid00;
		 break;	
    }
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(sGrid, fv_menuTitle, fv_menuTitle, false);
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
	 fn_setFilter(div_search.Radio00.index);
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
// 사원조회 팝업
function fnc_searchSawon(nPopName, nVal) {
	var arrRect = fn_getScreenCenterXY(500, 480);
	var objNew = new ChildFrame();	 
	objNew.init(nPopName, arrRect[0], arrRect[1], arrRect[0] + 200, arrRect[1] + 180, "Common::popSawonListF.xfdl");	
    objRtnPopup = objNew.showModeless(nPopName, this.getOwnerFrame(), {a : nVal, b : ""});
}

// 사원조회 Return
function fn_return() {
	if(objRtnPopup) {
		ds_info.setColumn(0, "NO_EMP", rtnVal1);
		ds_info.setColumn(0, "NM_EMP", rtnVal2);
	}
}
 
// 조회기준 Filter Set
function fn_setFilter(idx) {
	var tIdx = Tab00.tabindex;
   
    //fnc_SupChk(); // suppress 사용여부 체크...
  
	switch(idx) {
		case 0 : // 지사별
			fv_Ds.filterstr = "순서4 <= 2";
			
  			fv_Grd.setFormatColProperty(1, "size", 60);
  			fv_Grd.setFormatColProperty(2, "size", 0); 
  			fv_Grd.setFormatColProperty(3, "size", 0); 
	        fv_Grd.setFormatColProperty(4, "size", 0);
	        fv_Grd.setFormatColProperty(5, "size", 0);
			
			break;
		
		case 1 :  // 지점
			fv_Ds.filterstr = "순서4 <=3";
            fv_Grd.setFormatColProperty(1, "size", 60);
  			fv_Grd.setFormatColProperty(2, "size", 60); 
		    fv_Grd.setFormatColProperty(3, "size", 0); 
		    fv_Grd.setFormatColProperty(4, "size", 0); 
		    fv_Grd.setFormatColProperty(5, "size", 0);
			break;
			
		case 2 : // 팀 
			fv_Ds.filterstr = "순서4 <= 4";
			
            fv_Grd.setFormatColProperty(1, "size", 60);
  			fv_Grd.setFormatColProperty(2, "size", 60);
  			fv_Grd.setFormatColProperty(3, "size", 60);
  			fv_Grd.setFormatColProperty(4, "size", 0);
  			fv_Grd.setFormatColProperty(5, "size", 0);
 		    break;
 		    
		case 3 : // FC 
			fv_Ds.filterstr = "순서4 <= 10";
			
            fv_Grd.setFormatColProperty(1, "size", 60);
  			fv_Grd.setFormatColProperty(2, "size", 60);
  			fv_Grd.setFormatColProperty(3, "size", 60);
  			fv_Grd.setFormatColProperty(4, "size", 60); 
  			fv_Grd.setFormatColProperty(5, "size", 50);
			break;
			
		 
			
		default :
			ds_list.filterstr = "";
			 
			break;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox00.value; // suppress 사용여부, 체크...엑셀받는용.
	var tabGbn = Tab00.tabindex;
     
	if(tabGbn == 0) { // 장기...
		for(var i = 0; i < ds_tab00.rowcount; i++) {
			ds_tab00.setColumn(i, "sup_본부",	tSupChk);
			ds_tab00.setColumn(i, "sup_지사",	tSupChk);
			ds_tab00.setColumn(i, "sup_지점",	tSupChk);
			ds_tab00.setColumn(i, "sup_팀",		tSupChk);
		}
	}
     
	if(tabGbn == 1) { // 자동차...
		for(var i = 0; i < ds_tab01.rowcount; i++) {
			ds_tab01.setColumn(i, "sup_본부",	tSupChk);
			ds_tab01.setColumn(i, "sup_지사",	tSupChk);
			ds_tab01.setColumn(i, "sup_지점",	tSupChk);
			ds_tab01.setColumn(i, "sup_팀",		tSupChk);
		}
	}
     
	if(tabGbn == 2) { // 일반...
		for(var i = 0; i < ds_tab02.rowcount; i++) {
			ds_tab02.setColumn(i, "sup_본부",	tSupChk);
			ds_tab02.setColumn(i, "sup_지사",	tSupChk);
			ds_tab02.setColumn(i, "sup_지점",	tSupChk);
			ds_tab02.setColumn(i, "sup_팀",		tSupChk);
		}
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 보험사 조회 후
function ds_schInsure_onload(obj:Dataset, e:DSLoadEventInfo) {
	div_search.cbo_Insure.index = 0;
}

 
// 사원찾기 팝업창
function div_search_btn_schFP_onclick(obj:Button,  e:ClickEventInfo) {
	fnc_searchSawon("fndSawon", "RECSAWON");
}

// 사원 초기화
function div_search_btn_initFP_onclick(obj:Button,  e:ClickEventInfo) {
	ds_info.setColumn(0, "NO_EMP", "");
	ds_info.setColumn(0, "NM_EMP", "");
}


// 탭 변경
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo) {
	switch(obj.tabindex) {
		case 0 : // 생보
			fv_Ds = ds_tab00;
			fv_DsTxt = "ds_tab00";
			
			fv_Fsp = "NewReceiptionCalcLowData_long_MaxDate_s";
			fv_Fsp2 = "NewReceiptionCalcLowData_long_s";
			fv_Grd = Tab00.tabpage1.exGrid00;
			 
			
			//ds_insure.filter("STR_RELATION2 != 'Z'");
			//ds_insure.filter("NM_CODE != '-전체-'");
			div_search.cbo_Insure.index = 0;
			
			div_search.sta_type.visible = true;
			div_search.cbo_type.visible = true;
			
			div_search.sta_ynRetire.text = "계약일자";
			//div_search.cp_periodCal00.setData([firstDate, today]);
			
			div_search.sta_ynRetire04.visible = false;
			div_search.cp_monthCal00.visible = false;
			
			div_search.sta_ynRetire06.visible = true;
			div_search.Edit01.visible = true;
			
			div_search.sta_ynRetire05.visible = false;
			div_search.Edit00.visible = false;
			break;
			
		case 1 : // 손보
			fv_Ds = ds_tab03;
			fv_DsTxt = "ds_tab03";
			
			fv_Fsp = "NewReceiptionCalcLowData_car_MaxDate_s";
			fv_Fsp2 = "NewReceiptionCalcLowData_long_s";
			fv_Grd = Tab00.tabpage4.exGrid00;
			
			
			//ds_insure.filter("STR_RELATION2 == 'N' ");
			//ds_insure.setColumn(0,"NM_CODE","-전체-");
			//var nRow = ds_insure.addRow();
			//ds_insure.setColumn(nRow,"NM_CODE","-전체-");
			 
			//div_search.cbo_Insure.index = nRow;
			
			
			
			div_search.sta_type.visible = false;
			div_search.cbo_type.visible = false;
			
			//div_search.sta_ynRetire.text = "영수일자";
			//div_search.cp_periodCal00.setNullValue("F");
			
			//div_search.sta_ynRetire04.visible = true;
			//div_search.cp_monthCal00.visible = true;
			
			div_search.sta_ynRetire06.visible = true;
			div_search.Edit01.visible = true;
			
			div_search.sta_ynRetire05.visible = true;
			div_search.Edit00.visible = true;
			break;
			
		case 2 :  // 일반
			fv_Ds = ds_tab02;
			fv_DsTxt = "ds_tab02";
			
			fv_Fsp = "NewReceiptionCalcLowData_basic_MaxDate_s";
			fv_Fsp2 = "NewReceiptionCalcLowData_basic_s";
			fv_Grd = Tab00.tabpage3.exGrid00;
			
			//ds_insure.filter("STR_RELATION2 != 'Z'");
			//ds_insure.filter("NM_CODE != '-전체-'");
			div_search.cbo_Insure.index = 0;
			
			div_search.sta_type.visible = true;
			div_search.cbo_type.visible = true;
			
			div_search.sta_ynRetire.text = "계약일자";
			//div_search.cp_periodCal00.setData([firstDate, today]);
			
			div_search.sta_ynRetire04.visible = false;
			div_search.cp_monthCal00.visible = false;
			
			div_search.sta_ynRetire06.visible = false;
			div_search.Edit01.visible = false;
			
			div_search.sta_ynRetire05.visible = false;
			div_search.Edit00.visible = false;
			break;
		
		case 3 : // 자동차
	
			fv_Ds = ds_tab01;
			fv_DsTxt = "ds_tab01";
			
			fv_Fsp = "NewReceiptionCalcLowData_car_MaxDate_s";
			fv_Fsp2 = "NewReceiptionCalcLowData_car_s";
			fv_Grd = Tab00.tabpage2.exGrid00;
			
			
			//ds_insure.filter("STR_RELATION2 == 'N' ");
			//ds_insure.setColumn(0,"NM_CODE","-전체-");
			//var nRow = ds_insure.addRow();
			//ds_insure.setColumn(nRow,"NM_CODE","-전체-");
			 
			//div_search.cbo_Insure.index = nRow;
			
			
			
			div_search.sta_type.visible = false;
			div_search.cbo_type.visible = false;
			
			div_search.sta_ynRetire.text = "영수일자";
			//div_search.cp_periodCal00.setNullValue("F");
			
			//div_search.sta_ynRetire04.visible = true;
			//div_search.cp_monthCal00.visible = true;
			
			div_search.sta_ynRetire06.visible = true;
			div_search.Edit01.visible = true;
			
			div_search.sta_ynRetire05.visible = true;
			div_search.Edit00.visible = true;
			break;
	}
	
	fn_setFilter(div_search.Radio00.index);
}

// 조회기준 선택 시
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_setFilter(obj.index);
}

// 조직명포함(엑셀다운용) 클릭 시
function div_search_CheckBox00_onclick(obj:CheckBox,  e:ClickEventInfo) {
    fnc_SupChk();
}
