/********************************************************************************
 * Name			: VOCHistoryPgm_NEW.xfdl
 * Title		: 보험사 민원(VOC)
 * Desc			: 보험사 민원(VOC)
 * 작성자		: 박지영
 * 작성일		: 2020.01.02
 * 변경사항	:  
	
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 5;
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
	
	//공통코드 설정
	var param = [
			 {code:"IS213", dsName:"ds_IS213", selecttype:"A", targetObj:div_search.cbo_YN02} // 처리결과
			 ,{code:"IS167", dsName:"ds_IS167", selecttype:"A", targetObj:div_search.cbo_YN03} // 민원구분
			 ,{code:"IS211", dsName:"ds_IS211", selecttype:"A", targetObj:div_search.cbo_YN00} // 민원유형_대분류
			 ,{code:"IS212", dsName:"ds_IS212", selecttype:"A", targetObj:div_search.cbo_YN04} // 민원유형_소분류
			 ,{code:"IS01", dsName:"ds_IS01_03", selecttype:"A", targetObj:div_search.cbo_YN01} // 접수처 (보험사코드)
			 ,{code:"IS168", dsName:"ds_IS168_03", selecttype:"A", targetObj:div_search.cbo_YN05} // 요청내용 - 2024/02/23 추가
 
			,{code:"IS167", dsName:"ds_IS167_1",	targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"민원구분"}
			,{code:"IS211", dsName:"ds_IS211_1",	targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"민원유형_대분류"}
			,{code:"IS212", dsName:"ds_IS212_1",	targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"민원유형_소분류"}
			,{code:"IS168", dsName:"ds_IS168",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"요청내용"}
			,{code:"IS213", dsName:"ds_IS213_1",	targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"처리결과"}
			,{code:"IS01", 	dsName:"ds_IS01_1",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"보험사코드"}
			//,{code:"IS139", dsName:"ds_IS139",		targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"계약상태"}
			
			,{code:"IS167", dsName:"ds_IS167_1",	targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"민원구분"}
			,{code:"IS211", dsName:"ds_IS211_1",	targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"민원유형_대분류"}
			,{code:"IS212", dsName:"ds_IS212_1",	targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"민원유형_소분류"}
			,{code:"IS168", dsName:"ds_IS168",		targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"요청내용"}
			,{code:"IS213", dsName:"ds_IS213_1",	targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"처리결과"}
			//,{code:"IS139", dsName:"ds_IS139",		targetObj:Tab00.tabpage2.exGrid00, bindcolumn:"계약상태"}
		
			,{code:"IS01", 	dsName:"ds_IS01",		targetObj:Grid00, bindcolumn:"보험사코드"} //업로드 그리드
			
			,{code:"IS167", dsName:"ds_IS167_2",	targetObj:exGrid02, bindcolumn:"민원구분"} //엑셀 export
			,{code:"IS211", dsName:"ds_IS211_2",	targetObj:exGrid02, bindcolumn:"민원유형_대분류"}
			,{code:"IS212", dsName:"ds_IS212_2",	targetObj:exGrid02, bindcolumn:"민원유형_소분류"}
			,{code:"IS168", dsName:"ds_IS168_2",	targetObj:exGrid02, bindcolumn:"요청내용"}
			,{code:"IS213", dsName:"ds_IS213_2",	targetObj:exGrid02, bindcolumn:"처리결과"}
			,{code:"IS01", 	dsName:"ds_IS01_2",		targetObj:exGrid02, bindcolumn:"보험사코드", edit: false}
			//,{code:"IS139", dsName:"ds_IS139_2",	targetObj:exGrid02, bindcolumn:"계약상태", edit: false}
			
			,{code:"IS167", dsName:"ds_IS167_2",	targetObj:exGrid00, bindcolumn:"민원구분"} //엑셀 export
			,{code:"IS211", dsName:"ds_IS211_2",	targetObj:exGrid00, bindcolumn:"민원유형_대분류"}
			,{code:"IS212", dsName:"ds_IS212_2",	targetObj:exGrid00, bindcolumn:"민원유형_소분류"}
			,{code:"IS168", dsName:"ds_IS168_2",	targetObj:exGrid00, bindcolumn:"요청내용"}
			,{code:"IS213", dsName:"ds_IS213_2",	targetObj:exGrid00, bindcolumn:"처리결과"}
			,{code:"IS01", 	dsName:"ds_IS01_2",		targetObj:exGrid00, bindcolumn:"보험사코드", edit: false}
			//,{code:"IS139", dsName:"ds_IS139_2",	targetObj:exGrid00, bindcolumn:"계약상태", edit: false}

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	Tab00.tabpage1.exGrid00.valid = "민원구분|required^민원유형_대분류|required^민원유형_소분류|required^민원인|required^요청내용|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	//그리드 버튼 또는 기능 SetCellProperty 설정
	fn_gridSetCellProperty("F", "Body" 	, 2	, "edittype"	,	""	,	"none"		,"combo");	//민원구분
	fn_gridSetCellProperty("F", "Body" 	, 3	, "edittype"	,	""	,	"none"		,"combo");	//민원유형_대
	fn_gridSetCellProperty("F", "Body" 	, 4	, "edittype"	,	""	,	"none"		,"combo");	//민원유형_소
	fn_gridSetCellProperty("F", "Body" 	, 5	, "edittype"	,	""	,	"none"		,"text");	//민원유형_상세
	fn_gridSetCellProperty("F", "Body" 	, 6	, "edittype"	,	""	,	"none"		,"text");	//민원인
	fn_gridSetCellProperty("F", "Body" 	, 7	, "edittype"	,	""	,	"none"		,"combo");	//요청내용
	fn_gridSetCellProperty("F", "Body" 	, 13, "edittype"	,	""	,	"none"		,"button");	//사원찾기버튼
	fn_gridSetCellProperty("F", "Body" 	, 14, "edittype"	,	""	,	"none"		,"combo");	//처리결과
	fn_gridSetCellProperty("F", "Body" 	, 15, "edittype"	,	""	,	"none"		,"date");	//종결일자	
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var fv_MonthBefore = Base.date.addMonth(today, -3);
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([fv_MonthBefore, today]);
	
	//민원유형필터링
	ds_IS212.filter("STR_RELATION2 == 'Y' || CD_CODE == ''");
	ds_IS211.filter("STR_RELATION2 == 'Y' || CD_CODE == ''");
	ds_IS212_1.filter("STR_RELATION2 == 'Y'");
	ds_IS211_1.filter("STR_RELATION2 == 'Y'");
	ds_IS212_2.filter("STR_RELATION2 == 'Y'");
	ds_IS211_2.filter("STR_RELATION2 == 'Y'");

}


/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
	Grid01.binddataset = "ds_IS167_1";
	Grid02.binddataset = "ds_IS211_1";
	Grid03.binddataset = "ds_IS212_1";
	Grid04.binddataset = "ds_IS168";
	Grid05.binddataset = "ds_IS213_1";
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
	
	//var nRow	= ds_input.addRow();
	
	var sHuman	= comSys.transNullToEmpty(div_search.Edit00.value); //민원인
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //관련사원코드
	var sDateS = div_search.cp_periodCal.getData()[0];
	var sDateE = div_search.cp_periodCal.getData()[1];
	var isCode = comSys.transNullToEmpty(div_search.cbo_YN01.value);//접수처 (보험사코드)
	var sRes	= comSys.transNullToEmpty(div_search.cbo_YN02.value); //처리결과
	var sNum	= comSys.transNullToEmpty(div_search.Edit01.value); //증권번호
	var complaintsGbn = comSys.transNullToEmpty(div_search.cbo_YN03.value);//민원구분
	var complaintsType1 = comSys.transNullToEmpty(div_search.cbo_YN00.value);//민원유형_대분류
	var complaintsType2 = comSys.transNullToEmpty(div_search.cbo_YN04.value);//민원유형_소분류
	var requestDetail = comSys.transNullToEmpty(div_search.cbo_YN05.value);//요청내용 - 2024/02/23 추가
	var sTabIndex = Tab00.tabindex;
	
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"민원인",sHuman);
	ds_input.setColumn(0,"관련사원코드",sawonCD);
	ds_input.setColumn(0,"시작일자",sDateS);
	ds_input.setColumn(0,"종료일자",sDateE)
	ds_input.setColumn(0,"접수처",isCode);
	ds_input.setColumn(0,"처리결과",sRes);
	ds_input.setColumn(0,"증권번호",sNum);
	ds_input.setColumn(0,"민원구분",complaintsGbn);
	ds_input.setColumn(0,"민원유형_대분류",complaintsType1);
	ds_input.setColumn(0,"민원유형_소분류",complaintsType2);
	ds_input.setColumn(0,"요청내용",requestDetail);
	
	if(sTabIndex == 0){
		var dsNm = "ds_list";
	}
	else{
		var dsNm = "ds_list2";
	}
	
	fsp_clear();
	
	fsp_addSearch("10.metlife/risk:VOCHistoryPgm_NEW2_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,dsNm+"=ds_output"	// outDs
		,"tabindex="+sTabIndex// args 
		,"fn_afterSearch"
		,true
		);
}


/**
 * 저장 호출
 */
