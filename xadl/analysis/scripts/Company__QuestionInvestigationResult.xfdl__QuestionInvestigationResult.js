/********************************************************************************
 * Name			: QuestionInvestigationResult.xfdl
 * Title		: 설문조사	결과 
 * Desc			: 설문조사 결과
 * 작성자		: S.H.J
 * 작성일		: 2016.10.10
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
		
		var sTitle = comSys.transNullToEmpty(div_search.edt_title.value);
		ds_input_QIR.setColumn(0,"제목",sTitle);
		
		
		fsp_clear();
		fsp_addSearch("company:QuestionInvestigationResult_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_QIR=ds_input_QIR"	// inDs
			,"ds_title=ds_output_QIR"	// outDs
			,"MOD=M"// args 
			,""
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

 
      comSys.exportExcel2(Grid00, "","Sheet1",false); 
 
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
	ds_answer_E.copyData(ds_answer);
	ds_answer.filter( "모드 != '제목'" );
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_answer);
	
	
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 
function ds_title_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sTopNo = ds_title.getColumn(e.newrow,"대분류");

	fsp_clear();
	fsp_addSearch("company:QuestionInvestigationResult_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_answer=ds_output_QIR"	// outDs
		,"MOD=L 대분류="+sTopNo// args 
		,"fn_afterSearch"
		,true
		);
}
