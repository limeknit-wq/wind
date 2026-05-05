/********************************************************************************
 * Name			: SawonRegPgm.xfdl
 * Title		: 사용자별메뉴관리
 * Desc			: 사용자별메뉴관리
 * 작성자		: 양경호
 * 작성일		: 2016.1.8
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 5;
 var fv_deptCode  = '0000000000'; // 회사전체..코드
  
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
  
  //사진 이미지 경로
  //var imageFullPath = '';
  
  //var curFrame = '';
  //var reloadAfterSave = true;
  //var issueDate = 190001;		//직책 발령월
  
//   var arrMst = new Array(ds_person_mst.colcount - 1);			//ds_person_mst.colcount - 1
//   var arrHis = new Array(ds_person_his.colcount - 1);			//ds_person_his.colcount - 1
//   var arrDt1 = new Array(ds_person_detail1.colcount - 1);		//ds_person_detail1.colcount - 1
//   var arrDt2 = new Array(ds_person_detail2.colcount - 1);		//ds_person_detail2.colcount - 1
//   var arrKLN = new Array(ds_KLNIA.colcount - 1);				//ds_KLNIA.colcount - 1
//   var arrEnt = new Array(ds_entrust.colcount - 1);				//ds_entrust.colcount - 1
//   var arrFmy = new Array(ds_family.colcount - 1);				//ds_family.colcount - 1
//   var arrJst = new Array(ds_justice.colcount - 1);				//ds_justice.colcount - 1
//   var arrCrt = new Array(ds_certi.colcount - 1);				//ds_certi.colcount - 1
//   var arrFil = new Array(ds_file.colcount - 1);					//ds_file.colcount - 1
//   var arrAct = new Array(ds_account.colcount - 1);				//ds_account.colcount - 1
//   
//   var sFilterString1 = "해촉일자 == ''";
//   
  //var theFNClosed = false;  
  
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

	//div_detail00.edt_cdProgram.valid = "required";
	//div_detail00.edt_nmProgram.valid = "required";
	//div_detail00.cbo_cdProgramGbn.valid = "required";
	//div_detail00.mae_noDisplay.valid = "required";
	//div_detail00.edt_noLevel.valid = "required,max:4";
	
// // 	Tab00.tabpage4.Grid00.valid = "협회구분|required^협회등록일자|required";
// // 	Tab00.tabpage5.Grid00.valid = "가족관계|required^가족명|required";
// // 	Tab00.tabpage11.Grid00.valid = "접수일자|required";
// // 	Tab00.tabpage12.Grid00.valid = "자격구분|required^자격증번호|required";
// // 		
	//공통코드 설정
	var param = [
	        // 권한
	        // {code:"SY00", dsName:"_ds_cdAuthority",selecttype:"A",targetObj:div_search.cbo_cdAuthority, edit: false} 
	         // 직책
 	        {code:"IS10", dsName:"_ds_cdJobres",selecttype:"A",targetObj:div_search.cbo_cdJobres, edit: false} 
 	         // 입사구분
//  	        ,{code:"HU01", dsName:"_ds_cdHire",selecttype:"S",targetObj:div_detail00.cbo_authority00, edit: false}
//  	         // 직무(총무)
//  	        ,{code:"HU44", dsName:"_ds_cdJob3",selecttype:"S",targetObj:div_detail00.cbo_cdParent05, edit: false}
//  			 // 계좌정보 - 은행
//  			,{code:"IS46", dsName:"_ds_cdBank1",targetObj:Tab00.tabpage8.Grid00, bindcolumn:"은행코드", edit: false}
//  			 // 계좌정보 - 은행 SY36
//  			 ,{code:"SY36", dsName:"_ds_cdBank2",targetObj:Tab00.tabpage8.Grid00, bindcolumn:"계좌구분", edit: false}
//  			 // 협회등록상태
//  			,{code:"IS06", dsName:"_ds_cdReg1",selecttype:"S",targetObj:div_detail00.cbo_cdParent07, edit: false}
// 			 // 출신회사
// 			,{code:"HU70", dsName:"_ds_cdPrev",selecttype:"S",targetObj:Tab00.tabpage1.div_detail01.cbo_cdAccount00, edit: false}
// 			 // 직군
// 			,{code:"SY01", dsName:"_ds_cdJob4",selecttype:"S",targetObj:div_detail00.cbo_cdParent06, edit: false}
			 //#########################################################################################################
			 //	그리드 콤보용
			 //
			 // 상벌항목
// 			,{code:"HU30", dsName:"_ds_cdJustice1",targetObj:cbo_hiden1, edit: false}
// 			 // 상벌상세
// 			,{code:"HU31", dsName:"_ds_cdJustice2",targetObj:cbo_hiden2, edit: false}
// 			 // 협회구분
// 			,{code:"HU98", dsName:"_ds_협회구분",targetObj:cbo_hiden3, edit: false}
// 			 // 자격증종류
// 			,{code:"HU52", dsName:"_ds_자격증종류",targetObj:cbo_hiden4, edit: false}
// 			 // 가족관계
// 			,{code:"HU24", dsName:"_ds_가족관계",targetObj:cbo_hiden5, edit: false}
// 			 // 입보가입방식
// 			,{code:"IS85", dsName:"_ds_recMethod",targetObj:cbo_hiden6, edit: false}
// 			// 예/아니오
// 			,{code:"IS98", dsName:"_ds_YN",targetObj:cbo_hiden7, edit: false}
// 			,{code:"IS10", dsName:"ds_aIS10a",targetObj:Tab00.tabpage15.Grid00,bindcolumn:"등록자직책",edit:false}
// 		    ,{code:"SY00", dsName:"_ds_cdAuthority1",targetObj:div_detail00.cbo_authority,edit:false} 
// 		    ,{code:"IS10", dsName:"_ds_cdJobres1",targetObj:div_detail00.cbo_job1,edit:false} 
// 		    ,{code:"IS10", dsName:"ds_aIS10b",targetObj:Tab00.tabpage15.Grid00,bindcolumn:"점포장직책",edit:false}
// 			,{code:"IS10", dsName:"ds_aIS10c",targetObj:Tab00.tabpage15.Grid00,bindcolumn:"민원대상자직책",edit:false}
// 			,{code:"IS01" ,dsName:"ds_aIS01a", targetObj:Tab00.tabpage16.Grid00,bindcolumn:"보험사코드",edit:false}

	         // 직위
// 	        ,{code:"IS09", dsName:"_ds_job2",targetObj:div_detail00.cbo_job2,edit:false} 
// 	         // 직무
// 	        //,{code:"HU44", dsName:"ds_job3",targetObj:div_detail00.cbo_job3} 
// 	        ,{code:"IS01" ,dsName:"ds_aIS01", targetObj:Tab00.tabpage14.Grid00,bindcolumn:"보험사코드",edit:false}
// 
// 	        ,{code:"IS167", dsName:"ds_aIS167", targetObj:Tab00.tabpage15.Grid00,bindcolumn:"대내외구분", edit:false}
// 			,{code:"IS168", dsName:"ds_aIS168", targetObj:Tab00.tabpage15.Grid00,bindcolumn:"민원인구분", edit:false}
// 	        
// 	        ,{code:"IS22", dsName:"ds_aIS22", targetObj:Tab00.tabpage16.Grid00,bindcolumn:"보종", edit:false} 
// 			,{code:"IS139", dsName:"ds_aIS139", targetObj:Tab00.tabpage16.Grid00,bindcolumn:"지점입력계약상태", edit:false} 
// 			,{code:"IS1421", dsName:"ds_aIS1421", targetObj:Tab00.tabpage16.Grid00,bindcolumn:"불완전판매사유", edit:false} 
// 			,{code:"IS628", dsName:"ds_aIS628", targetObj:Tab00.tabpage15.Grid00,bindcolumn:"민원결과", edit:false} 
			 //#########################################################################################################

			
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	

		
	//fn_search();
    //리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; //게시판 아이디 
	}catch(ex){}
	
	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 
	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	
	//사원상세
// 	Tab00.tabpage1.div_detail01.cp_periodCal00.cal_from.value = "";
// 	Tab00.tabpage1.div_detail01.cp_periodCal00.cal_to.value = "";
// 	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_from.value = "";
// 	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_to.value = "";
// 	
	//검색
	//div_search.cp_periodCal00.cal_from.value = "";
	//div_search.cp_periodCal00.cal_to.value = "";
	//div_search.cp_periodCal01.cal_from.value = "";
	//div_search.cp_periodCal01.cal_to.value = "";
	
// 	div_detail00.cp_monthCal01.cal_Month.value = "";
// 	div_detail00.cp_monthCal00.cal_Month.value = "";
	
	//trace(obj.parent.name);
	
// 	curFrame = obj.parent.name
// 	
// 	if (obj.parent.name == "childframe") btn_expend.visible = true;
// 	
// 	fn_setValid();

	if(gv_orgAuthCode == '99'){
		div_search.edt_nmKorname01.value = gv_userName;
		div_search.edt_nmKorname02.value = gv_userId;
		div_search.edt_nmKorname01.enable = false;
		div_search.edt_nmKorname02.enable = false;
		div_search.btn_schSawon.visible = false;
		div_search.btn_initSawon.visible = false;
		div_search.cbo_cdJobres.enable = false;
		div_search.cbo_cdAuthority.enable = false;
		div_search.edt_pkNo.enable = false;
	}

   
}
 

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//trace("!");
   // fn_search();
    Div00.url = "Insaorg::SawonRegMain_S.xfdl";
    //fn_searchAuthCode();
    
    fn_before_search();
    fn_searchAuthCode();
    
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 function fn_before_search(){
 
 
  var sCd_Dept = "x"; // 로그인한 사용자 조직권한에 따른 기본 조회조직코드
	
	switch(gv_orgAuthCode){
			case "00":
				sCd_Dept = gv_DeptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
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
				sCd_Dept = comSys.getUserInfo("직상점포"); // 직상점포
		}
  
    fsp_clear();
    
    if(gv_orgAuthCode == "99"){
		ds_input.setColumn(0,"CD_DEPT01",sCd_Dept);
		ds_input.setColumn(0,"NO_EMP",gv_userId);
		fsp_addSearch("insaorg:sel_sawon_tree_nm", false);
	}else{
		fsp_addSearch("insaorg:sel_sawon_tree", false);
	}
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept
		,"fn_afterSearch"
		,true
	);
}	
/**
 * 사용자정보 조회
 */ 
 
 function fn_search()
{
	fn_dataSearch("");
}

 function fn_dataSearch(sGbn)
{

  //170529 송 자격정보 -> 자격교육정보
  Div00.ds_certi.filter("");
  
  
  
  var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
  
  //trace("sCd_Dept="+sCd_Dept);
  
  if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
  var sName = div_search.edt_nmKorname01.value;
  
  var sempNo = div_search.edt_nmKorname02.value;
  
  var sAuth = div_search.cbo_cdAuthority.value;
  var sJobres = div_search.cbo_cdJobres.value;
  
  var sIpsa1 = "";//div_search.cp_periodCal00.cal_from.value;
  var sIpsa2 = "";//div_search.cp_periodCal00.cal_to.value;
  
  var sEntrust1;
  var sEntrust2;
  
  //trace(div_search.CheckBox00.isChecked());
  /*
  if (div_search.CheckBox00.isChecked() == true)
  {
	  sEntrust1 = div_search.cp_periodCal01.cal_from.value;
	  sEntrust2 = div_search.cp_periodCal01.cal_to.value;
  }
  */
  var sYNRetire = div_search.CheckBox01.value; 
  
  //var sYNCI = div_search.CheckBox03.value;
  //var sYNRegister = div_search.CheckBox02.value;
  
  //var sYN_SUSPEND = div_search.Combo00.value;
  
  var sYN_ENTRUST ="";// div_search.CheckBox00.value;
  
  var sPhone = div_search.edt_nmKorname00.value;
  
  var sJumpo = div_search.edt_nmJumpo.value;
	 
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
//  if (Base.isEmpty(sJumpo)) sJumpo = ''; 
  
  var pkNo = comSys.transNullToEmpty(div_search.edt_pkNo.value);
  
  ds_input.setColumn(0, "CD_DEPT01", sCd_Dept);
  //ds_input.setColumn(0, "NO_EMP", sempNo);
  //ds_input.setColumn(0, "NM_KORNAME", sName);
  ds_input.setColumn(0, "CD_AUTHORITY", sAuth);
  ds_input.setColumn(0, "CD_JOBRES", sJobres);
  ds_input.setColumn(0, "DT_IPSA1", sIpsa1);
  ds_input.setColumn(0, "DT_IPSA2", sIpsa2);
  ds_input.setColumn(0, "YN_RETIRE", sYNRetire);
 // ds_input.setColumn(0, "YN_CI", sYNCI);
 // ds_input.setColumn(0, "YN_REGISTER", sYNRegister);
 // ds_input.setColumn(0, "YN_SUSPEND", sYN_SUSPEND);
 // ds_input.setColumn(0, "YN_ENTRUST", sYN_ENTRUST);
 // ds_input.setColumn(0, "DT_ENT1", sEntrust1);
//  ds_input.setColumn(0, "DT_ENT2", sEntrust2);
  ds_input.setColumn(0, "NO_PHONE", sPhone);
//  ds_input.setColumn(0, "NM_DEPT", sJumpo);
  ds_input.setColumn(0, "폐쇄조직포함","T");
  ds_input.setColumn(0,"고유번호",pkNo); 
  //trace(ds_input.saveXML());
  
//   trace("NO_EMP="+ds_input.getColumn(ds_input.rowposition,"NO_EMP"));
//   trace("CD_DEPT01="+ds_input.getColumn(ds_input.rowposition,"CD_DEPT01"));
//   trace("NM_KORNAME="+ds_input.getColumn(ds_input.rowposition,"NM_KORNAME"));
//   trace("CD_AUTHORITY="+ds_input.getColumn(ds_input.rowposition,"CD_AUTHORITY"));
//   trace("CD_JOBRES="+ds_input.getColumn(ds_input.rowposition,"CD_JOBRES"));
//   trace("DT_IPSA1="+ds_input.getColumn(ds_input.rowposition,"DT_IPSA1"));
//   trace("DT_IPSA2="+ds_input.getColumn(ds_input.rowposition,"DT_IPSA2"));
//   trace("YN_RETIRE="+ds_input.getColumn(ds_input.rowposition,"YN_RETIRE"));
//   trace("YN_CI="+ds_input.getColumn(ds_input.rowposition,"YN_CI"));
//   trace("YN_REGISTER="+ds_input.getColumn(ds_input.rowposition,"YN_REGISTER"));
//   trace("YN_SUSPEND="+ds_input.getColumn(ds_input.rowposition,"YN_SUSPEND"));
//   trace("YN_ENTRUST="+ds_input.getColumn(ds_input.rowposition,"YN_ENTRUST"));
//   trace("DT_ENT1="+ds_input.getColumn(ds_input.rowposition,"DT_ENT1"));
//   trace("DT_ENT2="+ds_input.getColumn(ds_input.rowposition,"DT_ENT2"));
//   trace("NO_PHONE="+ds_input.getColumn(ds_input.rowposition,"NO_PHONE"));

 //   trace('sName='+sName+'    결과='+(sName != ''));
 //   trace('sempNo='+sempNo+'    결과='+(sempNo != ''));
//   trace('sAuth='+sAuth+'    결과='+(sAuth != ''));
//   trace('sJobres='+sJobres+'    결과='+(sJobres != ''));
//   trace('sYNRetire='+sYNRetire+'    결과='+(sYNRetire == 'T'));
//   trace('sYNCI='+sYNCI+'    결과='+(sYNCI == 'T'));
//   trace('sYNRegister='+sYNRegister+'    결과='+(sYNRegister == 'T'));
//   trace('sYN_SUSPEND(99)='+sYN_SUSPEND+'    결과='+(sYN_SUSPEND == '99'));
//   trace('sYN_SUSPEND(01)='+sYN_SUSPEND+'    결과='+(sYN_SUSPEND == '01'));
//   trace('sYN_SUSPEND(02)='+sYN_SUSPEND+'    결과='+(sYN_SUSPEND == '02'));
//   trace('sEntrust1='+sEntrust1+'    결과='+(sEntrust1 != ''));
//   trace('sEntrust2='+sEntrust2+'    결과='+(sEntrust2 != ''));
//   trace('sIpsa1='+sIpsa1+'    결과='+(sIpsa1 != ''));
//   trace('sIpsa2='+sIpsa2+'    결과='+(sIpsa2 != ''));
//   trace('sYN_ENTRUST='+sYN_ENTRUST+'    결과='+(sYN_ENTRUST != 'F'));
//   trace('sPhone='+sPhone+'    결과='+(sPhone != ''));
      
  if (sName != "" || 
      sempNo != "" || 
      sAuth != "" || 
      sJobres != "" || 
      sYNRetire == 'T' || 
      //sYNCI == 'T' || 
      //sYNRegister == 'T' || 
     // sYN_SUSPEND == '99' || 
      //sYN_SUSPEND == '01' || 
     // sYN_SUSPEND == '02' || 
     // sEntrust1 != "" || 
     // sEntrust2 != "" || 
     // sIpsa1 != "" || 
     // sIpsa2 != "" || 
     // sYN_ENTRUST != "F" || 
     // sPhone != "" ||
      //sJumpo != "" ||
      pkNo != "")
  {
	//trace("sCd_Dept="+sCd_Dept+" sName="+sName+" sempNo="+sempNo);
	//trace(ds_input.saveXML());
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:sel_sawon_tree_nm", false);
		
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
  }
  else
  {
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept+" sGbn="+sGbn
		,"fn_afterSearch"
		,true
	);
  }
  
  //fn_BCE00();
  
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
 * 권한코드 조회
 */
