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
 var reloadAfterSave = true;
 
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
  
  var arrMst = new Array(ds_dept_mst.colcount - 1);				//
  var arrHis = new Array(ds_org_his.colcount - 1);				//조직변경이력
  var arrBnk = new Array(ds_bank.colcount - 1);					//계좌
  var arrJis = new Array(ds_jisacode.colcount - 1);				//지사코드
  var arrLes = new Array(ds_lease.colcount - 1);				//임차
  var arrMhs = new Array(ds_mcareer.colcount - 1);				//대표이력
  var arrIns = new Array(ds_inspect.colcount - 1);				//실사이력
  var arrCnt = new Array(ds_ocontract.colcount - 1);			//계약서이력
  var arrApv = new Array(ds_approve.colcount - 1);				//결제라인
  var arrJsa = new Array(ds_jisa_suhis.colcount - 1);				//수수료지사장
  
  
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
// 	div_detail.edt_cdProgram.valid = "required";
// 	div_detail.edt_nmProgram.valid = "required";
// 	div_detail.cbo_cdProgramGbn.valid = "required";
// 	div_detail.mae_noDisplay.valid = "required";
// 	div_detail.edt_noLevel.valid = "required,max:4";
	//Tab00.tabpage9.exGrid00.valid = "결재구분|required^결재라인|required^결재사원명|required^시작일자|required^종료일자|required"; 	
	//
	//공통코드 설정
	var param = [
	         {code:"OG25", dsName:"ds_cdGbn1",  selecttype:"A",targetObj:div_search.cbo_cdAuthority} 
	        ,{code:"OG25", dsName:"ds_OrgGbn",  selecttype:"S",targetObj:div_detail00.Combo00} // 점포분류
	        //,{code:"OG25", dsName:"ds_cdGbn2",  selecttype:"S",targetObj:div_detail01.Combo00,bindcolumn:"NO_SORT",edit:"false"} // 점포분류
	       // ,{code:"OG02", dsName:"ds_OG02",    selecttype:"S",targetObj:div_detail00.Combo01} // 점포레벨
	        ,{code:"HU235", dsName:"ds_HU235",  selecttype:"S",targetObj:div_detail00.Combo04,bindcolumn:"점포구분"}  		 
	        ,{code:"IS20", dsName:"ds_IS20",    selecttype:"S",targetObj:div_detail01.Combo03} // 지역..
	        //,{code:"IS21", dsName:"ds_IS21",    selecttype:"S",targetObj:div_detail01.Combo02,bindcolumn:"점포구분",edit:"false"}
	        
	        ,{code:"IS65", dsName:"ds_IS65",    	selecttype:"S",targetObj:div_detail01.Combo06,bindcolumn:"지사등급"}  		// 지사등급
	        ,{code:"IS65_01", dsName:"ds_IS65_01",  selecttype:"S",targetObj:div_detail01.Combo14,bindcolumn:"점포규정등급"}  // 점포규정등급
	        
	        ,{code:"IS159",dsName:"ds_IS159",   selecttype:"S",targetObj:div_detail01.Combo01,bindcolumn:"점포유형"}  
	        ,{code:"IS153",dsName:"ds_IS153",   selecttype:"S",targetObj:div_detail01.Combo07,bindcolumn:"평가공제율"}  
	        //,{code:"IS27" ,dsName:"ds_IS27",    selecttype:"S",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"ACC_ITEMCD",edit:"false"}  
	        ,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드",edit:"false"}  
			,{code:"IS01" ,dsName:"_ds_IS01",    targetObj:cbo_hiden1}
	        ,{code:"IS126" ,dsName:"_ds_IS126",    targetObj:cbo_hiden2}
	        //,{code:"IS162" ,dsName:"_ds_IS162",	targetObj:Tab00.tabpage5.exGrid00,	bindcolumn:"구분"}  
	        //,{code:"SY34" ,dsName:"ds_SY34",    selecttype:"S", notCd:["05"],targetObj:Tab00.tabpage9.exGrid00,bindcolumn:"결재라인",edit:"false"} 
	        //,{code:"SY37" ,dsName:"ds_SY37",    selecttype:"S",targetObj:Tab00.tabpage9.exGrid00,bindcolumn:"결재구분"} 
	        ,{code:"HU114" ,dsName:"ds_hu114",    selecttype:"S",targetObj:div_detail01.cmb_updown,bindcolumn:"승감격여부"} 
	       // ,{code:"SY56" ,dsName:"ds_SY56",      selecttype:"S",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"지급항목"} 
	        ,{code:"HU236" ,dsName:"ds_HU236",    selecttype:"S",targetObj:Tab00.tabpage10.exGrid00,bindcolumn:"구분"} 
	        //,{code:"SY24" ,dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드_임차료" , edit:false} 
	       // ,{code:"SY24" ,dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드_정액관리비" , edit:false} 
			//,{code:"SY24" ,dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드_실비", edit:false} 
			//,{code:"SY24" ,dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드_전기료" , edit:false} 
			//,{code:"SY24" ,dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드_청소비" , edit:false} 
	       //,{code:"OG25", dsName:"ds_OrgGbn", selecttype:"S"}                        
		];
		 
	//공통코드 가져오기
	gfn_comCode(param);	
	//div_search.cbo_yn.index=1;
	//fn_search();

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
    ds_input.setColumn(0,"점포코드",fv_deptCode);
    //ds_input.setColumn(0,"사용여부","T");
    ds_input.setColumn(0,"점포명","");
    ds_input.setColumn(0,"teamGBN","6");
    ds_input.setColumn(0,"폐쇄조직포함","F");
    ds_input.setColumn(0,"협회등록지점장명","");

	
	_ds_IS01.addRow();
	_ds_IS01.setColumn(_ds_IS01.rowcount-1,"CD_CODE","ISR901");
	_ds_IS01.setColumn(_ds_IS01.rowcount-1,"NM_CODE","자가(개인)");
	_ds_IS01.addRow();
	_ds_IS01.setColumn(_ds_IS01.rowcount-1,"CD_CODE","ISR902");
	_ds_IS01.setColumn(_ds_IS01.rowcount-1,"NM_CODE","자가(메가)");
	
	//div_detail01.cp_monthCal00.cal_Month.value = "";
	//div_detail00.cp_monthCal02.cal_Month.value = "";
	//div_detail01.Calendar03.value = "";
	
	//trace(ds_IS01.saveXML());
	
	if (gv_orgAuthCode=='00'){  // 회사권한일때만, 바로 조직조회...
	   fn_search();
	 }   
	if (gv_Auth == 'admin'){
	   div_detail00.edt_btn09Nm00.enable = true;
	}
} 

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
   // fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{
	
  var sCd_Dept = fn_ogranLastVal(); 			// 선택한 최종조직코드 
  if (sCd_Dept == "") sCd_Dept = fv_deptCode; 	// 선택이 없으면 기본 회사전체코드 넣어주기.
  
  //trace(sCd_Dept);
  
  
  var teamGBN = new String();   	// True=10 전체, false:6 팀안나오게...
  
  teamGBN = '10';
  
  var closedJumpo = new String();
  if (div_search.CheckBox00.isChecked() == true)
  {
	closedJumpo = 'T';
  }else
  {
	closedJumpo = 'F';
  }
  
  var dsTreeNm;
  var fnAfterSearch;
  
  var jumpoNam = div_search.edt_search01.value;
  var instNo = div_search.edt_search02.value;
  var managerNam = div_search.edt_search03.value;
  
  //if (Base.isEmpty(teamGBN)) teamGBN = '';
  //if (new String(useYN).valueOf() == "undefined") useYN = '';
  if (new String(jumpoNam).valueOf() == "undefined") jumpoNam = '';
  if (new String(instNo).valueOf() == "undefined") instNo = '';
  if (new String(managerNam).valueOf() == "undefined") managerNam = '';
//   if (Base.isEmpty(jumpoNam)) jumpoNam = '';
//   if (Base.isEmpty(instNo)) instNo = '';
    
  ds_input.setColumn(0, "teamGBN", teamGBN);
  //ds_input.setColumn(0, "사용여부", useYN);
  ds_input.setColumn(0, "점포명", jumpoNam);
  ds_input.setColumn(0, "협회지점번호", instNo);
  ds_input.setColumn(0, "폐쇄조직포함", closedJumpo);
  ds_input.setColumn(0, "협회등록지점장명", managerNam);
 
  if (jumpoNam != "" || instNo != "" || managerNam != "" ) {
	//ds_input.setColumn(0, "CD_DEPT", "0000000001"); //회사전체로 검색
	dsTreeNm = "ds_tree_nm";
	fnAfterSearch = "fn_afterSearchNM";
  } else {
	ds_input.setColumn(0, "CD_DEPT", sCd_Dept);
	dsTreeNm = "ds_tree";
	fnAfterSearch = "fn_afterSearch";
  }
  
	 
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_Tree_nm", false);
	// connect the server 
	fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,dsTreeNm+"=ds_output"	// outDs
			//,""
			,"CD_DEPT="+sCd_Dept
			//" teamGBN="+div_search.CheckBox01.value   // True=10 전체, false:6 팀안나오게...
			,fnAfterSearch
			,true
	);
	
	//fn_searchD(sCd_Dept);

}

