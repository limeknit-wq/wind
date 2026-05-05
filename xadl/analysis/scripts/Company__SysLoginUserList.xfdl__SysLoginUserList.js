// /********************************************************************************
//  * Name			: SysUserList.xfdl
//  * Title			: 사용자관리
//  * Desc			: 사용자관리
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.01
//  * 변경사항		:
  
//	권한그룹 여러개로..비밀번호 암호화 가져오기
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_key = "AJIJHDSI(U#&U(*USIAFJU)Q(W@IPOASWJD";
 var fv_sDate;
 var fv_deptLevel = 4;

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
	/*
	var param = [
	
 	        {code:"IS09", dsName:"ds_IS09", targetObj:exGrid00,bindcolumn:"직위코드",edit:false} // 직책
 	        ,{code:"IS10", dsName:"ds_IS10", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직책
 	        //,{code:"SY00", dsName:"ds_SY00", targetObj:exGrid00,bindcolumn:"CD_AUTHORITY",edit:false} // 직책
 	        ,{code:"IS98", dsName:"ds_IS98", targetObj:exGrid00,bindcolumn:"YN_ADMIN",edit:false} // 직책
 	        ,{code:"IS98", dsName:"ds_IS98_1", targetObj:exGrid00,bindcolumn:"퇴직여부",edit:false} // 직책
 	        
 	        ,{code:"IS98", dsName:"ds_IS98_2", targetObj:div_detail01.cbo_admin} // 관리자권한
 	        //,{code:"SY00", dsName:"ds_SY00_1", targetObj:div_detail01.cbo_CA} // 권한그룹
 	        ,{code:"IS98", dsName:"ds_IS98_3", targetObj:div_detail01.cbo_use} // 직

 	        
 	        
		];
		*/
	//공통코드 가져오기
	//gfn_comCode(param);	
	
	//지사 불러오기
	fn_searchOrg();
	
	// 권한 불러오기
	//fnc_getComboData();
	
	// Tab3의 메뉴리스트 불러오기
	fn_MnuUserList();
}


/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
    fn_search_TABGBN(); 
 }
function fn_search_TABGBN()
 {
    var TabGbn = Tab00.tabindex;
    var sOutds;
    var sFsp;
    
    switch(TabGbn){
		case "0":
			sOutds = "ds_list=ds_output";
			sFsp = "company:SysLoginUserList_s";
			break;
		case "1":
			sOutds = "ds_mnu_user=ds_output";
			sFsp = "company:SysLoginUserList_s2";
			break;
		case "2":
			sOutds = "ds_mnu_user=ds_output";
			sFsp = "company:SysLoginUserList_s3";
			break;
		case "3":
			sOutds = "ds_tab4_list=ds_output";
			sFsp = "company:SysLoginUserList_s4";
			break;	
		case "4":   // 모바일 접속로그
			sOutds = "ds_tab5_list=ds_output";
			sFsp = "company:SysLoginUserList_s5";
			break;
		case "5":
			sOutds = "ds_pass_change_log=ds_output";
			sFsp = "company:SysLoginUserList_s6";
			break;
		default:;
		} 
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '0000000000';
	var sNoEmp = comSys.transNullToEmpty(div_search.edt_FPcd.value); 
	var sNmEmp = comSys.transNullToEmpty(div_search.edt_useNm.value);
	var sACCYYMM_S = div_search.cp_periodCal00.getData()[0]
	var sACCYYMM_E = div_search.cp_periodCal00.getData()[1]
    var sBonsaYN = div_search.CheckBox00.value;
    if (Base.isEmpty(sBonsaYN)) sBonsaYN = 'F';
    
		ds_input.setColumn(0,"점포코드",sDeptCd);
		ds_input.setColumn(0,"사원코드",sNoEmp); 
		ds_input.setColumn(0,"사원명",sNmEmp);
		ds_input.setColumn(0,"시작일",sACCYYMM_S);
		ds_input.setColumn(0,"종료일",sACCYYMM_E);
		ds_input.setColumn(0,"본사제외",sBonsaYN);
   
   		 
		fsp_clear();
		fsp_addSearch(sFsp, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds	// outDs
			,""// args 
			,"fn_afterSearch"
			,true
			);
			
}

function fn_MnuUserList()
{
     
	fsp_clear();
	fsp_addSearch("company:MenuMasterE_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_mnu_tree=ds_output"	// outDs
		,"cdProgramGbn= nmProgram= url= ynUse=1"	// args 
		,"fn_afterSearch"
		,true
	);    
}

/**
 * 저장 호출
 */