function fn_searchAuthCode()
{ 
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_AuthCombo", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_AuthCode=ds_out_AuthCode"	// outDs
		,""
		,""
		,true
	);    
}

/**
 * 신규 호출
 */

function fn_new()
{	
   var today = Base.date.getDate();
   var n;
   
  // div_detail00.Calendar00.value=today;
  
   n = ds_person_mst.colcount;
   ds_person_mst.clearData();
   ds_person_mst.addRow();
   
   for(var i=0; i<n-1;i++)
   {
		ds_person_mst.setColumn(0,i,'');
   }
   
   ds_person_mst.setColumn(0,"회사코드",fv_deptCode);
   
   n = ds_person_his.colcount;
   ds_person_his.clearData();
   ds_person_his.addRow();
   
   for(var i=0; i<n-1;i++)
   {
		ds_person_his.setColumn(0,i,'');
   }
   
   n = ds_person_detail1.colcount;
   ds_person_detail1.clearData();
   ds_person_detail1.addRow();
   for(var i=0; i<n-1;i++)
   {
		ds_person_detail1.setColumn(0,i,'');
   }
   
   n = ds_person_detail1.colcount;
   ds_person_detail2.clearData();
   ds_person_detail2.addRow();
   for(var i=0; i<n-1;i++)
   {
		ds_person_detail2.setColumn(0,i,'');
   }
   
   ds_FP.clearData();
   ds_KLNIA.clearData();   
   ds_family.clearData();   
   ds_JobTitleHis.clearData();   
   ds_FPip.clearData();   
   ds_justice.clearData();   
   ds_entrust.clearData();   
   ds_certi.clearData();
   
   n = _ds_lstKLNIA.colcount;
   _ds_lstKLNIA.clearData();
   _ds_lstKLNIA.addRow();
   for(var i=0; i<n-1;i++)
   {
		_ds_lstKLNIA.setColumn(0,i,'');
   }
   
   //trace(_ds_lstKLNIA.saveXML());
   
   n = _ds_lstKLNIAEdu.colcount;
   _ds_lstKLNIAEdu.clearData();
   _ds_lstKLNIAEdu.addRow();
   for(var i=0; i<n-1;i++)
   {
		_ds_lstKLNIAEdu.setColumn(0,i,'');
   }
      
   div_detail00.edt_Cnm_sawon01.value = "";
   div_detail00.exTelNoMask00.value = "";
   div_detail00.exTelNoMask01.value = "";
   div_detail00.exTelNoMask02.value = "";
   div_detail00.exTelNoMask03.value = "";
   
	Tab00.tabpage1.div_detail01.Edit05.value = "";
	Tab00.tabpage1.div_detail01.Calendar03.value = "";
	Tab00.tabpage1.div_detail01.Calendar04.value = "";
	Tab00.tabpage1.div_detail01.Calendar05.value = "";
	Tab00.tabpage1.div_detail01.Calendar06.value = "";
	Tab00.tabpage1.div_detail01.Calendar08.value = "";
	Tab00.tabpage1.div_detail01.Calendar07.value = "";
	Tab00.tabpage1.div_detail01.Calendar09.value = "";
	Tab00.tabpage1.div_detail01.Calendar10.value = "";
	
	Tab00.tabpage1.div_detail01.CheckBox02.value = "";
	Tab00.tabpage1.div_detail01.CheckBox03.value = "";
	
	Tab00.tabpage1.div_detail01.cp_periodCal00.cal_from.value = "";
	Tab00.tabpage1.div_detail01.cp_periodCal00.cal_to.value = "";
	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_from.value = "";
	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_to.value = "";
		
	div_detail00.ImageViewer00.image = "URL('Images::증명사진.jpg')"
	
	div_detail00.Edit03.value = "";
	div_detail00.Edit06.value = "";
	
	div_detail00.edt_btn18Nm02.value = "";
	
	div_detail00.cp_monthCal00.cal_Month.value = "";
	
	div_detail00.edt_btnBrAddress.value = "";
	
	Tab00.tabpage1.div_detail01.edt_btnRegAddress.value = "";
	
	Tab00.tabpage1.div_detail01.edt_btnCurAddress.value = "";

	div_detail00.edt_btn19Nm00.value = "";
	
	div_detail00.edt_nm_sawon.setFocus(); 
	
	
	/*
	########################################################
	#                                                      #
	#               테 스 트 용                           #
	#                                                      #
	########################################################
	*/
	
// 	div_detail00.edt_nm_sawon.value = '홍반장';
// 	div_detail00.cbo_cdParent10.index = 0;
// 	div_detail00.cbo_cdParent.index = 0;
// 	div_detail00.exTelNoMask00.value = '01012341234';
// 	div_detail00.edt_Enm_sawon.value = 'HONG BAN JANG';
// 	div_detail00.exTelNoMask01.value = '022223333';
// 	div_detail00.exTelNoMask02.value = '023332222';
// 	div_detail00.exTelNoMask03.value = '025551111';
// 	div_detail00.Calendar02.value = '20160401';
// 	div_detail00.cbo_authority00.index = 1;
// 	div_detail00.Edit04.value = 'hong@test.com';
// 	div_detail00.cbo_job1.index = 15;
// 	div_detail00.cbo_authority.index = 15;
// 	div_detail00.cbo_cdParent05.index = 10;
// 	div_detail00.cbo_cdParent06.index = 2;
// 	div_detail00.cbo_cdParent08.index = 1;
// 	div_detail00.cbo_cdParent09.index = 1;
// 	div_detail00.cbo_cdParent12.index = 1;
// 	div_detail00.cbo_cdParent02.index = 1;
// 	div_detail00.cbo_cdParent07.index = 1;
// 	div_detail00.cbo_cdParent01.index = 1;
// 	div_detail00.cbo_cdParent04.index = 1;
// 	//div_detail00.cbo_cdParent13.index = 2;
// 	
// 	Tab00.tabpage1.div_detail01.Calendar00.value = '19900101';
// 	Tab00.tabpage1.div_detail01.cbo_cdAccount00.index = 1;
// 	Tab00.tabpage1.div_detail01.cbo_cdForeign.index = 1;
// 	Tab00.tabpage1.div_detail01.cbo_cdParent15.index = 1;
// 	Tab00.tabpage1.div_detail01.Edit02.value = '1';
// 	Tab00.tabpage1.div_detail01.Edit03.value = '0';
// 	Tab00.tabpage1.div_detail01.Edit04.value = '1';
// 	//Tab00.tabpage1.div_detail01.cbo_cdAccount.index = 2;
// 	//Tab00.tabpage1.div_detail01.edt_btn18Nm03.value = '77';
// 	//Tab00.tabpage1.div_detail01.edt_btn18Nm04.value = '홍반장';
// 	Tab00.tabpage1.div_detail01.Calendar02.value = '20160401';
// 	//Tab00.tabpage1.div_detail01.Calendar05.value = '20160301';
// 	//Tab00.tabpage1.div_detail01.Calendar06.value = '20160201';
// 	Tab00.tabpage1.div_detail01.cbo_cdParent16.index = 2;
// 	Tab00.tabpage1.div_detail01.Calendar03.value = '20160101';
// 	//Tab00.tabpage1.div_detail01.Calendar09.value = '20160115';
// 	//Tab00.tabpage1.div_detail01.Edit05.value = '88';
// 	//Tab00.tabpage1.div_detail01.Calendar10.value = '20160315';
// 	
// 	Tab00.tabpage1.div_detail01.txtRegPost.value = '31700';
// 	Tab00.tabpage1.div_detail01.txtCurPost.value = '31700';
// 	Tab00.tabpage1.div_detail01.edt_btnRegAddress.value = '충청남도 당진시 석문면 대호만로 2276, 11';
// 	Tab00.tabpage1.div_detail01.edt_btnCurAddress.value = '충청남도 당진시 석문면 대호만로 2276, 11';
// 	
// 	ds_person_mst.setColumn(0, '주민등록지우편번호', '31700');
// 	ds_person_mst.setColumn(0, '주민등록지주소1', '충청남도 당진시 석문면 대호만로 2276, 11');
// 	ds_person_mst.setColumn(0, '주민등록지주소2', "");
// 
// 	ds_person_mst.setColumn(0, '현주소우편번호', '31700');
// 	ds_person_mst.setColumn(0, '현주소1', '충청남도 당진시 석문면 대호만로 2276, 11');
// 	ds_person_mst.setColumn(0, '현주소2', "");
// 	
// 	fn_calAge();
// 	fn_workPeriod();
   
}