//저장/업데이트/삭제 후 새로고침
function reloadJumpo(sCdDept)
{
	if (sCdDept == "") sCdDept = div_detail00.edt_cdProgram.value;  // GET 조직코드 
	var sLvl  = ds_tree.getColumn(ds_tree.currentrow, "lvl");  // 레벨...

	var nTreeRow = grd_tree.getTreeRow(ds_tree.currentrow);		    
	var bStatus = (grd_tree.getTreeStatus(nTreeRow)) ? false : true;
	
	if (!Base.isEmpty(sCdDept))
	{ 
		fn_GetOrgDept(sCdDept);
		//fn_GetOrgTab(sCdDept,sLvl);
		//fn_GetJisaCode(sCdDept);
		//fn_BankList(sCdDept);
		//fn_LeaseList(sCdDept);
		//fn_MCareerList(sCdDept);
		//fn_OContractList(sCdDept);
		//fn_InspectList(sCdDept);
		
		grd_tree.setTreeStatus(nTreeRow,true);
		sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	}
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
* 탭조회
**/ 

/**
 * 신규 호출
 */
function fn_new()
{
   var n;
  
   n = ds_dept_mst.colcount;
   ds_dept_mst.clearData();
   ds_dept_mst.addRow();
   
   for(var i=0; i<n-1;i++)
   {
		ds_dept_mst.setColumn(0,i,'');
   }
   

   ds_bank.clearData();

   ds_jisacode.clearData();

   //ds_lease.clearData();
//   fn_searchD(sCdDept); 

   ds_mcareer.clearData();

   ds_inspect.clearData();

   ds_ocontract.clearData();

   ds_org_his.clearData();

   ds_approve.clearData();
   
   ds_jisa_suhis.clearData();

   
   	/*
	########################################################
	#                                                      #
	#               테 스 트 용                           #
	#                                                      #
	########################################################
	*/
	
	
	//ds_dept_mst.setColumn(0,"점포명","신규조직명");
	ds_dept_mst.setColumn(0,"점포명_단축","");
	ds_dept_mst.setColumn(0,"점포명_풀네임","");
	ds_dept_mst.setColumn(0,"점포분류","");
	ds_dept_mst.setColumn(0,"점포레벨","");
	ds_dept_mst.setColumn(0,"직상점포코드","");
	ds_dept_mst.setColumn(0,"최종개편사유","신규등록(수기)");
	/*
	ds_dept_mst.setColumn(0,"지역코드","AA");
	ds_dept_mst.setColumn(0,"순서1","910000");
	ds_dept_mst.setColumn(0,"순서2","910000");
	ds_dept_mst.setColumn(0,"순서3","91000000");
	
	ds_dept_mst.setColumn(0,"개설일자","20160502");
	ds_dept_mst.setColumn(0,"최종개편사유","신규등록");
	*/
	ds_dept_mst.setColumn(0,"사용여부","T");
	ds_dept_mst.setColumn(0,"화면표시여부","T");
	
	div_detail00.edt_nmProgram.setFocus();
	
	var sDate = Base.date.getDate();
	div_detail00.Calendar00.value = sDate;
	div_detail00.Calendar01.value = '99991231';
	/*
	ds_dept_mst.setColumn(0,"점포구분","J01");
	ds_dept_mst.setColumn(0,"입보확약서","T");
	ds_dept_mst.setColumn(0,"주소","서울특별시 영등포구 국제금융로 10, 1 (여의도동)");
	ds_dept_mst.setColumn(0,"우편번호","07326");
	ds_dept_mst.setColumn(0,"휴대폰","01012341234");
	ds_dept_mst.setColumn(0,"전화번호","0212341234");
	ds_dept_mst.setColumn(0,"팩스번호","0243214321");
	ds_dept_mst.setColumn(0,"설립승인일","20160502");
	ds_dept_mst.setColumn(0,"협회신고일","20160502");
	ds_dept_mst.setColumn(0,"협회지점번호","1234");
	ds_dept_mst.setColumn(0,"협회등록지점장코드","ADMIN");
	ds_dept_mst.setColumn(0,"협회등록지점장명","오정석");
	ds_dept_mst.setColumn(0,"사용인감번호","1234");
	ds_dept_mst.setColumn(0,"협회신고명","신흥본부");
	ds_dept_mst.setColumn(0,"직할여부","T");
	ds_dept_mst.setColumn(0,"지점합산여부","T");
	ds_dept_mst.setColumn(0,"수수료대상유무","T");
	ds_dept_mst.setColumn(0,"점포영업유무","T");
	ds_dept_mst.setColumn(0,"심사대상유무","T");
	ds_dept_mst.setColumn(0,"지사등급","K3");
	ds_dept_mst.setColumn(0,"평가공제율","0");
	ds_dept_mst.setColumn(0,"도입점포코드","0000000010");
	ds_dept_mst.setColumn(0,"ov개시년월","201605");
	div_detail01.cp_monthCal00.cal_Month.value = '201605';
	div_detail00.cp_monthCal02.cal_Month.value = '201605';
	ds_dept_mst.setColumn(0,"점포유형","R01");
	ds_dept_mst.setColumn(0,"배출이전계약적용","T");
	ds_dept_mst.setColumn(0,"배출이전등급","K3");
	ds_dept_mst.setColumn(0,"등록사원코드","120006");
	ds_dept_mst.setColumn(0,"upOrgNm","회사전체>");
	ds_dept_mst.setColumn(0,"GBN","i");
	ds_dept_mst.setColumn(0,"도입점포명","KGA에셋(본사)");
	ds_dept_mst.setColumn(0,"소득정산대상유무","T");
	ds_dept_mst.setColumn(0,"직할점포명","KGA에셋(본사)");
	ds_dept_mst.setColumn(0,"직할점포코드","0000000010");
	*/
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
	//trace("ds_dept_mst="+ds_dept_mst.saveXML());
	//var sDtOV = div_detail01.cp_monthCal00.getData();
	//ds_dept_mst.setColumn(0,'ov개시년월',sDtOV);
	/*
	try
	{
		//ov개시년월
		if(arrMst[61][0] != div_detail01.cp_monthCal00.cal_Month.value.toFormatString("%Y%m"))
		{
			ds_dept_mst.setColumn(0,'ov개시년월',div_detail01.cp_monthCal00.cal_Month.value.toFormatString("%Y%m"));
		}
	}
	catch(ex)
	{
		ds_dept_mst.setColumn(0,'ov개시년월',div_detail01.cp_monthCal00.cal_Month.value.toFormatString("%Y%m"));
	}
	*/
	
	var sNoDept;
	sNoDept = ds_dept_mst.getColumn(0,"점포코드");
		
    if(ds_dept_mst.rowcount == 0) return;
  
    var dsMST  = true;
    //var dsHIS  = true;
    var dsBNK  = true;
    var dsJIS  = true;
    var dsLES  = true;
    var dsMHS  = true;
    var dsINS  = true;
    var dsCNT  = true;
    
    dsMST = ds_validCheck(ds_dept_mst);
    //dsHIS = ds_validCheck(ds_org_his);
    //dsBNK = ds_validCheck(ds_bank);
    //dsJIS = ds_validCheck(ds_jisacode);
    dsLES = ds_validCheck(ds_lease);
    dsMHS = ds_validCheck(ds_mcareer);
    dsINS = ds_validCheck(ds_inspect);
    dsCNT = ds_validCheck(ds_ocontract);
    
    
    
    var sChkDept = comSys.transNullToEmpty(div_detail00.Combo00.value);
    var sChkSave = comSys.transNullToEmpty(ds_dept_mst.getColumn(0,"upOrgNm"));
    
    var sChkDeptName = comSys.transNullToEmpty(div_detail00.edt_nmProgram.value);
    
    if (sChkDeptName == ''){
        alert(" 조직명을 등록하세요 !!");
        div_detail00.edt_nmProgram.setFocus();
        return false;
    }    
    if (sChkDept == ''){
        alert(" 조직분류를 선택하세요 !!");
        return false;
    }    
    if (sChkSave == ''){        
        alert(" 상위 조직을 선택하세요 !!");
        return false;
    }
    
    if (_ds_UpDept.rowcount > 0 ) {
    
        var rtnUpDeptLevel = _ds_UpDept.getColumn(0,"점포레벨");
	    var thelv = div_detail00.Combo01.value; 
	    
	    if ( rtnUpDeptLevel >= thelv ){
	    
	       if(rtnUpDeptLevel == '2' && thelv == '4'){
	       // 지점등록시 2 차이남...
			}
			else {
			 alert(" 상위조직의 레벨이 신규조직레벨보다 높아야 합니다. !! 상위조직을 다시 선택하세요 !!");
			 return false;
			}
	    
	    }
	}
  //   trace(dsMST);
//     trace(dsHIS);
//     trace(dsBNK);
//     trace(dsJIS);
//     trace(dsLES);
//     trace(dsMHS);
//     trace(dsINS);
//     trace(dsCNT);
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(dsMST == false 
     //& dsHIS == false 
     //& dsBNK == false 
     & dsJIS == false 
	 & dsLES == false
	 & dsMHS == false
	 & dsINS == false
	 & dsCNT == false)
    {
        comSys.showMsg("I0010","I");        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    {
       // var sNoEmp = ds_userList.getColumn(ds_userList.rowposition,"NO_EMP");
       // trace("sNoEmp ==>"+sNoEmp);
       
        // 컴포지트(달력)에 값을 ds에 셋팅하는 방법
		//var sDtFrom = div_detail00.cp_monthCal00.getData(); 		
		//ds_dept_mst.setColumn(0,"시작년월",sDtFrom);
		
		//var sDtTo = div_detail00.cp_monthCal01.getData(); 
		//ds_dept_mst.setColumn(0,"종료년월",sDtTo);
		
		if (dsMST == true)
		{
		    //alert("dsMST");
			ds_dept_mst.setColumn(0,"등록사원코드",gv_userId);	
			ds_dept_mst.setColumn(0,"GBN","i");
					 
			fsp_clear();
			fsp_addMulti("10.metlife/insaorg:OrgCmpPgm_01_iiii", "", 0, "", "N");
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_dept_mst:U"		// inDs
				,""								// outDs
				,""								// args 
				,"fn_afterSave"
				,false
				,false
				,true
				,""
			);
			
			sleep(100);
			
			/* TRACE */
			//trace("점포마스터 완료");
			
			sleep(100);
						
			//신규 생성 후 점포코드 가져오기 및 설정
			if (Base.isEmpty(sNoDept))
			{	
				//신규 점포코드 get
				fsp_clear();
				fsp_addSearch("insaorg:OrgCmpPgm_maxCode", false,"");
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"_ds_New=ds_output"	// outDs
					,""
					,"fn_aftergetNewDeptCode"
					,false
					,false
					,true
					,""
				);
				
				sleep(100);
				
				var tName = _ds_New.getColumn(0,"점포명");
				var newName = div_detail00.edt_nmProgram.value;
				var lCounter = 0;
				
				newLoop :
				while(tName!=newName)
				{
					fsp_clear();
					fsp_addSearch("insaorg:OrgCmpPgm_maxCode", false,"");
					// connect the server 
					fsp_callService(
						""
						,""
						,""	// inDs
						,"_ds_New=ds_output"	// outDs
						,""
						,"fn_aftergetNewDeptCode"
						,false
						,false
						,true
						,""
					);
					
					lCounter += 1;
					
					tName = _ds_New.getColumn(0,"점포명");
					newName = div_detail00.edt_nmProgram.value;
					
					trace("getMax 점포명="+tName+" 입력한점포명="+newName);
					
					if (lCounter == 3) break newLoop;
				
				}
				
				if (tName!=newName) return;
				
				sNoDept = ds_dept_mst.getColumn(0,"점포코드");
				/* TRACE */
				trace("신규 점포코드 = "+sNoDept);
				
				if (Base.isEmpty(sNoDept)) return;				
				
				div_detail00.edt_cdProgram.value = sNoDept;
				
				for(var i=0; i<ds_org_his.getRowCount(); i++)
				{
					ds_org_his.setColumn(i,"점포코드",sNoDept);			
				}
				for(var i=0; i<ds_approve.getRowCount(); i++)
				{
					ds_approve.setColumn(i,"점포코드",sNoDept);			
				}
				for(var i=0; i<ds_bank.getRowCount(); i++)
				{
					ds_bank.setColumn(i,"CD_COMPANY",sNoDept);			
				}
				for(var i=0; i<ds_jisacode.getRowCount(); i++)
				{
					ds_jisacode.setColumn(i,"점포코드",sNoDept);			
				}
				for(var i=0; i<ds_lease.getRowCount(); i++)
				{
					ds_lease.setColumn(i,"점포코드",sNoDept);			
				}				
				for(var i=0; i<ds_mcareer.getRowCount(); i++)
				{
					ds_mcareer.setColumn(i,"점포코드",sNoDept);			
				}
				for(var i=0; i<ds_ocontract.getRowCount(); i++)
				{
					ds_ocontract.setColumn(i,"점포코드",sNoDept);			
				}
				for(var i=0; i<ds_inspect.getRowCount(); i++)
				{
					ds_inspect.setColumn(i,"점포코드",sNoDept);			
				}
				
				/* TRACE */
				trace("신규 코드 설정 완료");
			}
		}
		
		trace("MST reloadAfterSave="+reloadAfterSave);
		
// 		if (dsHIS == true)
// 		{	
// 		}
		/*
		if (dsBNK == true)
		{
			for(var i=0; i<ds_bank.getRowCount(); i++)
			{
				var regEmp = ds_bank.getColumn(i,"NO_REGIST");
				
				if(Base.isEmpty(regEmp))
				{
					ds_bank.setColumn(i,"NO_REGIST",gv_userId);		
				}	
			}
						
			//OrgCmpPgm_bank_iu
			fsp_clear();
			fsp_addSave(
				  "insaorg:OrgCmpPgm_bank_iu"   	// insert
				, "insaorg:OrgCmpPgm_bank_iu"	    // update
				, "insaorg:OrgCmpPgm_bank_d" 	    // delete
				, ""							// flag column 명
				, ""							// key sql id
				, 0								// key 증가 값
				, "" 
				, 0 
				, "N"							// 실행타입 //프로시저는 N:normal
			);
			// 서버 호출 		
			fsp_callService(
				""
				,""
				,"ds_input=ds_bank:U"			// inDs
				,""								// outDs
				,"MOD=i"						// args 
				,"fn_afterSaveBank"
				,false
			);
		}
		
		trace("BNK reloadAfterSave="+reloadAfterSave);
		*/
		
		/*
		if (dsJIS == true)
		{
			for(var i=0; i<ds_jisacode.getRowCount(); i++)
			{
				var regEmp = ds_jisacode.getColumn(i,"등록사원코드");
				
				if(Base.isEmpty(regEmp))
				{
					ds_jisacode.setColumn(i,"등록사원코드",gv_userId);		
				}	
			}
						
			fsp_clear();
			fsp_addSave(
				  "10.metlife/insaorg:OrgCmpPgm_jisacode_iu"   	// insert
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_iu"	    // update
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_d" 	    // delete
				, ""									// flag column 명
				, ""									// key sql id
				, 0										// key 증가 값
				, "" 
				, 0 
				, "N"									// 실행타입 //프로시저는 N:normal
			);
			// 서버 호출 		
			fsp_callService(
				""
				,""
				,"ds_input=ds_jisacode:U"			// inDs
				,""									// outDs
				,"MOD=i"							// args 
				,"fn_afterSaveJisacode"
				,false
			);
		}
		
		trace("JIS reloadAfterSave="+reloadAfterSave);
		*/
		if (dsLES == true)
		{
			for(var i=0; i<ds_lease.getRowCount(); i++)
			{
				var regEmp = ds_lease.getColumn(i,"등록사원코드");
				
				if(Base.isEmpty(regEmp))
				{
					ds_lease.setColumn(i,"등록사원코드",gv_userId);		
				}
					
			}
				
// 			fsp_clear();
// 			fsp_addSave(
// 				"insaorg:OrgCmpPgm_lease_iu"	// insert
// 				, "insaorg:OrgCmpPgm_lease_iu"	// update
// 				, "insaorg:OrgCmpPgm_lease_d"	// delete
// 				, ""							// flag column 명
// 				, ""							// key sql id
// 				, 0								// key 증가 값
// 				, "" 
// 				, 0 
// 				, "N"							// 실행타입
// 			);
// 			
// 			// 서버 호출 
// 			fsp_callService(
// 				""
// 				,""
// 				,"ds_input=ds_lease:U"	// inDs
// 				,""						// outDs
// 				,"MOD=i"				// args 
// 				,"fn_afterSaveLease"
// 				,false
// 			);
		}
		
		trace("LES reloadAfterSave="+reloadAfterSave);
		
		if (dsMHS == true)
		{
			for(var i=0; i<ds_mcareer.getRowCount(); i++)
			{
				var regEmp = ds_mcareer.getColumn(i,"등록사원코드");
				
				if(Base.isEmpty(regEmp))
				{
					ds_mcareer.setColumn(i,"등록사원코드",gv_userId);		
				}
			}
			
			fsp_clear();
			fsp_addSave(
				"insaorg:OrgCmpPgm_mcareer_iu"		// insert
				, "insaorg:OrgCmpPgm_mcareer_iu"	// update
				, "insaorg:OrgCmpPgm_mcareer_d"		// delete
				, ""								// flag column 명
				, ""								// key sql id
				, 0									// key 증가 값
				, "" 
				, 0 
				, "N"								// 실행타입
			);
			
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_mcareer:U"	// inDs
				,""						// outDs
				,"MOD=i"				// args 
				,"fn_afterSaveMCareer"
				,false
			);
		}
		
		trace("MHS reloadAfterSave="+reloadAfterSave);
		
		if (dsINS == true)
		{
			for(var i=0; i<ds_inspect.getRowCount(); i++)
			{
				var regEmp = ds_inspect.getColumn(i,"등록사원코드");
				
				if(Base.isEmpty(regEmp))
				{
					ds_inspect.setColumn(i,"등록사원코드",gv_userId);		
				}
			}
			
			fsp_clear();
			fsp_addSave(
				"insaorg:OrgCmpPgm_inspect_iu"		// insert
				, "insaorg:OrgCmpPgm_inspect_iu"	// update
				, "insaorg:OrgCmpPgm_inspect_d"		// delete
				, ""								// flag column 명
				, ""								// key sql id
				, 0									// key 증가 값
				, "" 
				, 0 
				, "N"								// 실행타입
			);
			
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_inspect:U"	// inDs
				,""						// outDs
				,"MOD=i"				// args 
				,"fn_afterSaveInspect"
				,false
			);
			
		}
		
		trace("INS reloadAfterSave="+reloadAfterSave);
		
		//trace(ds_ocontract.saveXML());
		
