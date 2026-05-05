/********************************************************************************
 * Name			: InComeCalcPgm.xfdl
 * Title		: 지사수수료 정산
 * Desc			: 지사수수료 정산 및 조회
 * 작성자		: B.S.H
 * 작성일		: 2016.2.24
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드
  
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
 
 var sDate      = '';
 var sCdDept    = '';
 var sCdDeptNm  = '';
 var sInsureCd  = '';
 var sInsureNm  = '';
 var sSaveProcChk = ''; 

 var sInitemgbCd  = '';  //항목구분코드
 var sInitemCd    = '';  //항목코드
 var sInitemName  = '';  //항목명
 var sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
 var sWorkGubun   = '';  //작업구분(BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목))
 var sWorkContent = '';  //작업내용(JISA(지사) / COMPANY(회사))
 
 var uploadCheck = '';
 var REDISTCheck = '';   //재분배 계산여부
 
 var sMagam = 'F';
 var sAuthCheck = 'F';
 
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
 	        {code:"IS01", dsName:"ds_cdGbn",  selecttype:"S",targetObj:div_search.cbo_Insure} // 보험사...
		];
		
	
	//공통코드 가져오기
	gfn_comCode(param);
	ds_cdGbn.filter("STR_RELATION2 == 'L'");
	ds_cdGbn.updateSortGroup("S:+NO_SORT");		
	div_search.cbo_Insure.index=0;

	//동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;  //소속상위코드 	
	div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
	    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    ///////////////////////////////////////////////// 
    
    
    fv_btnYN_excel ='T';  // 그리드에 엑셀 받기기능 추가
    
    FormClear('전체');	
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
 * 사용자정보 조회
 */ 
function fn_search()
{    
    var jumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text);

    if (jumpoNam == "") {		  
	  fn_Jojicsearch();    //점포조직에 의한 조회
    }
    else
    {
	  fn_JumpoNmSearch();  //점포명에 의한 조회
    }
    
    //마감체크
    var sDeptCd = fn_ogranLastVal(); 
    
    //trace(sDeptCd);
    
    fn_GetOrgDept_Mgm(sDeptCd);
    
    //담당자 체크
    fn_authCheck();
}

function fn_Jojicsearch()
{    
  var sCd_Dept = fn_ogranLastVal();           // 선택한 최종조직코드
  if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
  //원수사명 체크
  if(!(Base.isEmpty(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text))))  ModifyCheck();
  
  FormClear('전체');
     
  fsp_clear();
  fsp_addSearch("insaorg:sel_org_tree", false);
	
  //connect server
  fsp_callService(
		 ""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept
		,"fn_afterSearch"
		,true   //isErrorNotCall
		,false  //isNotShow
		,false  //isSync
		,"TREE"  //서비스요청 ID
  );
}

//담당자 체크
function fn_authCheck()
{
   ds_input1.setColumn(0,"사원코드",fv_sNoEmp);
   ds_input1.setColumn(0,"보험사코드",comSys.transNullToEmpty(div_search.cbo_Insure.value));
    
   //1.담당여부에 따른 버튼 안 보이게..
   fsp_clear();
   fsp_addSearch("pay:P_IncomePay_owner_s", false);
	
   fsp_callService(
		""
		,""
		,"ds_input1=ds_input1"	// inDs
		,"ds_authCheck=ds_output"// outDs
		,""
		,"fn_afterSearch" // 데이터셋 후처리..
		,true   //isErrorNotCall
		,false  //isNotShow
		,true  //isSync
		,"AUTH"  //서비스요청 ID
	); 
}

/**
 * 신규 호출
 */
function fn_new()
{
  // ds_dept_mst.clearData();
 //  ds_dept_mst.addRow();
}

/**
 * 삭제 호출
 */
function fn_delete()
{
    alert("삭제");
}

/**
 * 저장 호출
 */
function fn_save()
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('저장') != 'TRUE') 
    {
        return;    
    }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //수정된 자료가 있는지 체크 및 저장    
    if(!(Base.isEmpty(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text))))  ModifyCheck('저장');
}

/**
 * 출력 호출
 */
function fn_print()
{
   this. print(false);
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
   alert("엑셀");
}

// /**
//  * 화면 닫기 전 체크 함수 (필요없으면 함수를 없애거나 리턴값이 true를 적용)
//  */
// function fn_beforClose()
// {
//     if(comSys.isDsUpdateChk(ds_dept_mst))
//     {
//         return false;
//     }
//     else
//     {
//         return true;
//     }   
// }
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) 
{
     if (TrId == 'TREE') 
     {
         grd_tree.treeinitstatus= "collapse,null"; 
		 grd_tree.setTreeStatus(0,true);
		 sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	 }
	 else if (TrId == 'MAGAM')
	 {
		sMagam = ds_magam.getColumn(0,"마감여부");
		
	    if ((ds_magam.rowcount > 0) && sMagam == 'F')
	    {
	       BtnEnable('true');  //마감(X) 버튼 활성화
	    }
	    else 
	    {
	       BtnEnable('false');  //마감(O) : 버튼 비활성화
	    }
	 }
	 else if (TrId == 'AUTH')
	 {
		sAuthCheck = ds_authCheck.getColumn(0,"수수료담당자여부");
		
	    if ((ds_authCheck.rowcount > 0) && sAuthCheck == 'F')
	    {
	       BtnEnable('false');  //버튼 비활성화
	    }
	    else 
	    {
	       BtnEnable('true');  //버튼 활성화
	    }
	 }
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
        comSys.showMsg("I0004","I",["저장"]);
        fn_search();          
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
   }
}


function fn_afterGetOrgDept(){  
    /*
    var sFromDt = ds_detail.getColumn(0,"NOTICEFROM");
	var sToDt = ds_detail.getColumn(0,"NOTICETO");
	if(!(Base.isEmpty(sFromDt) || Base.isEmpty(sToDt))) div_detail1.cp_periodCal00.setData([sFromDt,sToDt]);
	*/
}
        

