// /********************************************************************************
//  * Name			: FPComplainManagementPgm.xfdl
//  * Title			: 민원관리
//  * Desc			: 민원관리
//  * 작성자		: 박지영
//  * 작성일		: 2019.12.18
//  * 변경사항	:  
//	
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var fv_userName = gv_userName;
 
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크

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
			 {code:"IS142", dsName:"ds_IS142", selecttype:"A", targetObj:div_search.cbo_YN00} // 진행상태
			 ,{code:"IS213", dsName:"ds_IS213", selecttype:"A", targetObj:div_search.cbo_YN02} // 처리결과
			 ,{code:"IS167", dsName:"ds_IS167", selecttype:"A", targetObj:div_search.cbo_YN01} //민원구분
			,{code:"IS211", dsName:"ds_IS211", selecttype:"A", targetObj:div_search.cbo_YN03} //민원유형 대분류
			,{code:"IS212", dsName:"ds_IS212", selecttype:"A", targetObj:div_search.cbo_YN04} //민원유형 소분류
			 
			,{code:"IS142", dsName:"ds_IS142_1", targetObj:exGrid00, bindcolumn:"진행상태", edit: false} 
			,{code:"IS167", dsName:"ds_IS167_1", targetObj:exGrid00, bindcolumn:"민원구분", edit: false}
			,{code:"IS211", dsName:"ds_IS211_1", targetObj:exGrid00, bindcolumn:"민원유형_대분류", edit: false} 
			,{code:"IS212", dsName:"ds_IS212_1", targetObj:exGrid00, bindcolumn:"민원유형_소분류", edit: false}
			,{code:"IS168", dsName:"ds_IS168", targetObj:exGrid00, bindcolumn:"요청내용", edit: false}
			,{code:"IS175", dsName:"ds_IS175", targetObj:exGrid00, bindcolumn:"접수경로", edit: false}
			,{code:"IS213", dsName:"ds_IS213_1", targetObj:exGrid00, bindcolumn:"처리결과", edit: false}
			
			,{code:"IS142", dsName:"ds_IS142_2", targetObj:exGrid01, bindcolumn:"진행상태", edit: false} 
			,{code:"IS167", dsName:"ds_IS167_2", targetObj:exGrid01, bindcolumn:"민원구분", edit: false}
			,{code:"IS211", dsName:"ds_IS211_2", targetObj:exGrid01, bindcolumn:"민원유형_대분류", edit: false} 
			,{code:"IS212", dsName:"ds_IS212_2", targetObj:exGrid01, bindcolumn:"민원유형_소분류", edit: false}
			,{code:"IS168", dsName:"ds_IS168_1", targetObj:exGrid01, bindcolumn:"요청내용", edit: false}
			,{code:"IS175", dsName:"ds_IS175_1", targetObj:exGrid01, bindcolumn:"접수경로", edit: false}
			,{code:"IS213", dsName:"ds_IS213_2", targetObj:exGrid01, bindcolumn:"처리결과", edit: false}
			
			,{code:"IS01", dsName:"ds_IS01", targetObj:exGrid01, bindcolumn:"보험사", edit: false}
			,{code:"IS139", dsName:"ds_IS139", targetObj:exGrid01, bindcolumn:"계약상태", edit: false}
			
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -2);
	
	div_search.cp_periodCal.setData([bToday, today]);
	
	ds_IS142.insertRow(0);
	ds_IS142.setColumn(0,"NM_CODE",'- 본사승인제외 -');
	ds_IS142.setColumn(0,"CD_CODE",'99');
	div_search.cbo_YN00.index = 0;
	
	
	if (gv_orgAuthCode != "00"){
		ds_IS142.filter("CD_CODE <> 'S01'");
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
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		
	var sCd_Dept2 = comSys.transNullToEmpty(div_search.cbo_YN05.value);//등록자 사업단
	var sHuman	= comSys.transNullToEmpty(div_search.Edit00.value); //민원인
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_sawon_cd.value); //관련사원코드
	var sDateS	= div_search.cp_periodCal.getData()[0];
	var sDateE	= div_search.cp_periodCal.getData()[1];
	var state	= comSys.transNullToEmpty(div_search.cbo_YN00.value); //진행상태
	var sRes	= comSys.transNullToEmpty(div_search.cbo_YN02.value); //처리결과
	var sNum	= comSys.transNullToEmpty(div_search.Edit01.value); //증권번호
	var sDesk	= comSys.transNullToEmpty(div_search.Edit02.value); //접수처명
	var sGu		= comSys.transNullToEmpty(div_search.cbo_YN01.value); //민원구분
	var sBing	= comSys.transNullToEmpty(div_search.cbo_YN03.value); //민원유형_대분류
	var sSmall	= comSys.transNullToEmpty(div_search.cbo_YN04.value); //민원유형_소분류
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"등록자사업단코드",sCd_Dept2);
	ds_input.setColumn(0,"민원인",sHuman);
	ds_input.setColumn(0,"관련사원코드",sawonCD);
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE);
	ds_input.setColumn(0,"진행상태",state);
	ds_input.setColumn(0,"처리결과",sRes);
	ds_input.setColumn(0,"증권번호",sNum);
	ds_input.setColumn(0,"접수처명",sDesk);
	ds_input.setColumn(0,"민원구분",sGu);
	ds_input.setColumn(0,"민원유형_대분류",sBing);
	ds_input.setColumn(0,"민원유형_소분류",sSmall);

   
	fsp_clear();
	fsp_addSearch("risk:FPComplainManagementPgm_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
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
			"risk:FPComplainManagementPgm_iu"	// insert
			, "risk:FPComplainManagementPgm_iu"	// update
			, "risk:FPComplainManagementPgm_d"	// delete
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
function fn_save_approval(){

	fsp_clear();
	fsp_addSave(
		"risk:FPComplainManagementPgm_iu"	// insert
		, "risk:FPComplainManagementPgm_iu"	// update
		, ""	// delete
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
		,"승인여부='Y'"	// args 
		,"fn_afterSave"
		,false
	);
}




/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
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
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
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

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        fn_search();
    }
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
   
   if(sDeptCd =="" && gv_orgAuthCode=="00"){
      sDeptCd = fv_deptCode;  /// 회사전체...
   }
   return sDeptCd;
}