// 		for(var i=0; i<ds_ocontract.getDeletedRowCount(); i++)
// 		{
// 			for(var j=0; j<ds_ocontract.getColCount(); j++)
// 			{
// 				trace('r='+i+'c='+j+':'+ds_ocontract.getDeletedColumn(i,toNumber(j)));
// 			}
// 		}
// 		
// 		return;
		
		if (dsCNT == true)
		{
			for(var i=0; i<ds_ocontract.getRowCount(); i++)
			{
				var regEmp = ds_ocontract.getColumn(i,"등록사원코드");
				
				if(Base.isEmpty(regEmp))
				{
					ds_ocontract.setColumn(i,"등록사원코드",gv_userId);		
				}
			}
			
			fsp_clear();
			fsp_addSave(
				"insaorg:OrgCmpPgm_ocontract_iu"		// insert
				, "insaorg:OrgCmpPgm_ocontract_iu"		// update
				, "insaorg:OrgCmpPgm_ocontract_d"		// delete
				, ""									// flag column 명
				, ""									// key sql id
				, 0										// key 증가 값
				, "" 
				, 0 
				, "N"									// 실행타입
			);
			
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_ocontract:U"		// inDs
				,""								// outDs
				,"MOD=i"						// args 
				,"fn_afterSaveOContract"
				,false
			);
		}
		
		trace("CNT reloadAfterSave="+reloadAfterSave);
		
		if (reloadAfterSave == true)
		{
			//comSys.showMsg("I0004","I",["저장"]);
        
			 reloadJumpo();
			
			
			//fn_search();   
			/* TRACE */
			trace("다시 불러오기 완료");
		}
		else
		{
			comSys.showMsg("E0002","E",["조회"]);   
			reloadAfterSave = true;
			return;
		}
	}
}

/**
 * 출력 호출
 */
function fn_print()
{
   //alert("출력");
  
  //var bSucc; 
  //bSucc = div_detail00.print(false);
   
   this. print(false);
 
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
   //alert("엑셀");
}

/**
 * 화면 닫기 전 체크 함수 (필요없으면 함수를 없애거나 리턴값이 true를 적용)
 */
