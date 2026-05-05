/********************************************************************************
 * Name			: SawonRegPgm_My.xfdl
 * Title		: 사원등록,관리(개인)
 * Desc			: 사원등록,관리(개인)
 * 작성자		: 박병섭
 * 작성일		: 2016.09.22
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 4;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
  
  // 조직변수 1~10개 생성....  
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
  var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
  var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
  var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
  var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
  var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");
  
  
  
  
  
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	
	gfn_loadForm(obj);
	
	//밸리데이션 설정
		
	//공통코드 설정
	var param = [
	        // 권한
	         {code:"SY00", dsName:"_ds_cdAuthority",selecttype:"A",targetObj:div_search.cbo_cdAuthority, edit: false} 
	         // 직책
 	        ,{code:"IS10", dsName:"_ds_cdJobres",selecttype:"A",targetObj:div_search.cbo_cdJobres, edit: false} 
			
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	


	try{ 
	   fv_sCdDept = pv_sCdDept; //게시판 아이디 
	}catch(ex){}
			
	//검색
	div_search.cp_periodCal00.cal_from.value = "";
	div_search.cp_periodCal00.cal_to.value = "";
	div_search.cp_periodCal01.cal_from.value = "";
	div_search.cp_periodCal01.cal_to.value = "";
	
  
   grd_tree.treeuseexpandkey = true;
   
  
   //fn_searchDept();
   
   
 // fn_search();
     
}
 

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//trace("!");
    //fn_search();
    Div00.url = "Insaorg::SawonRegMain_My.xfdl";
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 function fn_searchDept()
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_All_1", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_dept_1=ds_output_1 ds_dept_2=ds_output_2 ds_dept_3=ds_output_3 ds_dept_4=ds_output_4"	// outDs
		,"구분=''"	// args 
		,"fn_afterSearchDept"
		,true
		);
		
}

/**
 * 사용자정보 조회
 */ 
function fn_search()
{
    
  var sCd_Dept = fv_CD_DEPT; // 선택한 최종조직코드
    
  var sName = fv_NM_KORNAME;		//사원명  
  var sempNo = fv_NO_EMP;			//사원코드
  
  var sAuth = div_search.cbo_cdAuthority.value;
  var sJobres = div_search.cbo_cdJobres.value;
  
  var sIpsa1 = div_search.cp_periodCal00.cal_from.value;
  var sIpsa2 = div_search.cp_periodCal00.cal_to.value;
  
  var sEntrust1;
  var sEntrust2;
  
  //trace(div_search.CheckBox00.isChecked());
  
  if (div_search.CheckBox00.isChecked() == true)
  {
	  sEntrust1 = div_search.cp_periodCal01.cal_from.value;
	  sEntrust2 = div_search.cp_periodCal01.cal_to.value;
  }
  
  var sYNRetire = div_search.CheckBox01.value; 
  
  var sYNCI = div_search.CheckBox03.value;				//변액
  var sYNRegister = div_search.CheckBox02.value;		//재적FP
  
  var sYN_SUSPEND = div_search.Combo00.value;			//모집정지대상
  
  var sYN_ENTRUST = div_search.CheckBox00.value;		//위촉
  
  var sPhone = div_search.edt_nmKorname00.value;
 
	 
  if (Base.isEmpty(sempNo)) sempNo = ''; 
  if (Base.isEmpty(sName)) sName = ''; 
  if (Base.isEmpty(sIpsa1)) sIpsa1 = '';
  if (Base.isEmpty(sIpsa2)) sIpsa2 = '';
  if (Base.isEmpty(sEntrust1)) sEntrust1 = '';
  if (Base.isEmpty(sEntrust2)) sEntrust2 = '';
  if (Base.isEmpty(sYNRetire)) sYNRetire = 'F';  // 퇴직여부...
  if (Base.isEmpty(sYN_ENTRUST)) sYN_ENTRUST = 'F'; 
  if (Base.isEmpty(sEntrust1)) sEntrust1 = ''; 
  if (Base.isEmpty(sEntrust2)) sEntrust2 = ''; 
  if (Base.isEmpty(sPhone)) sPhone = ''; 
  
  ds_input.setColumn(0, "CD_DEPT01", sCd_Dept);
  ds_input.setColumn(0, "NO_EMP", sempNo);
  ds_input.setColumn(0, "NM_KORNAME", sName);
  ds_input.setColumn(0, "CD_AUTHORITY", sAuth);
  ds_input.setColumn(0, "CD_JOBRES", sJobres);
  ds_input.setColumn(0, "DT_IPSA1", sIpsa1);
  ds_input.setColumn(0, "DT_IPSA2", sIpsa2);
  ds_input.setColumn(0, "YN_RETIRE", sYNRetire);
  ds_input.setColumn(0, "YN_CI", sYNCI);
  ds_input.setColumn(0, "YN_REGISTER", sYNRegister);
  ds_input.setColumn(0, "YN_SUSPEND", sYN_SUSPEND);
  ds_input.setColumn(0, "YN_ENTRUST", sYN_ENTRUST);
  ds_input.setColumn(0, "DT_ENT1", sEntrust1);
  ds_input.setColumn(0, "DT_ENT2", sEntrust2);
  ds_input.setColumn(0, "NO_PHONE", sPhone);
  
  
        

	//trace("sCd_Dept="+sCd_Dept+" sName="+sName+" sempNo="+sempNo);
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree_nm", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree_sawon=ds_output"	// outDs
		,""	//"점포코드="+sCd_Dept+" 사원명="+sName
		,"fn_afterSearchName"
		,true
	);

  
  
  fn_BCE00();
  
}

