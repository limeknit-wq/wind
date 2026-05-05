/*===============================================================================
 * 0. LIB
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/

var today = Base.date.getDate(); // 오늘
var sday = today.substr(0,6)+"01"; // 당월 01
var lstMonth = Base.date.addMonth(today, -1); // 1개월 전
var lstMonthDay = lstMonth.substring(0, 6) + Base.date.getLastDayOfMonth(lstMonth);	// 1개월 전의 마지막날

// 사원정보 -------------------------------------------------
// 글로벌 데이터셋을 로컬 데이터셋에 넣어준다...====================
ds_gds_UserInfo.copyData(gds_userInfo);

var gv_sawon_level 		= ds_gds_UserInfo.getColumn(0,'권한코드');
var gv_sawon_level_org 	= ds_gds_UserInfo.getColumn(0,'조직권한코드');
var gv_business_code 	= ds_gds_UserInfo.getColumn(0,'사업단');
var gv_business_name 	= ds_gds_UserInfo.getColumn(0,'사업단명');
var gv_bonbu_code		= ds_gds_UserInfo.getColumn(0,'본부');
var gv_bonbu_name		= ds_gds_UserInfo.getColumn(0,'본부명');
// var gv_jisa_code		= ds_gds_UserInfo.getColumn(0,'지사');
// var gv_jisa_name		= ds_gds_UserInfo.getColumn(0,'지사명');
var gv_jijum_code		= ds_gds_UserInfo.getColumn(0,'지점');
var gv_jijum_name		= ds_gds_UserInfo.getColumn(0,'지점명');
var gv_center_code		= ds_gds_UserInfo.getColumn(0,'센터');
var gv_center_name		= ds_gds_UserInfo.getColumn(0,'센터명');
var gv_team_code		= ds_gds_UserInfo.getColumn(0,'팀');
var gv_team_name		= ds_gds_UserInfo.getColumn(0,'팀명');

var gv_EmpCode     		= ds_gds_UserInfo.getColumn(0,'사원코드');
var gv_EmpName    		= ds_gds_UserInfo.getColumn(0,'사원명');

// 검색시 사용할 조직값.
var gv_business_code1= gv_business_code;
var gv_bonbu_code1= gv_bonbu_code;
/*var gv_jisa_code1 = gv_jisa_code;*/
var gv_jijum_code1= gv_jijum_code;
var gv_center_code1 = gv_center_code;
var gv_team_code1 = gv_team_code;
// 사원정보 -------------------------------------------------

// 조직콤보
var strMsgSpace = "    ";
var fv_sCdDept = "";
var fv_deptLevel = 5;
var fv_deptCode  = '0000000000'; // 회사전체..코드

var gPNumberNo = ""; //전역변수:증권번호
var rtnConNum ="";  // 팝업에서 계약코드 받기..

var FV_FSP_ROOT = "12.yoursasset/"; // FSP 루트경로
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/