function fn_beforClose()
{
    if(comSys.isDsUpdateChk(ds_dept_mst))
    {
        return true;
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
	 
	Grid00.visible = false;
	grd_tree.visible = true;
	grd_tree.setTreeStatus(0,true);
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	
	var sCdDept = ds_tree.getColumn(ds_tree.rowposition,"점포코드");
	var sLvl    = ds_tree.getColumn(ds_tree.rowposition,"lvl");
	fn_getDetail(sCdDept,sLvl)
	
	 
}

function fn_afterBankList(ErrorCode, ErrorMsg)
{
	if (ds_bank.rowcount > 0)
	{
		for (var i = 0; i < ds_bank.getColCount(); i++) {
			arrBnk[i] = new Array(ds_bank.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_bank.getColCount(); i++)
		{
			for(var j=0; j<ds_bank.getRowCount(); j++)
			{
				var tValue = ds_bank.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_bank.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_bank.getColCount(); i++)
		{
			for(var j=0; j<ds_bank.getRowCount(); j++)
			{
				arrBnk[i][j] = ds_bank.getColumn(j,i);

				//trace('arrBnk['+i+']['+j+']='+arrBnk[i][j]);
			}
		}
	}
}

function fn_afterSearchNM(ErrorCode, ErrorMsg)
{
	Grid00.visible = true;
	grd_tree.visible = false;
	
	var sCdDept = ds_tree_nm.getColumn(ds_tree_nm.rowposition,"점포코드");
	var sLvl    = ds_tree_nm.getColumn(ds_tree_nm.rowposition,"lvl");
	 fn_getDetail(sCdDept,sLvl)
	
}

function fn_afterLeaseList(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Lease ErrorMsg="+ErrorMsg);
    }
    
    if (ds_lease00.rowcount > 0)
	{
		for (var i = 0; i < ds_lease00.getColCount(); i++) {
			arrLes[i] = new Array(ds_lease00.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_lease00.getColCount(); i++)
		{
			for(var j=0; j<ds_lease00.getRowCount(); j++)
			{
				var tValue = ds_lease00.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_lease00.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_lease00.getColCount(); i++)
		{
			for(var j=0; j<ds_lease00.getRowCount(); j++)
			{
				arrLes[i][j] = ds_lease00.getColumn(j,i);

				//trace('arrLes['+i+']['+j+']='+arrLes[i][j]);
			}
		}
	}
}

function fn_afterLeaseShare(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Lease ErrorMsg="+ErrorMsg);
    }
    
    if (ds_leaseShare.rowcount > 0)
	{
		for (var i = 0; i < ds_leaseShare.getColCount(); i++) {
			arrLes[i] = new Array(ds_leaseShare.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_leaseShare.getColCount(); i++)
		{
			for(var j=0; j<ds_leaseShare.getRowCount(); j++)
			{
				var tValue = ds_leaseShare.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_leaseShare.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_leaseShare.getColCount(); i++)
		{
			for(var j=0; j<ds_leaseShare.getRowCount(); j++)
			{
				arrLes[i][j] = ds_leaseShare.getColumn(j,i);

				//trace('arrLes['+i+']['+j+']='+arrLes[i][j]);
			}
		}
	}
}
function fn_afterLeaseSub(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Lease ErrorMsg="+ErrorMsg);
    }
    
    if (ds_leaseSub.rowcount > 0)
	{
		for (var i = 0; i < ds_leaseSub.getColCount(); i++) {
			arrLes[i] = new Array(ds_leaseSub.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_leaseSub.getColCount(); i++)
		{
			for(var j=0; j<ds_leaseSub.getRowCount(); j++)
			{
				var tValue = ds_leaseSub.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_leaseSub.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_leaseSub.getColCount(); i++)
		{
			for(var j=0; j<ds_leaseSub.getRowCount(); j++)
			{
				arrLes[i][j] = ds_leaseSub.getColumn(j,i);

				//trace('arrLes['+i+']['+j+']='+arrLes[i][j]);
			}
		}
	}
}

function fn_afterMCareerList(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("MCareer ErrorMsg="+ErrorMsg);
    }
    
    if (ds_mcareer.rowcount > 0)
	{
		for (var i = 0; i < ds_mcareer.getColCount(); i++) {
			arrMhs[i] = new Array(ds_mcareer.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_mcareer.getColCount(); i++)
		{
			for(var j=0; j<ds_mcareer.getRowCount(); j++)
			{
				var tValue = ds_mcareer.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_mcareer.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_mcareer.getColCount(); i++)
		{
			for(var j=0; j<ds_mcareer.getRowCount(); j++)
			{
				arrMhs[i][j] = ds_mcareer.getColumn(j,i);

				//trace('arrMhs['+i+']['+j+']='+arrMhs[i][j]);
			}
		}
	}
}

function fn_afterOContractList(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("OContract ErrorMsg="+ErrorMsg);
    }
    
    if (ds_ocontract.rowcount > 0)
	{
		for (var i = 0; i < ds_ocontract.getColCount(); i++) {
			arrCnt[i] = new Array(ds_ocontract.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_ocontract.getColCount(); i++)
		{
			for(var j=0; j<ds_ocontract.getRowCount(); j++)
			{
				var tValue = ds_ocontract.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_ocontract.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_ocontract.getColCount(); i++)
		{
			for(var j=0; j<ds_ocontract.getRowCount(); j++)
			{
				arrCnt[i][j] = ds_ocontract.getColumn(j,i);

				//trace('arrCnt['+i+']['+j+']='+arrCnt[i][j]);
			}
		}
	}
	
	//삭제된 값 표시안함 사용여부=N
	var sFilterString = "사용여부 == 'Y' || 사용여부 == '' || 사용여부 == null";
	ds_ocontract.filter(sFilterString);
}

function fn_afterInspectList(ErrorCode, ErrorMsg)
{
	//trace(ds_inspect.saveXML());
	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Inspect ErrorMsg="+ErrorMsg);
    }
    
    if (ds_inspect.rowcount > 0)
	{
		for (var i = 0; i < ds_inspect.getColCount(); i++) {
			arrIns[i] = new Array(ds_inspect.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_inspect.getColCount(); i++)
		{
			for(var j=0; j<ds_inspect.getRowCount(); j++)
			{
				var tValue = ds_inspect.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_inspect.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_inspect.getColCount(); i++)
		{
			for(var j=0; j<ds_inspect.getRowCount(); j++)
			{
				arrIns[i][j] = ds_inspect.getColumn(j,i);

				//trace('arrIns['+i+']['+j+']='+arrIns[i][j]);
			}
		}
	}
}

function fn_afterGetUpDept(ErrorCode, ErrorMsg)
{
	//순서1(=순서2), 순서3 설정
	var thelv = div_detail00.Combo01.value;
	var tSortLv1 = _ds_UpDept.getColumn(0,"순서1");
	var tSortLv2;
	var tSortLv3 = _ds_UpDept.getColumn(0,"순서3");
	var iLv1, iLv3;
	var iLv2 = 0;
	
	var rtnUpDeptLevel = _ds_UpDept.getColumn(0,"점포레벨"); 
	 
	if ( ( thelv - rtnUpDeptLevel !=1) ){
	    if(rtnUpDeptLevel == '2' && thelv == '4'){
	       // 지점등록시 2 차이남...
	    }
	    else {
	     alert(" 상위조직의 레벨이 신규조직레벨보다 높아야 합니다. !! 상위조직을 다시 선택하세요 !!");
	     div_detail00.upOrg.value = "";
	     ds_dept_mst.setColumn(0,"직상점포코드","");   
	     return false;
	    }
	}
	
	//trace(_ds_UpDept.saveXML()); 
 	if (thelv == '1')	//신규 점포 레벨 = 사업단.
 	{
		iLv1 = parseFloat(tSortLv3) + 100000000000; // 12칸
		                         //   90000000000000 
		iLv2 = iLv1;
		//tSortLv3 = iLv1 + '00';
		iLv3 = parseFloat(tSortLv1);
		
		ds_dept_mst.setColumn(0,"upOrgNm","회사전체>");
		ds_dept_mst.setColumn(0,"직상점포코드","0000000000");
 	}
 	else if (thelv == '2')	//신규 점포 레벨 = 본부
	{
		iLv1 = parseFloat(tSortLv3) + 10000000000; //11
		//iLv2 = iLv1;
		//tSortLv3 = iLv1 + '00';
		iLv3 =  iLv1; //parseInt(tSortLv3);
	}
	else if (thelv == '4')	//신규 점포 레벨 = 지점 
	{    
		iLv1 = parseFloat(tSortLv3) + 10000000; //8칸
		 
		//iLv2 = iLv1;
		//tSortLv3 = iLv1 + '00';
		iLv3 =  iLv1; //parseInt(tSortLv3);
	}
	else if (thelv == '5')	//신규 점포 레벨 =센터
	{  
		iLv1 = parseFloat(tSortLv3) +100000; //6칸 // + 10000;
		//iLv2 = iLv1;
		//tSortLv3 = iLv1 + '00';
		 
		iLv3 =  iLv1; //parseInt(tSortLv3);
		//10200001010000
	}
	else if (thelv == '6')	//신규 점포 레벨 = 팀
	{
		iLv1 = parseFloat(tSortLv3) + 100;
		//iLv2 = iLv1;
		//tSortLv3 = iLv1 + '00';
		iLv3 =  iLv1; //parseInt(tSortLv3);
	}
	
	tSortLv1 = iLv1.toString();
	tSortLv2 = iLv2.toString();
	tSortLv3 = iLv3.toString();
	//trace(tSortLv3);
	//ds_dept_mst.setColumn(0,"순서1",tSortLv1);
	//ds_dept_mst.setColumn(0,"순서2",tSortLv2);
	ds_dept_mst.setColumn(0,"순서3",tSortLv3);
	ds_dept_mst.setColumn(0,"지역코드",_ds_UpDept.getColumn(0,"지역코드"));

}

function fn_afterSearchMnu(ErrorCode, ErrorMsg)
{

    sta_gridListCnt2.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 새 점포코드
 */
function fn_aftergetNewDeptCode(ErrorCode, ErrorMsg)
{
    
    var tName = _ds_New.getColumn(0,"점포명");
    var tCode = _ds_New.getColumn(0,"점포코드");
    var newName = div_detail00.edt_nmProgram.value;
    var tempCount = 0;
    
    //trace("_ds_New="+_ds_New.saveXML());
    //trace("ds_dept_mst="+ds_dept_mst.saveXML());
    
    if(tName <> newName)
    {
		//trace("getMax 점포명="+tName+" 입력한점포명="+newName);
		
		//trace(tName == newName);
		
		while(tName != newName)
		{			
			tName = _ds_New.getColumn(0,"점포명");
					
			sleep(100);
			tempCount += 1;
			
			//trace("tempCount="+tempCount+" 점포명="+tName+" 입력한점포명="+newName);
			
			sleep(100);
			
			if (tempCount == 3) break;		
		}
    }
    
    if (tName == newName) ds_dept_mst.setColumn(0,"점포코드",tCode);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{    
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("MST ErrorMsg="+ErrorMsg);
    }
     else
     {
         comSys.showMsg("I0004","I",["저장"]);
         _ds_UpDept.clearData();
        // fn_search();          
     }
}

function fn_afterSave_moveOrg(ErrorCode, ErrorMsg) 
{    
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("MST ErrorMsg="+ErrorMsg);
    }
     else
     {
         comSys.showMsg("I0004","I",["저장"]);
         //alert(" 지점을 이동하셨으면, 이동한지점의 본점(직할)을 수정하셔야 합니다(수수료에 영향)!!");
         fn_search();          
     }
}

function fn_afterSaveBank(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("BNK ErrorMsg="+ErrorMsg);
    }
}

function fn_afterSaveJisacode(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("JIS ErrorMsg="+ErrorMsg);
    }
    else {
      comSys.showMsg("I0004","I",["지점코드 저장"]); 
    }
}

function fn_afterSave_approve(ErrorCode, ErrorMsg)
{
 
 if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["저장"]);
        fn_GetOrgTab_approve(ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포코드"));     
    }
 }   
function fn_afterSave_suhis(ErrorCode, ErrorMsg)
{
 
 if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
    }
    else
    {
        comSys.showMsg("I0004","I",["저장"]);
        fn_GetOrgTab_jisa_suhis(ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포코드"));     
    }
 } 
function fn_afterDeptHis(){
   //Tab00.tabindex=7;
	if(ds_bank.rowcount>0)
		ds_bank.rowposition=0;
	if(ds_approve.rowcount>0)
		ds_approve.rowposition=-1;
	if(ds_jisa_suhis.rowcount>0)
		ds_jisa_suhis.rowposition=-1;
				
	ds_org_his.rowposition=-1;
	
	//Tab00.tabpage8.Grid00.setFormatColProperty(0, "size", 100);
	//Tab00.tabpage8.Grid00.setFormatColProperty(1, "size", 100);
	//Tab00.tabpage8.Grid00.setFormatColProperty(2, "size", 100);
	
	
	if (ds_org_his.rowcount > 0)
	{
		for (var i = 0; i < ds_org_his.getColCount(); i++) {
			arrHis[i] = new Array(ds_org_his.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_org_his.getColCount(); i++)
		{
			for(var j=0; j<ds_org_his.getRowCount(); j++)
			{
				var tValue = ds_org_his.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_org_his.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_org_his.getColCount(); i++)
		{
			for(var j=0; j<ds_org_his.getRowCount(); j++)
			{
				arrHis[i][j] = ds_org_his.getColumn(j,i);

				//trace('arrHis['+i+']['+j+']='+arrHis[i][j]);
			}
		}
	}
}

function fn_afterGetJisaCode(ErrorCode, ErrorMsg)
{
	
	if(ds_jisacode.rowcount>0)
		ds_jisacode.rowposition= -1;
		
	if (ds_jisacode.rowcount > 0)
	{
		for (var i = 0; i < ds_jisacode.getColCount(); i++) {
			arrJis[i] = new Array(ds_jisacode.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_jisacode.getColCount(); i++)
		{
			for(var j=0; j<ds_jisacode.getRowCount(); j++)
			{
				var tValue = ds_jisacode.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_jisacode.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_jisacode.getColCount(); i++)
		{
			for(var j=0; j<ds_jisacode.getRowCount(); j++)
			{
				arrJis[i][j] = ds_jisacode.getColumn(j,i);

				//trace('arrJis['+i+']['+j+']='+arrJis[i][j]);
			}
		}
	}
}

function fn_afterSaveLease(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("Lease ErrorMsg="+ErrorMsg);
    }
    else
    {
       comSys.showMsg("정상적으로 저장되었습니다."); 
    }
}

function fn_afterSaveMCareer(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
       // trace("Career ErrorMsg="+ErrorMsg);
    }
     else
    {
       comSys.showMsg("정상적으로 저장되었습니다."); 
    }
}

function fn_afterSaveInspect(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
        //trace("Inspect ErrorMsg="+ErrorMsg);
    }
     else
    {
       comSys.showMsg("정상적으로 저장되었습니다."); 
    }
}

function fn_afterSaveOContract(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        reloadAfterSave = false;
       // trace("OContract ErrorMsg="+ErrorMsg);
    }
     else
    {
       comSys.showMsg("정상적으로 저장되었습니다."); 
    }
}

function fn_after_suhis(){

  ds_jisa_suhis.rowposition = -1;
  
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
      //trace("code ==>"+sDsCplId,aData[i].code);
   }
//    ds_input.setColumn(0,"CD_DEPT01",aData[0].code);
//    ds_input.setColumn(0,"CD_DEPT02",aData[1].code);
//    
//    ds_input.setColumn(0,"CD_DEPT03",aData[2].code);
//    ds_input.setColumn(0,"CD_DEPT04",aData[3].code);
     
}

function fn_afterGetOrgDept(){  
    /*
    var sFromDt = ds_detail.getColumn(0,"NOTICEFROM");
	var sToDt = ds_detail.getColumn(0,"NOTICETO");
	if(!(Base.isEmpty(sFromDt) || Base.isEmpty(sToDt))) div_detail1.cp_periodCal00.setData([sFromDt,sToDt]);
	*/
	
    // 컴포지트(달력)에 값을 보여줄때, ds에서 가져오는 방법    
    //var sDtFrom = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"시작년월"); 
    //div_detail00.cp_monthCal00.setData(sDtFrom); 
    
    //var sDtTo = ds_dept_mst.getColumn(0,"종료년월");
    //div_detail00.cp_monthCal01.setData(sDtTo); 
    
    //var sDtChange = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"최종개편일"); 
    //div_detail00.cp_monthCal02.setData(sDtChange); 
    
    // Ov개시년월
    //var sOvyymm = ds_dept_mst.getColumn(0,"ov개시년월");     
    //div_detail01.cp_monthCal00.setData(sOvyymm); 
    
    _ds_UpDept.clearData();
    //trace(sDtChange); = undefined
    
    // 폐쇄일자, 사용여부 ='F' 이면, 폐쇄처리 버튼 disable
    
    var out_date = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"폐쇄일자");
    if (out_date == "99991231" || out_date == ""){
        div_detail00.Button00.enable = true;
        div_detail00.Button00.style.color="red";
     }
     else {
        div_detail00.Button00.enable = false;
        div_detail00.Button00.style.color="black";
     }
     
//    var sSdate = ds_dept_mst.getColumn(0,"DT_TO");
//    div_detail00.cp_dayCal00.setData(sSdate); 
  //  var sCal01 = cp_dayCal00.
  
	if (ds_dept_mst.rowcount > 0)
	{
		for (var i = 0; i < ds_dept_mst.getColCount(); i++) {
			arrMst[i] = new Array(ds_dept_mst.getRowCount() - 1);
		}
			
		for(var i=0; i<ds_dept_mst.getColCount(); i++)
		{
			for(var j=0; j<ds_dept_mst.getRowCount(); j++)
			{
				var tValue = ds_dept_mst.getColumn(j,i)
					
				if(new String(tValue).valueOf() == "undefined")
				{
					ds_dept_mst.setColumn(j,i,'');
				}
			}
		}
			
		for(var i=0; i<ds_dept_mst.getColCount(); i++)
		{
			for(var j=0; j<ds_dept_mst.getRowCount(); j++)
			{
				arrMst[i][j] = ds_dept_mst.getColumn(j,i);

					//trace('arrMst['+i+']['+j+']='+arrMst[i][j]);
			}
		}
	}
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
// 1.조직변경이력, 2.증명서결재라인셋팅, 3.수수료지사장.
function fn_GetOrgTab(sCdDept,sLvl){
    
   // var sDeptIdx = (sLvl < 10) ? "0"+(sLvl) : (sLvl);
   // var sDept = "CD_DEPT"+sDeptIdx;
   // var sDeptIdx2 = (sLvl+1 < 10) ? "0"+(sLvl+1) : (sLvl+1);
   // var sDept2 = "CD_DEPT"+sDeptIdx2;
    
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_02_s", false);      // 조직변경이력 
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_approve_s", false); // 증명서결재라인
	//fsp_addSearch("insaorg:OrgCmpPgm_jisacode_s", false); // 지사코드
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_suhis_s", false); // 수수료 지사장.
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_org_his=ds_output"	           // 조직변경이력
		 + " ds_approve=ds_out_approve"    // 결재라인
		 + " ds_jisa_suhis=ds_output_suhis"    // RM,MP,Mentor 가져오기...
		,"점포코드="+sCdDept
		+" 구분=s"
		// " sDept="+sDept+
		// " sDept2="+sDept2
		,"fn_afterDeptHis" // 데이터셋 후처리..
		,true
	);    

}
function fn_GetJisaCode(sCdDept)
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_jisacode_s", false); // 지사코드
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_jisacode=ds_out_jisa"      // 지사코드
		,"점포코드="+sCdDept
		// " sDept="+sDept+
		// " sDept2="+sDept2
		,"fn_afterGetJisaCode" // 데이터셋 후처리..
		,true
	); 
}
function fn_GetOrgTab_approve(sCdDept){ // 증명서결재라인 
    
	fsp_clear(); 
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_approve_s", false); // 증명서결재라인
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_org_his=ds_out_approve"	    // 결재라인
		,"점포코드="+sCdDept
		+" 구분=s"
		// " sDept="+sDept+
		// " sDept2="+sDept2
		,"" // 데이터셋 후처리..
		,true
	);    

}
function fn_GetOrgTab_jisa_suhis(sCdDept){ // 수수료지사장
    
	fsp_clear(); 
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_suhis_s", false); // 증명서결재라인
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_jisa_suhis=ds_output_suhis"	    // 결재라인
		,"점포코드="+sCdDept
		+" 구분=s"
		// " sDept="+sDept+
		// " sDept2="+sDept2
		,"" // 데이터셋 후처리..
		,true
	);    

}
// 조직정보 가져오기..클릭시..
function fn_GetOrgDept(sCdDept){
    var sGbn = 'U';
    fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_dept_mst=ds_output"	// outDs
		,"점포코드="+sCdDept+
		 " GBN=U"
		,"fn_afterGetOrgDept" // 데이터셋 후처리..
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
  
   return sDeptCd;
 } 


