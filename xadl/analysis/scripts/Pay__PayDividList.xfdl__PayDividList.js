// /********************************************************************************
//  * Name			: JijumCalcPayCheck.xfdl
//  * Title			: 정산수수료 지점별 체크
//  * Desc			: 정산수수료 지점별 체크
//  * 작성자		: S.H.J
//  * 작성일		: 2016.07.25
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
	
	//밸리데이션 설정
    
    //공통코드 설정
	var param = [
			 
			 {code:"IS26", dsName:"ds_codelist8",targetObj:exGrid00,bindcolumn:"마감상태",edit:"false"}			 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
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
 	var sDate = div_search.cp_monthCal00.getData();
	
	fsp_clear();

	fsp_addSearch("pay:PayDividList_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"구분=m 점포코드="+sDeptCd+" 업적년월="+sDate//+" 사원코드="+sNoEmp	// args 
		,"fn_afterSearch"
		,true
		);
}

function fn_search_dtl(sNoEmp)
{
 
	
	fsp_clear();

	fsp_addSearch("pay:PayDividList_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list_dtl=ds_output"	// outDs
		,"구분=s 사원코드="+sNoEmp	// args 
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

function fn_afterSearch(ErrorCode, ErrorMsg)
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


function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search_dtl(obj.getColumn(obj.rowposition,'사원코드'));
}
