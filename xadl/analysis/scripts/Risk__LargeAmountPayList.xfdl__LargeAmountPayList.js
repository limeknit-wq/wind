/********************************************************************************
 * Name			: LargeAmountPayList.xfdl
 * Title			: 고액다건수수료지급현황
 * Desc			: 고액다건수수료지급현황
 * 작성자		: S.H.J
 * 작성일		: 2016.07.18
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
	
	//공통코드 설정
	var param = [
			 
			 {code:"IS01", dsName:"ds_codelist8",selecttype:"A",targetObj:div_search.cbo_insure}
			,{code:"IS10", dsName:"ds_codelist2",targetObj:exGrid00,bindcolumn:"모집_직책",edit:"false"}
			,{code:"IS10", dsName:"ds_codelist4",targetObj:exGrid00,bindcolumn:"수금_직책",edit:"false"}
			 ,{code:"IS88", dsName:"ds_codelist1",targetObj:exGrid00,bindcolumn:"접수상태",edit:"false"}
			 ,{code:"IS98", dsName:"ds_codelist3",targetObj:exGrid00,bindcolumn:"특별위촉여부",edit:"false"}
			 ,{code:"IS139", dsName:"ds_IS139",targetObj:exGrid00,bindcolumn:"계약상태",edit:"false"}
		];
		
	//공통코드 가져오기
	
	
	gfn_comCode(param);	

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);

	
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


	var sDeptCd = fn_ogranLastVal();
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
 	var sDateS = div_search.cp_periodCal00.getData()[0];
 	var sDateE = div_search.cp_periodCal00.getData()[1];
 	var sCountS = div_search.edt_S.value;
 	var sCountE = div_search.edt_E.value;
	
	ds_input.setColumn(0,"보험사코드",sInsure);
	
	fsp_clear();

	fsp_addSearch("risk:LargeAmountPayList_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"점포코드="+sDeptCd+" 시작일자="+sDateS+" 종료일자="+sDateE+" 시작회차="+sCountS+" 종료회차="+sCountE  // args 
		,""
		,true
		);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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


function ds_list_onload(obj:Dataset, e:DSLoadEventInfo)
{
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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

