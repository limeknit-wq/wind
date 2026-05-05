/********************************************************************************
 * Name			: NewContractSalesHumanRating.xfdl
 * Title		: 신계약 순위(인별)
 * Desc			: 신계약 순위(인별)
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.16
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드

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
		{code:"IS1422", dsName:"ds_newCtRank", targetObj:div_search.cbo_rank} // 순위조건
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	ds_input.setColumn(0,"생손보","");
	
	//권한가져오기
    fnc_getComboData();
	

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
	
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	//조회년월(시작,종료)
	var nSDate	= div_search.cp_periodMonthCal.getData()[0];
	var nEDate	= div_search.cp_periodMonthCal.getData()[1];
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"시작년월",nSDate);
	ds_input.setColumn(0,"종료년월",nEDate);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:NewContractSalesHumanRating_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
	);
}          

 /**
 * 출력
 */

function fn_print()
{
	//this. print(false);
}

 /**
 * 엑셀
 */

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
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
	ds_list.rowposition=-1;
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

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					,"구분=J2"	// args  
					,"" //---- 콜백
					,true);
						
     
}

 function ds_authority_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_syAuth.insertRow(0)
	ds_syAuth.setColumn(0,"권한명","- 전체 -");	
    ds_syAuth.setColumn(0,"권한코드","");
    div_search.cbo_cdAuthority.index=0;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