// grid 에 인서트 함수
function fnc_GridInsert(sGrid:Grid,sDs:Dataset){

    //if(!comValid.isValid(Tab00.tabpage9.exGrid00)) return; 
	var objDate = new Date();
	sDate = objDate.toFormatString("%Y%m%d"); 
	sYYMM = objDate.toFormatString("%Y%m"); 
	
	var nRow = sDs.addRow();
	if (sDs == ds_approve ){
	sDs.setColumn(nRow,"점포코드",ds_dept_mst.getColumn(ds_dept_mst.rowposition,'점포코드')); 
	sDs.setColumn(nRow,"시작일자",sDate);
	sDs.setColumn(nRow,"종료일자",'99991231');
	bDetailUpdate = true;
	} 
	else if( sDs == ds_jisa_suhis ){
	sDs.setColumn(nRow,"점포코드",ds_dept_mst.getColumn(ds_dept_mst.rowposition,'점포코드')); 
	sDs.setColumn(nRow,"시작년월",sYYMM);
	sDs.setColumn(nRow,"종료년월",'999912');
	bDetailUpdate = true;
	}
	else {
	sDs.setColumn(nRow,"점포코드",ds_dept_mst.getColumn(ds_dept_mst.rowposition,'점포코드'));
	sDs.setColumn(nRow,"점포구분",ds_dept_mst.getColumn(ds_dept_mst.rowposition,'점포분류'));
	sDs.setColumn(nRow,"시작일자",sDate);
	sDs.setColumn(nRow,"종료일자",'99991231');
	bDetailUpdate = true;
	}
}