/**
 * 삭제 호출
 */
function fn_delete()
{
    //alert("삭제");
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
   var sYNRetire = div_search.CheckBox01.value; 
   if (Base.isEmpty(sYNRetire)) sYNRetire = 'F';  // 퇴직여부...
  
   var oArgs = {pv_sCdDept:sCd_Dept,pv_reTire:sYNRetire};    
   var sOption = "resizable=true";
   comSys.openPopup("Insaorg::SawonListALL.xfdl", "SawonListALL", oArgs,sOption);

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
 	var t13;	//센터
 	var t14;	//센터명		LV5
 	var t15;	//팀
 	var t16;	//팀명		LV5
 	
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
		Div00.fnc_clear_dspersonmst(); 
		return;
	}
	
	ds_tree.enableevent = false; 
	
	ds_tree.clearData();
	
	//trace(ds_tree_sawon.getRowCount());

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
 		t13 = ds_tree_sawon.getColumn(i,13);	//센터
 		t14 = ds_tree_sawon.getColumn(i,14);	//센터명		LV5
 		t15 = ds_tree_sawon.getColumn(i,15);	//팀
 		t16 = ds_tree_sawon.getColumn(i,16);	//팀명		LV5
 		
 		// trace("레벨="+tlv);
 		//trace("t5="+t5+"     preT5="+preT5);
 		//trace("t7="+t7+"     preT7="+preT7);
 		//trace("t9="+t9+"     preT9="+preT9);
 		//trace("t11="+t11+"     preT11="+preT11);
		
		// trace(tlv);
		
		if (tlv == 6)
 		{
 		   //LV6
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
				ds_tree.setColumn(nRow,1,t15);
				ds_tree.setColumn(nRow,2,t16);
				//LV6
				nRow = ds_tree.addRow();
				ds_tree.setColumn(nRow,0,6);
				ds_tree.setColumn(nRow,1,t1);
				ds_tree.setColumn(nRow,2,t2);
				ds_tree.setColumn(nRow,3,t3);
				ds_tree.setColumn(nRow,4,t4);
				
 		}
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
		
		ds_tree.enableevent = true; 
		
		ds_tree.rowposition = varCol;
		
		//reloadPerson(varColValue);
	}
	else if (sempNo != '')
	{
		var varCol = ds_tree.findRowAs("사원코드",sempNo);
		var varColValue = ds_tree.getColumn(varCol, "사원코드");
		
		//trace(varCol);
		
		ds_tree.rowposition = 0;
		
		ds_tree.enableevent = true; 
		
		ds_tree.rowposition = varCol;
		
		//reloadPerson(varColValue);
	}
	else
	{
		ds_tree.rowposition = 0;
		ds_tree.enableevent = true; 
	}
	
	
	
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