//[일괄 정산] 저장 후
//(순서 : 1.지사 계산 -> 2.회사 계산 -> 끝)
function fn_CallBackIncomeBatch(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {              
        Display_Message("", false);  ////작업진행시 진행상태 Display
   }
   else {
      
      if (TrId == 'JISA') //1.지사 계산
      {
	    //comSys.showMsg("수입수수료 [지사정산] 작업이 완료되었습니다.","I");	    
	    Display_Message("[2/2] 수입수수료 [회사 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
	    
	    //순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
        fn_Income_Batch_Proc('BATCH', 'COMPANY', "", "");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	  }
	  else if (TrId == 'COMPANY') 
	  {	
	    Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("수입수수료 [정산] 작업이 완료되었습니다.","I");	 
	    	       
        //결과 조회
	    //fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	    fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));	    	       
	  }
   }
}

//[재분배 정산] 저장 후
//(순서 : 1.지사 계산 -> 2.회사 계산 -> 끝)
//전체 지사별 재분배수수료 계산 (※재분배 인 경우 -> 재분배작업(REDISTYN = Y) 수수료 항목만 계산함)
function fn_CallBackIncomeREDIST(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {              
        Display_Message("", false);  ////작업진행시 진행상태 Display
   }
   else {
      
      if (TrId == 'JISA') //1.지사 계산
      {
	    //comSys.showMsg("지사수수료 [지사정산] 작업이 완료되었습니다.","I");	    
	    Display_Message("[2/2] 수입수수료 [회사 재분배 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
	    	    
	    //순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
        fn_Income_REDIST_Proc('REDIST', 'COMPANY', "", "");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	  }
	  else if (TrId == 'COMPANY') 
	  {	
	    Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("수입수수료 [재분배 정산] 작업이 완료되었습니다.","I");	 
	    	       
        //결과 조회
	    //fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	    fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));	    	       
	  }
   }
}


//[개별정산] 저장 후
//(순서 : 1.지사 계산 -> 끝)
function fn_CallBackIncomeIndiv(ErrorCode, ErrorMsg, TrId)
{   
   if(ErrorCode < 0) { 
        Display_Message("", false);  ////작업진행시 진행상태 Display	
   }
   else {
        Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("수입수수료 [개별정산] 작업이 완료되었습니다.","I");	 
	       
        //결과 조회
	    //fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	    fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));		       
   }
}

//[특정수수료항목 정산] 저장 후
//(순서 : 1.지사 계산 -> 2.회사 계산 -> 끝)
function fn_CallBackIncomeSpecial(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {              
        Display_Message("", false);  ////작업진행시 진행상태 Display
   }
   else {
      
      if (TrId == 'JISA') //1.지사 계산
      {
	    //comSys.showMsg("지사수수료 [지사정산] 작업이 완료되었습니다.","I");	    
	    Display_Message("[2/2] 수입수수료 [회사 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
	    	    
	    //순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
        fn_Income_Special_Proc('SPECIAL', 'COMPANY', sInitemgbCd, sInitemCd);  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	  }
	  else if (TrId == 'COMPANY') 
	  {	
	    Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("수입수수료 [정산] 작업이 완료되었습니다.","I");	 
	    	       
        //결과 조회
	    //fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	    fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));	
	    
	  }
   }
}

//(일괄용) [특정수수료항목 정산] 저장 후
//(순서 : 1.지사 계산 -> 2.회사 계산 -> 끝)
function fn_CallBackIncomeSpecial1(ErrorCode, ErrorMsg, TrId)
{
	if(ErrorCode < 0) {              
		Display_Message("", false);  ////작업진행시 진행상태 Display
	} else {
      
		if (TrId == 'JISABATCH') //1.지사 계산
		{
			//comSys.showMsg("수입수수료 [지사정산] 작업이 완료되었습니다.","I");	    
			Display_Message("[2/2] 수입수수료 [회사 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
	    	    
			//순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
			fn_Income_Special_Proc1('SPECIAL', 'COMPANY', sInitemgbCd, sInitemCd, "BATCH");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
		}
		else if (TrId == 'JISABATCHEND') 
		{	
			//comSys.showMsg("수입수수료 [지사정산] 작업이 완료되었습니다.","I");	    
			Display_Message("[2/2] 수입수수료 [회사 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
	    	    
			//순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
			fn_Income_Special_Proc1('SPECIAL', 'COMPANY', sInitemgbCd, sInitemCd, "BATCHEND");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	    
		}
		else if (TrId == 'COMPANYBATCHEND') 
		{	
			Display_Message("", false);  ////작업진행시 진행상태 Display
			comSys.showMsg("수입수수료 [정산] 작업이 완료되었습니다.","I");	 
	    	       
			//결과 조회
			//fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
			fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));	
	    
	  }
   }
}

//일괄마감,개별마감 저장 후                                
function fn_CallBackIncomeMagamBatch(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {
      if (TrId == 'BATCH')
      {
	    comSys.showMsg("수입수수료 [일괄마감] 작업이 실패되었습니다."+ErrorMsg,"E");
	  }
	  else
	  {
	    comSys.showMsg("수입수수료 [개별마감] 작업이 실패되었습니다."+ErrorMsg,"E");
	  }
   }
   else {
      BtnEnable('false');  //마감(O) : 버튼 비활성화
      
      if (TrId == 'BATCH')
      {
	    comSys.showMsg("수입수수료 [일괄마감] 작업이 완료되었습니다.","I");
	  }
	  else
	  {
	    comSys.showMsg("수입수수료 [개별마감] 작업이 완료되었습니다.","I");
	  }
   }
}


//항목별(실적,소득,지원,공제) DATA 수정 후
function fn_CallBackIncomeSave(ErrorCode, ErrorMsg, TrId)
{
   sSaveProcChk = '';

   if(ErrorCode < 0) {
      comSys.showMsg("수입수수료 [실적저장] 작업이 실패되었습니다."+ErrorMsg,"E");
      sSaveProcChk = '';
	  return;
   }
   else 
   {
      if (TrId == 'C01') 
      {
		 if(comSys.isDsUpdateChk(ds_income)==true) 
		 {
		    fn_Income_Save_C02(); //2.보험사별 수수료 집계 DATA 저장 --> 소득항목 수정(저장)
		 }		 
		 else if(comSys.isDsUpdateChk(ds_deduct)==true) 
		 {
		    fn_Income_Save_C04(); //4.보험사별 수수료 집계 DATA 저장 --> 공제항목 수정(저장)
		 }	         
         
         //실적(C01) 항목만 변경될 경우에는 총소득을 수정 작업을 하지 않는다.         
         comSys.showMsg("수입수수료 [저장] 작업이 완료되었습니다.","I");
         sSaveProcChk = '';
         
	     //결과 조회   	     
	     fn_GetOrgDept_Mgm(sCdDept);  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	     fn_GetOrgDept(sCdDept);          
      }
      else if (TrId == 'C02') 
      {
		 if(comSys.isDsUpdateChk(ds_deduct)==true) 
		 {
		    fn_Income_Save_C04(); //4.보험사별 수수료 집계 DATA 저장 --> 공제항목 수정(저장)
		 }	
         
         sSaveProcChk = 'TRUE';
      }       
      else if (TrId == 'C04') 
      {
         sSaveProcChk = 'TRUE';
      }  
      else if (TrId == 'TOTAL') //총소득 반영 후 최종 결과 저장 완료 메세지 보여줌
      {
         comSys.showMsg("수입수수료 [저장] 작업이 완료되었습니다.","I");
         sSaveProcChk = '';
         
	     //결과 조회   	     
	     fn_GetOrgDept_Mgm(sCdDept);  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	     fn_GetOrgDept(sCdDept);      	     
      }                     
   }
   
   if (sSaveProcChk == 'TRUE')
   {
      //alert('총소득 저장 시작');      
      fn_Income_Save_TOTAL(); //5.보험사별 수수료 집계 DATA 저장 --> 총소득 수정(저장)
   }
}


//[건별생성,건별삭제,총소득재생성,보험사초기화] 저장 후
function fn_CallBackIncomeEtc(ErrorCode, ErrorMsg, TrId)
{
   if(ErrorCode < 0) {              
        Display_Message("", false);  //작업진행시 진행상태 Display
   }
   else {
      
      if ( (TrId == '건별생성') || (TrId == '건별삭제') ) //1.건별생성(11)
      {	  
        Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("[ " +TrId+ " ] 작업이 완료되었습니다.","I");	 
	  }     
	  else if ( (TrId == '총소득재생성') || (TrId == '전체삭제') )
	  {	
	    Display_Message("", false);  ////작업진행시 진행상태 Display
	    comSys.showMsg("[ " +TrId+ " ] 작업이 완료되었습니다.","I");	 
	    	       
        //결과 조회
	    //fn_GetOrgDept_Mgm(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	  
	    fn_GetOrgDept(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));	    	       
	  }
   }
}


function fn_afterSearch_BRAcc(ErrorCode, ErrorMsg, TrId)
{
  var chkGbn = '';
  var nRow = 0;
  
  if (ds_detail.rowcount > 0) {  
     if (TrId == 'C01'){//실적
		
		for(var i =0;i<ds_detail.rowcount; i++){  //조회한 항목명 리스트
		   chkGbn = 'T';
		   
		   for(var j =0;j<ds_result.rowcount; j++) {
			  if (ds_detail.getColumn(i,"INITEMCD") == ds_result.getColumn(j,"항목코드"))
			   {
				  chkGbn = 'F';
			   }
		   }  //End of (For ~~~ 2번)	
		   
		   //새로운 항목이면 그리드 추가
		   if (chkGbn == 'T'){
		     
			 //1.화면에 보이는 그리드 설정
			 nRow = ds_result.addRow();
			 		 	 
		 	 ds_result.setColumn(nRow,"일련번호",     ds_result.rowcount);
		 	 ds_result.setColumn(nRow,"업적년월",     div_search.cp_monthCal00.getData());
		 	 ds_result.setColumn(nRow,"점포코드",     comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));
			 ds_result.setColumn(nRow,"보험사코드",   ds_detail.getColumn(i,"ISRCORPCD"));
			 ds_result.setColumn(nRow,"항목구분코드", ds_detail.getColumn(i,"INITEMGBCD"));
			 ds_result.setColumn(nRow,"항목코드",     ds_detail.getColumn(i,"INITEMCD"));
			 ds_result.setColumn(nRow,"항목명",       ds_detail.getColumn(i,"INITEMNM"));             
             ds_result.setColumn(nRow,"금액", 0);             
             ds_result.setColumn(nRow,"문자", "");              
             ds_result.setColumn(nRow,"체크", "IN");
		   }		   
	   }  //End of (For ~~~ 1번)	   	    
     } //End of (if (TrId == 'C01'))
     
     if (TrId == 'C02'){//소득
		
		for(var i =0;i<ds_detail.rowcount; i++){  //조회한 항목명 리스트
		   chkGbn = 'T';
		   
		   for(var j =0;j<ds_income.rowcount; j++) {
			  if (ds_detail.getColumn(i,"INITEMCD") == ds_income.getColumn(j,"항목코드"))
			   {
				  chkGbn = 'F';
			   }
		   }  //End of (For ~~~ 2번)	
		   
		   //새로운 항목이면 그리드 추가
		   if (chkGbn == 'T'){
		     
			 //1.화면에 보이는 그리드 설정
			 nRow = ds_income.addRow();
		 	 
		 	 ds_income.setColumn(nRow,"일련번호",     ds_income.rowcount);
		 	 ds_income.setColumn(nRow,"업적년월",     div_search.cp_monthCal00.getData());
		 	 ds_income.setColumn(nRow,"점포코드",     comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));
			 ds_income.setColumn(nRow,"보험사코드",   ds_detail.getColumn(i,"ISRCORPCD"));
			 ds_income.setColumn(nRow,"항목구분코드", ds_detail.getColumn(i,"INITEMGBCD"));
			 ds_income.setColumn(nRow,"항목코드",     ds_detail.getColumn(i,"INITEMCD"));
			 ds_income.setColumn(nRow,"항목명",       ds_detail.getColumn(i,"INITEMNM")); 
             ds_income.setColumn(nRow,"금액", 0);             
             ds_income.setColumn(nRow,"체크", "IN");
		   }		   
	   }  //End of (For ~~~ 1번)	   	    
     } //End of (if (TrId == 'C02'))
     
     if (TrId == 'C04'){//공제
		
		for(var i =0;i<ds_detail.rowcount; i++){  //조회한 항목명 리스트
		   chkGbn = 'T';
		   
		   for(var j =0;j<ds_deduct.rowcount; j++) {
			  if (ds_detail.getColumn(i,"INITEMCD") == ds_deduct.getColumn(j,"항목코드"))
			   {
				  chkGbn = 'F';
			   }
		   }  //End of (For ~~~ 2번)	
		   
		   //새로운 항목이면 그리드 추가
		   if (chkGbn == 'T'){
		     
			 //1.화면에 보이는 그리드 설정
			 nRow = ds_deduct.addRow();
		 	 
		 	 ds_deduct.setColumn(nRow,"일련번호",     ds_deduct.rowcount);
		 	 ds_deduct.setColumn(nRow,"업적년월",     div_search.cp_monthCal00.getData());
		 	 ds_deduct.setColumn(nRow,"점포코드",     comSys.transNullToEmpty(div_detail00.edt_cdCompany.text));
			 ds_deduct.setColumn(nRow,"보험사코드",   ds_detail.getColumn(i,"ISRCORPCD"));
			 ds_deduct.setColumn(nRow,"항목구분코드", ds_detail.getColumn(i,"INITEMGBCD"));
			 ds_deduct.setColumn(nRow,"항목코드",     ds_detail.getColumn(i,"INITEMCD"));
			 ds_deduct.setColumn(nRow,"항목명",       ds_detail.getColumn(i,"INITEMNM")); 
             ds_deduct.setColumn(nRow,"금액", 0);             
             ds_deduct.setColumn(nRow,"체크", "IN");
		   }		   
	   }  //End of (For ~~~ 1번)	   	    
     } //End of (if (TrId == 'C04'))
     
  }  //End of (if (ds_detail.rowcount > 0))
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

//조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)
function fn_GetOrgDept_Mgm(sCdDept) {
   sDate = div_search.cp_monthCal00.getData();
   sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
   
   //trace("업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd);
   
   //1.마감여부에 따른 일괄정산 버튼 안 보이게..
   //마감체크하는 로직 여기에.
   fsp_clear();
   fsp_addSearch("pay:P_IncomePay_magam_01_s", false);
	
   fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_magam=ds_output6"// outDs
		,"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd
		,"fn_afterSearch" // 데이터셋 후처리..
		,true   //isErrorNotCall
		,false  //isNotShow
		,false  //isSync
		,"MAGAM"  //서비스요청 ID
	); 
}


