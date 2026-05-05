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
var fv_deptLevel = 5;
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

var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
var FV_SIGN_JSP_ROOT = "http://sign.megafn.com/view/jsp/cert"; // 전자서명 JSP 위촉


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

	
	//trace(gv_DeptCode);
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
	       {code:"HU261", dsName:"ds_HU261_s", selecttype:"A",targetObj:div_search.Combo00}
	       , {code:"HU262", dsName:"ds_HU262_s", selecttype:"A",targetObj:div_search.Combo02}
	       , {code:"HU262", dsName:"ds_HU262", targetObj:exGrid00,bindcolumn:"본사_진행상태", edit: "false"}
	       , {code:"HU261", dsName:"ds_HU261", targetObj:exGrid00,bindcolumn:"사업단_진행상태", edit: "false"}
	       , {code:"IS10", dsName:"ds_IS10", targetObj:exGrid00,bindcolumn:"직급코드", edit: "false"}
	       	       
	       //엑셀용
	       ,{code:"IS01", dsName:"ds_IS01", targetObj:exGrid01,bindcolumn:"생보협회_보험사", edit: "false"}
	       ,{code:"IS01", dsName:"ds_IS01_2", targetObj:exGrid01,bindcolumn:"손보협회_보험사", edit: "false"}
	       ,{code:"HU203", dsName:"ds_HU203", targetObj:exGrid01,bindcolumn:"생보협회_자격", edit: "false"}
	       ,{code:"HU203", dsName:"ds_HU203_2", targetObj:exGrid01,bindcolumn:"손보협회_자격", edit: "false"}
	       ,{code:"HU204", dsName:"ds_HU204", targetObj:exGrid01, bindcolumn:"생보협회_경력여부",edit: false}  // 생손보_경력여부
	       ,{code:"HU204", dsName:"ds_HU204_1",targetObj:exGrid01,bindcolumn:"손보협회_경력여부",edit: false}  // 생손보_경력여부
	       {code:"HU262", dsName:"ds_HU262_2", targetObj:exGrid01,bindcolumn:"본사_진행상태", edit: "false"}
	       , {code:"HU261", dsName:"ds_HU263", targetObj:exGrid01,bindcolumn:"사업단_진행상태", edit: "false"}
	       ,{code:"IS10", dsName:"ds_IS10_1", targetObj:exGrid01,bindcolumn:"직급코드", edit: "false"}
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
	
	if(gv_orgAuthCode == '99'){
		div_search.edt_sawon_nm.value = gv_userName;
		div_search.edt_sawon_cd.value = gv_userId;
	}
    // 날짜 변수 셋팅
	//today = Base.date.getDate();												// 오늘날짜 
	//firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	// 컴포넌트 기본 설정
	//div_search.cp_periodCal00.setData([firstDate, today]); 
	
	div_search.Combo00.index=0;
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
	var nSDate		  = div_search.cp_periodCal.getData()[0]; //신청기간시작
	var nEDate		  = div_search.cp_periodCal.getData()[1]; //신청기간종료
	var nSState		  = div_search.Combo00.value; //사업단진행상태
	var nBState		  = div_search.Combo02.value; //본사진행상태
	var nSState		  = div_search.Combo00.value; //사업단진행상태
	var nBState		  = div_search.Combo02.value; //본사진행상태
	var nSawonCd	  = div_search.edt_sawon_cd.value;
	var bonsaYN	  = div_search.chk_bonsaYN.value;
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow, "직상점포", nDeptCD);
	ds_input.setColumn(nRow, "조회시작일"  , nSDate);
	ds_input.setColumn(nRow, "조회종료일"  , nEDate);
	ds_input.setColumn(nRow, "사업단_진행상태"  , nSState);
	ds_input.setColumn(nRow, "본사_진행상태"  , nBState);
	ds_input.setColumn(nRow, "입사자_사원코드"  , nSawonCd);
	ds_input.setColumn(nRow, "조회구분"  , 'A');
	ds_input.setColumn(nRow, "조회일자구분"  , 'B');
	ds_input.setColumn(nRow, "본사승인제외여부"  , bonsaYN);
    
	ds_list.enableevent=false;
	ds_list.clearData()
	ds_list.enableevent=true; 
  
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:FpNewMember_s", false);
	fsp_addSearch("10.metlife/insaorg:FpNewMember_static_2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		+" ds_static=ds_output_static" // 통계  
		//,""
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


/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["조직이동 저장"]); 
        fnc_getList();
    }
}

/**
 * 저장 콜백  - 문자발송
 */