function fn_afterPersonCalendar(){ 

	//trace(ds_person_mst.saveXML());

    // 컴포지트(달력)에 값을 보여줄때, ds에서 가져오는 방법
    
    // 입사일셋팅.
    // var sDtCoent = ds_person_mst.getColumn(0,"DT_COENT");    
    //div_detail00.dtCoent.setData(sDtCoent); 
    // 퇴사일셋팅
    //var sDtRetire = ds_person_mst.getColumn(0,"DT_RETIRE");
    //div_detail00.dtRetire.setData(sDtRetire); 
    
    
    var sDtFrom = ds_person_mst.getColumn(ds_person_mst.rowposition,"최종조직변경일"); 
    div_detail00.cp_monthCal00.setData(sDtFrom); 
    
    var sDtImg = ds_person_mst.getColumn(ds_person_mst.rowposition,"사진"); 
    //trace("사진(sDtImg)="+sDtImg);
    
    //근속년월 계산
    var t1Year, t2Year;
    var t1Month, t2Month;
    var fYear, fMonth;
    
    var t1Year = div_detail00.Calendar02.getYear();
    var date = new Date();
 	//var curAge = date.toFormatString("%Y") - bYear;
 	
 	//입사일이 있는 경우
 	if (div_detail00.Calendar02.value!=null)
 	{
		t1Year = div_detail00.Calendar02.getYear();
		t1Month = div_detail00.Calendar02.getMonth();
		//trace("입사일"+div_detail00.Calendar02.value);
		
		//퇴사일
		if (div_detail00.Calendar03.value!=null)
		{
			t2Year = div_detail00.Calendar03.getYear();
			t2Month = div_detail00.Calendar03.getMonth();
			//trace("퇴사일"+div_detail00.Calendar03.value);
		}
		else
		{
			t2Year = date.toFormatString("%Y");
			t2Month = parseInt(date.toFormatString("%m"));
			//trace("퇴사일 없음");
		}
		
		//trace("t1Year="+t1Year+"t2Year="+t2Year);
		//trace("t1Month="+t1Month+"t2Month="+t2Month);
		
		if(t2Month - t1Month >=0)
		{
			fYear = t2Year - t1Year;
			fMonth = t2Month - t1Month;
		}
		else
		{
			fYear = t2Year - t1Year - 1;
			fMonth = 12 - t1Month + t2Month;
		}
		
		div_detail00.Edit03.value = fYear;
		div_detail00.Edit06.value = fMonth;
		
 	}
 	
 	//기존 주소는 주소1, 주소2
 	//To-Be 주소는 주소1 에 전체 주소
 	var sRegAdd1 = ds_person_mst.getColumn(ds_person_mst.rowposition, "주민등록지주소1");
	var sRegAdd2 = ds_person_mst.getColumn(ds_person_mst.rowposition, "주민등록지주소2");
	
	Tab00.tabpage1.div_detail01.edt_btnRegAddress.value = sRegAdd1 + ' ' + sRegAdd2;
	
	var sCurAdd1 = ds_person_mst.getColumn(ds_person_mst.rowposition, "현주소1");
	var sCurAdd2 = ds_person_mst.getColumn(ds_person_mst.rowposition, "현주소2");
	
	Tab00.tabpage1.div_detail01.edt_btnCurAddress.value = sCurAdd1 + ' ' + sCurAdd2;
	
	if (ds_person_mst.rowcount > 0)
	{
		for (var i = 0; i < ds_person_mst.getColCount(); i++) {
			arrMst[i] = new Array(ds_person_mst.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_person_mst.getColCount(); i++)
		{
			for(var j=0; j<ds_person_mst.getRowCount(); j++)
			{
				var tValue = ds_person_mst.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_person_mst.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_person_mst.getColCount(); i++)
		{
			for(var j=0; j<ds_person_mst.getRowCount(); j++)
			{
				arrMst[i][j] = ds_person_mst.getColumn(j,i);

				//trace('arrMst['+i+']['+j+']='+arrMst[i][j]);
			}
		}
	}
  //  var sCal01 = cp_dayCal00.
}

function fn_workPeriod(){
	//근속년월 계산
    var t1Year, t2Year;
    var t1Month, t2Month;
    var fYear, fMonth;
    
    var t1Year = div_detail00.Calendar02.getYear();
    var date = new Date();
 	//var curAge = date.toFormatString("%Y") - bYear;
 	
 	//입사일이 있는 경우
 	if (div_detail00.Calendar02.value!=null)
 	{
		t1Year = div_detail00.Calendar02.getYear();
		t1Month = div_detail00.Calendar02.getMonth();
		//trace("입사일"+div_detail00.Calendar02.value);
		
		//퇴사일
		if (div_detail00.Calendar03.value!=null)
		{
			t2Year = div_detail00.Calendar03.getYear();
			t2Month = div_detail00.Calendar03.getMonth();
			//trace("퇴사일"+div_detail00.Calendar03.value);
		}
		else
		{
			t2Year = date.toFormatString("%Y");
			t2Month = parseInt(date.toFormatString("%m"));
			//trace("퇴사일 없음");
		}
		
		//trace("t1Year="+t1Year+"t2Year="+t2Year);
		//trace("t1Month="+t1Month+"t2Month="+t2Month);
		
		if(t2Month - t1Month >=0)
		{
			fYear = t2Year - t1Year;
			fMonth = t2Month - t1Month;
		}
		else
		{
			fYear = t2Year - t1Year - 1;
			fMonth = 12 - t1Month + t2Month;
		}
		
		div_detail00.Edit03.value = fYear;
		div_detail00.Edit06.value = fMonth;
		
 	}
}

function fn_afterPersonHis(){
   
/*   trace(ds_person_his.saveXML());*/
   //Tab00.tabindex=0;
   
   	if (ds_person_his.rowcount == 0)
	{
		ds_person_his.addRow();
	}
   
	if (ds_person_his.rowcount > 0)
	{
		for (var i = 0; i < ds_person_his.getColCount(); i++) {
			arrHis[i] = new Array(ds_person_his.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_person_his.getColCount(); i++)
		{
			for(var j=0; j<ds_person_his.getRowCount(); j++)
			{
				var tValue = ds_person_his.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_person_his.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_person_his.getColCount(); i++)
		{
			for(var j=0; j<ds_person_his.getRowCount(); j++)
			{
				arrHis[i][j] = ds_person_his.getColumn(j,i);
			
				//trace('arrHis'+i+'='+arrHis[i]);
				//trace('arrHis['+i+']['+j+']='+arrHis[i][j]);
			}
		}
	}
}

function fn_afterPersonDetail1(){
	
	if (ds_person_detail1.rowcount == 0)
	{
		ds_person_detail1.addRow();
	}
	
	for (var i = 0; i < ds_person_detail1.getColCount(); i++) {
		arrDt1[i] = new Array(ds_person_detail1.getRowCount() - 1);
	}
	
	if (ds_person_detail1.rowcount > 0)
	{
		for(var i=0; i<ds_person_detail1.getColCount(); i++)
		{
			for(var j=0; j<ds_person_detail1.getRowCount(); j++)
			{
				var tValue = ds_person_detail1.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_person_detail1.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_person_detail1.getColCount(); i++)
		{
			for(var j=0; j<ds_person_detail1.getRowCount(); j++)
			{
				arrDt1[i][j] = ds_person_detail1.getColumn(j,i);
				
				//trace('arrDt1['+i+']['+j+']='+arrDt1[i][j]);
			}
		}
	}
	
 	//나이 계산
 	var bYear = Tab00.tabpage1.div_detail01.Calendar00.getYear();
 	
 	var date = new Date();
 	var curAge = date.toFormatString("%Y") - bYear;
	//trace("curAge="+curAge);
	
	div_detail00.edt_Cnm_sawon01.value = curAge;
 	
}

function fn_calAge()
{
	//나이 계산
 	var bYear = Tab00.tabpage1.div_detail01.Calendar00.getYear();
 	
 	var date = new Date();
 	var curAge = date.toFormatString("%Y") - bYear;
	//trace("curAge="+curAge);
	
	div_detail00.edt_Cnm_sawon01.value = curAge;
}

function fn_afterPersonDetail2(ErrorCode, ErrorMsg) {

	//trace(ds_person_detail2.saveXML());
	
	if (ds_person_detail2.rowcount == 0)
	{
		ds_person_detail2.addRow();
	}
	
	for (var i = 0; i < ds_person_detail2.getColCount(); i++) {
		arrDt2[i] = new Array(ds_person_detail2.getRowCount() - 1);
	}
	
	if (ds_person_detail2.rowcount > 0)
	{
		for(var i=0; i<ds_person_detail2.getColCount(); i++)
		{
			for(var j=0; j<ds_person_detail2.getRowCount(); j++)
			{
				var tValue = ds_person_detail2.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_person_detail2.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_person_detail2.getColCount(); i++)
		{
			for(var j=0; j<ds_person_detail2.getRowCount(); j++)
			{
				arrDt2[i][j] = ds_person_detail2.getColumn(j,i);
			
				//trace('arrDt2['+i+']['+j+']='+arrDt2[i][j]);
			}
		}
	}
}

function fn_afterKLNIA(ErrorCode, ErrorMsg){
	
	//trace(ds_KLNIA.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("KLNIA ErrorMsg="+ErrorMsg);
    }
	//trace("ds_KLNIA="+ds_KLNIA.getColumn(ds_KLNIA.rowposition,"협회말소일자"));
	
	
	
	if (ds_KLNIA.rowcount > 0)
	{
		for (var i = 0; i < ds_KLNIA.getColCount(); i++) {
			arrKLN[i] = new Array(ds_KLNIA.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_KLNIA.getColCount(); i++)
		{
			for(var j=0; j<ds_KLNIA.getRowCount(); j++)
			{
				var tValue = ds_KLNIA.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_KLNIA.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_KLNIA.getColCount(); i++)
		{
			for(var j=0; j<ds_KLNIA.getRowCount(); j++)
			{
				arrKLN[i][j] = ds_KLNIA.getColumn(j,i);
			}
		}

	}	
}

function fn_afterKLNIAEdu(ErrorCode, ErrorMsg){

	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("KLNIAEdu ErrorMsg="+ErrorMsg);
    }
    
   
/*    trace('보수교육이력');*/
//     for(var i=0; i<ds_KLNIAEdu.getRowCount(); i++)
// 	{
// 		for(var j=0; j<ds_KLNIAEdu.getColCount(); j++)
// 		{
// 			trace('['+i+'] ['+j+'] ='+ds_KLNIAEdu.getColumn(i,j));
// 		}
// 	}
//     
}
function fn_afterEntrust(ErrorCode, ErrorMsg){
	//trace("ds_entrus 위촉계약");
	
/*	trace(ds_entrust.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Entrust ErrorMsg="+ErrorMsg);
    }
    
    if (ds_entrust.rowcount > 0)
	{
		for (var i = 0; i < ds_entrust.getColCount(); i++) {
			arrEnt[i] = new Array(ds_entrust.getRowCount() - 1);
		}
	
		for(var i=0; i<ds_entrust.getColCount(); i++)
		{
			for(var j=0; j<ds_entrust.getRowCount(); j++)
			{
				var tValue = ds_entrust.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_entrust.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_entrust.getColCount(); i++)
		{
			for(var j=0; j<ds_entrust.getRowCount(); j++)
			{
				arrEnt[i][j] = ds_entrust.getColumn(j,i);
			
				//trace('arrEnt['+i+']['+j+']='+arrEnt[i][j]);
			}
		}
	}
}

function fn_afterFP(ErrorCode, ErrorMsg){
	
/*	trace(ds_FP.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("FP ErrorMsg="+ErrorMsg);
    }
    
//     for(var i=0; i<ds_FP.getRowCount(); i++)
// 	{
// 		trace(ds_FP.getColumn(i,"해촉일자"));
// 	}
	
	ds_FP.filter("");
	
	for(var i=0; i<ds_FP.getColCount(); i++)
	{
		for(var j=0; j<ds_FP.getRowCount(); j++)
		{
			var tValue = ds_FP.getColumn(j,i)
			
			//trace("j="+j+" i="+i+" tValue="+tValue);
			
			if(new String(tValue).valueOf() == "undefined")
			{
				ds_FP.setColumn(j,i,'');
			}
		}
	}
	
	for(var j=0; j<ds_FP.getRowCount(); j++)
	{
		var tValue = ds_FP.getColumn(j,"해촉일자");
		
		//trace("j="+j+" 해촉일자="+ds_FP.getColumn(j,"해촉일자"));
		
		if(new String(tValue).valueOf() == "undefined")
		{
			ds_FP.setColumn(j,"해촉일자",'');
		}
	}
	
	switch(Tab00.tabpage2.Radio00.value){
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

function fn_afterFamily(ErrorCode, ErrorMsg){
	//trace("ds_Family 가족정보");
/*	trace(ds_family.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Family ErrorMsg="+ErrorMsg);
    }
    
    if (ds_family.rowcount > 0)
	{
		for (var i = 0; i < ds_family.getColCount(); i++) {
			arrFmy[i] = new Array(ds_family.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_family.getColCount(); i++)
		{
			for(var j=0; j<ds_family.getRowCount(); j++)
			{
				var tValue = ds_family.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_family.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_family.getColCount(); i++)
		{
			for(var j=0; j<ds_family.getRowCount(); j++)
			{
				arrFmy[i][j] = ds_family.getColumn(j,i);
			
				//trace('arrFmy['+i+']['+j+']='+arrFmy[i][j]);
			}
		}	
	}
}

function fn_afterCerti(ErrorCode, ErrorMsg){
	//trace("ds_certi 자격증정보");
	//var t1 = ds_certi.getColumn(ds_certi.rowposition,"자격구분");
	
	//trace("자격구분="+t1);
/*	trace(ds_certi.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Certi ErrorMsg="+ErrorMsg);
    }
	
	if (ds_certi.rowcount == 0)
	{
		Tab00.tabpage1.div_detail01.Calendar09.value = '';
		Tab00.tabpage1.div_detail01.Edit05.value = '';
	}
	else if (ds_certi.rowcount > 0)
	{
		//변액 자격정보 [사원상세] 탭 출력
		var v_EqLk;			//자격구분
		var noEqLk;			//자격증번호
		var dtEqLk = '0';
		var theDt;			//취득일자
		var newDtEqLk;
		for(var i=0; i<ds_certi.getRowCount(); i++)
		{
			v_EqLk = ds_certi.getColumn(i,'자격구분');
			
			if (v_EqLk=='L004')		//변액자격증
			{
				newDtEqLk = ds_certi.getColumn(i,'취득일자');
				
				if(newDtEqLk > dtEqLk)
				{
					noEqLk = ds_certi.getColumn(i,'자격증번호');
					theDt = ds_certi.getColumn(i,'취득일자');
				}
				
				dtEqLk = ds_certi.getColumn(i,'취득일자');

			}
		}
		
		//trace('취득일자='+theDt+' 자격증번호='+noEqLk);
		
		Tab00.tabpage1.div_detail01.Calendar09.value = theDt;
		Tab00.tabpage1.div_detail01.Edit05.value = noEqLk;
		
		
		for (var i = 0; i < ds_certi.getColCount(); i++) {
			arrCrt[i] = new Array(ds_certi.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_certi.getColCount(); i++)
		{
			for(var j=0; j<ds_certi.getRowCount(); j++)
			{
				var tValue = ds_certi.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_certi.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_certi.getColCount(); i++)
		{
			for(var j=0; j<ds_certi.getRowCount(); j++)
			{
				arrCrt[i][j] = ds_certi.getColumn(j,i);
			
				//trace('arrCrt['+i+']['+j+']='+arrCrt[i][j]);
			}
		}
	}
	
}

function fn_afterFPip(ErrorCode, ErrorMsg){

// 	var t1 = ds_FPip.getColumn(ds_FPip.rowposition,"가입방식");
// 	
// 	trace("가입방식="+t1);	
/*	trace(ds_FPip.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("FPip ErrorMsg="+ErrorMsg);
    }
}

function fn_afterAccount(ErrorCode, ErrorMsg){
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Account ErrorMsg="+ErrorMsg);
    }
    
    if (ds_account.rowcount > 0)
	{
		for (var i = 0; i < ds_account.getColCount(); i++) {
			arrAct[i] = new Array(ds_account.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_account.getColCount(); i++)
		{
			for(var j=0; j<ds_account.getRowCount(); j++)
			{
				var tValue = ds_account.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_account.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_account.getColCount(); i++)
		{
			for(var j=0; j<ds_account.getRowCount(); j++)
			{
				arrAct[i][j] = ds_account.getColumn(j,i);
			}
		}
	}
}

function fn_afterJustice(ErrorCode, ErrorMsg){
	//trace("ds_justice");
	/*trace(ds_justice.saveXML());*/
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Justice ErrorMsg="+ErrorMsg);
    }
    
    if (ds_justice.rowcount > 0)
	{
		for (var i = 0; i < ds_justice.getColCount(); i++) {
			arrJst[i] = new Array(ds_justice.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_justice.getColCount(); i++)
		{
			for(var j=0; j<ds_justice.getRowCount(); j++)
			{
				var tValue = ds_justice.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_justice.setColumn(j,i,'');
				}
			}
		}
		
		for(var i=0; i<ds_justice.getColCount(); i++)
		{
			for(var j=0; j<ds_justice.getRowCount(); j++)
			{
				arrJst[i][j] = ds_justice.getColumn(j,i);
			}
		}
	}
}

function fn_afterLatestKLNIA(ErrorCode, ErrorMsg)
{
/*	trace(.saveXML());*/

	//trace("_ds_lstKLNIA.rowcount="+_ds_lstKLNIA.rowcount);
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("LatestKLNIA ErrorMsg="+ErrorMsg);
    }
    
    if(_ds_lstKLNIA.rowcount == 0)
    {
		_ds_lstKLNIA.addRow();
    }
}

function fn_afterLatestKLNIAEdu(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("LatestKLNIAEdu ErrorMsg="+ErrorMsg);
    }
    
    Tab00.tabpage1.div_detail01.cp_periodCal00.cal_from.value = _ds_lstKLNIAEdu.getColumn(0,"생보보수교육시작일자");
 	Tab00.tabpage1.div_detail01.cp_periodCal00.cal_to.value = _ds_lstKLNIAEdu.getColumn(0,"생보보수교육종료일자");
 	//Tab00.tabpage1.div_detail01.CheckBox02.value = _ds_lstKLNIAEdu.getColumn(0,"생보보수교육이수여부");
 	
 	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_from.value = _ds_lstKLNIAEdu.getColumn(0,"손보보수교육시작일자");
 	Tab00.tabpage1.div_detail01.cp_periodCal01.cal_to.value = _ds_lstKLNIAEdu.getColumn(0,"손보보수교육종료일자");
 	//Tab00.tabpage1.div_detail01.CheckBox03.value = _ds_lstKLNIAEdu.getColumn(0,"손보보수교육이수여부");

}

function fn_afterJobTitleHis()
{
   
/*   trace(ds_JobTitleHis.saveXML());*/
	
	//발령월 설정
	if (ds_JobTitleHis.rowcount > 0)
	{
		for(var i=0; i<ds_JobTitleHis.getRowCount(); i++)
		{
			var sDate = ds_JobTitleHis.getColumn(i, "시작일자");
			var eDate = ds_JobTitleHis.getColumn(i, "종료일자");
			
			//trace('sDate='+sDate+' eDate='+eDate);
			
			if (eDate == '999912')
			{
				div_detail00.cp_monthCal01.cal_Month.value = sDate;
				issueDate = sDate;
			}
		}
	}
	
}

function fn_afterSawonList()
{
   
	var modiSawon = ds_person_mst.getColumn(ds_person_mst.rowcount - 1,"수정사원코드");
	var modiSawonrow = _ds_Sawon.findRow( "사원코드", modiSawon );
	var modiSawonNm = _ds_Sawon.getColumn(modiSawonrow,"사원명");
	div_detail00.edt_btn19Nm00.value = modiSawonNm;
	
	
	modiSawon = ds_person_mst.getColumn(ds_person_mst.rowcount - 1,"도입자사원코드");
	modiSawonrow = _ds_Sawon.findRow( "사원코드", modiSawon );
	modiSawonNm = _ds_Sawon.getColumn(modiSawonrow,"사원명");
	div_detail00.edt_btn18Nm02.value = modiSawonNm;
	
}

function fn_aftergetFile()
{
/*	trace(ds_file.saveXML());*/
	
	if (ds_file.rowcount > 0)
	{
		for (var i = 0; i < ds_file.getColCount(); i++) {
			arrFil[i] = new Array(ds_file.getRowCount() - 1);
		}
		
		for(var i=0; i<ds_file.getColCount(); i++)
		{
			for(var j=0; j<ds_file.getRowCount(); j++)
			{
				var tValue = ds_file.getColumn(j,i)
				
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_file.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_file.getColCount(); i++)
		{
			for(var j=0; j<ds_file.getRowCount(); j++)
			{
				arrFil[i][j] = ds_file.getColumn(j,i);
			
/*				trace('arrFil['+i+']['+j+']='+arrFil[i][j]);*/
			}
		}
	}
	
	Tab00.tabpage13.cp_multiFileUpDown00.fn_init();
}

function fn_aftergetFPSactionHis(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("FPSactionHis ErrorMsg="+ErrorMsg);
    }
}

function fn_aftergetFPCompMgt(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("FPCompMgt ErrorMsg="+ErrorMsg);
    }
}

function fn_aftergetVOC(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("VOC ErrorMsg="+ErrorMsg);
    }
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

function fn_afterSavegetSawonCode(ErrorCode, ErrorMsg)
{   
    //trace("_ds_New="+_ds_New.saveXML());
    
    var tName = _ds_New.getColumn(0,"사원명");
    var tCode = _ds_New.getColumn(0,"사원코드");
    var newName = div_detail00.edt_nm_sawon.value;
    var tempCount = 0;
    
    if(tName <> newName)
    {
		//trace("getMax 사원명="+tName+" 입력한사원명="+newName);
		
		while(tName == newName)
		{
			//trace("_ds_New="+_ds_New.saveXML());
			
			tName = _ds_New.getColumn(0,"사원명");
					
			//trace(tempCount+"  :::  finished="+theFNClosed)
			sleep(100);
			tempCount += 1;
			
			if (tempCount == 200) return;
					
		}
    }
    
    ds_person_mst.setColumn(0,"사원코드",tCode);
    
    //trace("사원코드="+ds_person_mst.getColumn(0,"사원코드"));
    
//     theFNClosed = true;
//     
//     return theFNClosed;
    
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

function fn_ogranEvent()
{
   var aData = div_search.exOrg_dept.getData();
   
   var sDsColIdPx = "CD_DEPT";
   var sDsCplId;
   var sColIdx = "";
   for(var i=0; i<fv_deptLevel; i++)
   {
      sColIdx = (i < 10) ? "0"+(i+1) : (i+1);
      sDsCplId = sDsColIdPx+sColIdx;
      ds_input.setColumn(0,sDsCplId,aData[i].code);
      //trace("sColIdx="+sColIdx+"sDsCplId="+sDsCplId+"aData[i].code="+aData[i].code);
      //trace("code ==>"+sDsCplId,aData[i].code);
   }
//    ds_input.setColumn(0,"CD_DEPT01",aData[0].code);
//    ds_input.setColumn(0,"CD_DEPT02",aData[1].code);
//    
//    ds_input.setColumn(0,"CD_DEPT03",aData[2].code);
//    ds_input.setColumn(0,"CD_DEPT04",aData[3].code);
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_ogranChoice()
{
   //var aData = div_search.exOrg_dept.getData();
   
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

function fn_GetPersonMst(sNoEmp){  // 왼쪽트리...클릭시, 사원한명 정보보기..
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_person_mst=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterPersonCalendar()"
		,true
	);
}

function fn_GetPersonHis(sNoEmp){
 
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_person_his=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterPersonHis"
		,true
	);    

}

function fn_GetPersonDetail1(sNoEmp){  // 사원한명 디테일1 정보
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_03_1", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_person_detail1=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterPersonDetail1"
		,true
	);    
}

function fn_GetPersonDetail2(sNoEmp){  // 사원한명 디테일2 정보
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_03_2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_person_detail2=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterPersonDetail2"
		,true
	);    
}

function fn_latestKLNIA(sNoEmp)
{
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_05_sl", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"_ds_lstKLNIA=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterLatestKLNIA"
		,true
	); 
}