//사번찾기 팝업띄우기 
function fnc_grd_btn_click(sDs:Dataset){

	var oArgs = "" 
	/*{pv_sNoEmp:ds_receive.getColumn(ds_receive.rowposition,"RCV_NO_EMP"),
	             pv_sNoEmpNm:ds_receive.getColumn(ds_receive.rowposition,"RCV_NM_KORNAME"),
	             pv_sNoKeepCd:ds_receive.getColumn(ds_receive.rowposition,"KEEP_CD_DEPT")};    
	             */
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	
    
    var TabGbn = Tab00.tabindex; 
    
    trace(TabGbn);
    
	switch(TabGbn){
		case "8":  // 결제라인...
			if(!Base.isEmpty(rtn))
			{
				sDs.setColumn(sDs.rowposition,"사원코드",rtn[0]);
				sDs.setColumn(sDs.rowposition,"사원명",rtn[1]);
				sDs.setColumn(sDs.rowposition,"직책",rtn[4]);
				//sDs.setColumn(sDs.rowposition,"KEEP_NM_DEPT",rtn[3]);
				// div_detail.edt_adminAuth.value = rtn[1];
			} 
			break;
		case "2":
			if(!Base.isEmpty(rtn))
			{
				ds_dfaft.setColumn(ds_dfaft.rowposition,"APP_NO_EMP",rtn[0]);
				ds_dfaft.setColumn(ds_dfaft.rowposition,"APP_NM_KORNAME",rtn[1]);
				ds_dfaft.setColumn(ds_dfaft.rowposition,"KEEP_BRANCH",rtn[2]);
				ds_dfaft.setColumn(ds_dfaft.rowposition,"KEEP_NM_BRANCH",rtn[4]);
				// div_detail.edt_adminAuth.value = rtn[1];
			} 
			break;
		case "7":  // 수수료지사장...
			if(!Base.isEmpty(rtn))
			{
				sDs.setColumn(sDs.rowposition,"사원코드",rtn[0]);
				sDs.setColumn(sDs.rowposition,"사원명",rtn[1]);
				//sDs.setColumn(sDs.rowposition,"직책",rtn[4]);
				//sDs.setColumn(sDs.rowposition,"KEEP_NM_DEPT",rtn[3]);
				// div_detail.edt_adminAuth.value = rtn[1];
			} 
			break;	
	}
	
} 
// 계좌정보 조회
function fn_BankList(sCdDept)
{
     
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_bank_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_bank=ds_output"	// outDs
		,"점포코드="+sCdDept
		,"fn_afterBankList"
		,true
	);
	
}

//임차정보 조회
// function fn_LeaseList(sCdDept)
// {
// 	fsp_clear();
// 	fsp_addSearch("insaorg:OrgCmpPgm_lease_s", false);
// 	// connect the server 
// 	fsp_callService(
// 		""
// 		,""
// 		,"ds_input=ds_input"	// inDs
// 		,"ds_lease=ds_output"	// outDs
// 		,"점포코드="+sCdDept
// 		,"fn_afterLeaseList"
// 		,true
// 	);
// }
function fn_LeaseList(sCdDept){
	//trace(sCdDept)
	fsp_clear(); 
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_Lease_s", false); // 점포코드
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_lease00=ds_output_Lease"	    // 결재라인
		,"점포코드="+sCdDept
		,"fn_afterLeaseList" // 데이터셋 후처리..
		,true
	); 
}
function fn_LeaseListShare(sCdDept){
	
 	fsp_clear();
 	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_LeaseShare_s", false);
 	// connect the server 
 	fsp_callService(
 		""
 		,""
 		,""    // inDs
 		,"ds_leaseShare=ds_output_LeaseShare"	// outDs
 		,"점포코드="+sCdDept	// args 
 		,"fn_afterLeaseShare"
 		,true
 		);
 		
}
function fn_LeaseListSub(sCdDept){
	
 	fsp_clear();
 	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_LeaseSub_s", false);
 	// connect the server 
 	fsp_callService(
 		""
 		,""
 		,""    // inDs
 		,"ds_leaseSub=ds_output_LeaseSub"	// outDs
 		,"점포코드="+sCdDept	// args 
 		,"fn_afterLeaseSub"
 		,true
 		);
 		
}
//점포 대표 이력 조회
function fn_MCareerList(sCdDept)
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_mcareer_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_mcareer=ds_output"	// outDs
		,"점포코드="+sCdDept
		,"fn_afterMCareerList"
		,true
	);
}

function fn_OContractList(sCdDept)
{
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_ocontract_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_ocontract=ds_output"	// outDs
		,"점포코드="+sCdDept
		,"fn_afterOContractList"
		,true
	);
}

function fn_InspectList(sCdDept)
{
	//trace("sCdDept="+sCdDept);
	
	ds_input2.setColumn(0, "점포코드", sCdDept);
	ds_input2.setColumn(0, "주소", "");
	
	//trace(ds_input2.saveXML());
	
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_inspect_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input2"	// inDs
		,"ds_inspect=ds_output"	// outDs
		,"MOD=OrgCmpPgm"
		,"fn_afterInspectList"
		,true
	);
}

function fn_HistoryList(sCdDept)
{
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:OrgCmpPgm_history_s2", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_tab2_infohis=ds_output"	// outDs
		,"점포코드="+sCdDept
		,"fn_after_his001"
		,true
	);
}

 
function fn_after_his001(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
      	ds_tab2_infohis.rowposition = -1;
    } 

}

/* 파일 팝업창
 */
function fn_getFileList(obj:Dataset){


	var oArgs = {pv_sCdDept:ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포코드"),
				 pv_sNmDept:ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포명")}; 

    comSys.openPopup("Insaorg::OrgCmpPgm_p01.xfdl", "OrgCmpPgm_p01", oArgs);	
						
		
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


/*

function ds_authority_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search();
}

function ds_userList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_searchMnu();
}
 */

function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{/*
	var sCdDept = ds_tree.getColumn(e.row, "점포코드");  // GET 조직코드 
	var sLvl  = ds_tree.getColumn(e.row, "lvl");  // 레벨...
    if(e.clickitem != "treebutton"){  // 트리아이콘이 아닌, 조직명을 클릭시만...반영.
	  div_detail00.edt_cdProgram.value = sCdDept;
	  fn_GetOrgDept(sCdDept);
	  fn_GetOrgTab(sCdDept,sLvl); 
	  fn_BankList(sCdDept);
	}  
	*/
	
	var objDs = objects[obj.binddataset];
	

	var sCdDept = objDs.getColumn(e.row, "점포코드");  // GET 조직코드 
	var sLvl  = objDs.getColumn(e.row, "lvl");  // 레벨...
	
	if(e.clickitem != "treebutton")
    {	
		
        if(obj.isTreeLeafRow(e.row))
        {
			//var noEmp = ds_tree.getColumn(e.row, "사원코드");  // GET 사원코드 

			//if (!Base.isEmpty(noEmp))
			//{ 
				
			//}
		}
		else
		{
		    
		    var nTreeRow = obj.getTreeRow(e.row);		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;
	        obj.setTreeStatus(nTreeRow,bStatus);
	        
// 	        div_detail00.edt_cdProgram.value = sCdDept;
// 			fn_GetOrgDept(sCdDept);
// 			fn_GetOrgTab(sCdDept,sLvl); 
// 			fn_BankList(sCdDept);
				
		}
		
		div_detail00.edt_cdProgram.value = sCdDept;
		
		fn_getDetail(sCdDept,sLvl);
		//fn_GetOrgDept(sCdDept);
		
		/*
		fn_GetOrgDept(sCdDept);
		fn_GetOrgTab(sCdDept,sLvl);
		fn_GetJisaCode(sCdDept);
		fn_BankList(sCdDept);
		fn_searchD(sCdDept);
		//fn_LeaseList(sCdDept);
		fn_MCareerList(sCdDept);
		
		fn_OContractList(sCdDept);
		fn_InspectList(sCdDept);
		fn_HistoryList(sCdDept);
				*/
		//fn_jisa_suhis(sCdDept);  // 수수료지사장 이력...
		
	}
	
	//trace(ds_dept_mst.saveXML());

	
}

function fn_getDetail(sCdDept,sLvl){

        fn_GetOrgDept(sCdDept); 

		fn_GetOrgTab(sCdDept,sLvl);
	    
	    fn_GetJisaCode(sCdDept); // 지사코드
	    
		fn_BankList(sCdDept);
		fn_MCareerList(sCdDept);
		
		fn_OContractList(sCdDept);
		fn_InspectList(sCdDept);
		fn_HistoryList(sCdDept);
		 
		//fn_lease(sCdDept);
		
		fn_LeaseList(sCdDept);
		
		
		
		
		
		
		//fn_LeaseListShare(sCdDept);
		//fn_LeaseListSub(sCdDept);
		
		//fn_searchD(sCdDept,3);
		//fn_LeaseList(sCdDept);
}
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
 /*
   switch
   {
       case 0 : ds_list.addRow(); 
       default : break;
     
   }
	if(Tab00.tabindex = 0)
	{
	
	}
	*/
}

function div_detail00_btn_09_onclick(obj:Button,  e:ClickEventInfo)
{
	var thelv;
	thelv = div_detail00.Combo01.text;
			
	if (Base.isEmpty(thelv))
	{
		comSys.showMsg("점포분류를 설정한 후 다시 시도하세요.","w");
		div_detail00.Combo00.setFocus();
		return;
	}
			
	var sNoDept;
	sNoDept =  div_detail00.edt_cdProgram.value;
	
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p01", oArgs);	
    
    
    
    if(Base.isEmpty(rtn)){ // 상위점포를 선택하지 않은경우..
    
         alert(" 신청한 '조직구분(레벨)'의 직전 상위 조직까지만 선택 가능합니다. 상위조직을 다시 선택하세요 !!");
	     return false;	  
	     
        ds_dept_mst.setColumn(0,"직상점포코드","0000000000");  // 회사코드 셋팅...
        div_detail00.upOrg.value = "메가(주)"; 
        
        _ds_up.setColumn(0,"레벨",thelv);
		_ds_up.setColumn(0,"점포코드","0000000000");
    }
    
     
    if(!Base.isEmpty(rtn))
    {
        ds_dept_mst.setColumn(0,"직상점포코드",rtn[0]);
        div_detail00.upOrg.value = rtn[1];
        
        trace(rtn[1]);
        //점포코드가 없는 경우
		//if (Base.isEmpty(sNoDept))
		//{
			var theUpDpCode = rtn[0];
			
			_ds_up.setColumn(0,"레벨",thelv);
			_ds_up.setColumn(0,"점포코드",theUpDpCode);
	}		
			//trace(_ds_up.saveXML());
			
			//직상점포 순서 get
			fsp_clear();
			fsp_addSearch("insaorg:OrgCmpPgm_UpDept", true);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=_ds_up"			// inDs
				,"_ds_UpDept=ds_output"		// outDs
				,""
				,"fn_afterGetUpDept"
				,false
				,false
				,true
				,""
			);
    
}