function fn_afterSaveSendSMS(ErrorCode, ErrorMsg) {
    if(ErrorCode != 0 ){
        comSys.showMsg("E0002","E",["저장"]); 
        return;
    }
    
    comSys.showMsg("문자발송이 완료되었습니다.","I",""); 
    fn_search();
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
    
   
   if(sDeptCd == "") {
		sDeptCd = gv_DeptQueryCode;
	}
   return sDeptCd;
 }
 



 /**
 * 변경전 팀원 조회
 */
function fn_GetOrgDept(sCdDept){

	var sJobres = comSys.transNullToEmpty(div_search.cbo_jobres.value);;
	var sRetire = comSys.transNullToEmpty(div_search.cbo_retire.value);;
	var sDate = div_search.cp_monthCal00.getData();
	
	ds_input00.setColumn(0,"CD_DEPT",sCdDept);
	ds_input00.setColumn(0,"CD_JOBRES",sJobres);
	ds_input00.setColumn(0,"YN_RETIRE",sRetire);
   	ds_input00.setColumn(0,"업적년월",sDate);
   	
    fsp_clear();
	fsp_addSearch("insaorg:OrgMove_emp_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input00"	// inDs
		,"ds_list=ds_output"	// outDs
		,""//"CD_DEPT="+sCdDept+" CD_JOBRES="+sJobres+" YN_RETIRE="+sRetire
		,"fn_afterSearch" // 데이터셋 후처리..
		,true
	);     
}

 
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

/**
 * 전자서명관련 문자보내기
*/
function fn_sendSMS(gbn){
    if(!comSys.showMsg("문자를 발송하시겠습니까?","Q","")){
        return;
    } // End of if
    
    ds_input_sms.clearData();
    ds_input_sms.addRow();
    ds_input_sms.setColumn(0,"신청일자",ds_list.getColumn(ds_list.rowposition,"신청일자"));
    ds_input_sms.setColumn(0,"일련번호",ds_list.getColumn(ds_list.rowposition,"일련번호"));
        
    switch(gbn){
        case "전자서명" : 
            ds_input_sms.setColumn(0,"발송구분","전자서명");
            break;
        case "필수첨부파일" : 
            ds_input_sms.setColumn(0,"발송구분","필수첨부파일");
            break;
        default :
            trace("error");
            return;
    } // End of switch
    
    fsp_clear();
    fsp_addSave(
          "insaorg:certSignSMS_i"	// insert
        , ""	// update
        , "" // delete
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
        ,"ds_input=ds_input_sms:U" 	// inDs
        ,""	// outDs
        ,""	// args 
        ,"fn_afterSaveSendSMS"
        ,false
    );	
}

/**
 * 계약서파일 직접생성
 * @param orgCode 사업단코드
 * @param empCode 사원코드
*/
function fn_createFile(orgCode,empCode){
    var p = new Array();
    
    if(comSys.transNullToEmpty(empCode) == "" || comSys.transNullToEmpty(orgCode) == ""){
        trace("fn error");
        return;
    } // End of if
    
    // 파라미터 정보
	p.push("empCode="+empCode);
	p.push("orgCode="+orgCode);

	// system.execBrowser(FV_SIGN_JSP_ROOT+"/cert_dti_view_direact.jsp?"+p.join("&"));
	gfn_execEX_Web(FV_SIGN_JSP_ROOT+"/cert_dti_view_direact.jsp?"+p.join("&"));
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

function fn_save()
{
   
     if(comSys.showMsg( "변경된 내용을 저장하시겠습니까?","Q")){
     // if(!comSys.isDsUpdateChk(ds_list))
      // {
      //   comSys.showMsg("I0010","I");
      //   return;
      // }
      // else {
		    
		    // P_사원점포변경이력(#GBN#,#사원코드#,#직상점포#,#최종조직변경일#,#gds_userInfo.NO_EMP#)
		   // 사원코드, 이동할조직, 
		    fsp_clear();
			fsp_addSave(
				  ""	// insert
				, "insaorg:OrgMove_master_i"	// update
				, "" // delete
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
				,"ds_input=ds_master:U" 	// inDs
				,""	// outDs
				,"GBN=J"	// args 
				,"fn_afterSave"
				,false
			);		
	  
  }
}

function fn_save_detail()  // 신청상세 저장...
{
   
		    // P_사원점포변경이력(#GBN#,#사원코드#,#직상점포#,#최종조직변경일#,#등록사원코드#)
		    fsp_clear();
			fsp_addSave(
				  ""	// insert
				, ""  //"insaorg:OrgMove_master_i"	// update  OrgMove_i
				, "insaorg:OrgMove_master_d" // delete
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
				,"ds_input=ds_list:U" 	// inDs
				,""	// outDs
				,"GBN=D"	// ar"gs 
				,"fn_afterSave_detail"
				,false
			);		
	    
    
}
/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        fn_save_detail();  
    }
}
function fn_afterSave_detail(ErrorCode, ErrorMsg) 
{
 
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["조직이동 저장"]); 
        fn_search();
            
    }
}
 
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
  
     if(ds_list.rowcount == 0) return;
	   ds_list.enableevent = false;
	   ds_list.deleteRow(ds_list.rowposition);
	   ds_list.enableevent = true;
  /*
	 for (var i=0; i<ds_list.getRowCount(); i++) { // 선택된건만 처리하기..    
	        ds_list.setColumn(i, "선택", "0");
            ds_list.setColumn(i, "변경조직명", "");      	 
		    ds_list.setColumn(i, "직상점포", "");		    
	  }
	  */
}
 
