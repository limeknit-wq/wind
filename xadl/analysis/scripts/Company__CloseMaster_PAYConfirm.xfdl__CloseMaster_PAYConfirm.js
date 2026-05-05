/********************************************************************************
 * Name			: CollectionList.xfdl
 * Title		: 수금리스트 조회
 * Desc			: 수금리스트 조회
 * 작성자		: S.H.J
 * 작성일		: 2016.12.02
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
var FV_CD_AUTHORITY = application.gds_userInfo.getColumn(0,"CD_AUTHORITY");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	// 공통코드 설정
	//var param = [
		//{code:"IS139",		dsName:"ds_IS100",		selecttype:"A",			targetObj:div_search.Combo00}					// 계약상태
		//, {code:"IS43",		dsName:"ds_IS43",		selecttype:"A", 		targetObj:div_search.Combo02}					// 수금상태
		//, {code:"IS01",	    dsName:"ds_IS103",		selecttype:"A",			targetObj:div_search.cbo_insure}					// 보험사
		//, {code:"IS01",		dsName:"ds_IS01",		targetObj:grd_payList,	bindcolumn:"보험사코드",			edit:"false"}	// 보험사코드
		//, {code:"IS43",		dsName:"ds_IS43_1",		targetObj:grd_payList,	bindcolumn:"수금상태",			edit:"false"}	// 수금상태
		//, {code:"IS139",	dsName:"ds_IS100_1",	targetObj:grd_payList,	bindcolumn:"계약상태",			edit:"false"}	// 계약상태
	//];
	
	// 공통코드 가져오기
	//gfn_comCode(param);
	
	//공통코드 생손보 추가 적용가능하게...
    //var param_STR_RELATION
    //공통코드 설정
	//var param_STR_RELATION = [
	//	{code:"IS01",dsName:"ds_IS01_S",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	//];
	// 공통코드 가져오기.
    //gfn_comCode_STR_RELATION(param_STR_RELATION);
     
	
	//div_search.cp_monthCal00.setData(gv_LastMonth); // 전월셋팅..
	//div_search.cp_monthCal01.setData("");
 
 	 div_search.cp_monthCal00.setData(gv_LastMonth);
	
	 
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	/*fsp_clear();
	fsp_addSearch("common:Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_insureCD=ds_output"	// outDs
		, "MOD=B"// args 
		, ""
		, true
	);*/
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search() {
 
 
	var sDeptCd 	= fn_ogranLastVal();  
	var sYYMM 		= div_search.cp_monthCal00.getData();							// 업적년월
	
	ds_input.setColumn(0, "구분",		    "Z"); // O:조직, I:인사, A:지급대상자추출, Z:추출반영된자료
	ds_input.setColumn(0, "점포코드",		sDeptCd); 
	ds_input.setColumn(0, "업적년월",		sYYMM); 
    
	fsp_clear();
	fsp_addSearch("10.metlife/company:CloseMaster_ORG", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output" 
		, ""							// args 
		, "fn_afterSearch"
		, true
	);
}
 
		
/**
 * 출력
 */
function fn_print() {
	this.print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(grd_payList, "","Sheet1",false);   
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition=-1;
	
}
 
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i=0; i<aData.length; i++) {
		if(!Base.isEmpty(aData[i].code)) sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000000"; // 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(dsGbn) {
	var oArgs = "";
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
	if(!Base.isEmpty(rtn)) {
		switch(dsGbn) {
			case "FP_S" :
				div_search.edt_collectFP_cd.value = rtn[0];
				div_search.edt_collectFP_nm.value = rtn[1];
				break;
				
			case "FP_O" :
				div_search.edt_collectFP_cd00.value = rtn[0];
				div_search.edt_collectFP_nm00.value = rtn[1];
				break;
		}
	}
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// FP찾기
function btn_FPSearch(obj:Button,  e:ClickEventInfo) {
	switch(obj.name) {
		case "btn_schCollectFP" :
			fn_sawonSearch("FP_S");
			break;
			
		case "btn_initCollectFP" :
			div_search.edt_collectFP_cd.value = "";
			div_search.edt_collectFP_nm.value = "";
			break;
			
		case "btn_schCollectFP00" :
			fn_sawonSearch("FP_O");
			break;
			
		case "btn_initCollectFP00" :
			div_search.edt_collectFP_cd00.value = "";
			div_search.edt_collectFP_nm00.value = "";
			break;
	}
}
  
// 엑셀
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo) {
	var GridNam = grd_payList;
	 
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?","Q")) { 
		comSys.exportExcel3(GridNam, "", "Sheet1", false);   
    }
}

function ds_list_onload(obj:Dataset, e:DSLoadEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}

/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_IS01_S.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_IS01_S.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_IS01_S.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
	
}

//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	var   today		= Base.date.getDate();				// 오늘날짜
	var fileNm = form.titletext;
	
	if (fv_OrgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_list_csv.copyData(ds_list);
			ds_list_csv.updatecontrol = false;
			ds_list_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list_csv);
			ds_list_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list);
		}
	}
}
function div_search_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDeptCd 	= fn_ogranLastVal();  
	var sYYMM 		= div_search.cp_monthCal00.getData();							// 업적년월
	
	ds_input.setColumn(0, "구분",		    "I"); // O:조직, I:인사
	ds_input.setColumn(0, "점포코드",		sDeptCd); 
	ds_input.setColumn(0, "업적년월",		sYYMM); 
    
	fsp_clear();
	fsp_addSearch("10.metlife/company:CloseMaster_ORG", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output" 
		, ""							// args 
		, "fn_afterSearch"
		, true
	);
}

function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDeptCd 	= fn_ogranLastVal();  
	var sYYMM 		= div_search.cp_monthCal01.getData();							// 업적년월
	
	ds_input.setColumn(0, "구분",		    "A"); // O:조직, I:인사
	ds_input.setColumn(0, "점포코드",		sDeptCd); 
	ds_input.setColumn(0, "업적년월",		sYYMM); 
    
	fsp_clear();
	fsp_addSearch("10.metlife/company:CloseMaster_ORG", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output" 
		, ""							// args 
		, "fn_afterSearch"
		, true
	);
}

function div_search_Button04_onclick(obj:Button,  e:ClickEventInfo)
{
	 var sDeptCd 	= fn_ogranLastVal();  
	var sYYMM 		= div_search.cp_monthCal01.getData();							// 업적년월
	
	ds_input.setColumn(0, "구분",		    "Z"); // O:조직, I:인사 , Z:지급대상자
	ds_input.setColumn(0, "업적년월",		sYYMM); 
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("신규추가 지급대상자를 확정 저장하시겠습니까?","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "company:CloseMasterPgm_all_iu"	// insert
			, "company:CloseMasterPgm_all_iu"	// update
			, "company:CloseMasterPgm_all_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input_CMP=ds_closeAll:U" 	// inDs
			,""	// outDs
			,"구분=i 조회년월="	// args 
			,"fn_afterSave"
			,false
		);
	}
}