function fn_BCE00()
{
	//본부장, 지사장, 지점장
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_B00", false);
	fsp_addSearch("insaorg:SawonRegPgm_C00", false);
	fsp_addSearch("insaorg:SawonRegPgm_E00", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"_ds_B00=ds_output _ds_C00=ds_output1 _ds_E00=ds_output2"	// outDs
		,""
		,"fn_afterSearchBCE"
		,true
	);
}

/**
 * 메뉴설정 조회
 */
function fn_searchMnu()
{
    var sNoEmp = ds_userList.getColumn(ds_userList.rowposition,"NO_EMP");
	fsp_clear();
	fsp_addSearch("company:EmpAuthPgm_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"NO_EMP="+sNoEmp
		,"fn_afterSearchMnu"
		,true
	);    
}

/**
 * 신규 호출
 */

function fn_new()
{	
   
}

/**
 * 삭제 호출
 */
function fn_delete()
{

}


/**
 * 저장 호출
 */
function fn_save()
{
	
	Div00.fn_save();
 
}

/**
 * 출력 호출
 */
function fn_print()
{
// 	var bindlist = form.objects;	
// 	for(var i=0; i<bindlist.length;i++)
// 	{
// 		trace(bindlist[i].name);
		
// 		if(bindlist[i] == "[object Dataset]"){	
// 			trace(bindlist[i].saveXML());
// 			bindlist[i].clearData();
// 			trace(bindlist[i].saveXML());
// 		}
//	}
    this. print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
   //alert("엑셀");
   
   var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
   if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode;
  
   var oArgs = {pv_sCdDept:sCd_Dept};    
   var sOption = "resizable=true";
   comSys.openPopup("Insaorg::SawonListALL_Jisa.xfdl", "SawonListALL_Jisa", oArgs,sOption);

}

/**
 * 화면 닫기 전 체크 함수 (필요없으면 함수를 없애거나 리턴값이 true를 적용)
 */
function fn_beforClose()
{
    if(comSys.isDsUpdateChk(ds_list))
    {
        return false;
    }
    else
    {
        return true;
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
	//gfn_showMessage("1","04","","KR",[ds_list.rowcount]);	
	
	//trace(ds_tree.saveXML());
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
	grd_tree.treeinitstatus = "collapse,null"; 
	grd_tree.setTreeStatus(0,true);
	// grd_tree.setTreeStatus(1,true);
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	

}

function fn_afterSearchDept(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Dept ErrorMsg="+ErrorMsg);
    }
       
    div_search.cbo_Dept01.value = gds_userInfo.getColumn(0,'본부');
    div_search.cbo_Dept02.value = gds_userInfo.getColumn(0,'지사');
    div_search.cbo_Dept03.value = gds_userInfo.getColumn(0,'지점');
    div_search.cbo_Dept04.value = gds_userInfo.getColumn(0,'팀');
   
}