function div_detail00_btn_10_onclick(obj:Button,  e:ClickEventInfo)
{ 
	var sNoDept;
	sNoDept = ds_dept_mst.getColumn(0,"점포코드");
	
	if (Base.isEmpty(sNoDept))
	{
		comSys.showMsg("점포코드가 없습니다.","w");
	    return;
	}
	
	
	var sDtChange = div_detail00.MaskEdit00.value;    //.cp_monthCal02.getData();   
	if(sDtChange == '' ) {
	   comSys.showMsg(" 조직 이동기준년월을 확인하세요","w");
	   div_detail00.MaskEdit00.setFocus();
	    return;
	} 		
	
	//ds_dept_mst.setColumn(0,"DT_CHANGE",sDtChange);
	ds_dept_mst.setColumn(0,"최종개편일",sDtChange);
	ds_dept_mst.setColumn(0,"등록사원코드",gv_userId);	
	ds_dept_mst.setColumn(0,"GBN","P");
	
	//2021.03.26 이민희과장 요청: 개편년월이 동일하거나 개편년월 이전으로 조직이동이 불가
	var old_sDtChange = ds_dept_mst.getColumn(0,"최종개편일_OLD");
	
	if(sDtChange <= old_sDtChange){
		comSys.showMsg(" 조직 개설일자와 이동기준년월이 동일하거나, 이전으로는 조직이동이 불가합니다.","w");
		div_detail00.MaskEdit00.setFocus();
	    return;
	}
	
	if(ds_dept_mst.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_dept_mst))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    
        
    if(comSys.showMsg(" 조직이동을 진행합니다. 조직은 월단위로 이동가능하며, \n\n 이동기준년월은 ["+sDtChange+"] 이 됩니다. \n\n 이동기준년월이 신청월 익월로 입력시 메가넷 조직이동은 익월에 확인가능합니다. \n\n 이동하시겠습니까? \n\n※ 사원의 조직이력이 입력한 이동기준년월 이후 날짜로 이동 된 이력이 있는경우, 이력 오류가 발생할수 있습니다. ","Q"))
    {
        //var sNoEmp = ds_person_mst.getColumn(ds_userList.rowposition,"NO_EMP");
        // trace("sNoEmp ==>"+sNoEmp);
		fsp_clear();
		fsp_addMulti("insaorg:OrgCmpPgm_02_i", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_dept_mst:U"	// inDs
			,""// outDs
			,""		// args 
			,"fn_afterSave_moveOrg"
			,false
		);
	}	
}
function Radio00_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='0'){
	   grd_tree.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_tree.treeinitstatus= "collapse,all";
	   grd_tree.setTreeStatus(0,true);
	}
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	fn_new();
	
// 	 var TabGbn = Tab00.tabindex;
// 	 switch(TabGbn){
// 		case "0":		    
// 			sOutds = "ds_bank";
// 			ds_bank.addRow();
// 			break;
// 		case "1":
// 			sOutds = "ds_confirm=ds_output";
// 			break;
// 		default:;
// 		}
}


function Tab00_tabpage9_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//var gbnYN = ds_receive.getColumn(ds_receive.rowposition,'YN_CONFIRM');
		
	if(e.col==3 ){	// 11번째...col

		fnc_grd_btn_click(ds_approve);
  }  
}
 

function Tab00_tabpage9_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	//if(ds_approve.rowcount == 0) return;
    
    if(!comValid.isValidGridValue(Tab00.tabpage9.exGrid00)) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_approve))
    {
        comSys.showMsg("I0010","I");        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    { 
		
		fsp_clear(); 
		fsp_addSave(
			  "10.metlife/insaorg:OrgCmpPgm_approve_i"	// insert
			, "10.metlife/insaorg:OrgCmpPgm_approve_i"	// update
			, "10.metlife/insaorg:OrgCmpPgm_approve_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_approve:U"	// inDs
			,""// outDs
			,""		// args 
			,"fn_afterSave_approve"
			,false
		);
	}
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_new();
}

function div_detail00_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
    div_detail00.Combo01.value = ds_OrgGbn.getColumn(obj.index,4); 
   
    if (obj.index == 1)
    {
		ds_dept_mst.setColumn(0,"upOrgNm","회사전체>");
		
		_ds_up.setColumn(0,"레벨","2");
		_ds_up.setColumn(0,"점포코드","0000000000");
			
		//직상점포 순서 get
		fsp_clear();
		fsp_addSearch("insaorg:OrgCmpPgm_UpDept", true);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=_ds_up"			// inDs
			,"_ds_UpDept=ds_output"		// outDs
			,""
			,"fn_afterGetUpDept"
			,false
			,false
			,true
			,""
		);
    }
    else if (obj.index > 1)
    {
		ds_dept_mst.setColumn(0,"upOrgNm","");
		ds_dept_mst.setColumn(0,"순서1","0");
		ds_dept_mst.setColumn(0,"순서3","0");
		ds_dept_mst.setColumn(0,"지역코드",">");
    }
}
  

function ds_dept_mst_onload(obj:Dataset, e:DSLoadEventInfo)
{
	
}

function Tab00_tabpage9_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_GridInsert(Tab00.tabpage9.exGrid00,ds_approve);
}

function Tab00_tabpage9_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_approve.deleteRow(ds_approve.rowposition);
}

function div_detail01_btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "" 
	
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

	if(!Base.isEmpty(rtn))
	{	
		ds_dept_mst.setColumn(0,"OM",rtn[0]);
		ds_dept_mst.setColumn(0,"OM명",rtn[1]);

	} 
}

function div_detail01_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p013", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_dept_mst.setColumn(0,"직할점포코드",rtn[0]);
        div_detail01.Edit04.value = rtn[1];
    }    
}

function div_detail00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 해당 조직을 폐쇄처리 하시겠습니까?","Q"))
    {
        //var sNoEmp = ds_person_mst.getColumn(ds_userList.rowposition,"NO_EMP");
        // trace("sNoEmp ==>"+sNoEmp);
		fsp_clear();
		fsp_addSingle("insaorg:OrgCmpPgm_03_i", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_dept_mst:U"	// inDs
			,""// outDs
			,""		// args 
			,"fn_afterSave"
			,false
		);
	}	
}

