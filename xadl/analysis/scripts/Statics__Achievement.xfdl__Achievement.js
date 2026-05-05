/********************************************************************************
 * Name			: ActivitySuspensionManagement.xfdl
 * Title		: 활동중지대상자관리
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-01-15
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
var fv_orgGBN = "";
var csvYN = "N";
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	//공통코드 설정
	var param = [
	         {code:"IS139", dsName:"ds_IS139",  selecttype:"A",targetObj:div_search.Combo00}						// 계약상태
	        ,{code:"HU202", dsName:"ds_HU202",  selecttype:"A", inCd: ["100","101","102"],targetObj:div_search.Combo01}	//재직구분
	        ,{code:"IS01",	dsName:"ds_insure",			selecttype:"A",	targetObj:div_search.cbo_insure}			// 보험사
// 	        ,{code:"HU122", dsName:"ds_HU122",  selecttype:"A",targetObj:div_search.Combo02} // 활동중지승인상태
// 	        ,{code:"HU120" ,dsName:"ds_HU120_2",  targetObj:exGrid00,bindcolumn:"활동상태구분",edit:false}  
// 	        ,{code:"HU121" ,dsName:"ds_HU121_2",  targetObj:exGrid00,bindcolumn:"활동중지사유",edit:false}  
// 	        ,{code:"HU122" ,dsName:"ds_HU122_2",  targetObj:exGrid00,bindcolumn:"승인상태",edit:false}
// 	        ,{code:"HU120" ,dsName:"ds_HU120_2",  targetObj:exGrid01,bindcolumn:"활동상태구분",edit:false}  
// 	        ,{code:"HU121" ,dsName:"ds_HU121_2",  targetObj:exGrid01,bindcolumn:"활동중지사유",edit:false}  
// 	        ,{code:"HU122" ,dsName:"ds_HU122_2",  targetObj:exGrid01,bindcolumn:"승인상태",edit:false}  
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);
	
	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
// 		,{code:"IS01",dsName:"ds_insureCode00",targetObj:Tab00.tabpage1.Combo17}	// 원수사..생손보포함해서..
// 		,{code:"IS01",dsName:"ds_insureCode01",targetObj:Tab00.tabpage2.Combo17}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//로그인한 조직권한에따라 최초에 조회기준 설정
	switch(gv_orgAuthCode) {
		case "00" : // 전체
			div_search.Radio01.value = "A";
			break;
			
		case "01" : // 사업단
			div_search.Radio01.value = "A";
			break;
			
		case "02" :  // 본부
			div_search.Radio01.value = "B";
			break;
			
		case "04":  // 지점
			div_search.Radio01.value = "C";
			break;
			
		case "05" :  // 센터
			div_search.Radio01.value = "D";
			break;
			
		case "06" :  // 팀
			div_search.Radio01.value = "E";
			break;
			
		case "99" :  // 설계사
			div_search.Radio01.value = "F";
			break;
		default :;
	}
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_schRecruitFP.enable = true;
        div_search.btn_initRecruitFP.enable = true;
       // div_search.edt_recruitFP_nm.enable = true;
        
	} else {
        div_search.btn_schRecruitFP.enable = false;
        div_search.btn_initRecruitFP.enable = false;
       // div_search.edt_recruitFP_nm.enable = false;
	}

	//FP일경우 신청인fp 고정
	if(gv_orgAuthCode == '99'){
		div_search.edt_recruitFP_cd.value = fv_NO_EMP;
		div_search.edt_recruitFP_nm.value = fv_NM_KORNAME;
		div_search.btn_schRecruitFP.visible = false;
		div_search.btn_initRecruitFP.visible = false;
	}  
	
// 	// 밸리데이션 설정
// 	exGrid00.valid = "사원명|required^신청일자|required^활동상태구분|required^첨부파일명|required";

	fv_orgGBN = div_search.Radio01.value;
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
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		= ds_input.addRow();
	var nSDate		= div_search.cp_periodCal.getData()[0];	//시작일자
	var nEDate		= div_search.cp_periodCal.getData()[1];	//종료일자
// 	var BusinessCD	= div_search.exOrg_dept.getData()[0].code;	//사업단 코드
// 	var BonBuCD		= div_search.exOrg_dept.getData()[1].code;	//본부 코드
// 	var JijeomCD	= div_search.exOrg_dept.getData()[2].code;	//지점 코드
// 	var CenterCD	= div_search.exOrg_dept.getData()[3].code;	//센터 코드
//	var TimCD		= div_search.exOrg_dept.getData()[4].code;	//팀 코드

	var contStatus	= comSys.transNullToEmpty(div_search.Combo00.value);	//계약상태
	var employment 	= comSys.transNullToEmpty(div_search.Combo01.value);	//재직구분
	var	productGbn	= comSys.transNullToEmpty(div_search.Combo02.value);	//상품구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); 	//보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
	
	var sawonCd		= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); //사원코드
	var sawonNm		= comSys.transNullToEmpty(div_search.edt_recruitFP_nm.value); //사원명
	var payMth		= comSys.transNullToEmpty(div_search.chk_payMth.value); //납입방법
	
	ds_input.setColumn(nRow, "시작일자"	, nSDate);
	ds_input.setColumn(nRow, "종료일자"	, nEDate); 
	ds_input.setColumn(nRow, "점포코드"	, sCd_Dept);
// 	ds_input.setColumn(nRow, "사업단코드"	, BusinessCD);
// 	ds_input.setColumn(nRow, "본부코드"	, BonBuCD);
// 	ds_input.setColumn(nRow, "지점코드"	, JijeomCD);
// 	ds_input.setColumn(nRow, "센터코드"	, CenterCD);
	//ds_input.setColumn(0, "팀코드"		, SeungIngubun);
	ds_input.setColumn(nRow, "보험사구분"	, insureGbn);
	ds_input.setColumn(nRow, "보험사코드"	, insureCD);
	ds_input.setColumn(nRow, "상품구분"	, productGbn);
	ds_input.setColumn(nRow, "사원코드"	, sawonCd);
	
	ds_input.setColumn(nRow, "계약상태"	, contStatus);
	ds_input.setColumn(nRow, "재직구분"	, employment);
	if(programID == "MN050104") {//업적총괄_본사랑 사업단 프로그램 ID
		ds_input.setColumn(nRow, "본사구분"	, "본사");
	} else {
		ds_input.setColumn(nRow, "본사구분"	, "사업단");
	}
	
	ds_input.setColumn(nRow, "납입방법"	, payMth);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:Achievement_s", false);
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
 *  사업단 엑셀 조회 
 */ 