function fn_afterSearchName(ErrorCode, ErrorMsg)
{
	var nRow;
	var tlv;	//lvl
 	var t1;		//점포코드
 	var t2;		//점포명
 	var t3;		//사원번호
 	var t4;		//사원명
 	var t5;		//회사코드
	var t6;		//회사명
 	var t7;		//본부
 	var t8;		//본부명	LV2
 	var t9;		//지사
 	var t10;	//지사명	LV3
 	var t11;	//지점
 	var t12;	//지점명	LV4
 	var t13;	//팀
 	var t14;	//팀명		LV5
 	
 	//이전 데이터 본부/지사/지점
 	var preT5;
 	var preT7;
 	var preT9;
 	var preT11;
 	var preT13;
 	
	//trace(ds_tree_sawon.saveXML());
	
	if (ds_tree_sawon.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	
	ds_tree.enableevent = false; 
	
	ds_tree.clearData();
	
	trace(ds_tree_sawon.getRowCount());

	for(var i=0; i<ds_tree_sawon.getRowCount(); i++)
	{
			
		tlv = ds_tree_sawon.getColumn(i,0);		//lvl
 		t1 = ds_tree_sawon.getColumn(i,1);		//점포코드
 		t2 = ds_tree_sawon.getColumn(i,2);		//점포명
 		t3 = ds_tree_sawon.getColumn(i,3);		//사원번호
 		t4 = ds_tree_sawon.getColumn(i,4);		//사원명
 		t5 = ds_tree_sawon.getColumn(i,5);		//회사코드
 		t6 = ds_tree_sawon.getColumn(i,6);		//회사명	LV1
 		t7 = ds_tree_sawon.getColumn(i,7);		//본부
 		t8 = ds_tree_sawon.getColumn(i,8);		//본부명	LV2
 		t9 = ds_tree_sawon.getColumn(i,9);		//지사
 		t10 = ds_tree_sawon.getColumn(i,10);	//지사명	LV3
 		t11 = ds_tree_sawon.getColumn(i,11);	//지점
 		t12 = ds_tree_sawon.getColumn(i,12);	//지점명	LV4
 		t13 = ds_tree_sawon.getColumn(i,13);	//팀
 		t14 = ds_tree_sawon.getColumn(i,14);	//팀명		LV5
 		
 		//trace("레벨="+tlv);
 		//trace("t5="+t5+"     preT5="+preT5);
 		//trace("t7="+t7+"     preT7="+preT7);
 		//trace("t9="+t9+"     preT9="+preT9);
 		//trace("t11="+t11+"     preT11="+preT11);
		
		//trace(tlv);
		
 		if (tlv == 5)
 		{
			if (preT5 == t5 & preT7 == t7 & preT9 == t9 & preT11 == t11 & preT13 == t13)		// 이전 데이터와 본부/지사/지점/팀이 동일
			{
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7 & preT9 == t9 & preT11 == t11)		// 이전 데이터와 본부/지사/지점이 동일
			{
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t13);
				ds_tree.setColumn(nRow,2,t14);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7 & preT9 == t9)					// 이전 데이터와 본부/지사가 동일
			{
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t13);
				ds_tree.setColumn(nRow,2,t14);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7)								// 이전 데이터와 본부가 동일
			{
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t13);
				ds_tree.setColumn(nRow,2,t14);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5)
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t7);
				ds_tree.setColumn(nRow,2,t8);
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t13);
				ds_tree.setColumn(nRow,2,t14);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,0);
				ds_tree.setColumn(nRow,1,t5);
				ds_tree.setColumn(nRow,2,t6);
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t7);
				ds_tree.setColumn(nRow,2,t8);
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t13);
				ds_tree.setColumn(nRow,2,t14);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,5);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			
 		}
 		else if (tlv == 4)
 		{
			if (preT5 == t5 & preT7 == t7 & preT9 == t9 & preT11 == t11)		// 이전 데이터와 본부/지사/지점이 동일
			{
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7 & preT9 == t9)					// 이전 데이터와 본부/지사가 동일
			{
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7)								// 이전 데이터와 본부가 동일
			{
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5)
			{
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t7);
				ds_tree.setColumn(nRow,2,t8);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,0);
				ds_tree.setColumn(nRow,1,t5);
				ds_tree.setColumn(nRow,2,t6);
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t7);
				ds_tree.setColumn(nRow,2,t8);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV5
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,4);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			
 		}
 		else if (tlv == 3)
 		{
			if (preT5 == t5 & preT7 == t7 & preT9 == t9)
			{
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5 & preT7 == t7)
			{
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if (preT5 == t5)
			{
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,0);
				ds_tree.setColumn(nRow,1,t7);
				ds_tree.setColumn(nRow,2,t8);
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV4
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,3);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			
 		}
 		else if (tlv == 2)
 		{
			if (preT5 == t5 & preT7 == t7)
			{
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else if(preT5 == t5)
			{
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
			else
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,0);
				ds_tree.setColumn(nRow,1,t9);
				ds_tree.setColumn(nRow,2,t10);
				//LV2
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,1);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
				//LV3
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,2);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
			}
 			
 		}
 		else if (tlv == 1)
 		{
			if(preT5 != t5)
			{
				//LV1
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,0);
				ds_tree.setColumn(nRow,1,t11);
				ds_tree.setColumn(nRow,2,t12);
			}
			
			//LV2
			nRow = ds_tree.addRow();
			ds_tree.setColumn(nRow,0,1);
			ds_tree.setColumn(nRow,1,t1);
			ds_tree.setColumn(nRow,2,t2);
			ds_tree.setColumn(nRow,3,t3);
			ds_tree.setColumn(nRow,4,t4);
			
 		}
 		else
 		{
			//예외 발생 구간 >>
			trace("레벨="+tlv+" 내용="+ds_tree_sawon.getColumn(i,1)+"/"+ds_tree_sawon.getColumn(i,2)+"/"+ds_tree_sawon.getColumn(i,3)+"/"+ds_tree_sawon.getColumn(i,4));
 		}
 		
 		preT5 = t5;
 		preT7 = t7;
 		preT9 = t9;
 		preT11 = t11;
 		preT13 = t13;
 			
 	}
 	
 	//grd_tree.setTreeStatus(0,true);
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree_sawon);
	
	grd_tree.treeinitstatus = "expand,all";
	
	
	
	//trace(ds_tree.saveXML());
	
	var sName = div_search.edt_nmKorname01.value;		//사원명  
    var sempNo = div_search.edt_nmKorname02.value;		//사원번호
	
	
	if (sName != '')
	{
		var varCol = ds_tree.findRowAs("사원명",sName);
		var varColValue = ds_tree.getColumn(varCol, "사원코드");
		
		//trace(varCol);
		
		ds_tree.rowposition = 0;
		ds_tree.rowposition = varCol;
		
		
		//reloadPerson(varColValue);
	}
	else if (sempNo != '')
	{
		var varCol = ds_tree.findRowAs("사원코드",sempNo);
		var varColValue = ds_tree.getColumn(varCol, "사원코드");
		
		//trace(varCol);
		
		ds_tree.rowposition = 0;
		ds_tree.rowposition = varCol;
		
		//reloadPerson(varColValue);
	}
	else
	{
		ds_tree.rowposition = 0;
	}
	
	ds_tree.enableevent = true;
	
}