function ds_master_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
      var sConfirm = ds_master.getColumn(ds_master.rowposition,"지사장승인여부");
      if (sConfirm == 'T') btn_01.enable=false;
      else btn_01.enable=true;
      
	  fnc_getList();
}
 

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
   }
}

// 신규후보자 등록창 및 수정/상세내용보는 창...//////////////////////////////////////////////
function openNewMemberPop(vSNum) {  // 일련번호...를 넘겨서, 신규여부 판단.
    // 
	var oArgs = {pv_vSNum:vSNum};
	
	var rtn = comSys.openPopup("Insaorg::FpNewMember_p01.xfdl", "FpNewMember_p01", oArgs);
	
	if (Base.isEmpty(rtn)){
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
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
			div_search.edt_sawon_cd.value = rtn[0];
			div_search.edt_sawon_nm.value = rtn[1];
		}
     
    } else {
// 		nDataset.setColumn(0, nSawonCD, "");
// 		nDataset.setColumn(0, nSawonNM, "");
		div_search.edt_sawon_cd.value = "";
		div_search.edt_sawon_nm.value = "";
		
    }
}
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "입사자_사원코드", "사원명");
}

function fn_schDocu()
{
	// 위촉서류찾기
	var oArgs = {pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드") , pv_sState: ds_list.getColumn(ds_list.rowposition, "사업단_진행상태")};
	var rtn;

	rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_p01.xfdl", "FpNewDocumentPop_p01", oArgs);

	if(!Base.isEmpty(rtn)) {
		fn_search();
	}
	
// 	if(rtn == 0) { //성공		
// 		ds_list.setColumn(cRow, "발행여부", "T");
// 		fn_afterPrint();//발행여부 저장
// 	} else {
// 		ds_list.setColumn(cRow, "발행여부", "F");
// 	}
}
 
/**
* 셀클릭
*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if(tooltip == "위촉서류") {
		
		fn_schDocu();
		
	}
	
	/* 2022-07-20 임시주석처리 */
	/* 2022-07-27 활성화 */
	
// 	if (tooltip == "계약서발행"){
// 		
// 		var oArgs = { pv_sEmpCd: ds_list.getColumn(ds_list.rowposition, "사원코드") 
// 					 ,popJrfName:""
// 					 ,popArgs:""
// 					 ,popTitle:"위촉계약서 출력"
// 					 ,popDataList:null
// 					 ,popCnt:0 //여러건 출력아니면 : 0
// 					};
// 		var rtn;
// 		
// 		rtn = comSys.openPopup("Insaorg::FpNewDocumentPop_p02.xfdl", "FpNewDocumentPop_p02", oArgs);
// 		
// 	}


	// 전자서명관련 문자보내기
	if(tooltip == "전자서명" || tooltip == "필수첨부파일") {
		fn_sendSMS(tooltip);
	}
	
	if(tooltip == "계약서생성") {
		var ds = this[obj.binddataset];
		
		if(comSys.transNullToEmpty(ds.getColumn(e.row,"전자서명_완료여부")) != "Y"){
            comSys.showMsg("전자서명완료대상자만 가능합니다.","E","");
            return;
        } // End of if
		
		// 지점권한 이상만 생성가능
		if(!(
            FV_EMP_ORG_LEVEL == "00"
            || FV_EMP_ORG_LEVEL == "01"
            || FV_EMP_ORG_LEVEL == "02"
            || FV_EMP_ORG_LEVEL == "03"
            || FV_EMP_ORG_LEVEL == "04"
        )){
            comSys.showMsg("권한이 없습니다.","E","");
            return;
        } // End of if
        
        comSys.showMsg("파일이 자동생성 되지 않은 경우 사용하시기바랍니다.\n(기존파일 존재여부와 상관없이 파일은 생성됩니다.)","I","");
        
		fn_createFile(ds.getColumn(e.row,"사업단"),ds.getColumn(e.row,"사원코드"));
	} // End of if
}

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
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}

}