function form_onload(obj:Form, e:LoadEventInfo)
{
    gfn_loadForm(obj);
    
    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
    
    //공통코드 가져오기
	gfn_comCode([
        {code:"IS22",dsName:"ds_insureKind",selecttype:"",targetObj:null} // 보험종목
		,{code:"IS106",dsName:"ds_goods_gbn",selecttype:"",targetObj:null} // 보험종목(상세)
        ,{code:"IS139",dsName:"ds_IS139",selecttype:"A", targetObj:null} // 계약상태
        ,{code:"IS139_1",dsName:"ds_IS139_1",selecttype:"", targetObj:null} // 계약상태 - 상세
        
	]);
	
	//공통코드 생손보 추가 적용가능하게...
    var param_STR_RELATION
    //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
    div_search.cmb_insuCode.value = ""; // 보험사코드, 기본값 = 전체
   // div_search.rdo_conType.value = ""; // 계약상태, 기본값 = 전체
    div_search.cmb_status.value = ""; // 수납상태, 기본값 = 전체
    
    // 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.Button00.visible = false; // 엑셀2 버튼 숨김 처리
		div_search.Button03.visible = false; // CSV   버튼 숨김 처리
	} // End of if
    
    if(gv_sawon_level_org == '99'){
       div_search.edt_collectFP_cd.value = gv_EmpCode;
       div_search.edt_collectFP_nm.value = gv_EmpName;
       
       div_search.btn_collectFP.visible = false;
       div_search.btn_collectFP_clear.visible = false;
       div_search.btn_recruitFP.visible = false;
       div_search.btn_recruitFP_clear.visible = false;
    }
    
    fn_treeSearch("init");
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_treeSearch(gbn){
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	if (Base.isEmpty(sCd_Dept) || sCd_Dept == gv_DeptCode || gbn == "init"){ 
		
		// 00:회사, 01:사업단, 02:본부, 03: , 04:지점, 05:센터, 06:팀, 99:FP
		switch(gv_orgAuthCode){
			case "00":
				sCd_Dept = Base.isEmpty(sCd_Dept) ? gv_DeptCode : sCd_Dept; // 선택이 없으면 기본 회사전체코드 넣어주기.
				break;
			case "01":
				sCd_Dept = comSys.getUserInfo("사업단");
				break;
			case "02":
				sCd_Dept = comSys.getUserInfo("본부");
				break;
			case "04":
				sCd_Dept = comSys.getUserInfo("지점");
				break;
			case "05":
				sCd_Dept = comSys.getUserInfo("센터");
				break;
			case "06":
				sCd_Dept = comSys.getUserInfo("팀");
				break;
			default:
				sCd_Dept = orgCode; // 직상점포
		}
	}
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn",chk_tree.value);
	
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,"tree"
	);
}

 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"점포코드"));
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드"));
		
		if(ds_input.rowcount == 0) ds_input.addRow();
		 ds_input.setColumn(0,"점포코드",dept0);
		ds_input.setColumn(0,"수금사원코드",noEmp);
		
		fn_dataSearch();
	}
}

/**
 * 조회
*/
function fn_search(){
    var orgCode		= fn_ogranLastVal(); // 점포코드    
    var sdate		= div_search.cp_periodConDate.getData(); // 계약일자
    var empCode		= comSys.transNullToEmpty(div_search.edt_collectFP_cd.value); // 수금사원코드
    var empCode2 	= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); // 모집사원코드
    var insuCode 	= comSys.transNullToEmpty(div_search.cbo_insure.value); // 보험사코드
    var conState 	= comSys.transNullToEmpty(div_search.cmb_status.value); // 계약상태
    var conSState 	= comSys.transNullToEmpty(div_search.cmb_sstatus.value); // 계약상태
    var conType 	= comSys.transNullToEmpty(div_search.rdo_conType.value); // 계약구분
    var fnd 		= comSys.transNullToEmpty(div_search.cmb_fnd.value); // 조회구분
    var find 		= comSys.transNullToEmpty(div_search.edt_find.value); // 조회값

    // 로그인권한이 FC인 경우
    if(gv_sawon_level_org == '99'){
       empCode = gv_EmpCode;
    }
	
	if(ds_input.rowcount == 0) ds_input.addRow();
	
    ds_input.setColumn(0,"점포코드",orgCode);
    ds_input.setColumn(0,"수금사원코드",empCode);
 
    
    //ds_ContractList.firefirstcount = 1000;
    //ds_ContractList.firenextcount = 5000;
    
	fn_dataSearch();
}