/**
 * 수수료 정산 데이터 조회 함수
 */
//function fn_GetCalculate(obj:Dataset,sFSP,sCdDept,sGbn,sOut) //데이터셋, fsp주소, 조직코드, 항목구분코드 
function fn_GetOrgDept(sCdDept)
{ 	
	sDate = div_search.cp_monthCal00.getData();
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);

	fsp_clear();
	fsp_addSearch("pay:P_IncomePay_Total_01_s", false); //총소득	
	fsp_addSearch("pay:P_IncomePay_SJK_01_s", false);   //실적
	fsp_addSearch("pay:P_IncomePay_SJK_02_s", false);   //소득
	fsp_addSearch("pay:P_IncomePay_SJK_04_s", false);   //공제
	
	fsp_callService(
		""
		,""
		,""	// inDs
		, "ds_total=ds_output0"		
		+ " ds_result=ds_output1"
		+ " ds_income=ds_output2"
		+ " ds_deduct=ds_output4"// outDs
		,"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd
		,"" // 데이터셋 후처리..
		,true
	); 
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
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...
   }
   return sDeptCd;
 }
 
 //정산 전 업로드 데이터 검증
 function fn_upload_check()
 {
	
	var chkdate = div_search.cp_monthCal00.getData();  
	var isrCD  = div_search.cbo_Insure.value; 
	
	ds_upload_input.setColumn(0,"업적년월",chkdate);
	ds_upload_input.setColumn(0,"보험사코드",isrCD);
	    
	//trace(ds_upload_input.saveXML());
	                 
	fsp_clear();
	fsp_addSingle("pay:PayUpload_check_2", "", 0, "", "N");
	// 서버 호출 
	fsp_callService(
		""
		,""
		,"ds_input=ds_upload_input:A"	// inDs
		,"ds_upload_result=ds_output"	// outDs 
 		,""
		,"fn_upload_check_result"
		,false
		,false
		,true
		,''
	);
}


//재분배 정산 전 [재분배계산하는 수수료 항목]이 있는지 체크
//전체 지사별 재분배수수료 계산 (※재분배 인 경우 -> 재분배작업(REDISTYN = Y) 수수료 항목만 계산함)
function fn_REDIST_check()
 {	
	var chkdate = div_search.cp_monthCal00.getData();  
	var isrCD  = div_search.cbo_Insure.value; 	
	
	ds_upload_input.setColumn(0,"업적년월",chkdate);
	ds_upload_input.setColumn(0,"보험사코드",isrCD);
		                 
	fsp_clear();
	fsp_addSingle("pay:P_IncomePgm_REDIST_Check", "", 0, "", "N");
	// 서버 호출 
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_upload_input:A"	// inDs
		,"ds_REDIST_result=ds_output"	// outDs 
 		,""
		,"fn_REDIST_check_result"
		,false
		,false
		,true
		,''
	);
}


function fn_upload_check_result(strSvcId, nErrorCode, strErrorMsg)
{
	if( nErrorCode < 0 ){
		comSys.showMsg("E0002","E",[strErrorMsg]);  
		return;
	}	 
	else {
		
		var rtbl;
		var r1;
		var r2;
		var rX1;
		var rX2;
		var rMsg = '';
		
		for(i = 0; i < ds_upload_result.rowcount; i++)
		{
			rtbl = ds_upload_result.getColumn(i,"테이블명");
			r1 = ds_upload_result.getColumn(i,"증번미매칭");
			r2 = ds_upload_result.getColumn(i,"계약상태미매칭");
			
			if (r1 == "0"){
				rX1 = '';
			} else {
				rX1 = '증번미매칭 [' + r1 + '] 건';
			}
			
			if (r2 == "0"){
				rX2 = '';
			} else {
				rX2 = '계약상태미매칭 [' + r2 + '] 건';
			}
			
			if (rX1 != '' || rX2 != '')
			{
				rMsg = rMsg + '원장::' + rtbl + ' : \t' + rX1 + ' ' + rX2 + '\n';
			}

		}
				
		
		if(rMsg != ''){
			comSys.showMsg("보험사 원장에 미매칭 건이 있습니다!!!\n\n" + 
						"[미매칭건]\n" +
						rMsg,"I");
						
			uploadCheck = 'FALSE';

		} else {
			//comSys.showMsg("보험사 원장 체크 완료!" ,"I");
			
			uploadCheck = 'TRUE';
		}
	}    
}
 

//재분배 정산 전 [재분배계산하는 수수료 항목]이 있는지 체크
function fn_REDIST_check_result(strSvcId, nErrorCode, strErrorMsg)
{
	if( nErrorCode < 0 ){
		comSys.showMsg("E0002","E",[strErrorMsg]);  
		return;
	}	 
	else {
		
		var rtbl;
		var rMsg = '';
		REDISTCheck = 'FALSE';  
		
		for(i = 0; i < ds_REDIST_result.rowcount; i++)
		{
			rtbl = ds_REDIST_result.getColumn(i,"INITEMNM");  //수수료항목명
			
			rMsg = rMsg + '수수료 항목명 : ' + rtbl + '\n';
		}
				
		
		if(rMsg != ''){
			comSys.showMsg("[재분배 정산] 수수료 항목이 있습니다!!!\n\n\n" + rMsg,"I");
			REDISTCheck = 'TRUE';
		}
	}    
}

       
//[BATCH(일괄작업)] 보험사별 수수료 집계작업 proc 호출 .. 
function fn_Income_Batch_Proc(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    sCdDept = '0000000001';  //일괄정산 처리시 기본값(회사)
//     
//     if ( div_detail05.cbLifeJ.isChecked() == true && div_detail05.cbFireJ.isChecked() == true )    {		
// 		sInsureCd = 'ISR000';
//     } else if ( div_detail05.cbLifeJ.isChecked() == true && div_detail05.cbFireJ.isChecked() == false )    {
// 		sInsureCd = 'ISR100';
//     } else if ( div_detail05.cbLifeJ.isChecked() == false && div_detail05.cbFireJ.isChecked() == true )    {
// 		sInsureCd = 'ISR200';
//     } 
    
    //타임아웃 설정 30분
	application.httptimeout = 1800;
	
	//trace("업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp);
	
		
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료계산_통합)
	
	//작업구분(WORKGBN)  = [BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / REDIST(재분배정산)]
	//작업내용(WORKNAME) = [JISA(지사) / COMPANY(회사)]
	//작업항목구분코드(WORKINITEMGBCD) = [항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)]
    //작업항목코드(WORKINITEMCD)      = [특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)]
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeBatch" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 
}


//[REDIST(재분배정산)] 보험사별 수수료 집계작업 proc 호출 .. 
//전체 지사별 재분배수수료 계산 (※재분배 인 경우 -> 재분배작업(REDISTYN = Y) 수수료 항목만 계산함)
function fn_Income_REDIST_Proc(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    sCdDept = '0000000001';  //재분배정산 처리시 기본값(회사)
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료계산_통합)
	
	//작업구분(WORKGBN)  = [BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / REDIST(재분배정산)]
	//작업내용(WORKNAME) = [JISA(지사) / COMPANY(회사)]
	//작업항목구분코드(WORKINITEMGBCD) = [항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)]
    //작업항목코드(WORKINITEMCD)      = [특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)]
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeREDIST" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 
}