function fn_searchSaupdanExcel()
{ 
	ds_input.clearData();
	exGrid00.clear();
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nRow		= ds_input.addRow();
	var nSDate		= div_search.cp_periodCal.getData()[0];	//시작일자
	var nEDate		= div_search.cp_periodCal.getData()[1];	//종료일자

	var contStatus	= comSys.transNullToEmpty(div_search.Combo00.value);	//계약상태
	var employment 	= comSys.transNullToEmpty(div_search.Combo01.value);	//재직구분
	var	productGbn	= comSys.transNullToEmpty(div_search.Combo02.value);	//상품구분
	var insureGbn	= comSys.transNullToEmpty(div_search.Radio02.value); 	//보험사구분
	var insureCD	= comSys.transNullToEmpty(div_search.cbo_insure.value); //보험사코드
	
	var sawonCd		= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); //사원코드
	var sawonNm		= comSys.transNullToEmpty(div_search.edt_recruitFP_nm.value); //사원명
	var payMth		= comSys.transNullToEmpty(div_search.chk_payMth.value); //납입방법
	
	ds_input.setColumn(nRow, "시작일자"	, nSDate);
	ds_input.setColumn(nRow, "종료일자"	, nEDate); 
	ds_input.setColumn(nRow, "점포코드"	, sCd_Dept);

	ds_input.setColumn(nRow, "보험사구분"	, insureGbn);
	ds_input.setColumn(nRow, "보험사코드"	, insureCD);
	ds_input.setColumn(nRow, "상품구분"	, productGbn);
	ds_input.setColumn(nRow, "사원코드"	, sawonCd);
	
	ds_input.setColumn(nRow, "계약상태"	, contStatus);
	ds_input.setColumn(nRow, "재직구분"	, employment);
	ds_input.setColumn(nRow, "본사구분"	, "");
	
	ds_input.setColumn(nRow, "납입방법"	, payMth);
	
	fsp_clear();
	fsp_addSearch("10.metlife/statics:Achievement_s_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_listSaupdan=ds_output"	// outDs
		,""
		,"fn_afterSearchExcel"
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
// 	// 로딩 커서 실행
// 	this.setWaitCursor(true, true);
	var idx = div_search.Radio01.index;
	fn_setFilter(idx)
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
// 	// 로딩 커서 종료
// 	this.setWaitCursor(false, true);
	
	ds_list.rowposition = -1;
}
function fn_afterSearchExcel(ErrorCode, ErrorMsg) 
{	
	if(csvYN == "Y"){
		gfn_excel_down_csv(form.titletext,ds_listSaupdan);
		csvYN = "N";
	}else{
		comSys.exportExcel2(exGrid_excelSaupdan, "", "Sheet1", false);
	}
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

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(gbn,objDs:Dataset) {
	
	var oArgs = {};
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
	
    if(gbn == "G"){
		var nRow = objDs.rowposition;
		
		objDs.setColumn(nRow,"사원코드","");
		objDs.setColumn(nRow,"사원명","");
	}else{
		div_search.edt_recruitFP_cd.value = "";
		div_search.edt_recruitFP_nm.value = "";
	}
	
	if(!Base.isEmpty(rtn)) {
	
		if(gbn == "G"){
			objDs.setColumn(nRow,"사원코드",rtn[0]);
			objDs.setColumn(nRow,"사원명",rtn[1]);
		}else{
			div_search.edt_recruitFP_cd.value = rtn[0];
			div_search.edt_recruitFP_nm.value = rtn[1];
		}
		
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//조회조건 사원찾기
function div_search_btn_schRecruitFP_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("S",null);
}

//조회조건 사원찾기 클리어
function div_search_btn_initRecruitFP_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_recruitFP_cd.value = "";
	div_search.edt_recruitFP_nm.value = "";
}

// ---- Tree Start ---------//
var nCurRow = 0;
var treeStatus = 0;
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	
	var objDs = this[obj.binddataset];
	var saCode = '';
	
	if (this.treeStatus == 1) 
	{
		this.treeStatus = 0;
		return;
	} 
	var childRow = obj.getTreeChildRow(objDs.rowposition, 0, true);

	// 자식 노드가 존재할 경우
	if (childRow >= 0) 
	{
		var gridRow = obj.getTreeRow(objDs.rowposition);
		if (obj.isTreeCollapsedRow(childRow, true)) 
		{
			obj.setTreeStatus(gridRow, true);
			//fnc_getConmst();
				
		}
		else 
		{
			obj.setTreeStatus(gridRow, false);
			//fnc_getConmst();
			
		}
		
	} else { 		 		
		//fnc_getConmst();
	}
	this.treeStatus = 0; 	
}