function fn_save()
{	

	if(Tab00.tabindex == 0){
		var ds = ds_list;
		var dsNm = "ds_list";
		var grid = Tab00.tabpage1.exGrid00;
	}
	else if(Tab00.tabindex == 1){
		var ds = ds_list2;
		var dsNm = "ds_list2";
		var grid = Tab00.tabpage2.exGrid00;
	}
	
	
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds))
    {
        comSys.showMsg("I0010","I");
        return;
    }
	
    //밸리데이션 체크
	if(!comValid.isValid(grid)) return;
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/risk:VOCHistoryPgm_NEW2_i"	// insert
			, "10.metlife/risk:VOCHistoryPgm_NEW2_u"	// update
			, "10.metlife/risk:VOCHistoryPgm_NEW2_d"	// delete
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
			,"ds_input="+dsNm+":U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
* 매칭
**/ 
function fn_match(btnNm){

	var ds = ds_list2_match;
	var dsNm = "ds_list2_match";
	var grid = Tab00.tabpage2.exGrid00;
	ds.clearData();
	
	var choice_count = 0;
    for(var i = 0; i < ds_list2.getRowCount(); i++){
		if(ds_list2.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    trace(choice_count)
    if(choice_count == 0){
		alert("처리할 데이터가 선택되지 않았습니다.");
		return;
	} 
	else {
	
		for(var i=0; i<ds_list2.rowcount; i++) {
			if(ds_list2.getColumn(i,"CHK") == "1"){
				var nRow = ds_list2_match.addRow();
				ds_list2_match.copyRow(nRow, ds_list2, i);
			}
		}
		//for문
	}
	if(btnNm == 'btn_05'){
		var matchGbn = '매칭'
	}
	else {
		var matchGbn = '비매칭'
	}
	

    //저장하시겠습니까 질의
    if(comSys.showMsg(matchGbn+"처리 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/risk:VOCHistoryPgm_NEW2_match"	// insert
			, "10.metlife/risk:VOCHistoryPgm_NEW2_match"	// update
			, "10.metlife/risk:VOCHistoryPgm_NEW2_d"	// delete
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
			,"ds_input="+dsNm+":U"	// inDs
			,""	// outDs
			,"매칭구분="+matchGbn	// args 
			,"fn_afterSave"
			,false
		);
	}

}
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	// 오늘날짜 가져오기
	var objDate = new Date();
	var sDate = objDate.toFormatString("%Y%m%d");

	//기본값 셋팅
	var nRow;
	nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow, "접수일", sDate);
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{

	var tpgId = Tab00.components[Tab00.tabindex];
	var objDs = ds_list;
	
	if(tpgId.name == "tabpage2"){
		objDs = ds_list2;
	}

	var choice_count = objDs.getCaseCount("CHK == 1");
	
    if(choice_count == 0){
		objDs.enableevent = false;
		objDs.deleteRow(objDs.rowposition);
		objDs.enableevent = true;
			
		return false;
	} 
	else {
	
		for(var i=objDs.getRowCount(); i>= 0; i--) {
			if(objDs.getColumn(i,"CHK") == "1"){
				objDs.deleteRow(i);
			}
		}
		//for문
	}

    comSys.showMsg(choice_count+"건이 삭제되었습니다. 저장해야 완전히 반영됩니다.","Q");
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

	if(Tab00.tabindex == 0){
		var grid = exGrid02;
	}
	else {
		
		var grid = exGrid00;
	}
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(grid, "","Sheet1",false);   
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
	if(Tab00.tabindex == 0){
		var ds = ds_list;
	}
	else {
		var ds = ds_list2;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(ds);
}
// 탭변경후
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if(e.postindex == 0){
		var ds = ds_list;
	}
	else {
		var ds = ds_list2;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(ds);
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
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체..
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
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "사업단명", rtn[46]);
			nDataset.setColumn(nRow, "본부명"	, rtn[6]);
			nDataset.setColumn(nRow, "지점명"	, rtn[10]);
			nDataset.setColumn(nRow, "관련사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명"	, rtn[1]);
			
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

function fn_schConNumber(nDataset:Dataset) {
	var oArgs = "";
	var rtn = comSys.openPopup("Risk::VOCHistoryPgm_NEW_p01.xfdl", "VOCHistoryPgm_NEW_p01", oArgs);
	
	if(!Base.isEmpty(rtn)) {
 		nDataset.setColumn(nDataset.rowposition, "증권번호", gfn_decodeURI(rtn["증권번호"]));
 		nDataset.setColumn(nDataset.rowposition, "보험사명", gfn_decodeURI(rtn["보험사명"]));
	}
}


/**
 * 그리드 setCellProperty 설정
 * @uniqueness	{string} 특이사항
 * @strBand 	{string} 설정하고자 하는 셀의 영역입니다.'Head'/'Body'/'Summ'('Summary')를 지정합니다.
 * @nCellIdx	{number} 설정하고자 하는 셀의 인덱스입니다.
 * @strPropID	{string} 설정하고자 하는 셀의 속성명입니다.
 * @varValue	{string} 설정할 속성값입니다.
 * @type		{string} none OR normal
 * @component	{string} button,combo 등등....
 */
 
//
function fn_gridSetCellProperty(uniqueness,strBand,nCellIdx,strPropID,varValue,type,component){
	if (uniqueness == "F") {
		Tab00.tabpage1.exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(gv_orgAuthCode != '00')"
								   +"? '"+type+"' : '"+component+"'");
	} else {
		Tab00.tabpage1.exGrid00.setCellProperty( strBand
								  , nCellIdx
								  , strPropID
								  , "expr:"
								   +"(gv_orgAuthCode != '00')"
								   +"? '' : '"+component+"'");
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "관련사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "관련사원코드", "사원명");
}

 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	ds_info.setColumn(0,"사원코드","");
	ds_info.setColumn(0,"사원명","");
	fn_sawonSearch(ds_info);
}

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	if(Tab00.tabindex == 0){
		fnc_exUpload(ds_excel_up);
	}
	else {
		alert("민원현황 탭에서 엑셀 업로드가 가능합니다.");
	}
}

