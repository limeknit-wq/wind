/********************************************************************************
 * Name			: OrgRegPgm.xfdl
 * Title		: 조직등록 관리 
 * Desc			: 조직등록, 이동.
 * 작성자		: IC,KIM
 * 작성일		: 2016.1.18
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = '0000000000'; // 회사전체..코드


//==== 행 추가 수정시 제어하기 위한 변수
var bMainUpdate = false; 
var bDetailUpdate = false;

// 조직변수 1~10개 생성...   
var fv_deptCode01 = '';
var fv_deptCode02 = '';
var fv_deptCode03 = '';
var fv_deptCode04 = '';
var fv_deptCode05 = '';
var fv_deptCode06 = '';
var fv_deptCode07 = '';
var fv_deptCode08 = '';
var fv_deptCode09 = '';
var fv_deptCode10 = '';
  
  // 로그인 사원정보 가져오기
var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
var fv_NM_SAWONGBN 			= gds_userInfo.getColumn(0,"사원구분");
var fv_OrgAuthCode 			= gv_orgAuthCode;//권한코드
var fv_CD_RESPONSIBILITIES	= gds_userInfo.getColumn(0,"CD_AUTHORITY");
var fv_CD_RANK				= gds_userInfo.getColumn(0,"직책코드");
var fv_retirement			= gds_userInfo.getColumn(0,"퇴직여부");
var fv_retirement2			= gds_userInfo.getColumn(0,"재직여부");
var fv_retirement3			= gds_userInfo.getColumn(0,"재직구분명");
var fv_associationYN		= gds_userInfo.getColumn(0,"협회등록상태_현재일자기준NO");
// fv_OrgAuthCode == FP = 99, OM = 05, 본사 = 00
// fv_CD_RESPONSIBILITIES == 임원 = 00001, OM = 00024, admin = 00002
//var programID = gds_openMenu.getColumn(gds_openMenu.rowposition, "CD_PROGRAM");
var programID = parent.pv_menuId;
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");

var gv_IsGridCheckAll = 0; // 그리드 전체 체크

var gv_fspGroup = "10.metlife/"
var gv_fspName = "insaorg:FpNewMember_executives"

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);

	trace(gv_DeptCode);
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal.setData([thisMonthFirstDate, today]);
	
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	 
	//공통코드 설정
	var param = [
	       {code:"HU202", dsName:"ds_HU202", inCd:["100","101","102"], selecttype:"A",targetObj:div_search.Combo00}
	       ,{code:"HU224", dsName:"ds_HU224", selecttype:"A",targetObj:div_search.Combo02}
	       ,{code:"HU224", dsName:"ds_HU224_1", targetObj:exGrid00,bindcolumn:"승인상태", edit: "false"}
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_fndsawon.enable = true;
        div_search.btn_initSawon.enable = true;
        div_search.edt_sawon_nm.enable = true;
        
	}else{
        div_search.btn_fndsawon.enable = false;
        div_search.btn_initSawon.enable = false;
        div_search.edt_sawon_nm.enable = false;
	}
	
	//div_search.Combo00.index = 0; //재직구분 -전체- 설정
	fn_search();
	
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
 * 사용자정보 조회
 */ 
function fn_search()
{  
   	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드 
	 
	var nSDate		= div_search.cp_periodCal.getData()[0]; //신청기간시작
	var nEDate		= div_search.cp_periodCal.getData()[1]; //신청기간종료
	var Tenure		= comSys.transNullToEmpty(div_search.Combo00.value);
	var Approval	= comSys.transNullToEmpty(div_search.Combo02.value);
	var sawonCD		= comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
	var sChk		= comSys.transNullToEmpty(div_search.CheckBox00.value);
	
	//trace(sawonCD);
	ds_input.setColumn(0, "직상점포코드"	,	nDeptCD);
	ds_input.setColumn(0, "조회시작일"		,	nSDate);
	ds_input.setColumn(0, "조회종료일"		,	nEDate);
	ds_input.setColumn(0, "재직구분"		,	Tenure);
	ds_input.setColumn(0, "승인상태"		,	Approval);
	ds_input.setColumn(0, "입사자_사원코드"	,	sawonCD);
	ds_input.setColumn(0, "본사승인제외여부"	,	sChk);

	ds_list.enableevent=false;
	ds_list.clearData();
	ds_list.enableevent=true; 
  
	fsp_clear();
	fsp_addSearch(gv_fspGroup+gv_fspName+"_s", false);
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

 

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	//grd_tree.setTreeStatus(0,true);
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	ds_list.rowposition = -1;
}


// /**
//  * 저장 콜백  
//  */
// function fn_afterSave(ErrorCode, ErrorMsg) 
// {
//     if(ErrorCode <> 0) {
//         comSys.showMsg("E0002","E",["저장"]); 
//     } else {
//         comSys.showMsg("I0004","I",["조직이동 저장"]); 
//         fnc_getList();
//     }
// }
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


	if(sDeptCd == "") {
		sDeptCd = gv_DeptQueryCode;
	}
		return sDeptCd;
}

