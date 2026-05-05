/********************************************************************************
 * Name			: NewContractSalesRating.xfdl
 * Title		: 신계약 순위(속보)
 * Desc			: 신계약 순위(속보)
 * 작성자		: S.H.J
 * 작성일		: 2016.12.06
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_unitGbn; // 단위구분
var fv_fsp_long; //장기
var fv_fsp_car;	//자동차

var fv_outDs_long; 	//장기
var fv_outDs_car; 	//자동차
var fv_ds_long;		//데이터셋
var fv_ds_car; 		//데이터셋
var fv_TabIndex = 0;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodconDate.setData([thisMonthFirstDate, today]);
	
	fv_unitGbn = "지사별";
	
	fv_fsp_long = "NewContractSalesRating_long_s";
	fv_fsp_car = "NewContractSalesRating_car_s";
	fv_outDs_long ="ds_long";
	fv_outDs_car  ="ds_car"; 
	fv_ds_long = ds_long;
	fv_ds_car = ds_car; 	
}            

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 조회
 */ 
 function fn_search()
{	
	// 1. 장기보험 순위 조회

	var sYYMM 		= div_search.cp_monthCal00.getData();
	var sInsure 	= comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sRankGbn 	= div_search.rdo_long_rankGbn.value;
	var sState 		= div_search.cbo_type.value;
	
	var sDate =""; 
	var eDate ="";
	switch(fv_TabIndex){
		case 0:
			sDate 		= div_search.cp_periodconDate.getData()[0];
			eDate 		= div_search.cp_periodconDate.getData()[1];
			break;
		case 1:
			sDate 		= div_search.cp_monthCal00.getData();
			break;
	} 
		
		ds_input.setColumn(0,"메뉴ID",pv_menuId); 
		ds_input.setColumn(0,"단위구분",fv_unitGbn);
		ds_input.setColumn(0,"보험사코드",sInsure);
		ds_input.setColumn(0,"조회시작일자",sDate);	// FROM_DATE 담기
		ds_input.setColumn(0,"조회종료일자",eDate);	// TO_DATE 담기
		ds_input.setColumn(0,"순위구분",sRankGbn);		// 순위구분 담기
		ds_input.setColumn(0,"접수상태",sState);		// 접수상태 담기
 
		fsp_clear();
		fsp_addSearch("statics:"+fv_fsp_long, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,fv_outDs_long+"=ds_output_long"	// outDs
			,"" // args 
			,"fn_carSearch"
			,true
			);
			
}          

 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	var TabGbn = Tab00.tabindex; 
	
	switch(TabGbn){
		case 0:
			sGbn = Tab00.tabpage1.exGrid01;
			sGbn1= Tab00.tabpage1.exGrid03;
			break;
		case 1:
			sGbn = Tab00.tabpage2.exGrid01;
			sGbn1 = Tab00.tabpage2.exGrid03;
			break;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
     comSys.ExportMultSheet("신계약순위", "sGbn::장기계약순위속보::TITLE1,sGbn1::자동차순위속보::TITLE2"); //Sheet1 여러개일 때
     
	}
	
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 자동차 순위속보
 */
function fn_carSearch() 
{	
	// 2. 자동차 순위 조회

	var sRankGbn 	= div_search.rdo_car_rankGbn.value;

		ds_input.setColumn(0,"순위구분",sRankGbn);		// 순위구분 담기
	 
		fsp_clear();
		fsp_addSearch("statics:"+fv_fsp_car, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,fv_outDs_car+"=ds_output_car"	// outDs
			,"" // args 
			,""
			,true
			);
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 단위구분
 */
function div_search_rdo_unitGbn_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fv_unitGbn = e.postvalue;
	
	fv_ds_long.enableevent = false;
	fv_ds_long.clearData();
	fv_ds_long.enableevent = true;

	fv_ds_car.enableevent = false;
	fv_ds_car.clearData();
	fv_ds_car.enableevent = true;
	
	switch(e.postvalue){
		case "지사별":
			Tab00.tabpage1.exGrid00.visible = true;
			Tab00.tabpage1.exGrid02.visible = true;
			Tab00.tabpage1.exGrid01.visible = false;
			Tab00.tabpage1.exGrid03.visible = false;
			Tab00.tabpage2.exGrid00.visible = true;
			Tab00.tabpage2.exGrid02.visible = true;
			Tab00.tabpage2.exGrid01.visible = false;
			Tab00.tabpage2.exGrid03.visible = false;
			break;
		case "지점별":
			Tab00.tabpage1.exGrid01.visible = true;
			Tab00.tabpage1.exGrid03.visible = true;
			Tab00.tabpage1.exGrid00.visible = false;
			Tab00.tabpage1.exGrid02.visible = false;
			Tab00.tabpage2.exGrid01.visible = true;
			Tab00.tabpage2.exGrid03.visible = true;
			Tab00.tabpage2.exGrid00.visible = false;
			Tab00.tabpage2.exGrid02.visible = false;
			break;
	}
	

}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabIndex = e.postindex;

	switch(e.postindex){
		case 0:
			fv_ds_long = ds_long;
			fv_ds_car = ds_car;
			fv_fsp_long = "NewContractSalesRating_long_s";
			fv_fsp_car = "NewContractSalesRating_car_s";
			fv_outDs_long ="ds_long";
			fv_outDs_car  ="ds_car"; 
			div_search.sta_ynRetire.text = "기준일자";
			div_search.cp_periodconDate.visible = true;
			div_search.cp_monthCal00.visible = false;
			break;
		case 1:
			//fv_ds_long = ds_long00;
			//fv_ds_car = ds_car00;
			fv_fsp_long = "NewContractSalesRating_long_s2";
			fv_fsp_car = "NewContractSalesRating_car_s2";
			fv_outDs_long ="ds_long00";
			fv_outDs_car  ="ds_car00"; 
			div_search.sta_ynRetire.text = "업적년월";
			div_search.cp_monthCal00.visible = true;
			div_search.cp_periodconDate.visible = false;
			break;
	}
}
