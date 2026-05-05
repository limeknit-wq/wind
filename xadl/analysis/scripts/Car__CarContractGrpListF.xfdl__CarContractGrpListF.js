// /********************************************************************************
//  * Name			: CarContractGrpList.xfdl
//  * Title			: 자동차계약조회
//  * Desc			: 자동차계약조회
//  * 작성자		: 임준용
//  * 작성일		: 2017.09.08
//  * 변경사항	    :
/* 2020-01-16
* 조회로직 변경, JSP -> FSP
*/
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var today = Base.date.getDate(); // 오늘
var firstDate = Base.date.getFirstDate(today); // 오늘날짜의 첫째날
var preDay = Base.date.addMonth(today, -1); // 1개월 전
var nxtYear = Base.date.addMonth(today, 12); // 1년전

var gv_sawon_level = gds_userInfo.getColumn(0,'권한코드');
var gv_sawon_level = gds_userInfo.getColumn(0,'권한명');
var gv_bonbu_code  = gds_userInfo.getColumn(0,'사업단');
var gv_bonbu_name  = gds_userInfo.getColumn(0,'사업단명');
var gv_jisa_code   = gds_userInfo.getColumn(0,'본부');
var gv_jisa_name   = gds_userInfo.getColumn(0,'본부명');
var gv_jijum_code  = gds_userInfo.getColumn(0,'지점');
var gv_jijum_name  = gds_userInfo.getColumn(0,'지점명');
var gv_EmpCode     = gds_userInfo.getColumn(0,'사원코드');
var gv_EmpName     = gds_userInfo.getColumn(0,'사원명');
var gv_orgLevelCode = gds_userInfo.getColumn(0,'조직권한코드');

var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
 
 function form_load(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj); // 필수
	
	var strConvertLevel = gv_sawon_level.toUpperCase();
	
	if(strConvertLevel == "FP" || strConvertLevel == "개인"){
        strConvertLevel = "FC";
    }
    
    // 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.btn_CSV.visible = false; // CSV   버튼 숨김 처리
	} // End of if
    
    // FC 인 경우 본인것만 조회
    if(strConvertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
    }
    
    fn_commonCode(); // 공통코드
    div_search.cp_sDate.setData([firstDate, today]);
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회
 * 대용량 데이터 조회를 위한 FirstRow 방식 사용
*/
function fn_search(){
    var div = div_search;

    ds_input.clearData();
    ds_input.addRow();
    ds_input.setColumn(0,"기준일자",comSys.transNullToEmpty(div.cmb_dateType.value));
    ds_input.setColumn(0,"보험사코드",comSys.transNullToEmpty(div.cmb_company.value));
    ds_input.setColumn(0,"사원구분",comSys.transNullToEmpty(div.cmb_empGbn.value));
    ds_input.setColumn(0,"사원코드",comSys.transNullToEmpty(div.edt_empCode.value)); // 수금사원코드
    ds_input.setColumn(0,"시작일자",comSys.transNullToEmpty(div.cp_sDate.getData()[0]));
    ds_input.setColumn(0,"종료일자",comSys.transNullToEmpty(div.cp_sDate.getData()[1]));
    ds_input.setColumn(0,"조회조건1",comSys.transNullToEmpty(div.cmb_filter.value));
    ds_input.setColumn(0,"조회조건2",comSys.transNullToEmpty(div.edt_filter.value));
    ds_input.setColumn(0,"점포코드",fn_ogranLastVal());
    
    // 검색조건 1이 없는 경우 검색조건 2 무시
    if(ds_input.getColumn(0,"조회조건1") == ""){
        ds_input.setColumn(0,"조회조건2","");
    }
    
    fsp_clear();
    fsp_addSearch("car:CarContractGrpListF_s", false);
    
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input" // inDs
        , "ds_list=ds_output" // outDs
        , "" // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "searchList" // trId
    );
}

// 엑셀다운로드
function fn_excel(){
	fn_excelDown("자동차계약등록현황", grd_list);
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/**
 * 조회콜백
*/
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E","");
		return;
	}
}

/**
 * 조회콜백 - 공용코드
*/
function fn_afterSearchComCode(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E","");
		return;
	}
	
    ds_bohum.insertRow(0);
    ds_bohum.setColumn(0, "구분1", "");
    ds_bohum.setColumn(0, "구분2", "전체");
    div_search.cmb_company.value = "";
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 	 공통코드
 */