//[INDIVIDUAL(개별작업)] 보험사별 수수료 집계작업 proc 호출 .. 
function fn_Income_Individual_Proc(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료계산_통합)
	
	//작업구분(WORKGBN)  = [BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / SISANG(시상)]
	//작업내용(WORKNAME) = [JISA(지사) / COMPANY(회사)]
	//작업항목구분코드(WORKINITEMGBCD) = [항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)]
    //작업항목코드(WORKINITEMCD)      = [특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)]
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeIndiv" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 
}

//[SPECIAL(특정수수료항목)] 보험사별 수수료 집계작업 proc 호출 .. 
function fn_Income_Special_Proc(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    sCdDept = '0000000001';  //일괄정산 처리시 기본값(회사)
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료계산_통합)
	
	//작업구분(WORKGBN)  = [BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / SISANG(시상)]
	//작업내용(WORKNAME) = [JISA(지사) / COMPANY(회사)]
	//작업항목구분코드(WORKINITEMGBCD) = [항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)]
    //작업항목코드(WORKINITEMCD)      = [특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)]
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeSpecial" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 
}

//(일괄용) [SPECIAL(특정수수료항목)] 보험사별 수수료 집계작업 proc 호출 .. 
function fn_Income_Special_Proc1(WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD, BATCH)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    sCdDept = '0000000001';  //일괄정산 처리시 기본값(회사)
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료계산_통합)
	
	//작업구분(WORKGBN)  = [BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목) / SISANG(시상)]
	//작업내용(WORKNAME) = [JISA(지사) / COMPANY(회사)]
	//작업항목구분코드(WORKINITEMGBCD) = [항목구분코드별 작업시 / 특정수수료항목계산(SPECIAL) (입력값: 항목구분코드 = C01,C02,C04)]
    //작업항목코드(WORKINITEMCD)      = [특정수수료항목계산:SPECIAL 일때만 사용 (입력값: 항목코드 = 201)]
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+WORKGBN+" 작업내용="+WORKNAME+" 작업항목구분코드="+WORKINITEMGBCD+" 작업항목코드="+WORKINITEMCD+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeSpecial1" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,true   //isSync
		,WORKNAME+BATCH  //서비스요청 ID
	); 
}

//[일괄마감:BATCH/개별마감:MANUAL] 보험사/소속사별 지사수수료 마감작업 proc 호출 .. 
function fn_Income_Magam_Proc(WORKGBN)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Magam_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료_마감)
	
	//작업구분(WORKGBN) = [일괄마감:BATCH/개별마감:MANUAL]
	//※일괄마감: BATCH  인 경우 -> 소속사코드 : 전체를 일괄 마감처리
	//※개별마감: MANUAL 인 경우 -> 소속사코드 : 선택한 소속사코드값만 마감처리
			
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 점포코드="+sCdDept+" 보험사코드="+sInsureCd+" 작업구분="+WORKGBN+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeMagamBatch" // 데이터셋 후처리..
		,true   //isErrorNotCall
		,false  //isNotShow
		,false  //isSync
		,WORKGBN  //서비스요청 ID
	); 
}

//[건별생성,건별삭제,총소득재생성,보험사초기화] 수수료 집계작업 proc 호출 .. 
function fn_Income_ETC_Proc(WORKGBN, WORKNAME)
{
	sDate = div_search.cp_monthCal00.getData();	
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);    
    
    if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == true )    {		
		sInsureCd = 'ISR000';
    } else if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == false )    {
		sInsureCd = 'ISR100';
    } else if ( div_detail05.cbLife.isChecked() == false && div_detail05.cbFire.isChecked() == true )    {
		sInsureCd = 'ISR200';
    } 
    
	fsp_clear();
	fsp_addSearch("pay:P_Income_Calc_Etc_id", false);  //SP호출(SP_Name : P_지사수수료기타계산_통합)
	
	//작업구분(WORKGBN)  = 11(건별생성)/12(건별삭제)/21(총소득재생성)/51(전체삭제-실적,소득,총소득,원수사별 건별상세)
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 작업구분="+WORKGBN+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeEtc" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,WORKNAME  //서비스요청 ID
	); 
}

//Form Clear
function FormClear(ClearGBN)
{
   //1.DataSet Clear
   if (ClearGBN == '전체')
   {
     sCdDept   = "";
     sCdDeptNm = "";
     ds_total.clearData();    //총액
   }
     
   ds_result.clearData();   //실적
   ds_income.clearData();   //소득   
   ds_deduct.clearData();   //공제
   ds_detail.clearData();   //항목코드
   ds_magam.clearData();    //마감체크
   
   //BtnEnable('true');
   BtnEnable('false');
}

//false -> 마감(O) : 버튼 비활성화, true -> 마감(X) 버튼 활성화
function BtnEnable(GBN)
{  
  if ( sAuthCheck == 'T')
  {
	  pdp_commonBtn.btn_save.visible   = GBN; //저장
	  pdp_commonBtn.btn_new.visible    = GBN; //신규
	  pdp_commonBtn.btn_delete.visible = GBN; //삭제
		
	  //div_detail05.Btn_Indiv_Proc.visible  = GBN; //개별정산
	  div_detail05.Btn_Batch_Proc.visible  = GBN; //일괄정산
	  //div_detail05.Btn_Indiv_Mgm.visible   = GBN; //개별마감
	  div_detail05.Btn_Batch_Mgm.visible   = GBN; //일괄마감   
	  //div_detail05.Btn_Total_Proc.visible  = GBN; //총소득재생성  
	  //div_detail05.Btn_REDIST_Proc.visible = GBN; //재분배정산
	  div_detail05.Btn_ALL_Del.visible     = GBN; //전체삭제(초기화)
	  
	  div_detail05.Btn_Pay_Proc.visible    = GBN; //건별 생성
	  //div_detail05.Btn_Pay_Del.visible     = GBN; //건별 삭제
	  
	  //div_detail05.Btn_FPBatch_Proc.visible = GBN;	//FP건별 일괄정산
	  
	   
	  //실적
	//   if (sCdDept == '0000000001')
	//   {
	//      div_detail01.Btn_All_Add.visible = GBN; //전체추가  
	//      div_detail01.Btn_Del.visible     = GBN; //행삭제
	//   }
	//   else  //회사전체가 아닌경우 실적에서 항목 추가는 없다.(실적부분은 회사전체 집계시에서 사용됨)
	//   {
	//      div_detail01.Btn_All_Add.visible = false; //전체추가  
	//      div_detail01.Btn_Del.visible     = false; //행삭제  
	//   }
	  
	  div_detail01.Btn_All_Add.visible = GBN; //전체추가  
	  div_detail01.Btn_Del.visible     = GBN; //행삭제
	  
	  //소득
	  div_detail01.Btn_All_Add00.visible = GBN; //전체추가  
	  div_detail01.Btn_Del00.visible     = GBN; //행삭제 
	  //공제
	  div_detail01.Btn_All_Add01.visible = GBN; //전체추가  
	  div_detail01.Btn_Del01.visible     = GBN; //행삭제
  } else {
	  pdp_commonBtn.btn_save.visible   = false; //저장
	  pdp_commonBtn.btn_new.visible    = false; //신규
	  pdp_commonBtn.btn_delete.visible = false; //삭제
		
	  //div_detail05.Btn_Indiv_Proc.visible  = false; //개별정산
	  div_detail05.Btn_Batch_Proc.visible  = false; //일괄정산
	  //div_detail05.Btn_Indiv_Mgm.visible   = false; //개별마감
	  div_detail05.Btn_Batch_Mgm.visible   = false; //일괄마감   
	  //div_detail05.Btn_Total_Proc.visible  = false; //총소득재생성  
	  //div_detail05.Btn_REDIST_Proc.visible = false; //재분배정산
	  div_detail05.Btn_ALL_Del.visible     = false; //전체삭제(초기화)
	  
	  div_detail05.Btn_Pay_Proc.visible    = false; //건별 생성
	  //div_detail05.Btn_Pay_Del.visible     = false; //건별 삭제
	  
	  //div_detail05.Btn_FPBatch_Proc.visible = false;	//FP건별 일괄정산
	  
	  div_detail01.Btn_All_Add.visible 		= false; //전체추가  
	  div_detail01.Btn_Del.visible     		= false; //행삭제
	  
	  //소득
	  div_detail01.Btn_All_Add00.visible 	= false; //전체추가  
	  div_detail01.Btn_Del00.visible     	= false; //행삭제 
	  //공제
	  div_detail01.Btn_All_Add01.visible 	= false; //전체추가  
	  div_detail01.Btn_Del01.visible     	= false; //행삭제
  }
  
  //trace(GBN);
  
  if (GBN == 'true' && sAuthCheck == 'T' )
  {
		div_detail01.exGrid00.readonly = false;
		div_detail01.exGrid01.readonly = false;
		div_detail01.exGrid02.readonly = false;

  } else {
		div_detail01.exGrid00.readonly = true;
		div_detail01.exGrid01.readonly = true;
		div_detail01.exGrid02.readonly = true;
  }
}