// /**
// * 변경전 팀원 조회
// */
// function fn_GetOrgDept(sCdDept){
// 
// 	var sJobres = comSys.transNullToEmpty(div_search.cbo_jobres.value);;
// 	var sRetire = comSys.transNullToEmpty(div_search.cbo_retire.value);;
// 	var sDate = div_search.cp_monthCal00.getData();
// 	
// 	ds_input00.setColumn(0,"CD_DEPT",sCdDept);
// 	ds_input00.setColumn(0,"CD_JOBRES",sJobres);
// 	ds_input00.setColumn(0,"YN_RETIRE",sRetire);
//    	ds_input00.setColumn(0,"업적년월",sDate);
//    	
//     fsp_clear();
// 	fsp_addSearch("insaorg:OrgMove_emp_s", false);
// 	// connect the server 
// 	fsp_callService(
// 		""
// 		,""
// 		,"ds_input=ds_input00"	// inDs
// 		,"ds_list=ds_output"	// outDs
// 		,""//"CD_DEPT="+sCdDept+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
// 		,"fn_afterSearch" // 데이터셋 후처리..
// 		,true
// 	);     
// }

 
/**
* 전체 체크
*/
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
	
	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
	
	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);

	dsObj.enableevent = false;
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
	}
	
	if(e.col == 0 && gv_IsGridCheckAll==0){
		for (var i=0; i<dsObj.getRowCount(); i++) {
		dsObj.setColumn(i, "선택", "0");
		}
	}
	
	if(e.col == 0 && gv_IsGridCheckAll == 1){
		for (var i=0; i<dsObj.getRowCount(); i++) {
				dsObj.setColumn(i, "선택", "1");
		}
	}
		
	dsObj.enableevent = true;
		
		
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


 /**
 * 조직명 선택시 변경전 팀원 조회
 */
 
 function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  //fnc_getList();
}

function fnc_getList(){
    var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
    if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
	var sSEQ = ds_master.getColumn(ds_master.rowposition, "신청일련번호");  // GET 조직코드 
	//var sDate   = ds_master.getColumn(ds_master.rowposition, "신청년월");  //  
	//var sEmpNo  = ds_master.getColumn(ds_master.rowposition, "등록사원코드");  //
	//trace(sLvl);
	  
	 
    fsp_clear();
	fsp_addSearch("insaorg:OrgMove_master_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"GBN=S 신청일련번호="+sSEQ +" 점포코드="+sCd_Dept  //+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
		,"fn_afterSearch" // 데이터셋 후처리..
		,true
	);     
    
	
	
}


function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	if (e.col == 0) {
		gf_SetGridCheckAll(obj, e);
	}
} 

// // // // // function fn_save()
// // // // // {
// // // // // 	if(!comSys.isDsUpdateChk(ds_list))
// // // // // 	{
// // // // // 		comSys.showMsg("I0010","I");
// // // // // 		return;
// // // // // 	}
// // // // // 	
// // // // // 	if(comSys.showMsg( "변경된 내용을 저장하시겠습니까?","Q")){
// // // // // 		
// // // // // 		fsp_clear();
// // // // // 		fsp_addSave(
// // // // // 			""	// insert
// // // // // 			, gv_fspGroup+gv_fspName+"_state_u"	// update
// // // // // 			, "" // delete
// // // // // 			, ""	// flag column 명
// // // // // 			, ""	// key sql id
// // // // // 			, 0	// key 증가 값
// // // // // 			, "" 
// // // // // 			, 0 
// // // // // 			, "N"	// 실행타입 //프로시저는 N:normal
// // // // // 		);
// // // // // 		// 서버 호출 
// // // // // 		fsp_callService(
// // // // // 			""
// // // // // 			,""
// // // // // 			,"ds_input=ds_list:U" 	// inDs
// // // // // 			,""	// outDs
// // // // // 			,""	// args 
// // // // // 			,"fn_afterSave"
// // // // // 			,false
// // // // // 		);		
// // // // // 		
// // // // // 	}
// // // // // }
// // // // // 
// // // // // /**
// // // // //  * 저장 콜백  
// // // // //  */
// // // // // function fn_afterSave(ErrorCode, ErrorMsg) 
// // // // // {
// // // // //  
// // // // //     if(ErrorCode <> 0 )
// // // // //     {
// // // // //         comSys.showMsg("E0002","E",["저장"]); 
// // // // //     }
// // // // //     else
// // // // //     {
// // // // //         fn_search(); 
// // // // //     }
// // // // // }
 
function fn_excel(obj:Button,  e:ClickEventInfo)
{	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

// 신규후보자 등록창 및 수정/상세내용보는 창...//////////////////////////////////////////////
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
    
	var oArgs = {pv_vSNum:vSNum};
	
	var rtn = comSys.openPopup("Insaorg::FpNewMember_p01_executives.xfdl", "FpNewMember_p01_executives", oArgs);
	
	if (Base.isEmpty(rtn)){
		fn_search();
	}
// 	if(comSys.transNullToEmpty(rtn) != "") { //성공		
// 		fn_search();
// 	}
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var vSNum	= '0'; // 신규추가...
		    
	openNewMemberPop(vSNum);
}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var vSNum	=  ds_list.getColumn(e.row, "일련번호");  // 기존자료 호출..
	
	openNewMemberPop(vSNum); 
    
}
//////////////////////////////////////////////////////////////////////////////////////////////

function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "입사자_사원코드", "사원명");
}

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

function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "입사자_사원코드", "사원명");
}

//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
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

 
// /**
// * 셀클릭
// */
// function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
// {
// 	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
// 	
// 	if(tooltip == "위촉서류") {
// 		fn_schDocu();
// 	}
//   
// }
// 
// function fn_schDocu()
// {
// 	// 입사서류찾기
// 	var oArgs = {	pv_sEmpCd:ds_list.getColumn(ds_list.rowposition, "사원코드")
// 					, pv_sScreenGbn:"임직원등록및승인"
// 				};
// 	var rtn;
// 	rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_executives_p01.xfdl", "FpNewDocumentPop_executives_p01", oArgs);
// 
// 	if(!Base.isEmpty(rtn)) {
// 		//fn_search();
// 	}
// 
// }