/**
 * 조회
*/
function fn_dataSearch(){   
    var sdate		= div_search.cp_periodConDate.getData(); // 계약일자
    var empCode2 	= comSys.transNullToEmpty(div_search.edt_recruitFP_cd.value); // 모집사원코드
    var insuCode 	= comSys.transNullToEmpty(div_search.cbo_insure.value); // 보험사코드
    var conState 	= comSys.transNullToEmpty(div_search.cmb_status.value); // 계약상태
    var conSState 	= comSys.transNullToEmpty(div_search.cmb_sstatus.value); // 계약상태
    var conType 	= comSys.transNullToEmpty(div_search.rdo_conType.value); // 계약구분
    var fnd 		= comSys.transNullToEmpty(div_search.cmb_fnd.value); // 조회구분
    var find 		= comSys.transNullToEmpty(div_search.edt_find.value); // 조회값

    // 로그인권한이 FC인 경우
    if(gv_sawon_level_org == '99'){
       empCode = gv_EmpCode;
    }
   
    
    ds_input.setColumn(0,"시작일자",sdate[0]);
    ds_input.setColumn(0,"종료일자",sdate[1]);
    ds_input.setColumn(0,"모집사원코드",empCode2);
    ds_input.setColumn(0,"보험사코드",insuCode);
    ds_input.setColumn(0,"계약상태",conState);
    ds_input.setColumn(0,"수납상태",conSState);
    ds_input.setColumn(0,"계약구분",conType);
    ds_input.setColumn(0,"조회구분",fnd);
    ds_input.setColumn(0,"조회값",find);
    
    //ds_ContractList.firefirstcount = 1000;
    //ds_ContractList.firenextcount = 5000;
    
    fsp_clear();
	// fsp_addSearch(FV_FSP_ROOT+"contract:ContracDataListF_sa_s",false);
	fsp_addSearch("contract:ContracDataListF_GA_s",false);
	
	// 서버 호출 
    fsp_callService(
        "" // actionName
        , "" // cmdName
        , "ds_input=ds_input" // inDs
        , "ds_ContractList=ds_output" // outDs
        , "" // args
        , "fn_afterSearch" // callback
        , false // isErrorNotCall 
        , false // isNotShow 
        , false // isSync 
        , "s" // trId
    );
}

/**
 * 엑셀다운로드
*/
function fn_excel(){
    /*
    if (ds_ContractList.rowcount > 50000 ){
	   gfn_excel_down_csv("계약리스트("+today+")",ds_ContractList);
	   
	} else {
	  gfn_excel_down_form("계약리스트("+today+")",Grid00);
	}
	*/
	
    if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){
        return;
	} 
    
    comSys.exportExcel2(Grid00, "","계약리스트("+today+")",false);   
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, trId) {
    if(ErrorCode < 0){
        alert(ErrorMsg);
        // comSys.showMsg("E0002", "W", null);
        return;
    } // End of if
    
    div_search.sta_gridListCnt.text = comSys.getGridRowCntText(ds_ContractList); 
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 콤보에서 선택된 조직 맨 마지막값가져오기.
*/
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


/**
 * 사원찾기 팝업 호출
*/
function fn_openSawonList(){
	var oArgs = "";
	var sOption = "resizable=true";//,autosize=false,width=1200,height=900";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs,sOption);

	if(Base.isEmpty(rtn)) {
		return null;
	}
	
	return rtn;
}

/**
 * 계약상세 팝업
*/
function fn_openPopConDe(){
    var ds = ds_ContractList;
    var row = ds.rowposition;
    
    var oArgs = {
       // pv_conCode : comSys.transNullToEmpty(ds.getColumn(row,"계약코드"))  // 계약코드
        pv_conNo : comSys.transNullToEmpty(ds.getColumn(row,"증권번호")) // 증권번호
        ,pv_insuCode : comSys.transNullToEmpty(ds.getColumn(row,"보험사코드")) // 보험사코드
    };
    
	var rtn = comSys.openPopup("Contract::ContractDataListF_p01.xfdl", "ContractDataListF_p01", oArgs);
	
	if(Base.isEmpty(rtn)){
        return;
	}
}

/* 화면사이즈구하기 - Script::Script_ExtCommonAPI_Resolution.xfdl 참조 */
function fn_getScreenCenterXY(nWidth, nHeight) 
{
	var nMarginX = 0;
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory);
	
	if (nMoniterIndex > 1) 
	{
		var strMarginRes = system.getScreenResolution(nMoniterIndex - 1);
		nMarginX = new Number(strMarginRes.split(" ")[0]);
	}

	var strScreenRes = system.getScreenResolution(nMoniterIndex);
	var arrRes 		 = strScreenRes.split(" ");

	var nScreenX 	 = new Number(arrRes[0]);
	var nScreenY 	 = new Number(arrRes[1]);
	var nLeft 		 = Math.round((nScreenX - nWidth)  / 2) + nMarginX;
	var nTop 		 = Math.round((nScreenY - nHeight) / 2);

	var arrRtn = new Array(2);
	arrRtn[0]  = nLeft;
	arrRtn[1]  = nTop;

	return arrRtn;
}