function ErrCheck(GBN)
{
  var rtnVal = 'TRUE';
  
  //--------------- ERROR CHECK (START) ---------------------//
  var sYYMM = div_search.cp_monthCal00.getData();                   //업적년월
  sInsureNm = comSys.transNullToEmpty(div_search.cbo_Insure.text);  //원수사명
   
   
   if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == true )
    {	
		sInsureNm = '전체';
    } else if ( div_detail05.cbLife.isChecked() == true && div_detail05.cbFire.isChecked() == false )
    {
		sInsureNm = '생보전체';
    } else if ( div_detail05.cbLife.isChecked() == false && div_detail05.cbFire.isChecked() == true )
    {
		sInsureNm = '손보전체';
    }    
    
    
  //원수사명 체크
  if((Base.isEmpty(sInsureNm))) 
  {
     comSys.showMsg("보험사는 필수항목 입니다.","E");
     rtnVal = 'F01';
     return rtnVal;    
  }
  
  //업적년월 체크
  if((Base.isEmpty(sYYMM))) 
  {
     comSys.showMsg("업적년월은 필수항목 입니다.","E");
     rtnVal = 'F02';
     return rtnVal;    
  }     
     
  //그리드 전체추가 버튼 클릭시만 사용   
  if ((GBN == '전체추가') || (GBN == '개별정산') || (GBN == '개별마감'))
  {
     if (Base.isEmpty(sCdDept))
     {
     comSys.showMsg("점포는 필수항목 입니다.(점포를 선택하십시오.)","E");
     rtnVal = 'F04';
     return rtnVal;
     }
  }
  //--------------- ERROR CHECK (END) ---------------------//
    
  return rtnVal;
}

//ModifyCheck
function ModifyCheck(GBN)
{
  sInsureNm = comSys.transNullToEmpty(div_search.cbo_Insure.text);	
  //trace('1'); 
  if( comSys.isDsUpdateChk(ds_result) || comSys.isDsUpdateChk(ds_income) ||
	  comSys.isDsUpdateChk(ds_deduct) ){ 	  
      //trace('2'); 
  	  if(confirm( "  [ "+sInsureNm +" ] 수정된 데이터가 있습니다. 저장하시겠습니까?", "Question", "Question")){         
					
		  //1.보험사별 수수료 집계 DATA 저장 --> 실적항목 수정(저장)
		  if(comSys.isDsUpdateChk(ds_result)==true) 
		  {
		     fn_Income_Save_C01();
		  }
		  else if(comSys.isDsUpdateChk(ds_income)==true) 
		  {
		     fn_Income_Save_C02();
		  }		  
		  else if(comSys.isDsUpdateChk(ds_deduct)==true) 
		  {
		     fn_Income_Save_C04();
		  }			  
	  }	  
  }
  else
  {
     //저장Button 클릭시에만 반영함.
     if (GBN == '저장') comSys.showMsg("수정된 데이터가 없습니다. 저장불가!","E");
  }  
}

//1.보험사별 수수료 집계 DATA 저장 --> 실적항목 수정(저장)
function fn_Income_Save_C01()
{
  var chkProc = '';
  
  //1.실적항목 수정(저장) 반영
  if(comSys.isDsUpdateChk(ds_result)==true){ 
        
        fsp_clear();
		fsp_addSave(
			  "pay:P_Income_SiljukSave_i"	// insert
			, "pay:P_Income_SiljukSave_u"	// update
			, "pay:P_Income_SiljukSave_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	    // key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			 ""
			,""
			,"ds_input=ds_result:U"	// inDs
			,""	// outDs
			,"" // args 
			,"fn_CallBackIncomeSave"
			,true   //isErrorNotCall
			,false  //isNotShow
			,false  //isSync
			,'C01'  //서비스요청 ID
		);	
  }
}

//2.보험사별 수수료 집계 DATA 저장 --> 소득항목 수정(저장)
function fn_Income_Save_C02()
{  
   //2.소득항목 수정(저장) 반영
   if(comSys.isDsUpdateChk(ds_income)==true){         
        fsp_clear();
		fsp_addSave(
			  "pay:P_Income_SiljukSave_i"	// insert
			, "pay:P_Income_SiljukSave_u"	// update
			, "pay:P_Income_SiljukSave_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	    // key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			 ""
			,""
			,"ds_input=ds_income:U"	// inDs
			,""	// outDs
			,"" // args 
			,"fn_CallBackIncomeSave"
			,true   //isErrorNotCall
			,false  //isNotShow
			,false  //isSync
			,'C02'  //서비스요청 ID
		);
   }
}

     
//4.보험사별 수수료 집계 DATA 저장 --> 공제항목 수정(저장)
function fn_Income_Save_C04()
{
  //4.공제항목 수정(저장) 반영
  if(comSys.isDsUpdateChk(ds_deduct)==true){ 
        fsp_clear();
		fsp_addSave(
			  "pay:P_Income_SiljukSave_i"	// insert
			, "pay:P_Income_SiljukSave_u"	// update
			, "pay:P_Income_SiljukSave_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	    // key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		// 서버 호출 
		fsp_callService(
			 ""
			,""
			,"ds_input=ds_deduct:U"	// inDs
			,""	// outDs
			,"" // args 
			,"fn_CallBackIncomeSave"
			,true   //isErrorNotCall
			,false  //isNotShow
			,false  //isSync
			,'C04'  //서비스요청 ID
		);	
  }
}


//5.보험사별 수수료 집계 DATA 저장 --> 총소득 수정(저장)
function fn_Income_Save_TOTAL()
{
	sDate = div_search.cp_monthCal00.getData();
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);

    //개별저장이므로...(고정)
    sWorkGubun   = 'INDIVIDUAL';  //작업구분(BATCH(일괄작업) / INDIVIDUAL(개별작업) / SPECIAL(특정수수료항목))
    sWorkContent = 'JISA';        //작업내용(JISA(지사) / COMPANY(회사))
	
	fsp_clear();
	fsp_addSearch("pay:P_Income_Total_i", false);  //SP호출(SP_Name : P_InComeCalcPgm_지사수수료총소득계산_통합)
	
	fsp_callService(
		 ""  //actionName
		,""  //cmdName
		,""	 //inDs
		,""	 //outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 점포코드="+sCdDept+" 작업구분="+sWorkGubun+" 작업내용="+sWorkContent+" 작업자="+fv_sNoEmp   //otherArg
		,"fn_CallBackIncomeSave" // 데이터셋 후처리..
		,true   //isErrorNotCall
		,false  //isNotShow
		,false  //isSync
		,'TOTAL'  //서비스요청 ID
		);			
}


//항목별(실적/소득,지원/공제) 전체추가 버튼 클릭시 조회
function BRAccItemMaster_Search(INITEMGBCD)
{
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	fsp_clear();
	fsp_addSearch("company:IncomeCalItemMaster_s", false); 

	//connect the server 	
	fsp_callService(		
	     ""  //actionName
		,""  //cmdName
		,""	 // inDs
		,"ds_detail=ds_output"	// outDs
		,"gbn=detail ISRCORPCD="+sInsureCd+" INITEMGBCD="+INITEMGBCD	// args 
		,"fn_afterSearch_BRAcc" //callBackFnc
		,true   //isErrorNotCall
		,false  //isNotShow
		,false  //isSync
		,INITEMGBCD  //서비스요청 ID
		);	
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	var sLvl = ds_tree.getColumn(e.row, "lvl");      // 레벨...
	sCdDept  = ds_tree.getColumn(e.row, "점포코드");  // GET 조직코드 
	sCdDeptNm = ds_tree.getColumn(e.row, "점포명");   // GET 조직명 

    //수정된 자료가 있는지 체크 및 저장
    if(!(Base.isEmpty(comSys.transNullToEmpty(div_detail00.edt_cdCompany.text))))  ModifyCheck();
    	
    if(e.clickitem != "treebutton"){  // 트리아이콘이 아닌, 조직명을 클릭시만...반영.
	  fn_GetOrgDept_Mgm(sCdDept);  //조회하는 점포 마감여부 체크(마감 -> 일괄정산 버튼 안보이게)	
	    
	  //담당자 체크
      fn_authCheck();
    
	  fn_GetOrgDept(sCdDept);
	}  
}

function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	FormClear('전체');
	
	var rdoVal = obj.value; 
	ds_cdGbn.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
	div_search.cbo_Insure.index=0;
	
	//담당자 체크
    fn_authCheck();
}
 
//특정수수료항목 정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
function Special_Proc(P_sInitemgbCd, P_sInitemCd, P_sInitemName)
{  
    
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('일괄정산') != 'TRUE') 
    {
        return;    
    }    
    
    //특정수수료항목 정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ] 수입수수료 ["+P_sInitemName +" 정산] 작업을 시작하겠습니까? [회사전체+모든 조직]값이 생성됩니다.", "Question", "Question")){         
        
        FormClear('일괄정산');        
        
        Display_Message("[1/2] 수입수수료 [조직 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
               
        //[특정수수료항목 정산] 보험사별 수수료 집계작업 proc 호출 ..
        //순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
        fn_Income_Special_Proc('SPECIAL', 'JISA', P_sInitemgbCd, P_sInitemCd);  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
    }
    else {
        comSys.showMsg("[정산] 작업을 취소하셨습니다.","I");        
        return;    
    }
}

