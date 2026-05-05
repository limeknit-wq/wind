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
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 
 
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
  
  var jijumName = gds_userInfo.getColumn(0,"지점명");
  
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

	 
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
  
    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜 
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	// 컴포넌트 기본 설정
	div_search.cp_periodCal_btn00.setData([firstDate, today]); 
	
	//로그인 접속 권한에 따른 Mentee, Mentor, MP 가 보는 Grid view 처리
	if(gds_userInfo.getColumn(0,"권한코드")=="00025"){				//Mentee
		exGrid00.setFormatColProperty(3, "size", 0);				//Mentor FP 항목 제거
		exGrid00.setFormatColProperty(4, "size", 0);				//Mentee FP 항목 제거
	} else if(gds_userInfo.getColumn(0,"권한코드")=="00023"){		//Mentor
		newRegBtn.visible = false;									//멘토 신규신청 제어
		exGrid00.setFormatColProperty(3, "size", 0);				//Mentor FP 항목 제거
	} else if(gds_userInfo.getColumn(0,"권한코드")=="00002"){		//ADMIN
	
	} else if(gds_userInfo.getColumn(0,"권한코드")!="00025" 		//Mentee, Mentor, ADMIN 이 아닌 경우 신청
				&& gds_userInfo.getColumn(0,"권한코드")!="00023"
				&& gds_userInfo.getColumn(0,"권한코드")!="00002"
				){
		newRegBtn.visible = false;									//Mentee,ADMIN 이외에 신규신청 제어
	}
	
	//접속 로그인 정보로 검색정보(사원) 기본설정
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"사원코드",gds_userInfo.getColumn(0,"사원코드"));
	ds_input.setColumn(0,"사원명",gds_userInfo.getColumn(0,"사원명"));
	

	//fn_search();
	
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
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var nSDate	= div_search.cp_periodCal_btn00.getData()[0];
	var nEDate	= div_search.cp_periodCal_btn00.getData()[1];
	
	ds_input.setColumn(0,"사원코드",div_search.edt_sawon_cd.value);
	ds_input.setColumn(0,"사원명",div_search.edt_sawon_nm.value);
	ds_input.setColumn(0,"점포코드",sCd_Dept);
	ds_input.setColumn(0,"신청시작일자",nSDate);
	ds_input.setColumn(0,"신청종료일자",nEDate);
	ds_input.setColumn(0,"권한코드",gds_userInfo.getColumn(0,"권한코드"));

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:JointWorkMag_01_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"			// inDs
		, "ds_list=ds_output"			// outDs
		, ""// args
		, "fn_afterSearch"
		, true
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
	 sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
// 초기화..
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	 for (var i=0; i<ds_list.getRowCount(); i++) { // 선택된건만 처리하기..    
	        ds_list.setColumn(i, "선택", "0");
            ds_list.setColumn(i, "변경조직명", "");      	 
		    ds_list.setColumn(i, "직상점포", "");		    
	  }
}
  
function ds_master_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
      var sConfirm = ds_master.getColumn(ds_master.rowposition,"지사장승인여부");
      if (sConfirm == 'T') btn_01.enable=false;
      else btn_01.enable=true;
      
	  fnc_getList();
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_list.rowcount == 0) return;
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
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
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}

// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

// 사원찾기 / 초기화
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
			nDataset.setColumn(nRow, "점포코드",		rtn[2]);
			nDataset.setColumn(nRow, "사원코드",		rtn[0]);
			nDataset.setColumn(nRow, "사원명",			rtn[1]);			
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

//신규신청 팝업창
function newRegBtn_onclick(obj:Button,  e:ClickEventInfo)
{
	//팝업창에 보낼 정보 조회(Mentee FP, Mentor FP)
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:JointWorkMag_02_s", false);

	// connect the server 
	fsp_callService(
		""
		, ""
		, ""			// inDs
		, "ds_newReg=ds_output"			// outDs
		, "사원코드="+gds_userInfo.getColumn(0,"사원코드")// args
		, "fn_newRegOpenPop"
		, true
	);
	
}

//수정 팝업창
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var cRow = ds_list.rowposition;
	var oArgs = {
		pv_serialNum	: comSys.transNullToEmpty(ds_list.getColumn(cRow,"일련번호"))
		,pv_menteeName	: comSys.transNullToEmpty(ds_list.getColumn(cRow,"멘티사원명"))
		,pv_mentorName	: comSys.transNullToEmpty(ds_list.getColumn(cRow,"멘토명"))
		,pv_jijumName	: comSys.transNullToEmpty(jijumName)
	
	};
	var rtn = comSys.openPopup("Insaorg::JointWorkMag_p02.xfdl", "JointWorkMag_p02", oArgs);
	
	fn_search();
}

//신규신청 팝업창 이동
function fn_newRegOpenPop()
{
	var cRow = ds_newReg.rowposition;
	var oArgs = {
		pv_authCode		: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"권한코드"))
		,pv_authName	: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"권한명"))
		,pv_menteeCode	: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"멘티사원코드"))
		,pv_menteeName	: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"멘티사원명"))
		,pv_mentorCode	: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"멘토사원코드"))
		,pv_mentorName	: comSys.transNullToEmpty(ds_newReg.getColumn(cRow,"멘토사원명"))
		,pv_jijumName	: comSys.transNullToEmpty(jijumName)
	};
	
	var rtn = comSys.openPopup("Insaorg::JointWorkMag_p01.xfdl", "JointWorkMag_p01", oArgs);
	
	fn_search();
}
