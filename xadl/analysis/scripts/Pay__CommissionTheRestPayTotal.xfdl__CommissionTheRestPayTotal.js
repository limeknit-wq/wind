// /********************************************************************************
//  * Name			: CommissionTheRestPayTotal.xfdl
//  * Title			: 수수료외지급(총괄)
//  * Desc			: 수수료외지급(총괄)
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.24
//  * 변경사항	:  
//  *******************************************************************************/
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
	
	
    //공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_codelist0",selecttype:"A",targetObj:div_search.cbo_insure}
			 
			 ,{code:"IS01", dsName:"ds_IS01_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"ISRCORPCD", edit: false}
			 ,{code:"IS01", dsName:"ds_IS01_2", targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"ISRCORPCD", edit: false}
				 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
 
     
    ds_codelist0.updateSortGroup("S:+NO_SORT");	
    
    // 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_periodMonthCal00.cal_from.value = gv_LastMonth;
    div_search.cp_periodMonthCal00.cal_to.value = gv_LastMonth;
    /////////////////////////////////////////////////
    
    //Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }


}  

 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
   

}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	var TabGbn = Tab00.tabindex;
	var sFsp = "";
	var sOutDs = "";
	switch(TabGbn){
		case 0:
			sFsp = "pay:CommissionTheRestPayTotal_st";
			sOutDs = "ds_tab00=ds_output";
			break;
		case 1:
			sFsp = "pay:CommissionTheRestPayTotal_ys";
			sOutDs = "ds_tab01=ds_output";
			break;
	}


 	var sDeptCd = fn_ogranLastVal();
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sDateS = div_search.cp_periodMonthCal00.getData()[0];
	var sDateE = div_search.cp_periodMonthCal00.getData()[1];
	
	ds_input.setColumn(0,"보험사코드",sInsure);
	
		fsp_clear();
		fsp_addSearch(sFsp, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutDs	// outDs
			,"점포코드="+sDeptCd+" 시작년월="+sDateS+" 종료년월="+sDateE// args 
			,"fn_afterSearch"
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


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
     
    var TabGbn = Tab00.tabindex;
    
	switch(TabGbn){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
	}
	
	var sRdo = div_search.rdo_gbn.value;
	
	div_search_rdo_gbn_onitemchanged(sRdo);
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

function fn_dataFilter(obj:Dataset)
{
	var sRdo = div_search.rdo_gbn.value;	
	var TabGbn = Tab00.tabindex;
    
	switch(TabGbn){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			
			if (sRdo == 1){
				obj.filter("ROW_LEVEL < 3");
			}else if (sRdo == 2){
				obj.filter("ROW_LEVEL < 4");
			}else if (sRdo == 3){
				obj.filter("ROW_LEVEL < 5");
			}else{
				obj.filter("");
			}
			
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			
			if (sRdo == 1){
				obj.filter("ROW_LEVEL < 2");
			}else if (sRdo == 2){
				obj.filter("ROW_LEVEL < 3");
			}else if (sRdo == 3){
				obj.filter("ROW_LEVEL < 4");
			}else{
				obj.filter("");
			}
			
			break;
	}
	
}

function div_search_rdo_gbn_onitemchanged(sRdo)
{
    var TabGbn = Tab00.tabindex;
    
	switch(TabGbn){
		case 0:
			fn_dataFilter(ds_tab00);
			break;
		case 1:
			fn_dataFilter(ds_tab01);
			break;
	}
}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	var TabGbn = Tab00.tabindex;
    
	switch(TabGbn){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
	  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