/*===============================================================================
* 6.사용자 EVENT 영역
*=============================================================================*/

/*===============================================================================
* 7.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 추가조건 선택 시
function div_search_cmb_fnd_canitemchange(obj:Combo, e:ItemChangeEventInfo)
{
	div_search.edt_find.value = "";
	div_search.edt_find.setFocus();
}

// 추가조건 값 엔터 시 조회
function div_search_edt_find_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13){
        var cmb = div_search.cmb_fnd;
    
        if(cmb.index == 0 || comSys.transNullToEmpty(cmb.value) == ""){
            alert("     검색 조건을 선택하세요 !");
            return false;
        } // End of if
        
        fn_search();
	} // End of if
}

function btn_new_onclick(obj:Button,  e:ClickEventInfo)
{
	cmbFnd.index=0;
	edtFind.value ='';
	edt_EmpCode.value='';
	Radio00.index=-1;
	cmbInsure.index=0;
	Radio01.index=0;
	cb_status.index=0;
	StrDate.value = sday;
    EndDate.value = today;
}

function btn_dwnExcel00_onclick(obj:Button,  e:ClickEventInfo)
{ 
	gfn_excel_down_csv("계약리스트("+today+")",ds_ContractList);
}

// 사원검색 - 수금사원
function div_search_btn_collectFP_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = fn_openSawonList();
	if(Base.isEmpty(rtn)) return;
	// trace(rtn); 
	
	div_search.edt_collectFP_cd.value = rtn[0]; // 사원코드
	div_search.edt_collectFP_nm.value = rtn[1]; // 사원명
}

// 사원검색 - 수금사원 초기화
function div_search_btn_collectFP_clear_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_collectFP_cd.value = "";
	div_search.edt_collectFP_nm.value = "";
}

// 사원검색 - 모집사원
function div_search_btn_recruitFP_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = fn_openSawonList();
	
	
	if(Base.isEmpty(rtn)) return;
    // trace(rtn);
    
    div_search.edt_recruitFP_cd.value = rtn[0]; // 사원코드
	div_search.edt_recruitFP_nm.value = rtn[1]; // 사원명
}

// 사원검색 - 모집사원 초기화
function div_search_btn_recruitFP_clear_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_recruitFP_cd.value = "";
	div_search.edt_recruitFP_nm.value = "";
}

// 계약상세팝업
function Grid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	fn_openPopConDe();
}

/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio02_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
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

//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	//var   today		= Base.date.getDate();				// 오늘날짜
	var fileNm = form.titletext;
	
	if (gv_orgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_ContractList_csv.copyData(ds_ContractList);
			ds_ContractList_csv.updatecontrol = false;
			ds_ContractList_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_ContractList_csv);
			ds_ContractList_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_ContractList);
		}
	}
}

function chk_tree_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch();
}


function div_search_cp_periodConDate_onkeyup(obj:cp_periodCal_btn, e:KeyEventInfo)
{
	
	if(e.keycode <> 13) return;
	div_search.Button03.setFocus();
	fn_search();
}