//작업진행시 진행상태 Display
function Display_Message(MSG, GBN)
{
   Div90000.text = MSG;
   Div90000.visible = GBN;
}


//실적 행 삭제
function div_detail01_Btn_Del_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_result.rowcount == 0) return;
	ds_result.enableevent = false;
	ds_result.deleteRow(ds_result.rowposition);
	ds_result.enableevent = true;	
}

//소득 행 삭제
function div_detail02_Btn_Del_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_income.rowcount == 0) return;
	ds_income.enableevent = false;
	ds_income.deleteRow(ds_income.rowposition);
	ds_income.enableevent = true;		
}

//공제 행 삭제
function div_detail04_Btn_Del_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_deduct.rowcount == 0) return;
	ds_deduct.enableevent = false;
	ds_deduct.deleteRow(ds_deduct.rowposition);
	ds_deduct.enableevent = true;		
}

function div_detail01_Btn_All_Add_onclick(obj:Button,  e:ClickEventInfo)
{   
   if(ErrCheck('전체추가') != 'TRUE') return;    
   BRAccItemMaster_Search('C01'); //항목별(실적/소득/공제)조회
}

function div_detail02_Btn_All_Add_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ErrCheck('전체추가') != 'TRUE') return;    
   BRAccItemMaster_Search('C02'); //항목별(실적/소득/공제)조회	
}

function div_detail04_Btn_All_Add_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ErrCheck('전체추가') != 'TRUE') return;    
   BRAccItemMaster_Search('C04'); //항목별(실적/소득/공제)조회	
}

function div_search_cbo_Insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
   FormClear('전체');	
   
   //담당자 체크
   fn_authCheck();
}

//실적
function div_detail01_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  //정산 버튼은 회사전체(0000000001)일때만 실행함(※ 정산버튼 로직 : 1.지사전체 실행 2.회사실행)
  
  //담당자 외 제외처리
  if( sAuthCheck == 'F' ) return;
  
  if(e.col == 2 && sCdDept == '0000000001'){
  
	if(sMagam == 'T'){
		comSys.showMsg("이미 마감되어 정산을 할 수 없습니다!","W");        
        return; 
	}
	
    sInitemgbCd  = '';  //항목구분코드
    sInitemCd    = '';  //항목코드
    sInitemName  = '';  //항목명
   	sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
   	
    sInitemgbCd  = ds_result.getColumn(e.row, '항목구분코드');
    sInitemCd    = ds_result.getColumn(e.row, '항목코드');	
    sInitemName  = ds_result.getColumn(e.row, '항목명');
    sYN_CALC_BTN = ds_result.getColumn(e.row, 'YN_CALC_BTN');
    	
    //실적 : FP건별용 환산성적(501), 부활성적(502), 환수환산성적(503)만 따로 집계 가능토록함	
    //alert('선택 :=> 1.항목구분코드: '+ sInitemgbCd + ' 2.항목코드: ' + sInitemCd + ' 3.항목명: ' + sInitemName); 
    if (sYN_CALC_BTN == 'T') {
       Special_Proc(sInitemgbCd, sInitemCd, sInitemName);  //SPECIAL(특정수수료항목) 정산 시작
    }
  }	
}

//소득
function div_detail02_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  
  //담당자 외 제외처리
  if( sAuthCheck == 'F' ) return;
  
  //정산 버튼은 회사전체(0000000001)일때만 실행함(※ 정산버튼 로직 : 1.지사전체 실행 2.회사실행)
  if(e.col == 2 && sCdDept == '0000000001'){	
    
    if(sMagam == 'T'){
		comSys.showMsg("이미 마감되어 정산을 할 수 없습니다!","W");        
        return; 
	}
	
    sInitemgbCd  = '';  //항목구분코드
    sInitemCd    = '';  //항목코드
    sInitemName  = '';  //항목명
   	sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
   	
    sInitemgbCd  = ds_income.getColumn(e.row, '항목구분코드');
    sInitemCd    = ds_income.getColumn(e.row, '항목코드');	
    sInitemName  = ds_income.getColumn(e.row, '항목명');
    sYN_CALC_BTN = ds_income.getColumn(e.row, 'YN_CALC_BTN');    	
    
    if (sYN_CALC_BTN == 'T') {    
       Special_Proc(sInitemgbCd, sInitemCd, sInitemName);  //SPECIAL(특정수수료항목) 정산 시작
       //trace(sInitemgbCd+' '+sInitemCd+' '+sInitemName);
       return;
    }
  }
}

//공제
function div_detail04_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
  //담당자 외 제외처리
  if( sAuthCheck == 'F' ) return;
  
  //정산 버튼은 회사전체(0000000001)일때만 실행함(※ 정산버튼 로직 : 1.지사전체 실행 2.회사실행)
  if(e.col == 2 && sCdDept == '0000000001' && div_detail01.exGrid02.readonly == false){
  	if(sMagam == 'T'){
		comSys.showMsg("이미 마감되어 정산을 할 수 없습니다!","W");        
        return; 
	}
	
    sInitemgbCd  = '';  //항목구분코드
    sInitemCd    = '';  //항목코드
    sInitemName  = '';  //항목명
   	sYN_CALC_BTN = '';  //지사수수료 정산버튼 활성화 여부 (T:활성, F:비활성)
   	
    sInitemgbCd  = ds_deduct.getColumn(e.row, '항목구분코드');
    sInitemCd    = ds_deduct.getColumn(e.row, '항목코드');	
    sInitemName  = ds_deduct.getColumn(e.row, '항목명');
    sYN_CALC_BTN = ds_deduct.getColumn(e.row, 'YN_CALC_BTN');   
    	
    if (sYN_CALC_BTN == 'T') {      	
       Special_Proc(sInitemgbCd, sInitemCd, sInitemName);  //SPECIAL(특정수수료항목) 정산 시작
    }    
  }	
}


//개별마감시
function div_detail05_Btn_Indiv_Mgm_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('개별마감') != 'TRUE') 
    {
        return;    
    }        
    
    //개별마감시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ]의 [ "+sCdDeptNm +" ] [개별마감] 처리 하시겠습니까?", "Question", "Question")){         
                
        //[개별마감] 보험사/소속사별 지사수수료 마감작업 proc 호출 .. 
        fn_Income_Magam_Proc('MANUAL');
    }
    else {
        comSys.showMsg("[개별마감] 작업을 취소하셨습니다.","I");        
        return;    
    }		
}

//일괄마감시
function div_detail05_Btn_Batch_Mgm_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('일괄마감') != 'TRUE') 
    {
        return;    
    }        
    
    //개별마감시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ]의 [일괄마감] 처리 하시겠습니까? [회사전체+모든 조직]값이 생성됩니다.", "Question", "Question")){    
        //[개별마감] 보험사/소속사별 지사수수료 마감작업 proc 호출 .. 
        fn_Income_Magam_Proc('BATCH');
    }
    else {
        comSys.showMsg("[일괄마감] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}

//개별정산시
function div_detail05_Btn_Indiv_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('개별정산') != 'TRUE') 
    {
        return;    
    }        
    
    //개별정산시 -> 회사전체(AAAA,0000000001) 코드값으로 집계할 수 없다.
    //회사전체 값은 일괄정산에서만 생성됨
    if ((sCdDept == 'AAAA') || (sCdDept == '0000000001')) 
    {
       comSys.showMsg("[회사전체]는 [개별정산] 작업을 할 수 없습니다. [회사전체]값 생성은 [일괄정산]에서만 가능합니다.","E");  
       return; 
    }
    
    //개별정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ] 지사수수료 [개별정산] 작업을 시작하겠습니까?", "Question", "Question")){         
                
        FormClear('개별정산');
        
        Display_Message("[1/2] 수입수수료 [조직 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
        
        //[개별정산] 보험사별 수수료 집계작업 proc 호출 ..
        //순서 : 1.지사 계산 -> 끝
        fn_Income_Individual_Proc('INDIVIDUAL','JISA', '', '');  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
    }
    else {
        comSys.showMsg("[개별정산] 작업을 취소하셨습니다.","I");        
        return;    
    }		
}

//일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
function div_detail05_Btn_Batch_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('일괄정산') != 'TRUE') 
    {
        return;    
    }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //수수료업로드 체크
    fn_upload_check();
    
    //trace(uploadCheck);
    
    var uploadCheckMSG = '';
    
    if(uploadCheck == 'FALSE') {
		uploadCheckMSG = '  원장에 미매칭건이 있습니다!! 그래도\n\n';	
	}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(confirm( uploadCheckMSG + "  [ "+sInsureNm +" ] 수입수수료 [일괄정산] 작업을 시작하겠습니까? [회사전체+모든 조직]값이 생성됩니다.", "Question", "Question")){         
			  
		FormClear('일괄정산');
			
		Display_Message("[1/2] 수입수수료 [조직 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
			
		//[일괄정산] 보험사별 수수료 집계작업 proc 호출 ..
		//순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
		fn_Income_Batch_Proc('BATCH', 'JISA', "", "");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	} else {
		comSys.showMsg("[일괄정산] 작업을 취소하셨습니다.","I");        
		return;    
	}
		
}

