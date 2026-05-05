/********************************************************************************
 * Name			: ContractItemCompareF.xfdl
 * Title		: 상품비교확인
 * Desc			: 상품비교확인
 * 작성자		: 임준용
 * 작성일		: 2017.09.11
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

// 전역변수 -----------------------------------------------------------------------
var FV_MSG_SPC = "";

var FV_TO_DAY = Base.date.getDate()(); // 당일
var FV_S_DAY  = Base.date.getDate()(); // 당월01

var FV_SAWON_LEVEL = gds_userInfo.getColumn(0,'권한코드');

var FV_BUSINESS_CODE	= gds_userInfo.getColumn(0,'사업단');
var FV_BUSINESS_CODE	= gds_userInfo.getColumn(0,'사업단명');
var FV_BONBU_CODE  		= gds_userInfo.getColumn(0,'본부');
var FV_BONBU_NAME 		= gds_userInfo.getColumn(0,'본부명');
// var FV_JISA_CODE   = gds_userInfo.getColumn(0,'지사');
// var FV_JISA_NAME   = gds_userInfo.getColumn(0,'지사명');
var FV_JIJUM_CODE 		= gds_userInfo.getColumn(0,'지점');
var FV_JIJUM_NAME  		= gds_userInfo.getColumn(0,'지점명');
var FV_CENTER_CODE   	= gds_userInfo.getColumn(0,'센터');
var FV_CENTER_NAME   	= gds_userInfo.getColumn(0,'센터명');
var FV_TEAM_CODE   		= gds_userInfo.getColumn(0,'팀');
var FV_TEAM_NAME   		= gds_userInfo.getColumn(0,'팀명');
var FV_EMP_CODE    		= gds_userInfo.getColumn(0,'사원코드');
var FV_EMP_NAME    		= gds_userInfo.getColumn(0,'사원명');

var gv_sawon_level = FV_SAWON_LEVEL;
var gv_business_code  = FV_BUSINESS_CODE;
var gv_bonbu_code  = FV_BONBU_CODE;
//var gv_jisa_code   = FV_JISA_CODE;
var gv_jijum_code  = FV_JIJUM_CODE;
var gv_center_code  = FV_CENTER_CODE;
var gv_team_code  = FV_TEAM_CODE;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
function fn_onload(obj:Form, e:LoadEventInfo){
    gfn_loadForm(obj);
    
    //동적으로 조직콤보 갯수가 변경될때
	div_top.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_top.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_top.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
    
    var convertLevel = FV_SAWON_LEVEL.toUpperCase();
    
   // if(convertLevel == "FP" || convertLevel == "개인" || gv_orgAuthCode = '99'){
    //    convertLevel = "FC";
   // }
    
    // FC 인 경우 본인것만 조회
    if(gv_orgAuthCode == '99'){
        div_top.edt_empCode.value = FV_EMP_CODE;
        div_top.edt_empName.value = FV_EMP_NAME;
        div_top.btn_fndsawon.enable = false;
        div_top.btn_clearEmp.enable = false;
    }
    
   //공통코드 설정
	var param = [
		{code:"IS01",dsName:"ds_insu",selecttype:"A",targetObj:div_top.cmb_insu}	// 원수사..생손보포함해서..
	];
	gfn_comCode(param);
}
 
 
 /*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/

/**
 * 조회
*/
function fn_search(obj:Button,  e:ClickEventInfo){
    fn_selectFSP("search","ds_list");
}

/**
 * 신규
*/
function fn_new(obj:Button,  e:ClickEventInfo){
    fn_btn_open_popup_onclick(obj,e);
}

/**
 * 엑셀다운로드
*/
function fn_excel(obj:Button,  e:ClickEventInfo){
	fn_excelDown("확인서출력_"+FV_TO_DAY, div_main.grd_list);
}

 /*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
	if(ErrorCode < 0){
        return;
	}
	div_main.sta_upGridListCnt.text = comSys.getGridRowCntText(ds_list);
	
}

// 확인서 팝업 콜백
function fn_popCallback(popId,state){
    if(state == "update"){
        fn_search();
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
  * 파라미터로 사용할 데이터셋 데이터 정의
  * @param dsName {String} 파라미터를 정의할 대상 데이터셋
  * @param key {String} 파라미터명
  * @param value {String} 파라미터값
  * @param type {String} 데이터타입 - Dataset 데이터타입 참조, 기본타입=STRING
  * @param init {boolean} 데이터셋 초기화여부 - true:초기화,false:초기화안함(기본값)
  
  * ex1) fn_createParamDS("ds_input","시작일자","20170801","",true);
  * ex2) fn_createParamDS("ds_input","종료일자","99991231","",false);
  * ex3) fn_createParamDS("ds_input","회차",1,"INT",false);
*/
function fn_createParamDS(dsName,key,value,type,init){
    var ds = this[dsName];
    var dataType = comSys.transNullToEmpty(type);
    
    dataType = (dataType == "") ? "STRING" : dataType.toUpperCase();
    
    if(init){
        ds.clear();
    }
    
    ds.updateColID(ds.addColumn("TMP_COL",dataType), key);
    
    if(ds.rowcount <= 0){
        ds.addRow();
    }
    
    ds.setColumn(0,key,value);
    
    ds.updatecontrol = false;
	ds.setRowType(0,Dataset.ROWTYPE_INSERT);
	ds.updatecontrol = true;
}

// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal(){
    var aData = div_top.exOrg_dept.getData();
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

// 조회
function fn_selectFSP(trId, dsName){
    var inList = "ds_input=ds_input"; // 서버에 전송할 데이터셋 리스트
    var outList = dsName+"=ds_output"; // 서버에서 받아올 데이터셋 리스트
    var args = ""; // fsp args
    var callbackName = "fn_afterSearch"; // callback
    var async = false; // 동기화 여부 - true:동기, false:비동기
    
    fsp_clear();
    
    switch(trId){
        case "search" : // 조회
            fn_createParamDS("ds_input","구분","main","",true);
            fn_createParamDS("ds_input","시작일자",div_top.cp_sDate.getData()[0],"",false);
            fn_createParamDS("ds_input","종료일자",div_top.cp_sDate.getData()[1],"",false);
            fn_createParamDS("ds_input","보험사코드",div_top.cmb_insu.value,"",false);
            fn_createParamDS("ds_input","계약자명",comSys.transNullToEmpty(div_top.edt_ctrName.value),"",false);
            fn_createParamDS("ds_input","상품명",comSys.transNullToEmpty(div_top.edt_itemName.value),"",false);
            fn_createParamDS("ds_input","점포코드",fn_ogranLastVal(),"",false);
            fn_createParamDS("ds_input","사원코드",comSys.transNullToEmpty(div_top.edt_empCode.value),"",false);
            fn_createParamDS("ds_input","보험사구분","","",false);
            
            fsp_addSearch("contract:ContractItemCompareF_S",false);
            break;
        default :
            return;
    } // End of switch
	
	// connect the server 
	fsp_callService(
		""
		,""
		,inList // inDs
		,outList  // outDs
		,args // args 
		,callbackName // callback
		,true
		,false
		,async // 동기/비동기 여부
		,trId // callback 구분
	);
}

// 엑셀다운로드
function fn_excelDown(jeName, gridNam) {
	//ExportItem 삭제 방법1
	var exportObject = new ExportObject();
    var nCnt = exportObject.clear();

    //trace("gridNam ==>"+gridNam.getCurFormatString());
	exportObject.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName + ".xlsx";
	
	exportObject.activepagename = sheetName;	
	exportObject.exportfilename = fileName;
	exportObject.exportopenmode = "overwrite";
	
	var ret = exportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName+"!A1", "allband");
	//ExportObject.addExportItem(ExportItemTypes.GRID, gridNam, sheetName + "!A1", "allband", "allrecord", "suppress", "none", "background", "font", "both");
	
	exportObject.exporteventtype = "itemrecord";
	exportObject.exportuitype = "exportprogress";
	exportObject.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	exportObject.export();
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

// 팝업열기
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo){
    var service = "Contract"; // 호출할 폼의 상대경로
    var formName = ""; // 팝업화면
    var popupParam = {popupId:""}; // 팝업 파라미터 
    var pOption = "modeless=true";
		 
    switch(obj.name){
        case "btn_fndsawon" : // 사원 찾가 - 검색조건
            popupParam.popupId = "fndsawon";
            service = "Insaorg";
            formName = "SawonList_p01";
            break;
        case "btn_addNew" : // 신규
            formName = "popContractItemCompareF";
            popupParam.popupId = "itemAdd";
            popupParam.popMode = "i";
            popupParam.popCallback = "fn_popCallback";
            break;
        case "btn_update" : // 수정
            formName = "popContractItemCompareF";
            popupParam.popupId = "itemUpdate";
            popupParam.popMode = "u";
            popupParam.popAddDate = ds_list.getColumn(ds_list.rowposition,"신청년월");
            popupParam.popAddIdx = ds_list.getColumn(ds_list.rowposition,"신청년월일련번호");
            popupParam.popCallback = "fn_popCallback";
            break;
        default : return;
    } // End of switch
    
    var rtn = comSys.openPopup(
                    service+"::"+formName+".xfdl"
                    ,popupParam.popupId
                    ,popupParam  
                    ,pOption
              );
              
    // 값이 없는 경우
    if(Base.isEmpty(rtn)) {
        return;
    }

    // 후처리
    switch(popupParam.popupId){
        case "fndsawon" : // 수금사원 찾가 - 검색조건
            div_top.edt_empCode.value = rtn[0]; 
			div_top.edt_empName.value = rtn[1]; 
            break;
    } // End of switch
}

// 상품기교공시 - 링크
function fn_btn_itemInfo_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(obj.name){
        case "btn_itemL" : // 생보
            system.execBrowser("https://pub.insure.or.kr/compareDis/prodCompare/assurance/list.do");
            break;
        default : // 손보
            system.execBrowser("http://kpub.knia.or.kr/popup/disclosurePopup.do");
            break;
	} // End of switch
}

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 수정
function div_main_grd_list_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
    div_main.btn_update.click();
}

// 사원코드 초기화
function div_top_btn_clearEmp_onclick(obj:Button,  e:ClickEventInfo)
{
	div_top.edt_empCode.value = "";
	div_top.edt_empName.value = "";
}

function div_main_btn_addOpt_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_btn_open_popup_onclick(obj,e);
}
