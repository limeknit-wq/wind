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
 var fv_deptLevel = 2;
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
	
	var nRow = ds_input.addRow();
    ds_input.setColumn(0,"CD_DEPT",fv_deptCode);
    ds_input.setColumn(0,"사용여부","");
    ds_input.setColumn(0,"점포명","");
    ds_input.setColumn(0,"teamGBN",'6');
  
  
    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜 
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	// 컴포넌트 기본 설정
	div_search.cp_periodCal00.setData([firstDate, today]); 
	
	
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
   
    
  //ds_input.setColumn(0, "CD_DEPT", sCd_Dept);
  //ds_input.setColumn(0, "teamGBN", "10");
  //ds_input.setColumn(0, "폐쇄조직포함", "F");
  
  ds_list.enableevent=false;
  ds_list.clearData()
  ds_list.enableevent=true;
  var cbo_jisa  = div_search.cbo_jisa.value;
  
	fsp_clear();
	fsp_addSearch("insaorg:OrgMove_master_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_master=ds_output"	// outDs
		//,""
		,"점포코드="+sCd_Dept+" GBN=L 신청조회시작일="+div_search.cp_periodCal00.getData()[0]+" 신청조회종료일="+div_search.cp_periodCal00.getData()[1]+" 지사="+cbo_jisa
		,""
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
	 grd_tree.setTreeStatus(0,true);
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

