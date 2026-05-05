/********************************************************************************
 * Name			: DeductionReportManagement.xfdl
 * Title			: 본사 공제내역 총괄
 * Desc			: 본사 공제내역 총괄
 * 작성자		: S.H.J
 * 작성일		: 2016.05.11
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_TabIndex = "";
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 보험사
	fn_getWSSCD();
}  


// /**
//  * 공통코드 후처리
//  */
// function fn_afterOnload()
// {
//     
// }

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var sISRCORPCD = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	var sACCYYMM_S = div_search.cp_periodMonthCal00.getData()[0]
	var sACCYYMM_E = div_search.cp_periodMonthCal00.getData()[1]
	var dsGbn = "";	
	var	sDate = div_search.cp_yearCal00.getData();
		fv_TabIndex = Tab00.tabindex;
		
		switch(fv_TabIndex){
		case 0 :
			dsGbn = "ds_tab00";
			break;
		case 1 :
			dsGbn = "ds_tab01";
			break;
		case 2 :
			dsGbn = "ds_tab02";
			break;
		case 3 :
			dsGbn = "ds_tab03";
			break;
		case 4 :
			dsGbn = "ds_tab04";
			break;
		case 5 :
			dsGbn = "ds_tab05";
			break;	
		case 6 :
			dsGbn = "ds_tab06";
			break;
		case 7 :
			dsGbn = "ds_tab07";
			break;
		case 8 :
			dsGbn = "ds_tab08";
			break;
		case 9 :
			dsGbn = "ds_tab09";
			break;
		case 10 :
			dsGbn = "ds_tab10";
			break;
		case 11 :
			dsGbn = "ds_tab11";
			break;
	
	}

		ds_input.setColumn(0,"ISRCORPCD",sISRCORPCD);
		ds_input.setColumn(0,"ACCYYYY",sDate);
		ds_input.setColumn(0,"ACCYYMM_S",sACCYYMM_S);
		ds_input.setColumn(0,"ACCYYMM_E",sACCYYMM_E);
		ds_input.setColumn(0,"TABINDEX",fv_TabIndex);
		
		fsp_clear();
		fsp_addSearch("company:DeductionReportManagement_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,dsGbn+"=ds_output"	// outDs
			,""// args 
			,"fn_afterSearch"
			,true
			);
}

 /**
  * 엑셀 다운로드 호출
  */
 function fn_excel() {
 
	fv_TabIndex = Tab00.tabindex;
	var	dsGrid = "";
	
		switch(fv_TabIndex){
		case 0 :
			dsGrid = Tab00.tabpage1.exGrid00;
			break;
		case 1 :
			dsGrid = Tab00.tabpage2.exGrid00;
			break;
		case 2 :
			dsGrid = Tab00.tabpage3.exGrid00;
			break;
		case 3 :
			dsGrid = Tab00.tabpage4.exGrid00;
			break;
		case 4 :
			dsGrid = Tab00.tabpage5.exGrid00;
			break;
		case 5 :
			dsGrid = Tab00.tabpage6.exGrid00;
			break;	
		case 6 :
			dsGrid = Tab00.tabpage7.exGrid00;
			break;
		case 7 :
			dsGrid = Tab00.tabpage8.exGrid00;
			break;
		case 8 :
			dsGrid = Tab00.tabpage9.exGrid00;
			break;
		case 9 :
			dsGrid = Tab00.tabpage10.exGrid00;
			break;
		case 10 :
			dsGrid = Tab00.tabpage11.exGrid00;
			break;
		case 11 :
			dsGrid = Tab00.tabpage12.exGrid00;
			break;
	
	}
	trace(dsGrid);

if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(dsGrid, "","Sheet1",false);   
   }
   
	
}
	

 /**
 * 출력
 */

function fn_print()
{
     this. print(false);
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	fv_TabIndex = Tab00.tabindex;

	switch(fv_TabIndex){
		case 0 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case 2 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case 3 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab03);
			break;
		case 4 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab04);
			break;
		case 5 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab05);
			break;	
		case 6 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab06);
			break;
		case 7 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab07);
			break;
		case 8 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab08);
			break;
		case 9 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab09);
			break;
		case 10 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab10);
			break;
		case 11 :
			sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab11);
			break;
	
	}


	
	 
}
 

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
   
 } 
 
 /**
 * 원수사 가져오기
 */
function fn_getWSSCD(){

    fsp_clear();
	fsp_addSearch("account:PayWithdrawPgm_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_WSSCD=ds_output"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/