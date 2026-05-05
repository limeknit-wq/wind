/********************************************************************************
 * Name			: CarSUAndBSF.xfdl
 * Title		: 자동차 수납/배서현황
 * Desc			: 자동차 - 수납/배서현황
 * 작성자		: 임준용
 * 작성일		: 2018.01.04
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var FV_MSG_SPC = "    ";

var gPATH_CAR = "FSPService::Car/"+gv_DB+"/";

var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드

var today = Base.date.getDate(); // 오늘
var firstDate = Base.date.getFirstDate(today); // 오늘날짜의 첫째날
var preDay = Base.date.addMonth(today, -1); // 1개월 전
var nextYear = Base.date.addMonth(today, 12); // 1년후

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

//사원팝업 리턴
var rtnVal0 = null;
var rtnVal1 = null;
var rtnVal2 = null;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_load(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj);
    
    var convertLevel = gv_sawon_level.toUpperCase();
    
    if(convertLevel == "FP" || convertLevel == "개인"){
        convertLevel = "FC";
    }
    
    // 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.btn_CSV.visible = false; // CSV   버튼 숨김 처리
	} // End of if
    
    // FC 인 경우 본인것만 조회
    if(convertLevel == "FC" || gv_orgLevelCode >= "99"){
        div_search.edt_empCode.value = gv_EmpCode;
        div_search.edt_empName.value = gv_EmpName;
        div_search.btn_fndsawon.enable = false;
        div_search.btn_clearEmp.enable = false;
    }
    
    fn_commonCode();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

function fn_search(){
    fn_select("list", "ds_list");
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	fn_excelDown("자동차_수납_배서현황",grd_list);
	
	// gfn_exportExcel3(grd_list, "","자동차_수납_배서현황",false); 
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

// transaction callback
function fn_callback(strSvcID, nErrorCode, strErrorMag){
    if(nErrorCode < 0){
        alert(FV_MSG_SPIC+"조회실패:"+strErrorMag);
        return;
    }
    
    switch(strSvcID){
        case "searchComCode" : // 공용코드 조회 - 보험사조회
            var ds = ds_bohum;
            var nRow = ds.insertRow(0);
            var bohumSelecter = null; // 검색조건 - 보험사
            
            ds.setColumn(nRow, "구분1", "");
            ds.setColumn(nRow, "구분2", "전체");
            
            div_search.cmb_company.value = "";
            break;
        case "list" : 
            grd_list.binddataset = ds_list; // 그리드 속도계선을 위해 바인딩 해제
            break;
        default :
            break;
    } // End of switch
}

// 사원검색팝업 콜백
function fn_return(){
    switch(rtnVal0){
        case "f1" :
            div_search.edt_empCode.value = rtnVal1;
            div_search.edt_empName.value = rtnVal2;
            break;
        default :
            break;
    } // End of switch
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

// 공용코드조회
function fn_commonCode(){
    var strUrl = gPATH_CAR+"select_carComCode.jsp";
    var strUrlParam = ""; // jsp requst param
    var strInputDsList = ""; // input data
    var strOutputDsList = "ds_bohum=ds_out"; // output data
    var strValueList = "gbn=comCode masterCode=00022"; // transaction param
    var strCallbackName = "fn_callback"; // callback
    var bAsync = false; // 동기화 여부 - true : 비동기화, false : 동기화
            
      if(strUrlParam == ""){
        strUrl = strUrl+"?cmpNam="+gv_DB;
    }else{
        strUrl = strUrl+"?"+strUrlParam+"&cmpNam="+gv_DB;
    }
    
    transaction("searchComCode", strUrl, strInputDsList, strOutputDsList, strValueList, strCallbackName, bAsync);
}

// 조회
function fn_select(svcId, dsName){
    var url = gPATH_CAR + "select_carSUAndBS_split.jsp";
    var urlParam = ""; // jsp requst param
    var inputDsList = ""; // input data
    var outputDsList = dsName+"=ds_out"; // output data
    var valueList = ""; // transaction param
    var callbackName = "fn_callback"; // callback
    // var bAsync = true; // 동기화 여부 - true : 비동기화, false : 동기화
    
    var startDate = comSys.transNullToEmpty(div_search.cp_sDate.getData()[0]);
    var endDate = comSys.transNullToEmpty(div_search.cp_sDate.getData()[1]);
    var sbGbn = div_search.cmb_sbGbn.value; // 수납배서구분
    var empGbn = div_search.cmb_empGbn.value; // 검색 사원구분
    var empCode = comSys.transNullToEmpty(div_search.edt_empCode.value); // 검섹 사원코드
    var insuCode = div_search.cmb_company.value; // 보험사
    
    var strjCode = fn_ogranLastVal(); // 점포코드
    
    if(empCode == ""){
        empGbn = "조직";
    }
    
    switch(svcId){
        case "list" : // 조회
            var firstcount = 100;
            var nextcount = 1000;
            var totalcount = 1000000;

            // FirstRow
            ds_list.firefirstcount = firstcount;
            ds_list.firenextcount = nextcount;
            
            valueList = "First="+firstcount
                            +" Next="+nextcount
                            +" Count="+totalcount;
        
            urlParam = "startDate="+startDate
                        +"&endDate="+endDate
                        +"&sbGbn="+sbGbn
                        +"&empGbn="+empGbn
                        +"&empCode="+empCode
                        +"&jCode="+strjCode
                        +"&insuCode="+insuCode;

            grd_list.binddataset = null; // 그리드 속도계선을 위해 바인딩 해제
            break;
        default : return;
    }
    
    if(urlParam == ""){
        url = url+"?cmpNam="+gv_DB;
    }else{
        url = url+"?"+urlParam+"&cmpNam="+gv_DB;
    }
    
    transaction(svcId, url, inputDsList, outputDsList, valueList, callbackName, true);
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

// 조회일자 설정
function fn_setDate_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(obj.name){
        case "btn_today" : // 당일
            div_search.cal_startDate.value = today;
            div_search.cal_endDate.value = today;
            break;
        case "btn_tomonth" : // 당월
            div_search.cal_startDate.value = today.substring(0,6)+"01";
            div_search.cal_endDate.value = today;
            break;
        case "btn_premonth" : // 전월
            div_search.cal_startDate.value = gfn_addMonth(today, -1).substring(0,6)+"01";
            div_search.cal_endDate.value = gfn_LastDate(gfn_addMonth(today, -1));
            break;
        case "btn_dayall" : // 전체
            div_search.cal_startDate.value = "20000101";
            div_search.cal_endDate.value = "99991231";
            break;
        default : break;
	} // End of switch
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 사원검색팝업
function div_search_btn_fndsawon_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = comSys.openPopup(
                    "Insaorg::SawonList_p01.xfdl"
                    ,"fndsawon"
                    ,null
              );
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    div_search.edt_empCode.value = rtn[0]; 
    div_search.edt_empName.value = rtn[1]; 
}

// 검색 - 사원 초기화
function div_search_btn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_empCode.value = "";
	div_search.edt_empName.value = "";
}
function fn_csv(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
		var ds = ds_list;
		trace(formTitle)
		var formTitle = '자동차 수납배서현황'
		gfn_excel_down_csv(formTitle,ds);
	}
}