/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}
 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 사원 찾기
function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "관련사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "관련사원코드", "사원명");
} 


// 민원등록 등록창 및 수정/상세내용보는 창...//////////////////////////////////////////////
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
   // trace(vSNum);
	var oArgs = {pv_vSNum:vSNum};
	//trace(oArgs);
	var rtn = comSys.openPopup("Insaorg::FpNewComplaint_p01.xfdl", "FpNewComplaint_p01", oArgs);
	
	
	if(Base.isEmpty(rtn)) { //성공		
		fn_search();
	}
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var vSNum	= '0'; // 신규추가...
	openNewMemberPop(vSNum);

}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var vSNum	=  ds_list.getColumn(e.row, "접수번호");  // 기존자료 호출..
	openNewMemberPop(vSNum);     
}
//////////////////////////////////////////////////////////////////////////////////////////////


//대분류에 따른 소분류 나오도록
function div_search_cbo_YN03_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if (!Base.isEmpty(e.postvalue)){
		div_search.cbo_YN04.enable = true;
	} else {
		div_search.cbo_YN04.index = 0;
		div_search.cbo_YN04.enable = false;
	}
	
	if (e.postvalue == 'A01'){
		ds_IS212.filter("STR_RELATION1 == 'A01' || STR_RELATION1 == null");
	} else if (e.postvalue == 'A02' ){
		ds_IS212.filter("STR_RELATION1 == 'A02' || STR_RELATION1 == null");
	} else if (e.postvalue == 'A03' ){
		ds_IS212.filter("STR_RELATION1 == 'A03' || STR_RELATION1 == null");
	} else if (e.postvalue == 'A04' ){
		ds_IS212.filter("STR_RELATION1 == 'A04' || STR_RELATION1 == null");
	} else if (e.postvalue == 'A05' ){
		ds_IS212.filter("STR_RELATION1 == 'A05' || STR_RELATION1 == null");
	}
}


function Button00_onclick(obj:Button,  e:ClickEventInfo)
{	
	if (ds_list.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list.getRowCount(); i++){
		if(ds_list.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
      
     for(var i=0; i<ds_list.getRowCount(); i++) {
		if(ds_list.getColumn(i,"CHK") == "1"){ //S02 = 사업단처리, S03 = 본사검토
			if(!(ds_list.getColumn(i, "진행상태")=='S02' || ds_list.getColumn(i, "진행상태") == 'S03')){
				comSys.showMsg("진행상태가 사업단처리나 본사검토가 아닙니다.","E",["오류"]);
				return false;
			}
		}
	}

    for(var i=0; i<ds_list.getRowCount(); i++) {
		if(ds_list.getColumn(i,"CHK") == "1"){ //S02 = 사업단처리, S03 = 본사검토
			if(ds_list.getColumn(i, "진행상태")=='S02' || ds_list.getColumn(i, "진행상태") == 'S03'){
				ds_list.setColumn(i, "진행상태", 'S04'); //S04 = 본사승인
			}
		}
	}
	
	if(comSys.showMsg(choice_count+"건의 상태가 변경되었습니다. 이대로 승인하시겠습니까?","Q")){
		fn_save_approval();
	}
	
}


function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) 
		sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
	  
	if (ckeycode == 13) {
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}


////조회조건 입력 후 엔터 시 조회 -- 시작
function div_search_Edit00_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	} 
}

function div_search_cbo_YN02_onkeydown(obj:Combo, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}

function div_search_Edit01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}

function div_search_Edit02_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
		fn_search();
	}
}
////조회조건 입력 후 엔터 시 조회 -- 끝