function btn_expend_onclick(obj:Button,  e:ClickEventInfo)
{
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

function div_search_edt_search01_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function div_search_edt_search02_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function ds_jisacode_onload(obj:Dataset, e:DSLoadEventInfo)
{
	obj.rowposition = -1;
}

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
	if(new String(div_detail00.edt_cdProgram.value).valueOf()=='undefined') return;
	
	if (obj.name == 'btn_add_1')
	{
		ds_bank.addRow();
		ds_bank.setColumn(ds_bank.rowcount-1,"YN_USE","T");
		ds_bank.setColumn(ds_bank.rowcount-1,"CD_COMPANY",div_detail00.edt_cdProgram.value);
		ds_bank.setColumn(ds_bank.rowcount-1,"NO_REGIST",gv_userId);
	}
	else if (obj.name == 'btn_del_1')
	{
		ds_bank.deleteRow(Tab00.tabpage1.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_2')
	{	
	    var OrgGbn = div_detail00.Combo00.value;
	    if (OrgGbn != "04"){
	       alert(" 지점조직 레벨에서만 지점코드 등록이 가능합니다. !");
	       return;
	    }
	    
		ds_jisacode.addRow();
		ds_jisacode.setColumn(ds_jisacode.rowcount-1,"등록사원코드",gv_userId);
		ds_jisacode.setColumn(ds_jisacode.rowcount-1,"점포코드",div_detail00.edt_cdProgram.value);	
	}
	else if (obj.name == 'btn_del_2')
	{
		ds_jisacode.deleteRow(Tab00.tabpage2.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_3')
	{		
		ds_lease00.addRow();
		ds_lease00.setColumn(ds_lease00.rowcount-1,	"등록사원코드",	gv_userId);
		ds_lease00.setColumn(ds_lease00.rowcount-1,	"점포코드",		div_detail00.edt_cdProgram.value);
		//ds_lease00.setColumn(ds_lease.rowcount-1,	"일련번호",		"");
	}
	else if (obj.name == 'btn_del_3')
	{
		ds_lease00.deleteRow(Tab00.tabpage3.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_4')
	{		
		//ds_??.addRow();
		//ds_??.setColumn(ds_??.rowcount-1,"등록사원코드",gv_userId);
		//ds_??.setColumn(ds_??.rowcount-1,"점포코드",div_detail00.edt_cdProgram.value);	
	}
	else if (obj.name == 'btn_del_4')
	{
		//ds_??.deleteRow(Tab00.tabpage4.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_5')
	{		
		ds_mcareer.addRow();
		ds_mcareer.setColumn(ds_mcareer.rowcount-1,"등록사원코드",gv_userId);
		ds_mcareer.setColumn(ds_mcareer.rowcount-1,"점포코드",div_detail00.edt_cdProgram.value);	
	}
	else if (obj.name == 'btn_del_5')
	{
		//ds_mcareer.deleteRow(Tab00.tabpage5.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_6')
	{		
		ds_inspect.addRow();
		ds_inspect.setColumn(ds_inspect.rowcount-1,"등록사원코드",gv_userId);
		ds_inspect.setColumn(ds_inspect.rowcount-1,"점포코드",div_detail00.edt_cdProgram.value);	
	}
	else if (obj.name == 'btn_del_6')
	{
		ds_inspect.deleteRow(Tab00.tabpage6.exGrid00.currentrow);
	}
	else if (obj.name == 'btn_add_7')
	{		
		ds_ocontract.addRow();
		ds_ocontract.setColumn(ds_ocontract.rowcount-1,"등록사원코드",gv_userId);
		ds_ocontract.setColumn(ds_ocontract.rowcount-1,"점포코드",div_detail00.edt_cdProgram.value);
		ds_ocontract.setColumn(ds_ocontract.rowcount-1,"종료일자","99991231");
	}
	else if (obj.name == 'btn_del_7')
	{
		ds_ocontract.deleteRow(Tab00.tabpage7.exGrid00.currentrow);
	}
}


function accountsearch_popup()
{
	//trace(Tab00.tabpage1.exGrid00.currentcol+' '+Tab00.tabpage1.exGrid00.currentrow);
	if (Tab00.tabpage1.exGrid00.currentcol == '1')
	{
		if (Tab00.tabpage1.exGrid00.getCellText(Tab00.tabpage1.exGrid00.currentrow,1) == '')
		{
			var oArgs = {pv_sCdDept:fv_sCdDept};  
			var rtn = comSys.openPopup("Insaorg::AccountList_p01.xfdl", "AccountList_p01", oArgs);	
			
			if(!Base.isEmpty(rtn))
			{
				ds_bank.setColumn(Tab00.tabpage1.exGrid00.currentrow,"ACCOUNTNUM",rtn[0]);
				ds_bank.setColumn(Tab00.tabpage1.exGrid00.currentrow,"BANKNM",rtn[1]);
				ds_bank.setColumn(Tab00.tabpage1.exGrid00.currentrow,"DEPOSITOR",rtn[2]);
				ds_bank.setColumn(Tab00.tabpage1.exGrid00.currentrow,"OPENDT",rtn[3]);
				ds_bank.setColumn(Tab00.tabpage1.exGrid00.currentrow,"CLOSEDT",rtn[4]);
			}  
		}
	}
}

function Edit_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	var n = e.keycode;
	
	if (n == 13)
	{
		accountsearch_popup();
	}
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
		
		if(obj.name == 'ds_dept_mst')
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
		}else if(obj.name == 'ds_org_his')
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
		}else if(obj.name == 'ds_bank')
		{
			try{
				arrayLength = arrBnk.length * arrBnk[0].length;
            }catch(e){
				arrayLength = arrBnk.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_jisacode')
		{
			try{
				arrayLength = arrJis.length * arrJis[0].length;
            }catch(e){
				arrayLength = arrJis.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_lease00')
		{
			try{
				arrayLength = arrLes.length * arrLes[0].length;
            }catch(e){
				arrayLength = arrLes.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_mcareer')
		{
			try{
				arrayLength = arrMhs.length * arrMhs[0].length;
            }catch(e){
				arrayLength = arrMhs.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_inspect')
		{
			try{
				arrayLength = arrIns.length * arrIns[0].length;
            }catch(e){
				arrayLength = arrIns.length;
            }
			
			if(arrayLength < dsLength)
			{
				validChk = true;
				return validChk;
			}
		}else if(obj.name == 'ds_ocontract')
		{
			try{
				arrayLength = arrCnt.length * arrCnt[0].length;
            }catch(e){
				arrayLength = arrCnt.length;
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
			if(obj.name == 'ds_dept_mst')
			{
				if(arrMst[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_org_his')
			{
				if(arrHis[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_bank')
			{
				if(arrBnk[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_jisacode')
			{
				if(arrJis[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_lease')
			{
				if(arrLes[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_mcareer')
			{
				if(arrMhs[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_inspect')
			{
				if(arrIns[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}else if(obj.name == 'ds_ocontract')
			{
				if(arrCnt[i][j] != obj.getColumn(j,i))
				{
					validChk = true;
					return validChk;
				}
			}
		}
	}
	return validChk;
}

//주소
function div_detail01_btn_08_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {};
    var sAddPost;
    var sAddress;
    
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn))
    {
		div_detail01.Edit00.value = rtn.zipNo;
		div_detail01.Edit02.value = rtn.roadFullAddr;
			
		sAddPost = rtn.zipNo;
		sAddress = rtn.roadFullAddr;
		ds_dept_mst.setColumn(0, "우편번호", sAddPost);
		ds_dept_mst.setColumn(0, "주소", sAddress);
    }
}

//협회등록지점장
function div_detail01_btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "" 
	
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

	if(!Base.isEmpty(rtn))
	{	
		ds_dept_mst.setColumn(0,"협회등록지점장코드",rtn[0]);
		ds_dept_mst.setColumn(0,"협회등록지점장명",rtn[1]);

	} 
}

function Tab00_tabpage6_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col==8)
	{
		fn_getFileList(ds_inspect);
	}
}



function Tab00_tabpage8_btn_15_onclick(obj:Button,  e:ClickEventInfo)
{
	// 사원조직변경이력
	
    //저장할(변경또는 추가) 데이터가 없으면 취소
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_org_his))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    
    //밸리데이션 체크
   // if(!comValid.isValid(div_detail)) return;
   
  // if(!comValid.isValid(grd_list)) return;
  // if(!comValid.isValid(grd_detail)) return;
   
     
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "insaorg:OrgCmpPgm_orghis_u"	// update
			, "insaorg:OrgCmpPgm_orghis_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 N (프로시져)
		);
		// 서버 호출 		
		fsp_callService(
			""
			,""
			,"ds_input=ds_org_his:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave_ds_org_his"
			,false
		);
		
		// fn_btn_enable();
		
	}
}
function fn_afterSave_ds_org_his(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
       // fn_GetPersonHis(noEmp);		         
       
    }
    else {
        comSys.showMsg("점포변경이력 저장중에 오류가 발생하였습니다. [전산실에 문의하세요!]","E");
        return false;
    }

}
 
    
	
 

function Tab00_tabpage8_btn_16_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_org_his.deleteRow(ds_org_his.rowposition); // 해당Row 삭제.
}
 

function Tab00_tabpage10_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_GridInsert(Tab00.tabpage10.exGrid00,ds_jisa_suhis);
}

function Tab00_tabpage10_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col==1){	// 11번째...col

		fnc_grd_btn_click(ds_jisa_suhis);
  }  
}

function Tab00_tabpage10_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	//if(ds_approve.rowcount == 0) return;
    
    if(!comValid.isValidGridValue(Tab00.tabpage10.exGrid00)) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_jisa_suhis))
    {
        comSys.showMsg("I0010","I");        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    { 
		
		fsp_clear(); 
		fsp_addSave(
			  "10.metlife/insaorg:OrgCmpPgm_suhis_i"	// insert
			, "10.metlife/insaorg:OrgCmpPgm_suhis_i"	// update
			, "insaorg:OrgCmpPgm_suhis_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_jisa_suhis:U"	// inDs
			,""// outDs
			,""		// args 
			,"fn_afterSave_suhis"
			,false
		);
	}
}

function Tab00_tabpage10_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_jisa_suhis.deleteRow(ds_jisa_suhis.rowposition);
}


function ds_tree_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	
}

function div_detail00_btn_00_onclick(obj:Button,  e:ClickEventInfo)
{
	  var oArgs = {pv_sCdDept:fv_sCdDept};    
      var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p012", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
        ds_dept_mst.setColumn(0,"모점포코드",rtn[0]);
        ds_dept_mst.setColumn(0,"도입점포명",rtn[1]);
       // div_detail01.Edit03.value = rtn[1];
    } 
}

function div_detail01_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_detail01.edt_boardId03.value="";
	div_detail01.Edit05.value="";
}

function Tab00_tabpage2_btn_tab5_save_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_tab1();
}

function fn_save_tab1()
{
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_jisacode)) {
		comSys.showMsg("I0010", "I");
        return;
    } 
	
	var sDeptLevel = ds_dept_mst.getColumn(ds_dept_mst.rowposition,"점포레벨");
	trace(sDeptLevel);
	
	if (sDeptLevel != '4'){
	    alert("      지점에서만 지점코드 관리가 가능합니다.!!");
	    return;
	}
	
	        fsp_clear();
			fsp_addSave(
				  "10.metlife/insaorg:OrgCmpPgm_jisacode_iu"   	// insert
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_iu"	    // update
				, "10.metlife/insaorg:OrgCmpPgm_jisacode_d" 	    // delete
				, ""									// flag column 명
				, ""									// key sql id
				, 0										// key 증가 값
				, "" 
				, 0 
				, "N"									// 실행타입 //프로시저는 N:normal
			);
			// 서버 호출 		
			fsp_callService(
				""
				,""
				,"ds_input=ds_jisacode:U"			// inDs
				,""									// outDs
				,"MOD=i"							// args 
				,"fn_afterSaveJisacode"
				,false
			);
			 
}
function Tab00_tabpage2_btn_tab1_excel_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" [지사코드 자료] 엑셀로 Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(Tab00.tabpage2.exGrid00, "","Sheet1",false);   
   }
}

function Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var objDs = objects[obj.binddataset];
	

	var sCdDept = objDs.getColumn(e.row, "점포코드");  // GET 조직코드 
	var sLvl  = objDs.getColumn(e.row, "lvl");  // 레벨...
	if(e.clickitem != "treebutton")
    {
        if(obj.isTreeLeafRow(e.row))
        {
			//var noEmp = ds_tree.getColumn(e.row, "사원코드");  // GET 사원코드 

			//if (!Base.isEmpty(noEmp))
			//{ 
				
			//}
		}
		else
		{
		    
		    var nTreeRow = obj.getTreeRow(e.row);		    
		    var bStatus = (obj.getTreeStatus(nTreeRow)) ? false : true;
	        obj.setTreeStatus(nTreeRow,bStatus);
	        
// 	        div_detail00.edt_cdProgram.value = sCdDept;
// 			fn_GetOrgDept(sCdDept);
// 			fn_GetOrgTab(sCdDept,sLvl); 
// 			fn_BankList(sCdDept);
				
		}
		
		div_detail00.edt_cdProgram.value = sCdDept;
		
		//fn_GetOrgDept(sCdDept);
		
		fn_getDetail(sCdDept,sLvl);
		
		//fn_GetOrgTab(sCdDept,sLvl);
		//fn_GetJisaCode(sCdDept);
		//fn_BankList(sCdDept);
		//fn_LeaseList(sCdDept);
		//fn_MCareerList(sCdDept);
		//fn_OContractList(sCdDept);
		//fn_InspectList(sCdDept);
		//fn_HistoryList(sCdDept);
	}
	
	//trace(ds_dept_mst.saveXML());
}

// 탭페이지 처리
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var tpg = obj.components[e.postindex].name;
	
	if(tpg == "tabpage6" || tpg == "tabpage7" || tpg == "tabpage10"){
        return false;
	}
}