function fn_latestKLNIAEdu(sNoEmp)
{
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_05_sle", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"_ds_lstKLNIAEdu=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterLatestKLNIAEdu"
		,true
	); 
}

function fn_KLNIA(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_05_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_KLNIA=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterKLNIA"
		,true
	); 
}

function fn_KLNIAEdu(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_05_1_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_KLNIAEdu=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterKLNIAEdu"
		,true
	);
}

function fn_enTrust(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_06_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_entrust=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterEntrust"
		,true
	); 
}

function fn_getFP(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_07_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_FP=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterFP"
		,true
	); 
}

function fn_getFamily(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_08_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_family=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterFamily"
		,true
	); 
}

function fn_getCerti(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_09_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_certi=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterCerti"
		,true
	); 
}

function fn_getIpbo(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_10_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_FPip=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterFPip"
		,true
	);
}

function fn_getAccount(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_17_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_account=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterAccount"
		,true
	);
}

function fn_getJustice(sNoEmp){
	//trace("sNoEmp="+sNoEmp);
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_11_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_justice=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterJustice"
		,true
	);
}

function fn_getJobTitleHis(sNoEmp){
	
	//trace("sNoEmp="+sNoEmp);
	
    fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_12_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_JobTitleHis=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_afterJobTitleHis"
		,true
	);
}

