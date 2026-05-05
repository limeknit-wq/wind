/********************************************************************************
 * Name			: RiskAllowancesReturnPayList.xfdl
 * Title		: 위험충당금반환내역
 * Desc			: 위험충당금반환내역
 * 작성자		: S.H.J
 * 작성일		: 2016.10.05
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
 

}  
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var sCd_Dept =  fn_ogranLastVal(); // 선택한 최종조직코드
	fn_searchData("S",sCd_Dept);
		
		
}

function fn_searchData(sGbn, sCD_DEPT){

	var sDsGbn = "";
	var sDate = "";  
 
	switch(sGbn){
		case "S":
			sDsGbn = "ds_RiskAllowRP=ds_output_RARP_1 ds_RiskAllowRP_C=ds_output_RARP_2 ds_RiskAllowRP2=ds_output_RARP_3";
			sDate = div_search.cp_payYMonth.getData();  
			break;
		case "DT":
			sDsGbn = "ds_RiskAllowRP_DT=ds_output_RARP_1";
			sDate = ds_RiskAllowRP.getColumn(ds_RiskAllowRP.rowposition,"위험충당금II_적립월");
			break;
	}
 
		fsp_clear();
		fsp_addSearch("account:RiskAllowancesReturnPay_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,sDsGbn // outDs
			,"MOD="+sGbn+" 지급년월="+sDate+" 점포코드="+sCD_DEPT// args 
			,"fn_afterSearch"
			,true
			,false
			,false
			,sGbn
			);
	


}
 
/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
 
if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      
    var TabGbn = Tab00.tabindex;   
	switch(TabGbn){
		case "0":
		 
			 comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","Sheet1",false);   
			
			break;
		case "1":
			 comSys.exportExcel2(Tab00.tabpage2.grd_list, "","Sheet1",false);   
			break; 
	}

   }

}
 
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{	
	if(TrId == "S"){
	 
		Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_RiskAllowRP);
		Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_RiskAllowRP2);
			 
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
 
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 배출지사 위험충당금II 조회
*/
function ds_RiskAllowRP_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sCD_DEPT = ds_RiskAllowRP.getColumn(e.newrow,"점포코드");
	fn_searchData("DT",sCD_DEPT);
}
 
//Excel2 
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	
var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.grd_list;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