function fn_commonCode(){
	fsp_clear();
    fsp_addSearch("car:CarComCode_s", false);
    
    // 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "" // inDs
        , "ds_bohum=ds_output" // outDs
        , "대표코드=00022" // args
        , "fn_afterSearchComCode" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "searchComCode" // trId
    );
}

function fn_excelDown(jeName, gridNam) {
	//ExportItem 삭제 방법1
	var nCnt = ExportObject.clear();

    //trace("gridNam ==>"+gridNam.getCurFormatString());
	ExportObject.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName + ".xlsx";
	
	ExportObject.activepagename = sheetName;	
	ExportObject.exportfilename = fileName;
	ExportObject.exportopenmode = "overwrite";
	
	var ret = ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName+"!A1", "allband");
	//ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName + "!A1", "allband", "allrecord", "suppress", "none", "background", "font", "both");
	
	ExportObject.exporteventtype = "itemrecord";
	ExportObject.exportuitype = "exportprogress";
	ExportObject.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject.export();
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal(){
    var aData = div_search.exOrg_dept.getData();
    var sDeptCd = "";

    for(var i=0; i<aData.length; i++){
        if(!Base.isEmpty(aData[i].code)){
            sDeptCd = aData[i].code;
        } // End of if
    } // End of for
    
    if(Base.isEmpty(sDeptCd)){
        sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    }
    
    return sDeptCd;
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

/**
 * 사원팝업
 */

function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo)
{
    var strService = "Car"; // 호출할 폼의 상대경로
    var strFormName = ""; // 팝업화면
    var objPopupParam = {strPopupId:"",strCallback:"fn_popupCallback"}; // 팝업 파라미터
    
    switch(obj.name){
        case "btn_fndsawon" : // 사원 찾가 - 검색조건
            objPopupParam.strPopupId = "fndsawon";
            strService = "Insaorg";
            strFormName = "SawonList_p01";
            break;
        default : return;
    } // End of switch
    
    var rtn = comSys.openPopup(
                    strService+"::"+strFormName+".xfdl"
                    ,objPopupParam.strPopupId
                    ,objPopupParam
              );
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    switch(objPopupParam.strPopupId){
        case "fndsawon" : // 수금사원 찾가 - 검색조건
            div_search.edt_empCode.value = rtn[0]; 
			div_search.edt_empName.value = rtn[1]; 
            break;
    } // End of switch
}

/**
 * 사원 선택 초기화
 */
function fn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	var div = div_search;
            div.edt_empCode.value = "";
            div.edt_empName.value = "";
}


/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 엔터키 조회
function div_search_edt_filter_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == "13"){
        fn_search();
	}
}

/**
 * 계약상세조회
 */

function grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sGbn = ds_list.getColumn(ds_list.rowposition,"보험종목");
	var sNo = ds_list.getColumn(ds_list.rowposition,"피보험자번호");
	var sCarNo = ds_list.getColumn(ds_list.rowposition,"차량번호");
	var sNM = ds_list.getColumn(ds_list.rowposition,"피보험자명");
	var sDate_s = ds_list.getColumn(ds_list.rowposition,"보험시작일자");
	var sDate_e = ds_list.getColumn(ds_list.rowposition,"보험종료일자");
	var sInsure = ds_list.getColumn(ds_list.rowposition,"보험사코드");
	var sConNo = ds_list.getColumn(ds_list.rowposition,"증권번호");

    var oArgs = {pv_sGbn:sGbn,
                 pv_sNo:sNo,
                 pv_sCarNo:sCarNo,
                 pv_sNM:sNM,
                 pv_sDate_s:sDate_s,
                 pv_sDate_e:sDate_e,
                 pv_sInsure:sInsure,
                 pv_sConNo:sConNo
                }; 
                
    fds_list.filter("currow == "+ds_list.rowposition+"");
    
    oArgs.popDs = fds_list;
    
    var rtn = comSys.openPopup(
                    "Car::popCarContractUpdateF.xfdl"
                    ,"popCarContractUpdateF"
                    ,oArgs
              );
    
}

// 검색조건 1 변경 시
function div_search_cmb_filter_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	var strVal = e.postvalue;
	
	if(strVal == ""){
        div_search.edt_filter.enable = false;
        return;
	}else{
        div_search.edt_filter.enable = true;
	} // End of if-else
	
	switch(strVal){
        case "설계사원코드" : // 설계사원코드 선택 시 사원검색 팝업 호출
            div_search.btn_fndsawon3.click();
            break;
        default :
            break;
	} // End of switch
}
    
function fn_csv(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var ds = ds_list;
		var formTitle = form.titletext;
		gfn_excel_down_csv(formTitle,ds);
	}
}