function fn_getSawonList(){
	fsp_clear();
	fsp_addSearch("insaorg:SawonList_All", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"_ds_Sawon=ds_output"	// outDs
		,""
		,"fn_afterSawonList"
		,true
	);
}

function fn_getFile(sNoEmp){
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_13_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_file=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_aftergetFile"
		,true
	);
}

function fn_getFPSactionHis(sNoEmp){
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_14_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_FPSanctionHis=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_aftergetFPSactionHis"
		,true
	);
}

function fn_getFPCompMgt(sNoEmp){
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_15_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_FPCompMgt=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_aftergetFPCompMgt"
		,true
	);
}

function fn_getVOC(sNoEmp){
	fsp_clear();
	fsp_addSearch("insaorg:SawonRegPgm_16_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_VOC=ds_output"	// outDs
		,"사원코드="+sNoEmp
		,"fn_aftergetVOC"
		,true
	);
}

function fn_saveBosu(status, sNoEmp){

	if (status == 'I')
	{
		var tVal;
		var regKLIA;
		var regKNIA;
				
		for(var i=0; i<ds_KLNIA.getRowCount(); i++)
		{	
			tVal = ds_KLNIA.getColumn(i,1);				//협회구분
					
			if (tVal == 'H01')
			{
				regKLIA = ds_KLNIA.getColumn(i,2);		//협회등록일자
			}
			else if (tVal == 'H02')
			{
				regKNIA = ds_KLNIA.getColumn(i,2);		//협회등록일자
			}
 		
		}
		
		_ds_lstKLNIAEdu.addRow();		
		_ds_lstKLNIAEdu.setColumn(0, "사원코드",sNoEmp);
		_ds_lstKLNIAEdu.setColumn(0, "생보등록일",regKLIA);
		_ds_lstKLNIAEdu.setColumn(0, "손보등록일",regKNIA);
		_ds_lstKLNIAEdu.setColumn(0, "등록사원코드",gv_userId);
				
		//trace(_ds_lstKLNIAEdu.saveXML());
				
		//trace("status="+status+" 사원코드="+sNoEmp+" 생보등록일="+regKLIA+" 손보등록일="+regKNIA+" 등록사원코드="+gv_userId);
				
		fsp_clear();
		fsp_addMulti("insaorg:SawonRegPgm_05_1_i", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=_ds_lstKLNIAEdu:U"		// inDs
			,""									// outDs
			,"MOD="+status						// args 
			,"fn_afterSaveKLNIABosu"
			,false
			,false
			,true
			,""
		);
	}
	else if (status == 'U')
	{
		var orgLIsu = _ds_lstKLNIAEdu.getOrgColumn(0,'생보보수교육이수여부');
		var orgNIsu = _ds_lstKLNIAEdu.getOrgColumn(0,'손보보수교육이수여부');
									
		//trace("사원코드="+sNoEmp+" 생보보수전교육이수여부="+orgLIsu+" 손보보수전교육이수여부="+orgNIsu+" 등록사원코드="+gv_userId);
		
		_ds_lstKLNIAEdu.setColumn(0, "생보보수전교육이수여부",orgLIsu);
		_ds_lstKLNIAEdu.setColumn(0, "손보보수전교육이수여부",orgNIsu);
		_ds_lstKLNIAEdu.setColumn(0, "등록사원코드",gv_userId);
					
		fsp_clear();
		fsp_addMulti("insaorg:SawonRegPgm_05_1_i", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=_ds_lstKLNIAEdu:U"	// inDs
			,""								// outDs
			,"MOD=U"						// args 
			,"fn_afterSaveKLNIABosu()"
			,false
			,false
			,true
			,""
		);
	}
}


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
 
 //전월 계산
 function fn_prevMon(sPreMon)
 {
	//trace('sPreMon='+sPreMon);
	
	var tYear = sPreMon.substring(0,4);
	var tMonth = sPreMon.substring(4,6);
	
	var iYear = parseInt(tYear, 10);
	var iMonth = parseInt(tMonth, 10);
	
	//trace('tYear='+tYear+' tMonth='+tMonth);
	//trace('iYear='+iYear+' iMonth='+iMonth);
	
	if(iMonth == 1)
	{
	 iYear = iYear - 1;
	 iMonth = 12;
	}
	else
	{
	 iMonth = iMonth - 1;
	}
	//trace('iYear='+iYear+' iMonth='+iMonth);
	
	tYear = iYear;
	tMonth = iMonth.toString().padLeft(2, "0"); 
	
	//trace('전월='+tYear+tMonth);
	return tYear+tMonth;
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
				trace("HERE");
				
				
			    Div00.fnc_getPersonInfo(noEmp);
// 				fn_GetPersonMst(noEmp);				
// 				fn_GetPersonHis(noEmp);				
//  				fn_GetPersonDetail1(noEmp);	//디테일1 				
//  				fn_GetPersonDetail2(noEmp);	//디테일2 				
//  				fn_KLNIA(noEmp);			//손보생보 등록/말소일자(리스트) 				
//  				fn_KLNIAEdu(noEmp);			//손보생보 보수교육 이력 (리스트) 				
//  				fn_enTrust(noEmp);			//위촉계약서 				
//  				fn_getFP(noEmp);			//FP코드 				
//  				fn_getFamily(noEmp);		//가족사항 				
//  				fn_getCerti(noEmp);			//자격증 				
//  				fn_getIpbo(noEmp);			//입보				
//  				fn_getJustice(noEmp);		//상벌 					
//  				fn_getJobTitleHis(noEmp);	//직책변경 				
// 				fn_getSawonList();			//전체사원리스트								
// 				fn_latestKLNIA(noEmp);		//F_FP별협회최종등록말소조회(최종)				
// 				fn_latestKLNIAEdu(noEmp);	//F_사원_FP별보수교육이력목록조회(최종)				
// 				fn_getFile(noEmp);			//파일
// 				fn_getFPSactionHis(noEmp);	//FP제재이력
// 				fn_getFPCompMgt(noEmp);		//FP민원현황
// 				fn_getVOC(noEmp);			//VOC
// 				fn_getAccount(noEmp);		//계좌
// 			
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
	
// 		fn_GetPersonMst(noEmp);				
// 		fn_GetPersonHis(noEmp);				
//  		fn_GetPersonDetail1(noEmp);	//디테일1 				
//  		fn_GetPersonDetail2(noEmp);	//디테일2 				
//  		fn_KLNIA(noEmp);			//손보생보 등록/말소일자(리스트) 				
//  		fn_KLNIAEdu(noEmp);			//손보생보 보수교육 이력 (리스트) 				
//  		fn_enTrust(noEmp);			//위촉계약서 				
//  		fn_getFP(noEmp);			//FP코드 				
//  		fn_getFamily(noEmp);		//가족사항 				
//  		fn_getCerti(noEmp);			//자격증 				
//  		fn_getIpbo(noEmp);			//입보				
//  		fn_getJustice(noEmp);		//상벌 					
//  		fn_getJobTitleHis(noEmp);	//직책변경 				
// 		fn_getSawonList();			//전체사원리스트								
// 		fn_latestKLNIA(noEmp);		//F_FP별협회최종등록말소조회(최종)				
// 		fn_latestKLNIAEdu(noEmp);	//F_사원_FP별보수교육이력목록조회(최종)				
// 		fn_getFile(noEmp);			//파일
// 		fn_getFPSactionHis(noEmp);	//FP제재이력
// 		fn_getFPCompMgt(noEmp);		//FP민원현황
// 		fn_getVOC(noEmp);			//VOC
// 		fn_getAccount(noEmp);		//계좌
// 				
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
	//trace(obj.name);
	
	//##################################	생손보협회
	if (obj.name == 'btn_add_4')
	{
		ds_KLNIA.addRow();
		ds_KLNIA.setColumn(ds_KLNIA.rowcount-1,"등록사원코드",gv_userId);
		ds_KLNIA.setColumn(ds_KLNIA.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));
		ds_KLNIA.setColumn(ds_KLNIA.rowcount-1,"등록당시점포코드",ds_person_mst.getColumn(0, "점포코드"));	
	}
	else if (obj.name == 'btn_del_4')
	{
		ds_KLNIA.deleteRow(Tab00.tabpage4.Grid00.currentrow);
	}
	
	//##################################	가족관계
	else if (obj.name == 'btn_add_5')
	{
		ds_family.addRow();
			
		ds_family.setColumn(ds_family.rowcount-1,"등록사원코드",gv_userId);
		ds_family.setColumn(ds_family.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));	

	}
	else if (obj.name == 'btn_del_5')
	{
		ds_family.deleteRow(Tab00.tabpage5.Grid00.currentrow);
	}
	
	//##################################	계좌
	else if (obj.name == 'btn_add_8')
	{
		ds_account.insertRow(0);
			
		ds_account.setColumn(0,"등록사원코드",gv_userId);
		ds_account.setColumn(0,"시작일자",Base.date.getDate());
		ds_account.setColumn(0,"종료일자","99991231");
		ds_account.setColumn(0,"사원코드",ds_person_mst.getColumn(0, "사원코드"));	

	}
	else if (obj.name == 'btn_del_8')
	{
		ds_account.deleteRow(Tab00.tabpage8.Grid00.currentrow);
	}
	
	//##################################	상벌사항
	else if (obj.name == 'btn_add_10')
	{
		ds_justice.addRow();
		
		ds_justice.setColumn(ds_justice.rowcount-1,"상벌일자", Base.date.getDate());
		ds_justice.setColumn(ds_justice.rowcount-1,"등록사원코드",gv_userId);
		ds_justice.setColumn(ds_justice.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));
	}
	else if (obj.name == 'btn_del_10')
	{
		ds_justice.deleteRow(Tab00.tabpage10.Grid00.currentrow);
	}
	
	//##################################	위촉계약서
	else if (obj.name == 'btn_add_11')
	{
		
		ds_entrust.addRow();
		
		ds_entrust.setColumn(ds_entrust.rowcount-1,"등록사원코드",gv_userId);
		ds_entrust.setColumn(ds_entrust.rowcount-1,"등록사원명",gv_userName);
		ds_entrust.setColumn(ds_entrust.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));
	
	}
	else if (obj.name == 'btn_del_11')
	{
		ds_entrust.deleteRow(Tab00.tabpage11.Grid00.currentrow);
	}
	
	//##################################	자격정보
	else if (obj.name == 'btn_add_12')
	{
		ds_certi.addRow();
		
		ds_certi.setColumn(ds_certi.rowcount-1,"등록사원코드",gv_userId);
		ds_certi.setColumn(ds_certi.rowcount-1,"사원코드",ds_person_mst.getColumn(0, "사원코드"));
	}
	else if (obj.name == 'btn_del_12')
	{
		ds_certi.deleteRow(Tab00.tabpage12.Grid00.currentrow);
	}
}