//총소득재생성 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
function div_detail05_Btn_Total_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('총소득재생성') != 'TRUE') 
    {
        return;    
    }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ] 수입수수료 [총소득 재생성] 작업을 시작하겠습니까? [총소득 자료]가 재생성됩니다.", "Question", "Question")){         
          
        //FormClear('일괄정산');
        
        Display_Message("수입수수료 [총소득 재생성] 작업 중 입니다.", true);  //작업진행시 진행상태 Display
        
        //보험사별 [총소득재생성] 집계작업 proc 호출 ..        
        fn_Income_ETC_Proc('21', '총소득재생성');  //WORKGBN, WORKNAME
    }
    else {
        comSys.showMsg("[총소득 재생성] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}

//FP개별재생성
function fn_FPBatch_Proc()
{
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ FP건별 정산 (전체) ] 작업을 시작하겠습니까?", "Question", "Question"))
    {   
        Display_Message("FP건별 정산 (전체) 작업 중 입니다.", true);	////작업진행시 진행상태 Display
        
        Div90000.visible = true;
        
		Div90000.redraw();
		
		sDate = div_search.cp_monthCal00.getData();	
		sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
		
		fsp_clear();
		fsp_addSingle("pay:P_Income_Calc_i_FP", "", 0, "", "N");
		
		fsp_callService(
			 ""  //actionName
			,""  //cmdName
			,""	 //inDs
			,""	 //outDs
			,"업적년월="+sDate+" 보험사코드="+sInsureCd+" 작업자="+fv_sNoEmp   //otherArg
			,"fn_afterFPBatchProc" // 데이터셋 후처리..
			,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
			,false   //isNotShow
			,false   //isSync
			,""  	//서비스요청 ID
		); 
       
	}
	else 
	{
		comSys.showMsg("[FP건별 정산 (전체)] 작업을 취소하셨습니다.","I");        
		return;    
	}
}

function fn_afterFPBatchProc(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("Save ErrorMsg="+ErrorMsg);
        
        Div90000.visible = false;
        
		Div90000.redraw();
    }
    else
    {
		Div90000.visible = false;
        
		Div90000.redraw();
		
		comSys.showMsg("[ FP건별 정산 (전체) ] 작업이 완료되었습니다.","I");
    }
    
}


//전체삭제(초기화) 
//1.IS_INCOMETOTAL(총소득), 2.IS_INCOMERESULT(실적), 3.IS_INCOMEDETAIL(소득), 4.Pay_보험사명, 5.Pay_증권번호별수수료 모두 삭제
function div_detail05_Btn_ALL_Del_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('전체삭제') != 'TRUE') 
    {
        return;    
    }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    //[총 <b v='true'>0</b> 건]
    if(confirm( " [ "+sInsureNm +" ] 수입수수료 [전체 삭제] 작업을 시작하겠습니까? ", "Question", "Question")){         
          
        //FormClear('일괄정산');
        
        Display_Message("수입수수료 [전체 삭제] 작업 중 입니다.", true);  //작업진행시 진행상태 Display
        
        //보험사별 [전체삭제] 집계작업 proc 호출 ..        
        fn_Income_ETC_Proc('51', '전체삭제');  //WORKGBN, WORKNAME
    }
    else {
        comSys.showMsg("[전체 삭제] 작업을 취소하셨습니다.","I");        
        return;    
    }		
}

//건별생성
function div_detail05_Btn_Pay_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('건별생성') != 'TRUE') 
    {
        return;    
    }    
    
    var tMonth = div_search.cp_monthCal00.cal_Month.text;
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "[" + tMonth + "] 업적월의 [ "+sInsureNm +" ] 수입수수료 [건별생성] 작업을 시작하겠습니까? ", "Question", "Question")){         
          
        //FormClear('일괄정산');
        
        Display_Message("수입수수료 [건별생성] 작업 중 입니다.", true);  //작업진행시 진행상태 Display
        
        //보험사별 [건별생성] 집계작업 proc 호출 ..        
        fn_Income_ETC_Proc('11', '건별생성');  //WORKGBN, WORKNAME
    }
    else {
        comSys.showMsg("[건별생성] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}

//건별삭제
function div_detail05_Btn_Pay_Del_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('건별삭제') != 'TRUE') 
    {
        return;    
    }    
    
    //일괄정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(confirm( "  [ "+sInsureNm +" ] 수입수수료 [건별삭제] 작업을 시작하겠습니까? ", "Question", "Question")){         
          
        //FormClear('일괄정산');
        
        Display_Message("수입수수료 [건별삭제] 작업 중 입니다.", true);  //작업진행시 진행상태 Display
        
        //보험사별 [건별삭제] 집계작업 proc 호출 ..        
        fn_Income_ETC_Proc('12', '건별삭제');  //WORKGBN, WORKNAME
    }
    else {
        comSys.showMsg("[건별삭제] 작업을 취소하셨습니다.","I");        
        return;    
    }	
}

function div_search_edt_JumpoNm_onkeydown(obj:Edit, e:KeyEventInfo)
{
    var jumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text);    
	if (e.keycode == '13'){
	   if (jumpoNam == "") {		  
		  fn_Jojicsearch();  //점포조직에 의한 조회
	   }
	   else
	   {
		  fn_JumpoNmSearch();  //점포명에 의한 조회
	   }
	}	
}

//점포명에 의한 조회
function fn_JumpoNmSearch()
{   
  var sCd_Dept = fn_ogranLastVal(); 			// 선택한 최종조직코드
  if (sCd_Dept == "") sCd_Dept = fv_deptCode; 	// 선택이 없으면 기본 회사전체코드 넣어주기.
  
  var dsTreeNm;
  var fnAfterSearch;  
  var jumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text);
  
  //ds_input3.setColumn(0,"CD_DEPT",sCd_Dept);
  ds_input3.setColumn(0,"CD_DEPT", "0000000001"); //회사전체로 검색
  
  ds_input3.setColumn(0,"teamGBN","6");  // True=10 전체, false:6 팀안나오게...  
  ds_input3.setColumn(0,"점포명",jumpoNam);
  //ds_input3.setColumn(0,"협회지점번호","");
  ds_input3.setColumn(0,"폐쇄조직포함","T");   //폐쇄조직포함(T,F) 안보내면 오류남
  //ds_input3.setColumn(0,"협회등록지점장명","");
    
  if (jumpoNam != "") {
	dsTreeNm = "ds_tree_nm";
	fnAfterSearch = "fn_afterSearchNM";
  } 
  
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_Tree_nm", false);
	// connect the server 
	fsp_callService(
			""
			,""
			,"ds_input=ds_input3"	// inDs
			,dsTreeNm+"=ds_output"	// outDs
			,""
			//,"CD_DEPT="+sCd_Dept+
			//" teamGBN="+div_search.CheckBox01.value   // True=10 전체, false:6 팀안나오게...
			,fnAfterSearch
			,true
	);
}