function fn_save()
{	
    var TabGbn = Tab00.tabindex;
    var sInds;
    var sFsp_i, sFsp_u, sFsp_d;
    
    switch(TabGbn){
		 
		case "2":
			sInds = "";
			break;
		case "3":
			sInds = "ds_input=ds_tab4_list:U";
			sFsp_i = "company:SysLoginUserList_i4";
			sFsp_u = "company:SysLoginUserList_u4";
			sFsp_d = "company:SysLoginUserList_d4";
			break;	
		default:;
		} 
		
	//데이터셋의 데이터가 없으면 취소
    if(ds_tab4_list.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_tab4_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
    //if(!comValid.isValid(div_detail)) return;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  sFsp_i	// insert
			, sFsp_u	// update
			, sFsp_d	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 B:쿼리, N:프로시져
		);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,sInds	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
    
   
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

	var TabGbn = Tab00.tabindex;
	var sInds;
	//trace(TabGbn)
	switch(TabGbn){
		case "0":
			sInds = Tab00.tabpage1.exGrid00;
			break;
		case "1":
			sInds = Tab00.tabpage2.exGrid00;
			break;
		case "2":
			sInds = Tab00.tabpage3.exGrid00;
			break;
		case "3":
			sInds = Tab00.tabpage4.exGrid00;
			break;
		case "4":
			sInds = Tab00.tabpage5.exGrid00;
			break;
		case "5":
			sInds = Tab00.tpg_passChangeLog.grd_list;
			break;
		default:;
	} 

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sInds, "","Sheet1",false);   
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
 var TabGbn = Tab00.tabindex;
      switch(TabGbn){
		case "0":
			Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
			ds_list.rowposition=-1;
			break;
		case "1":
			Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_mnu_user);
			break;
		case "2":
			sOutds = "";
			break;
		case "3":
			Tab00.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab4_list);
			break;	
		case "4":
			Tab00.tabpage5.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab5_list);
			ds_tab5_list.rowposition = -1;
			break;
		case "5":
			Tab00.tpg_passChangeLog.stc_gridListCnt.text = comSys.getGridRowCntText(ds_pass_change_log);
			break;
		default:;
		} 
		 
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
       fn_search_TABGBN(); 
    }
}


/**
 * 조직 콜백
 */
function fn_afterSearchOrg(ErrorCode, ErrorMsg) {
	//div_search.cbo_org.index = 1;
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
/**
 * 지사 조회
 */
function fn_searchOrg() {
	fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_org=ds_output"	// outDs
		, "구분=A"		// args
		, "fn_afterSearchOrg"
		, true
	);
} 
// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
}

// 날짜..
function str_date(str)
{
	var temp = '';
	temp += str;
	str = temp.substr(0,14);
	var dt = Base.date.strToDate(str);
	return Base.date.getMaskFormatString(dt, "yyyy-MM-dd HH:mm:ss");
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 
 
function div_search_edt_FPcd_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{ 
	var sEmpCode = ds_list.getColumn(ds_list.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}

function fnc_popUPSawonInfo(sEmpCode){
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain.xfdl", "sawonView_login", oArgs);	
}

function Tab00_tabpage2_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sEmpCode = ds_mnu_user.getColumn(ds_mnu_user.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}

function Tab00_tabpage3_grd_list_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			var cd_program = ds_mnu_tree.getColumn(e.row, "CD_PROGRAM");  // GET 메뉴코드

			if (!Base.isEmpty(cd_program))
			{  
				fnc_GetMnuUserList(cd_program);
			}
		}
		else
		{
		    var nTreeRow = obj.getTreeRow(e.row);
		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;

	        obj.setTreeStatus(nTreeRow,bStatus);
		}
	}
}
function fnc_GetMnuUserList(cd_program){
   // 메뉴명에 따를 유저리스트 조회.     
	fsp_clear();
	fsp_addSearch("company:SysLoginUserList_s3", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_mnu_list=ds_output3"	// outDs
		,"메뉴코드="+cd_program	// args 
		,"fn_afterSearch"
		,true
	);    
} 
function btnA_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//var nRow = ds_tab4_list.addRow();

     if(ds_tab4_list.rowcount == 0) return;
	 
	
	var nRow = ds_tab4_list.rowposition; 
	ds_tab4_list.insertRow(nRow); 
	ds_tab4_list.setColumn(nRow,"사용여부",'T');
	ds_tab4_list.setColumn(nRow,"알림메시지","변경[수정]된 프로그램이 존재 합니다!!  원활한 사용을 위하여 재로그인 하시기 바랍니다."); 
	ds_tab4_list.setColumn(nRow,"등록사원코드",gv_userId);
	ds_tab4_list.rowposition = nRow;
		
	
}

function Tab00_tabpage4_btnA_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_tab4_list.rowcount == 0) return;
	ds_tab4_list.enableevent = false;
	ds_tab4_list.deleteRow(ds_tab4_list.rowposition);
	ds_tab4_list.enableevent = true;
}
