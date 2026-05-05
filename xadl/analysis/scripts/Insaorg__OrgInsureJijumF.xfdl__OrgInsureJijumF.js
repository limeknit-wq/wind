/********************************************************************************
 * Name			: OrgInsureJijumF.xfdl
 * Title		: 보험사지점코드조회
 * Desc			: 보험사지점코드조회
 * 작성자		: 박지영
 * 작성일		: 2020.02.27
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	  //공통코드 설정
	var param = [
			  {code:"IS01" ,dsName:"ds_IS01", targetObj:exGrid00, bindcolumn:"보험사코드",edit:"false"}
			  ,{code:"IS01" ,dsName:"ds_IS01_2",selecttype:"A", targetObj:div_search.cbo_insure}
		];
		
			
	//공통코드 가져오기
	gfn_comCode(param);	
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
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var	cType		= comSys.transNullToEmpty(div_search.Combo00.value);	 //콤보박스(지점명/관리지점코드)
	var	inputType	= comSys.transNullToEmpty(div_search.edt_gbn.value); //입력조건
	var	PGbn		= comSys.transNullToEmpty(div_search.Combo01.value);	 //폐쇄여부
	var	sInsuCd		= comSys.transNullToEmpty(div_search.cbo_insure.value);	 //보험사코드
	
	ds_input.setColumn(0,"점포코드",sCd_Dept); 
	ds_input.setColumn(0,"조건",cType);
	ds_input.setColumn(0,"입력조건",inputType);
	ds_input.setColumn(0,"폐쇄여부",PGbn);
	ds_input.setColumn(0,"보험사코드",sInsuCd);

	fsp_clear();
	fsp_addSearch("insaorg:OrgInsureJijumF_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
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
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
