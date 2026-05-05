// /********************************************************************************
//  * Name			: JisaPayCalculationList.xfdl
//  * Title			: 수수료산출내역(총괄-경비공제전)
//  * Desc			: 수수료산출내역(총괄-경비공제전)
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.21
//  * 변경사항		:  2017.02.19 처브라이프 추가 BSPARK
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
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSearch("pay:JisaPayCalculationList_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_list=ds_output"	// outDs
			,"점포코드="+sDeptCd+" ACCYYMM="+sYYMM// args 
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
   sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
   
   var sRdo = div_search.Radio00.value;
	
	div_search_Radio00_onitemchanged(sRdo);
  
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
 * 조회기준 
 */
 
function div_search_Radio00_onitemchanged(sRdo)
{
	var sRdo = div_search.Radio00.value;
	
	if(sRdo=='3'){ //팀
	    ds_list.filter("");
	} 
	else if (sRdo=='2') {//지점
	   ds_list.filter("레벨 < 3");	   
	}
	else {//본부   
	   ds_list.filter("레벨 < 2");	   
	}
	
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}


function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