/**
* 엑셀양식 다운
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.ExportMultSheet("VOC민원관리_양식", "Grid00::VOC민원관리_양식::VOC민원관리_양식,Grid01::민원구분::민원구분,Grid02::민원유형대분류::민원유형대분류,Grid03::민원유형소분류::민원유형소분류,Grid04::요청내용::요청내용,Grid05::처리결과::처리결과"); //Sheet1
}

// Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	ds_list.clearData();
	ds_list.deleteAll();
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    this.setWaitCursor(false, true);
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){
	for (var i=0; i<ds_excel_up.getRowCount(); i++) {
		ds_list.addRow();	
	
        var nRow = ds_IS01.findRow( "NM_CODE", ds_excel_up.getColumn(i,"보험사코드") );
        ds_list.setColumn(i,"보험사코드"  ,ds_IS01.getColumn(nRow,"CD_CODE")); 
        
        ds_list.setColumn(i,"접수일"  ,ds_excel_up.getColumn(i,"접수일"));
        ds_list.setColumn(i,"증권번호"  ,ds_excel_up.getColumn(i,"증권번호"));
        
        var nRow = ds_IS167_1.findRow( "NM_CODE", ds_excel_up.getColumn(i,"민원구분") );
        ds_list.setColumn(i,"민원구분"  ,ds_IS167_1.getColumn(nRow,"CD_CODE"));
        
        var nRow = ds_IS211_1.findRow( "NM_CODE", ds_excel_up.getColumn(i,"민원유형_대분류") );
        ds_list.setColumn(i,"민원유형_대분류"  ,ds_IS211_1.getColumn(nRow,"CD_CODE"));
        
        var nRow = ds_IS212_1.findRow( "NM_CODE", ds_excel_up.getColumn(i,"민원유형_소분류") );
        ds_list.setColumn(i,"민원유형_소분류"  ,ds_IS212_1.getColumn(nRow,"CD_CODE"));
        
        ds_list.setColumn(i,"민원유형_상세사유"  ,ds_excel_up.getColumn(i,"민원유형_상세사유"));
        
        ds_list.setColumn(i,"민원인"  ,ds_excel_up.getColumn(i,"민원인"));
        
        var nRow = ds_IS168.findRow( "NM_CODE", ds_excel_up.getColumn(i,"요청내용") );
        ds_list.setColumn(i,"요청내용"  ,ds_IS168.getColumn(nRow,"CD_CODE"));
        
        var nRow = ds_IS213_1.findRow( "NM_CODE", ds_excel_up.getColumn(i,"처리결과") );
        ds_list.setColumn(i,"처리결과"  ,ds_IS213_1.getColumn(nRow,"CD_CODE"));
        
        ds_list.setColumn(i,"종결일자"  ,ds_excel_up.getColumn(i,"종결일자"));
	}
}

//대분류에 따른 소분류 나오도록
function div_search_cbo_YN00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	if (!Base.isEmpty(e.postvalue)){
		div_search.cbo_YN04.index = 0;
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

//그리드 안에서 대분류>소분류
function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{		
	
	if(e.columnid == "민원유형_대분류"){
		ds_list.setColumn(ds_list.rowposition,"민원유형_소분류", null);
		if(e.newvalue == 'A01'){
			ds_IS212_1.filter("STR_RELATION1 == 'A01' || STR_RELATION1 == null");
		} else if (e.newvalue == 'A02' ){
			ds_IS212_1.filter("STR_RELATION1 == 'A02' || STR_RELATION1 == null");
		} else if (e.newvalue == 'A03' ){
			ds_IS212_1.filter("STR_RELATION1 == 'A03' || STR_RELATION1 == null");
		} else if (e.newvalue == 'A04' ){
			ds_IS212_1.filter("STR_RELATION1 == 'A04' || STR_RELATION1 == null");
		} else if (e.newvalue == 'A05' ){
			ds_IS212_1.filter("STR_RELATION1 == 'A05' || STR_RELATION1 == null");
		}
	}
}

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow = ds_list.rowposition;
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기" && gv_orgAuthCode == "00") {
		fn_schSawon("G", ds_list, "", "");
	}
	if (tooltip == "비매칭사원찾기" && gv_orgAuthCode == "00") {
		fn_schSawon("G", ds_list2, "", "");
	}
	
	if (tooltip == "비매칭증번찾기" && gv_orgAuthCode == "00") {
		fn_schConNumber( ds_list2);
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
					div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
				}
				
				fn_search();
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}
function div_search_Edit01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	if (ckeycode == 13) {
		fn_search();
	}
}

//매칭처리
function Tab00_tabpage2_btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_match(obj.name);
}

function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}

}