function fn_afterSearchBCE(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("BCE ErrorMsg="+ErrorMsg);
    }
    
    //trace(_ds_B00.saveXML());
    //trace(_ds_C00.saveXML());
    //trace(_ds_E00.saveXML());
}

function fn_afterSearchMnu(ErrorCode, ErrorMsg)
{

    sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
}



/**
 * 저장 콜백
 */
 /*
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        
    }
}
*/
function fn_afterSave(ErrorCode, ErrorMsg) 
{
 
	//trace(ds_person_mst.saveXML());
	
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        reloadAfterSave = false;
        trace("MST ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}


function fn_afterSaveDetail1(ErrorCode, ErrorMsg)
{
	//trace(ds_person_detail1.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("DET1 ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveDetail2(ErrorCode, ErrorMsg)
{
	//trace(ds_person_detail2.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("DET2 ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}
function fn_afterSaveFamily(ErrorCode, ErrorMsg)
{
	//trace(ds_family.saveXML());
	//trace("Error="+ErrorMsg); 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false; 
        trace("FAMY ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveAccount(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false; 
        trace("Acct ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveJustice(ErrorCode, ErrorMsg)
{
// 	trace(ds_justice.saveXML());
// 	trace("Error="+ErrorMsg); 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("JUST ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveCerti(ErrorCode, ErrorMsg)
{
// 	trace(ds_certi.saveXML());
// 	trace("Error="+ErrorMsg); 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("CERT ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveEntrust(ErrorCode, ErrorMsg)
{
//  	trace(ds_entrust.saveXML());
//  	trace("Error="+ErrorMsg); 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("ENTU ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}
function fn_afterSaveKLNIA(ErrorCode, ErrorMsg)
{
	//trace(ds_KLNIA.saveXML());
 	//trace("Error="+ErrorMsg); 
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("KLNIA ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveKLNIABosu(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("KLNIABosu ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}

function fn_afterSaveFile(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        trace("File ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_ogranChoice()
{  
   fv_deptCode01 = ds_input.getColumn(0,"CD_DEPT01");
   fv_deptCode02 = ds_input.getColumn(0,"CD_DEPT02");
   fv_deptCode03 = ds_input.getColumn(0,"CD_DEPT03");
   fv_deptCode04 = ds_input.getColumn(0,"CD_DEPT04");   
   fv_deptCode05 = ds_input.getColumn(0,"CD_DEPT05");
   
   fv_deptCode06 = ds_input.getColumn(0,"CD_DEPT06");
   fv_deptCode07 = ds_input.getColumn(0,"CD_DEPT07");
   fv_deptCode08 = ds_input.getColumn(0,"CD_DEPT08");
   fv_deptCode09 = ds_input.getColumn(0,"CD_DEPT09");
   fv_deptCode10 = ds_input.getColumn(0,"CD_DEPT10");
   
   var fv_sCode = "";
   var sDsColIdPx = "CD_DEPT";
   var sDsCplId;
   var sColIdx = "";
   
   // 최종검색할려는 조직값을 리턴해준다....
   for(var i=0; i<fv_deptLevel; i++)
   {
      sColIdx = (i < 10) ? "0"+(i+1) : (i+1);
      sDsCplId = sDsColIdPx+sColIdx;
      if(ds_input.getColumn(0,sDsCplId) == ""){  
         return fv_sCode
      }
      else{    
          fv_sCode = ds_input.getColumn(0,sDsCplId);
          if (i == fv_deptLevel-1) return fv_sCode;
      }
       
   }    
 }  


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/




function ds_authority_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search();
}

function ds_userList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_searchMnu();
}

// 왼쪽트리...키보드로 이동시 사원정보 보기
function grd_tree_onselectchanged(obj:Grid, e:GridSelectEventInfo)
{
	if(obj.isTreeLeafRow(e.row))
    {
		var noEmp = ds_tree.getColumn(e.row, "사원코드");  // GET 사원코드 

		if (!Base.isEmpty(noEmp))
		{ 
		    Div00.fnc_getPersonInfo(noEmp);		
		}
	}
}

// 왼쪽트리...클릭시, 사원한명 정보보기..
function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			var noEmp = ds_tree.getColumn(e.row, "사원코드");  // GET 사원코드 

			if (!Base.isEmpty(noEmp))
			{ 
			    var t = Div00.fnc_getPersonInfo(noEmp);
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

//저장/업데이트/삭제 후 새로고침
function reloadPerson(snoEmp)
{
	var noEmp = Div00.div_detail00.edt_cdProgram.value;
	
	if (snoEmp != '')
	{
		noEmp = snoEmp;
	}
	
	
	//trace("noEmp="+noEmp);
	
	if(Base.isEmpty(noEmp)) noEmp = ds_person_mst.getColumn(0,"사원코드");
	
	if (!Base.isEmpty(noEmp))
	{ 
	     Div00.fnc_getPersonInfo(noEmp);			
	}
}

function div_detail00_btn_09_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_2", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_person_mst.setColumn(0,"점포코드",rtn[4]);
        ds_person_mst.setColumn(0,"직상점포",rtn[0]);
        ds_person_mst.setColumn(0,"본부",rtn[2]);
        ds_person_mst.setColumn(0,"지사",rtn[3]);
        ds_person_mst.setColumn(0,"지점",rtn[4]);
        
        //trace(ds_person_mst.getColumn(0,"점포코드"));
        
        div_detail00.upOrg.value = rtn[1];
        
        //trace("0점포코드="+rtn[0]+" 1="+rtn[1]+" 2본부="+rtn[2]+" 3지사="+rtn[3]+" 4지점="+rtn[4]+" 5팀="+rtn[5]+" 6="+rtn[6]+" 7="+rtn[7]+" 8="+rtn[8]+" 9="+rtn[9]);
    }    
}

function div_detail00_btn_10_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDtFrom = div_detail00.cp_monthCal00.getData().toString();
	var today = Base.date.getDate().toString();
	var iDtFrom, itoday;
	
	iDtFrom = parseInt(sDtFrom);
	itoday = parseInt(today.substring(0,6));
		
	if(iDtFrom > itoday)
	{
		comSys.showMsg("발령기준년월이 미래입니다.","w");
		div_detail00.cp_monthCal00.setFocus();
	    return;
	}
	
	if(Base.isEmpty(sDtFrom)) {
	   comSys.showMsg("발령기준년월을 확인하세요","w");
	   div_detail00.cp_monthCal00.setFocus();
	    return;
	}
	 		
	ds_person_mst.setColumn(0,"최종조직변경일",sDtFrom);
		
	if(ds_person_mst.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_person_mst))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    {
        //var sNoEmp = ds_person_mst.getColumn(ds_userList.rowposition,"NO_EMP");
        // trace("sNoEmp ==>"+sNoEmp);
		fsp_clear();
		fsp_addMulti("insaorg:SawonRegPgm_02_iu", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_person_mst:U"	// inDs
			,""// outDs
			,"GBN=P"		// args 
			,"fn_afterSave"
			,false
		);
	}
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_new();
}




//이미지
function div_detail00_ImageViewer00_onclick(obj:ImageViewer,  e:ClickEventInfo)
{
	var objFileList = ImgFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");

    var nArow = -1;
	for (var i = 0; i < objFileList.length; i++)
	{
		//trace(objFileList[i].fullpath);
		
		var imgPath = "file://"+objFileList[i].fullpath;
	
		//trace(imgPath);
		
		//trace(objFileList[i].filename);
 	
		div_detail00.ImageViewer00.image = 'URL("'+imgPath+'")';	
		div_detail00.ImageViewer00.redraw();
		
		imageFullPath = imgPath;
				
		break;
        
	} 	
	
}


function btn_openPopup_onclick(obj:Button,  e:ClickEventInfo)
{
	//trace(obj.name);
	
    var oArgs = {};
    var sAddPost;
    var sAddress;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn))
    {
		if(obj.name=='btn_04')					//지점주소
		{
			div_detail00.Edit01.value = rtn.zipNo;
			div_detail00.edt_btnBrAddress.value = rtn.roadFullAddr;
		}
		else if(obj.name=='btn_07')	//주번등록지주소
		{
			Tab00.tabpage1.div_detail01.txtRegPost.value = rtn.zipNo;
			Tab00.tabpage1.div_detail01.edt_btnRegAddress.value = rtn.roadFullAddr;
			
			sAddPost = rtn.zipNo;
			sAddress = rtn.roadFullAddr;
			ds_person_mst.setColumn(0, "주민등록지우편번호", sAddPost);		//기존 주소는 주소1, 주소2
			ds_person_mst.setColumn(0, "주민등록지주소1", sAddress);			//To-Be 주소는 주소1 에 전체 주소
			ds_person_mst.setColumn(0, "주민등록지주소2", "");
		}
		else if(obj.name=='btn_08')	//현재주소
		{
			Tab00.tabpage1.div_detail01.txtCurPost.value = rtn.zipNo;
			Tab00.tabpage1.div_detail01.edt_btnCurAddress.value = rtn.roadFullAddr;
			
			sAddPost = rtn.zipNo;
			sAddress = rtn.roadFullAddr;
			ds_person_mst.setColumn(0, "현주소우편번호", sAddPost);
			ds_person_mst.setColumn(0, "현주소1", sAddress);
			ds_person_mst.setColumn(0, "현주소2", "");
		}
		
//         ds_list.setColumn(0,1,rtn.roadFullAddr);
//         ds_list.setColumn(1,1,rtn.roadAddrPart1);
//         ds_list.setColumn(2,1,rtn.addrDetail);
//         ds_list.setColumn(3,1,rtn.roadAddrPart2);
//         ds_list.setColumn(4,1,rtn.engAddr);
//         ds_list.setColumn(5,1,rtn.jibunAddr);
//         ds_list.setColumn(6,1,rtn.zipNo);
//         ds_list.setColumn(7,1,rtn.admCd);
//         ds_list.setColumn(8,1,rtn.rnMgtSn);

    }	
}

//도입자 검색
function div_detail00_btn_00_onclick(){

	fn_sawonSearch(ds_person_mst);
	
}

function fn_sawonSearch(obj:Dataset)
{
	
	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			if(!Base.isEmpty(rtn))
			{	
				//trace('rtn0'+rtn[0]);
				obj.setColumn(0,"도입자사원코드",rtn[0]);			
				div_detail00.edt_btn18Nm02.value = rtn[1];
				div_detail00.edt_btn18Nm00.value = rtn[14];
				
				//trace("점포명="+rtn[3]);
				//trace("본부명="+rtn[6]);
				//trace("지사명="+rtn[8]);
				//trace("지점명="+rtn[10]);
				//trace("팀명="+rtn[12]);
				
			} 
}

//값이 있으면 날짜형식, 없으면 기본
function gf_IsEmpty(inVal) 
{ 
	if (new String(inVal).valueOf() == "undefined") return 'normal'; 
	if (inVal == null) return 'normal'; 

	var v_ChkStr = new String(inVal); 

	if (v_ChkStr == null) return 'normal'; 
	if (v_ChkStr.toString().length == 0 ) return 'normal'; 
	return 'date'; 
}

function fn_new_detail(obj:Button,  e:ClickEventInfo)
{

	//##################################	가족관계
	if (obj.name == 'btn_add_5')
	{
		ds_family.addRow();
			
		ds_family.setColumn(ds_family.rowcount-1,"등록사원코드",gv_userId);
		ds_family.setColumn(ds_family.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));	

	}
	else if (obj.name == 'btn_del_5')
	{
		ds_family.deleteRow(Tab00.tabpage5.Grid00.currentrow);
	}

}


//검색 위촉자
function div_search_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if (div_search.CheckBox00.isChecked() == true)
	{
		div_search.cp_periodCal01.enable = true;
	}
	else
	{
		div_search.cp_periodCal01.enable = false;
	}
}

//검색 엔터키 입력시 검색(퀵뷰)
function div_search_edt_nmKorname01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var n = e.keycode;
	
	//trace(n + ' ' + curFrame);
	
	if (n == 13)	//n == 13 & curFrame == "childframe"
	{
		fn_search();
	}
	
}

//생보교육기간 설정후 포커스를 잃으면 데이터셋에 설정
function Tab00_tabpage1_div_detail01_cp_periodCal00_onkillfocus(obj:cp_periodCal, e:KillFocusEventInfo)
{
	//trace(Tab00.tabpage1.div_detail01.cp_periodCal00.cal_from.value);
	//trace(Tab00.tabpage1.div_detail01.cp_periodCal00.cal_to.value);
	
	_ds_lstKLNIAEdu.setColumn(0,'생보보수교육시작일자',Tab00.tabpage1.div_detail01.cp_periodCal00.cal_from.value)
	_ds_lstKLNIAEdu.setColumn(0,'생보보수교육종료일자',Tab00.tabpage1.div_detail01.cp_periodCal00.cal_to.value)
}
//손보교육기간 설정후 포커스를 잃으면 데이터셋에 설정
function Tab00_tabpage1_div_detail01_cp_periodCal01_onkillfocus(obj:cp_periodCal, e:KillFocusEventInfo)
{
	//trace(Tab00.tabpage1.div_detail01.cp_periodCal01.cal_from.value);
	//trace(Tab00.tabpage1.div_detail01.cp_periodCal01.cal_to.value);
	
	_ds_lstKLNIAEdu.setColumn(0,'손보보수교육시작일자',Tab00.tabpage1.div_detail01.cp_periodCal01.cal_from.value)
	_ds_lstKLNIAEdu.setColumn(0,'손보보수교육종료일자',Tab00.tabpage1.div_detail01.cp_periodCal01.cal_to.value)
}


//저장시 불러온 값과 비교
function ds_validCheck(obj:Dataset)
{
	//trace(obj.name+' '+obj.getColCount()+' '+obj.getRowCount());
	var validChk = false;
	
	//삭제된 행 체크
	if ( obj.getDeletedRowCount() > 0 )
	{
		validChk = true;
		return validChk;
	}
	
	var arrayLength;
	var dsLength;
	
	//길이 비교
	if (obj.getRowCount() > 0)
	{
		dsLength = obj.getColCount() * obj.getRowCount();
		
		if(obj.name == 'ds_person_mst')
		{
			try{
				arrayLength = arrMst.length * arrMst[0].length;
            }catch(e){
				arrayLength = arrMst.length;
            }
		
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_person_his')
		{
			try{
				arrayLength = arrHis.length * arrHis[0].length;
            }catch(e){
				arrayLength = arrHis.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_person_detail1')
		{
			try{
				arrayLength = arrDt1.length * arrDt1[0].length;
            }catch(e){
				arrayLength = arrDt1.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_person_detail2')
		{
			try{
				arrayLength = arrDt2.length * arrDt2[0].length;
            }catch(e){
				arrayLength = arrDt2.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_KLNIA')
		{
			try{
				arrayLength = arrKLN.length * arrKLN[0].length;
            }catch(e){
				arrayLength = arrKLN.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_entrust')
		{
			try{
				arrayLength = arrEnt.length * arrEnt[0].length;
            }catch(e){
				arrayLength = arrEnt.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_family')
		{
			try{
				arrayLength = arrFmy.length * arrFmy[0].length;
            }catch(e){
				arrayLength = arrFmy.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_justice')
		{
			try{
				arrayLength = arrJst.length * arrJst[0].length;
            }catch(e){
				arrayLength = arrJst.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_certi')
		{
			try{
				arrayLength = arrCrt.length * arrCrt[0].length;
            }catch(e){
				arrayLength = arrCrt.length;
            }
            
            //trace('arrayLength='+arrayLength);
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_file')
		{		
			try{
				arrayLength = arrFil.length * arrFil[0].length;
            }catch(e){
				arrayLength = arrFil.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}
	}
	
	//값 비교
	for(var i=0; i<obj.getColCount(); i++)
	{
		for(var j=0; j<obj.getRowCount(); j++)
		{
			if(obj.name == 'ds_person_mst')
			{
				if(arrMst[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_person_his')
			{
				if(arrHis[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_person_detail1')
			{
				if(arrDt1[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_person_detail2')
			{
				if(arrDt2[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_KLNIA')
			{
				if(arrKLN[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_entrust')
			{
				if(arrEnt[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_family')
			{
				if(arrFmy[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_justice')
			{
				if(arrJst[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_certi')
			{
				if(arrCrt[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_file')
			{			
				if(arrFil[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}
		}
	}
	return validChk;
}

// 파일첨부
function btn_addFile_onclick(obj:Button,  e:ClickEventInfo)
{
	Tab00.tabpage13.cp_multiFileUpDown00.fileInfoSet();
}

// 파일삭제
function btn_delFile_onclick(obj:Button,  e:ClickEventInfo) {
	Tab00.tabpage13.cp_multiFileUpDown00.fileDelete("D");
}

// 다운로드
function btn_downFile_onclick(obj:Button,  e:ClickEventInfo) {
	Tab00.tabpage13.cp_multiFileUpDown00.fileDownload("SawonReqPgm");
}



function Tab00_tabpage2_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{

	//trace(obj.value);
	
	switch(obj.value){
		case "0":
			ds_FP.filter("");
			break;
		case "1":
			sFilterString1 = "해촉일자 == '' || 해촉일자 == '99991231'";
			ds_FP.filter(sFilterString1);
			break;
		case "2":
			sFilterString1 = "해촉일자 != '' && 해촉일자 != '99991231'";
			ds_FP.filter(sFilterString1);
			break;
		}
}