//트리 
function btn_expend_onclick(obj:Button,  e:ClickEventInfo)
{
	//trace(btn_expend.text);
	//trace("권한="+div_search.cbo_cdAuthority.value);
	if(btn_expend.text == ">")
	{
		btn_expend.text = "<";
		grd_tree.treeinitstatus = "expand,all"; 
	}
	else
	{
		btn_expend.text = ">";
		grd_tree.treeinitstatus = "collapse,null"; 
		grd_tree.setTreeStatus(0, true);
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
	var nameComp = obj;
	//trace(n + ' ' + curFrame);
	
	
  var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
  if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  div_search.edt_nmKorname02.value = '';
  
  
	if (n == 13)	//n == 13 & curFrame == "childframe"
	{
	 
    gfn_getListPopEmp({
            jumpoCode:sCd_Dept // 점포코드
            ,empName:comSys.transNullToEmpty(obj.value) // 사원명(선택입력)
            ,empCode:"" // 사원코드(선택입력)
            ,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
            ,formObj:this // 팝업이 생성될 Form
            // ,width: 300 // 팝업크기 - 가로(선택입력)
            // ,height: 200 // 팝업크기 - 세로(선택입력)
            ,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
                if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
                    nameComp.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
                    div_search.edt_nmKorname02.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
                    fn_search();
                }
                div_search.edt_nmKorname01.imemode= "hangul"; // 한글  
                return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
            }
        });
         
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

//음력표시 (제외)
// function fn_convertLuntoSol()
// {
// 	
// 	if(Tab00.tabpage1.div_detail01.cbo_cdSolar.value == '1')
// 	{
// 		Tab00.tabpage1.div_detail01.MaskEdit00.value = Tab00.tabpage1.div_detail01.Calendar00.value;
// 	}
// 	else if(Tab00.tabpage1.div_detail01.cbo_cdSolar.value == '2')
// 	{
// 		var dateT = Tab00.tabpage1.div_detail01.Calendar00.value;
// 				
// 		var sRtn = fn_lunarToSolar(String(dateT), lunT);	
// 		Tab00.tabpage1.div_detail01.MaskEdit00.value = sRtn;
// 		
// 	}
// }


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
function Tab00_tabpage8_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//trace(ds_account.getColumn(Tab00.tabpage8.Grid00.currentrow, "계좌구분"));
	
	//var varCol1 = ds_account.findRowAs("계좌구분","01");
	//var varCol2 = ds_account.findRowAs("계좌구분","02");
	
	//trace(varCol1 + "//" + varCol2);
}

