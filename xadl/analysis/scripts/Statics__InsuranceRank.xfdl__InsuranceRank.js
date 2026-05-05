/********************************************************************************
 * Name			: InsuranceRank.xfdl
 * Title		: 보험사별실적순위
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2020-03-24
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

//==== 행 추가 수정시 제어하기 위한 변수
var bMainUpdate = false; 
var bDetailUpdate = false;

var gv_IsGridCheckAll = 0; // 그리드 전체 체크

// 날짜 변수 설정
var today, firstDate;
var bToday, bFirstDate, bLastDate;
var aToday;
//프로그램 아이디
var programID = parent.pv_menuId;

var FV_DOCU_ROOT = application.services["DocuFileService"].url; //첨부파일경로
var programID 		= parent.pv_menuId;
var fv_NO_EMP      = gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  = gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
// 	//공통코드 설정
// 	var param = [
// 	         {code:"HU120", dsName:"ds_HU120",  selecttype:"A",targetObj:div_search.Combo00} //활동상태구분
// 	        ,{code:"HU121", dsName:"ds_HU121",  selecttype:"A",targetObj:div_search.Combo01} // 활동중지사유
// 	        ,{code:"HU122", dsName:"ds_HU122",  selecttype:"A",targetObj:div_search.Combo02} // 활동중지승인상태
// 	        ,{code:"HU120" ,dsName:"ds_HU120_2",  targetObj:exGrid00,bindcolumn:"활동상태구분",edit:false}  
// 	        ,{code:"HU121" ,dsName:"ds_HU121_2",  targetObj:exGrid00,bindcolumn:"활동중지사유",edit:false}  
// 	        ,{code:"HU122" ,dsName:"ds_HU122_2",  targetObj:exGrid00,bindcolumn:"승인상태",edit:false}
// 	        ,{code:"HU120" ,dsName:"ds_HU120_2",  targetObj:exGrid01,bindcolumn:"활동상태구분",edit:false}  
// 	        ,{code:"HU121" ,dsName:"ds_HU121_2",  targetObj:exGrid01,bindcolumn:"활동중지사유",edit:false}  
// 	        ,{code:"HU122" ,dsName:"ds_HU122_2",  targetObj:exGrid01,bindcolumn:"승인상태",edit:false}  
// 		];
// 		 
// 	//공통코드 가져오기
// 	gfn_comCode(param);
// 	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 *  조회 
 */ 
