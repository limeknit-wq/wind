/********************************************************************************
 * Name			: NewContractSalesOrgRating.xfdl
 * Title		: 신계약 순위(조직별)
 * Desc			: 신계약 순위(조직별)
 * 작성자		: Y.H.Y
 * 작성일		: 2019.04.16
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

 var fv_sCdDept = "";
 var fv_deptLevel = 2;
 var fv_deptCode  = '0000000001'; // 회사전체..코드

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {

	gfn_loadForm(obj);
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	ds_input.setColumn(0,"조직단위","지점");
	ds_input.setColumn(0,"생손보","");
	
	//공통코드 설정
	var param = [
		{code:"IS1422", dsName:"ds_newCtRank", targetObj:div_search.cbo_rank} // 순위조건
	];
		
	//공통코드 가져오기
	gfn_comCode(param);

	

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
	
	//조회년월
	var nSDate	= div_search.cp_monthCal00.getData();
	
	//-----------------------------------------------//START
	var orgGbn = ds_input.getColumn(0,"조직단위");
	
	//grid head size 초기값 설정
	
	//지점, 팀 에 따른 grid head size 설정
	if(orgGbn == "지점"){
	    exGrid00.setFormatColProperty(3,"size",70);//지점장
		exGrid00.setFormatColProperty(4,"size",0);
		exGrid00.setFormatColProperty(5,"size",0);
	}else if(orgGbn == "팀"){
	    exGrid00.setFormatColProperty(3,"size",0);
	    exGrid00.setFormatColProperty(4,"size",70);//팀명
	    exGrid00.setFormatColProperty(5,"size",70);//팀장		
	}
	//-----------------------------------------------//END
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"업적년월",nSDate);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:NewContractSalesOrgRating_01_s", false);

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
	
	/*
	--여기서 사용하지 않음.
	var orgGbn = ds_input.getColumn(0,"조직단위");
	
	//지점, 팀 에 따른 grid head size 설정
	if(orgGbn == "지점"){
		exGrid00.setFormatColProperty(4,"size",0);
		exGrid00.setFormatColProperty(5,"size",0);
	}else if(orgGbn == "팀"){
		exGrid00.setFormatColProperty(3,"size",0);
	}
	*/
	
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

/**
 * 선택된 조직 구분(팀별,지점별)
 */
 function fn_orgGbn()
{
	var aData = div_search.exOrg_dept.getData();
	var schOrgDept = 0;//1:본부, 2:지점, 3:팀

	for(var i=0; i<aData.length; i++)
	{
		if(!Base.isEmpty(aData[i].code)) schOrgDept++;
	}

	if(schOrgDept == 0) schOrgDept = 1;
	
	return schOrgDept;
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