function exGrid00_cantreestatuschange(obj:Grid, e:GridTreeStatusEventInfo)
{
	this.treeStatus = 1; 
}
//---  Tree End -------------// 


// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		if(fv_orgGBN == "A"){
			fn_searchSaupdanExcel();
		}else{
			comSys.exportExcel2(exGrid_excel, "", "Sheet1", false);
		}
	}
}

//csv 다운
function fn_csv()
{
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var formTitle = form.titletext;
		if(fv_orgGBN == "A"){
			csvYN = "Y";
			fn_searchSaupdanExcel();
		}else{
			gfn_excel_down_csv(formTitle,ds_list);
		}
	}
}



/**
* 보험사구분에 따라 보험사 필터
*/
function div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
// 	var rdoVal = obj.value;
// 	
// 	if (rdoVal == "L") {
// 		ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoVal + "'");
// 	} else if (rdoVal == "N") {
// 		ds_insure.filter("STR_RELATION2 == '' || STR_RELATION2 == '" + rdoVal + "'");
// 	} else {
// 		ds_insure.filter("");
// 	}
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
}

function div_search_Radio01_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fv_orgGBN = obj.value;
	fn_setFilter(obj.index);
}

// 조회기준 Filter Set
function fn_setFilter(idx) {
//	var tIdx = Tab00.tabindex;
   
    //fnc_SupChk(); // suppress 사용여부 체크...
    
	//ds_detail.clearData();
     
	switch(idx) {
		case 0 : // 사업단별
			ds_list.filterstr = "점포레벨 <= 1";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 0);
			exGrid00.setFormatColProperty(2, "size", 0);
			exGrid00.setFormatColProperty(3, "size", 0); 
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 0);
			exGrid_excel.setFormatColProperty(3, "size", 0); 
			exGrid_excel.setFormatColProperty(4, "size", 0);
			exGrid_excel.setFormatColProperty(5, "size", 0);
			exGrid_excel.setFormatColProperty(6, "size", 0);
			exGrid_excel.setFormatColProperty(7, "size", 0);
			exGrid_excel.setFormatColProperty(8, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 1 : // 본부별 
			ds_list.filterstr = "점포레벨 <= 2";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 0);
			exGrid00.setFormatColProperty(3, "size", 0);
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 100);
			exGrid_excel.setFormatColProperty(3, "size", 100);
			exGrid_excel.setFormatColProperty(4, "size", 0);
			exGrid_excel.setFormatColProperty(5, "size", 0);
			exGrid_excel.setFormatColProperty(6, "size", 0);
			exGrid_excel.setFormatColProperty(7, "size", 0);
			exGrid_excel.setFormatColProperty(8, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 2 :  // 지점별 
			ds_list.filterstr = "점포레벨 <= 4";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 0);
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 100);
			exGrid_excel.setFormatColProperty(3, "size", 100);
			exGrid_excel.setFormatColProperty(4, "size", 100);
			exGrid_excel.setFormatColProperty(5, "size", 100);
			exGrid_excel.setFormatColProperty(6, "size", 0);
			exGrid_excel.setFormatColProperty(7, "size", 0);
			exGrid_excel.setFormatColProperty(8, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 3 :  // 센터별 
			ds_list.filterstr = "점포레벨 <= 5";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 100);
			exGrid00.setFormatColProperty(4, "size", 0);
			exGrid00.setFormatColProperty(5, "size", 0);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 100);
			exGrid_excel.setFormatColProperty(3, "size", 100);
			exGrid_excel.setFormatColProperty(4, "size", 100);
			exGrid_excel.setFormatColProperty(5, "size", 100);
			exGrid_excel.setFormatColProperty(6, "size", 100);
			exGrid_excel.setFormatColProperty(7, "size", 0);
			exGrid_excel.setFormatColProperty(8, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 4 :  // 팀별 
			ds_list.filterstr = "점포레벨 <= 6";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 100);
			exGrid00.setFormatColProperty(4, "size", 100);
			exGrid00.setFormatColProperty(5, "size", 0);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 100);
			exGrid_excel.setFormatColProperty(3, "size", 100);
			exGrid_excel.setFormatColProperty(4, "size", 100);
			exGrid_excel.setFormatColProperty(5, "size", 100);
			exGrid_excel.setFormatColProperty(6, "size", 100);
			exGrid_excel.setFormatColProperty(7, "size", 100);
			exGrid_excel.setFormatColProperty(8, "size", 0);
			ds_list.rowposition=-1;
			break;
			
		case 5 :  // 설계별 
			ds_list.filterstr = "점포레벨 <= 99";
			exGrid00.setFormatColProperty(0, "size", 100);
			exGrid00.setFormatColProperty(1, "size", 100);
			exGrid00.setFormatColProperty(2, "size", 100);
			exGrid00.setFormatColProperty(3, "size", 100);
			exGrid00.setFormatColProperty(4, "size", 100);
			exGrid00.setFormatColProperty(5, "size", 100);
			
			exGrid_excel.setFormatColProperty(0, "size", 100);
			exGrid_excel.setFormatColProperty(1, "size", 100);
			exGrid_excel.setFormatColProperty(2, "size", 100);
			exGrid_excel.setFormatColProperty(3, "size", 100);
			exGrid_excel.setFormatColProperty(4, "size", 100);
			exGrid_excel.setFormatColProperty(5, "size", 100);
			exGrid_excel.setFormatColProperty(6, "size", 100);
			exGrid_excel.setFormatColProperty(7, "size", 100);
			exGrid_excel.setFormatColProperty(8, "size", 100);
			ds_list.rowposition=-1;
			break;
			
		default :
			ds_list.filterstr = "";
			break;
	}
	
	//sta_gridListCnt.text = comSys.getGridRowCntText(fv_Ds);
}

function div_search_CheckBox01_onclick(obj:CheckBox,  e:ClickEventInfo)
{
	fnc_SupChk();
}

// 조직명포함(엑셀다운용) 클릭 시
function fnc_SupChk() {
	var tSupChk = div_search.CheckBox01.value; // suppress 사용여부, 체크...엑셀받는용.
	
	for(var i = 0; i < ds_list.rowcount; i++) {
		ds_list.setColumn(i,"sup_사업단",tSupChk);
		ds_list.setColumn(i,"sup_본부",tSupChk);
		ds_list.setColumn(i,"sup_지점",tSupChk);
		ds_list.setColumn(i,"sup_센터",tSupChk);
		ds_list.setColumn(i,"sup_팀",tSupChk);
	}	
}