function fn_search()
{ 
	ds_input.clearData();
	ds_life.clearData();
	ds_sonbo.clearData();
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		  = ds_input.addRow();
	var nSDate		  = div_search.cp_monthCal00.getData(); //조회년월
	var rankGbn		  = comSys.transNullToEmpty(div_search.Radio00.value); //순위구분
	
	ds_input.setColumn(nRow, "순위구분", rankGbn);
	ds_input.setColumn(nRow, "점포코드", sCd_Dept);
	ds_input.setColumn(nRow, "업적년월", nSDate);
	
	if(programID == "MN050103") {//보험사별 실적순위_본사
		ds_input.setColumn(nRow, "등록구분"	, "0");
	} else {
		ds_input.setColumn(nRow, "등록구분"	, "1");
	}

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:InsuranceRank_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 *  저장
 */
function fn_save() {
	
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{	 	
	sta_gridListCnt1.text = comSys.getGridRowCntText(fds_life);
	sta_gridListCnt2.text = comSys.getGridRowCntText(fds_sonbo);
	
	
   fds_life.rowposition =-1;
   fds_sonbo.rowposition=-1;
   
	ds_life00.clearData();
	ds_life01.clearData();
	ds_sonbo00.clearData();
	ds_sonbo01.clearData();
}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i=0; i<aData.length; i++)
	{
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}

	return sDeptCd;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 엑셀 다운로드 호출
function fn_excel(obj:Button,  e:ClickEventInfo) {

	if(obj.name == "btn_lifeExcel") {
		
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			comSys.exportExcel2(exGrid00, "", "보험사별순위_생보", false);
		}
		
	} else {
		
		if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
			comSys.exportExcel2(exGrid01, "", "보험사별순위_손보", false);
		}
		
	}
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sDept = ds_input.getColumn(0,"점포코드");
	var sDate = ds_input.getColumn(0,"업적년월");
	var sGbn  = ds_input.getColumn(0,"순위구분");  // A : 건수 ,B : 보험료 
	var sReg  = ds_input.getColumn(0,"등록구분");  // 0:본사관리, 1:사업단관리계약
	var sInc  = fds_life.getColumn(fds_life.rowposition,"보험사코드");
	
	// trace(sDept+"--"+sDate+"--sgbn:"+sGbn+"--inc:"+sInc);
	ds_input2.setColumn(0, "순위구분", sGbn);
	ds_input2.setColumn(0, "점포코드", sDept);
	ds_input2.setColumn(0, "업적년월", sDate);
	ds_input2.setColumn(0, "등록구분", sReg); 
	ds_input2.setColumn(0, "보험사코드", sInc); 
	ds_input2.setColumn(0, "인별조직별", "G"); 
	
	// 조직별
	fsp_clear();
	fsp_addSearch("10.metlife/statics:InsuranceRank_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input2"	// inDs
		,"ds_life00=ds_output2"	// outDs
		,""
		,"fn_afterSearch2"
		,true
	);
	
	// 인별
	ds_input3.setColumn(0, "순위구분", sGbn);
	ds_input3.setColumn(0, "점포코드", sDept);
	ds_input3.setColumn(0, "업적년월", sDate);
	ds_input3.setColumn(0, "등록구분", sReg); 
	ds_input3.setColumn(0, "보험사코드", sInc); 
	ds_input3.setColumn(0, "인별조직별", "P"); 
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:InsuranceRank_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input3"	// inDs
		,"ds_life01=ds_output2"	// outDs
		,""
		,"fn_afterSearch2"
		,true
	); 
	 
}


function fn_afterSearch2(ErrorCode, ErrorMsg) 
{	 	
   ds_life00.rowposition=-1;
   ds_life01.rowposition=-1;
   ds_sonbo00.rowposition=-1;
   ds_sonbo01.rowposition=-1;
}
function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sDept = ds_input.getColumn(0,"점포코드");
	var sDate = ds_input.getColumn(0,"업적년월");
	var sGbn  = ds_input.getColumn(0,"순위구분");  // A : 건수 ,B : 보험료 
	var sReg  = ds_input.getColumn(0,"등록구분");  // 0:본사관리, 1:사업단관리계약
	var sInc  = fds_sonbo.getColumn(fds_sonbo.rowposition,"보험사코드");
	
	// trace(sDept+"--"+sDate+"--sgbn:"+sGbn+"--inc:"+sInc);
	ds_input2.setColumn(0, "순위구분", sGbn);
	ds_input2.setColumn(0, "점포코드", sDept);
	ds_input2.setColumn(0, "업적년월", sDate);
	ds_input2.setColumn(0, "등록구분", sReg); 
	ds_input2.setColumn(0, "보험사코드", sInc); 
	ds_input2.setColumn(0, "인별조직별", "G"); 
	
	// 조직별
	fsp_clear();
	fsp_addSearch("10.metlife/statics:InsuranceRank_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input2"	    // inDs
		,"ds_sonbo00=ds_output2"	// outDs
		,""
		,"fn_afterSearch2"
		,true
	);
	
	// 인별
	ds_input3.setColumn(0, "순위구분", sGbn);
	ds_input3.setColumn(0, "점포코드", sDept);
	ds_input3.setColumn(0, "업적년월", sDate);
	ds_input3.setColumn(0, "등록구분", sReg); 
	ds_input3.setColumn(0, "보험사코드", sInc); 
	ds_input3.setColumn(0, "인별조직별", "P"); 
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:InsuranceRank_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input3"	    // inDs
		,"ds_sonbo01=ds_output2"	// outDs
		,""
		,"fn_afterSearch2"
		,true
	); 
	 
}