// function Splitter00_cansplittermove(obj:Splitter,  e:MouseEventInfo)
// {
// 	var splitX = obj.position.right; //e.screenX + 815;
// 	
// 	trace("x="+splitX + " formX=" + this.position.width);
// 
// 	if(splitX + 820 > this.position.width) return false;
// }

function fnc_getSawonTree(gbn){    
 
  var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
  if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
  
  
    fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept+" sGbn="+gbn
		,"fn_afterSearch"
		,true
	);
   
  
  //fn_BCE00();
}

function CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
    var gbn = obj.value;
    fn_dataSearch(gbn);
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if(obj.text =='화면 크게(+)') {
	  // Tab00.tabpage2.Grid001.position2.left   = 7;
	  // Tab00.tabpage2.Grid001.position2.top    = 31;
	  // Tab00.tabpage2.Grid001.position2.right  = 6;
	  // Tab00.tabpage2.Grid001.position2.bottom = 20; 
	   Div00.Tab00.position2 = "absolute l:1 r:1 t:206 h:510"; 
	  
	   obj.text = '화면 작게(-)';
   }
   else {
        
       Div00.Tab00.position2 = "absolute l:1 r:1 t:406 h:310"; 
      // div_sawon.div_sawonD.tab_sawon.tabpage1.Grid00.position2 = "absolute l:1.23% w:52.59% t:26 h:90.12%";
	   obj.text = '화면 크게(+)';
   }
}
// 팝업열기

function div_search_btn_schSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "NO_EMP", "NM_KORNAME");
}
//사원찾기 초기화
function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "NO_EMP", "NM_KORNAME");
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
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }   
}
 