function fn_afterSearchNM(ErrorCode, ErrorMsg)
{	
	var jumpoNam = comSys.transNullToEmpty(div_search.edt_JumpoNm.text.toString().toUpperCase());
	var instNo = "";
	var managerNam = "";
		
	var nRow;
	var tlv;						//lvl
 	var t1;							//점포코드
	
 	var t3 = new String();			//점포명
 	
 	var tLv1;
 	var sLv1;
 	var preLv1 = '';
 	var tLv2;
 	var sLv2;
 	var preLv2 = '';
 	var tLv3;
 	var sLv3;
	
	var idxjumpoNam = -1;
	var tCounter = 0;
	var counter = 0;
	
	//trace(ds_tree_nm.saveXML());

	//#################################
 	//점포명으로 데이터셋 정리 (시작)
	for(var i=0; i<ds_tree_nm.rowcount; i++)
	{
		t3 = ds_tree_nm.getColumn(i,3).toString().toUpperCase();		//점포명
		if (new String(t3).valueOf() == "undefined") t3 = '';
		
		idxjumpoNam = t3.indexOf(jumpoNam);
		
		if (idxjumpoNam>-1)	tCounter += 1;
		
	}
	
	tCounter = tCounter*3;
	
	var arrJP = new Array(tCounter-1);
	
	for(var i=0; i<tCounter; i++)
	{
		arrJP[i] = -1;
	}
 	
 	counter = 0;
 	preLv1 = '';
 	preLv2 = '';
 	
 	//점포명 정리
 	if (jumpoNam != '')
 	{
		for(var i=0; i<ds_tree_nm.rowcount; i++)
		{
			tlv = ds_tree_nm.getColumn(i,0);	//lvl
			t3 = ds_tree_nm.getColumn(i,3).toString().toUpperCase();		//점포명
			
			if (new String(t3).valueOf() == "undefined") t3 = '';
			
			idxjumpoNam = t3.indexOf(jumpoNam);
						
			if(tlv == '0')
			{
				arrJP[0] = i;
				counter += 1;
			}
			else if(tlv == '1')
			{
				tLv1 = i;
				sLv1 = t3;
					
				tLv2 = -1;
				tLv3 = -1;
			}
			else if(tlv == '2')
			{
				tLv2 = i;
				sLv2 = t3;
					
				tLv3 = -1;
			}
			else if(tlv == '3')
			{
				sLv3 = t3;
				tLv3 = i;
				
				if(idxjumpoNam > -1)
				{	
					if(preLv1 == sLv1 && preLv2 == sLv2)
					{
						arrJP[counter] = tLv3;
						counter += 1;
					}
					else if (preLv1 == sLv1)
					{
						arrJP[counter] = tLv2;
						counter += 1;
						arrJP[counter] = tLv3;
						counter += 1;
					}
					else
					{
						arrJP[counter] = tLv1;
						counter += 1;
						arrJP[counter] = tLv2;
						counter += 1;
						arrJP[counter] = tLv3;
						counter += 1;
					}
					
					preLv1 = sLv1;
					preLv2 = sLv2;
				}
			}
		}
 	}
 	
 	var deleteLoc1;
 	var stLoc1 = ds_tree_nm.rowcount-1;
 	
 	for(var i=arrJP.length-1; i>-1; i--)
	{	
		//trace(i+'='+arrJP[i]);
		deleteLoc1 = arrJP[i];
		
		if(deleteLoc1 > -1)
		{
			for(var j=stLoc1; j>deleteLoc1; j--)
			{
				ds_tree_nm.deleteRow(j);
			}
			
			stLoc1 = deleteLoc1 - 1;
		}
 	}
 	
 	//점포명으로 데이터셋 정리 (끝)
 	//#################################
 	
 	//trace(ds_tree_nm.saveXML());
 	
 	//#################################
 	//조직 선택시 해당 조직+하위조직만 남게 정리 (시작)
	var theCDLv = -1;
	var sCd_Dept = fn_ogranLastVal();
	
	//trace(sCd_Dept);
	
 	if (sCd_Dept != '0000000001')
 	{
		var theLvs = -1;
		var theLve = -1;
		
		
		//해당 점포코드의 본부위치 시작
		for(var i=0; i<ds_tree_nm.rowcount; i++)
		{
			tlv = ds_tree_nm.getColumn(i,0);	//레벨
			t3 = ds_tree_nm.getColumn(i,1);		//점포코드

			idxjumpoNam = t3.indexOf(sCd_Dept);
			
			if (tlv == "1") theLvs = i;
			
			//trace("검색조직="+sCd_Dept+" 점포코드="+t3+" 위치="+idxjumpoNam);
			
			if (idxjumpoNam>-1){
				theCDLv = tlv;
				break;
			}
		}
		
		//trace("theCDLv="+theCDLv);
		
		//해당 점포코드의 본부위치 끝
		for(var i=theLvs+1; i<ds_tree_nm.rowcount; i++)
		{
			tlv = ds_tree_nm.getColumn(i,0);	//레벨

			if (tlv == "1"){
				theLve = i;
				break;
			}
		}
		
		//해당 본부+하위점포만 남기고 삭제
		if (theLvs <> -1)
		{
			for(var i=ds_tree_nm.rowcount; i>theLve; i--)
			{			
				ds_tree_nm.deleteRow(theLve);
			}
			
			for(var i=1; i<theLvs; i++)
			{			
				ds_tree_nm.deleteRow(1);
			}
		}
		
		//trace(ds_tree_nm.saveXML());
		
		//검색조직 레벨이 2 인 경우 해당 본부의 다른 레벨=2 는 삭제
		if ( theCDLv >= 2)
		{
			theLvs = -1;
			theLve = -1;
			
			//해당 점포코드의 지사위치 시작
			for(var i=0; i<ds_tree_nm.rowcount; i++)
			{
				tlv = ds_tree_nm.getColumn(i,0);	//레벨
				t3 = ds_tree_nm.getColumn(i,1);		//점포코드

				idxjumpoNam = t3.indexOf(sCd_Dept);
				
				if (tlv == "2") theLvs = i;
				
				if (idxjumpoNam>-1){
					break;
				}
			}
			
			//해당 점포코드의 지사위치 끝
			for(var i=theLvs+1; i<ds_tree_nm.rowcount; i++)
			{
				tlv = ds_tree_nm.getColumn(i,0);	//레벨

				if (tlv == "2"){
					theLve = i;
					break;
				}
			}
			
			//해당 지사+하위점포만 남기고 삭제
			if (theLvs <> -1)
			{
				for(var i=ds_tree_nm.rowcount; i>theLve; i--)
				{			
					ds_tree_nm.deleteRow(theLve);
				}
				
				for(var i=2; i<theLvs; i++)
				{			
					ds_tree_nm.deleteRow(2);
				}
			}
			
			//trace(ds_tree_nm.saveXML());
		}
		
		//검색조직 레벨이 3 인 경우 해당 본부의 다른 레벨=3 은 삭제
		if ( theCDLv >= 3)
		{
			//trace(ds_tree_nm.saveXML());
			
			theLvs = -1;
			theLve = -1;
			
			//해당 점포코드의 지점위치 시작
			for(var i=0; i<ds_tree_nm.rowcount; i++)
			{
				tlv = ds_tree_nm.getColumn(i,0);	//레벨
				t3 = ds_tree_nm.getColumn(i,1);		//점포코드

				idxjumpoNam = t3.indexOf(sCd_Dept);
				
				if (tlv == "3") theLvs = i;
				
				if (idxjumpoNam>-1){
					break;
				}
			}
			
			//해당 점포코드의 지점위치 끝
			for(var i=theLvs+1; i<ds_tree_nm.rowcount; i++)
			{
				tlv = ds_tree_nm.getColumn(i,0);	//레벨

				if (tlv == "3"){
					theLve = i;
					break;
				}
			}
			
			//해당 지점+하위점포만 남기고 삭제
			if (theLvs <> -1)
			{
				for(var i=ds_tree_nm.rowcount; i>theLve; i--)
				{			
					ds_tree_nm.deleteRow(theLve);
				}
				
				for(var i=2; i<theLvs; i++)
				{			
					ds_tree_nm.deleteRow(2);
				}
			}
			
			//trace(ds_tree_nm.saveXML());
		}
 	}
 	
	
 	//조직 선택시 해당 조직+하위조직만 남게 정리 (끝)
 	//#################################
 	
 	//조직 본부 이하 선택시 본사 및 상위 레벨 내용 삭제
 	if (theCDLv == 1){
		ds_tree_nm.deleteRow(0);
	} 	
 	else if (theCDLv == 2){
		ds_tree_nm.deleteRow(0);
		ds_tree_nm.deleteRow(0);
	}
	else if (theCDLv == 3){
		ds_tree_nm.deleteRow(0);
		ds_tree_nm.deleteRow(0);
		ds_tree_nm.deleteRow(0);
	}
	else if (theCDLv == -1){
		//ds_tree_nm.clearData();
	}
	
 	
 	//트리에 삽입
 	ds_tree.clearData();
	for(var i=0; i<ds_tree_nm.rowcount; i++)
	{
		nRow = ds_tree.addRow();
		ds_tree.copyRow(nRow,ds_tree_nm,i);
	}
	
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	grd_tree.treeinitstatus= "expand,all";
	ds_tree.rowposition = 0;
}

function gf_IsEmpty(inVal) 
{ 
	var v_ChkStr = new String();
	v_ChkStr = inVal;
	var i_ChkStr = parseInt(v_ChkStr);
	
	var v_toDay = Base.date.getDate().substring(0,6);
	var i_toDay = parseInt(v_toDay);

	if ( i_toDay > i_ChkStr) {
		return 'red';
	}
	else {
		return '';
	}
} 

//재분배정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
//전체 지사별 재분배수수료 계산 (※재분배 인 경우 -> 재분배작업(REDISTYN = Y) 수수료 항목만 계산함)
function div_detail05_Btn_REDIST_Proc_onclick(obj:Button,  e:ClickEventInfo)
{
    //--------------- ERROR CHECK (START) ---------------------//    
    if(ErrCheck('재분배정산') != 'TRUE') 
    {
        return;    
    }    
    
    //재분배정산시 -> 회사전체(0000000001) 코드값으로 데이터 마감이 되었는지 체크함.
    //--------------- ERROR CHECK (END) ---------------------//
    
    //재분배 정산 전 [재분배계산하는 수수료 항목]이 있는지 체크
    fn_REDIST_check();
     
    if(REDISTCheck == 'FALSE') {		
		comSys.showMsg("[재분배 정산]하는 수수료 항목이 없습니다.","I");        
		return;
	}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(confirm( "  [ "+sInsureNm +" ] 수입수수료 [재분배정산] 작업을 시작하겠습니까? [회사+모든 조직]값이 생성됩니다.", "Question", "Question")){         
			  
		FormClear('재분배정산');
			
		Display_Message("[1/2] 수입수수료 [조직 재분배 정산] 작업 중 입니다.", true);  ////작업진행시 진행상태 Display
			
		//[재분배정산] 보험사별 수수료 집계작업 proc 호출 ..
		//순서 : 1.지사 계산 -> 2.회사 계산 -> 끝
		fn_Income_REDIST_Proc('REDIST', 'JISA', "", "");  //WORKGBN, WORKNAME, WORKINITEMGBCD, WORKINITEMCD
	} else {
		comSys.showMsg("[재분배정산] 작업을 취소하셨습니다.","I");        
		return;    
	}	
}



//펑션키 F2, F9
 function fn_onkeydown(obj:Form, e:KeyEventInfo)
{

	//trace(e.keycode);
	
	if (e.keycode == '120' && pdp_commonBtn.btn_save.visible == true ){				//F9
		fn_save();
	}
	else if (e.keycode == '113' && pdp_commonBtn.btn_search.visible == true ){		//F2
		fn_search();
	}   
	
}
