// /********************************************************************************
//  * Name			: FPWithholdingTaxList.xfdl
//  * Title			: FP운천징수용 수수료 조회
//  * Desc			: FP운천징수용 수수료 조회
//  * 작성자		: 손혜진
//  * 작성일		: 2016.08.10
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
	
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);
		
		fsp_clear();
		fsp_addSearch("account:FPWithholdingTaxPgm_s", false);
		//fsp_addSearch("account:FPWithHoldingList_Excel_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"
			,"ACCYYMM="+sDate// args 
			,"fn_afterSearch"
			,true
			);
}

function fn_search_excel()
{
	var sDeptCd = fn_ogranLastVal();
	var sDate = div_search.cp_monthCal00.getData();
	
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);
		
		fsp_clear();
		//fsp_addSearch("account:FPWithholdingTaxPgm_s", false);
		fsp_addSearch("account:FPWithHoldingList_Excel_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input ds_input_excel=ds_input"	// inDs
			//,"ds_list=ds_output"
		    ,"ds_excel=ds_output_excel"// outDs
			,"ACCYYMM="+sDate// args 
			,""
			,true
			);
}
/**
 * 저장 호출
 */
function fn_save()
{	

    
     //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
   if(!comValid.isValid(exGrid00)) return;


   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
        
		fsp_clear();
		fsp_addSave(
			"account:FPWithholdingTaxPgm_i"	// insert
			, "account:FPWithholdingTaxPgm_u"	// update
			, "account:FPWithholdingTaxPgm_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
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
	fn_search_excel();	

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
