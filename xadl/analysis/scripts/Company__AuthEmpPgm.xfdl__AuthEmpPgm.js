/********************************************************************************
 * Name			: EmpAuthPgm.xfdl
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
 var fv_deptCode  = '0000000000'; // 회사전체..코드
 var fv_copy_uID;
 var fv_paste_uID;
 var fv_del_uID;
 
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
// 	
	//공통코드 설정
	var param = [
	        // {code:"IS10", dsName:"ds_cdAuthority",selecttype:"A",targetObj:div_search.cbo_cdAuthority} 
	        //,{code:"IS10", dsName:"ds_cdAuthority",selecttype:"A",targetObj:grd_list,bindcolumn:"CD_AUTHORITY",edit:"false"} 
	        {code:"IS10", dsName:"ds_cdJobres",selecttype:"S",targetObj:div_search.cbo_cdJobres} 
	        ,{code:"IS10", dsName:"ds_cdJobres",selecttype:"S",targetObj:grd_list,bindcolumn:"CD_JOBRES",edit:"false"} 
		];
	
	// 권한명 가져오기..
	fnc_getComboAuth();
		
	//공통코드 가져오기
	gfn_comCode(param);	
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
    ds_list.clearData(); 
    
    var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
    if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
    
    var noEmp = div_search.edt_noEmp.value;
    var nmEmp = div_search.edt_nmKorname.value;
    var sCD_JOBRES    = div_search.cbo_cdAuthority.value;
    var sCD_AUTHORITY = div_search.cbo_cdJobres.value;    
    var sYN_RETIRE    = div_search.chk_ynRetire.value;     
    if(Base.isEmpty(sYN_RETIRE)) sYN_RETIRE='F';
     
    ds_input.setColumn(0, "CD_DEPT", sCd_Dept);
    ds_input.setColumn(0, "NO_EMP", noEmp);
    ds_input.setColumn(0, "NM_KORNAME",   nmEmp);
    ds_input.setColumn(0, "CD_JOBRES",    sCD_JOBRES);
    ds_input.setColumn(0, "CD_AUTHORITY", sCD_AUTHORITY);
    ds_input.setColumn(0, "YN_RETIRE",    sYN_RETIRE);
    
	fsp_clear();
	fsp_addSearch("company:EmpAuthPgm_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs22 
		,"ds_userList=ds_output"	// outDs
		,""
		,"fn_afterSearch"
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
   alert("신규");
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
    if(ds_list.rowcount == 0) return;
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
        
    if(comSys.showMsg("C0001","Q"))
    {
        var sNoEmp = ds_userList.getColumn(ds_userList.rowposition,"NO_EMP");
		fsp_clear();
		fsp_addMulti("company:EmpAuthPgm_02_iu", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""// outDs
			,"NO_EMP="+sNoEmp		// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 출력 호출
 */
function fn_print()
{
   alert("출력");
}

/**
 * 엑셀 호출
 */
function fn_excel()
{
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.ExportMultSheet("사용자별메뉴관리", "grd_list::사용자정보::사용자정보,grd_list2::메뉴::메뉴",0); 
	}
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
	
	//trace(ds_list.saveXML());
	//comSys.showMsg("I0003","I",[ds_list.rowcount]);
	
	 sta_gridListCnt1.text = comSys.getGridRowCntText(ds_userList);
	 
	 
}

function fn_afterSearchMnu(ErrorCode, ErrorMsg)
{

    sta_gridListCnt2.text = comSys.getGridRowCntText(ds_list);
    
    fsp_clear();
	fsp_addSearch("company:MenuMasterE_02_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_mnMaster=ds_output"	// outDs
		,"ynUse=1"
		,""
		,false
	);  
}
/**
 * 저장 콜백
 */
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

// 그룹권한 복사 후처리.
function fn_afterAuthSave(ErrorCode, ErrorMsg) 
{ 
    if(ErrorCode < 0)
    {
        comSys.showMsg("E0002","W",["저장"]);
    }
    else
    {
        comSys.showMsg("I0004","I");
        
    }
}
function fn_ogranEvent()
{
   var aData = div_search.exOrg_dept.getData();
   
   //ds_input.setColumn(0,"CD_DEPT01",aData[0].code);
   //ds_input.setColumn(0,"CD_DEPT02",aData[1].code);
   //ds_input.setColumn(0,"CD_DEPT03",aData[2].code);
   //ds_input.setColumn(0,"CD_DEPT04",aData[3].code);
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 권한, 조직권한 가져오기.
function fnc_getComboAuth(){
    
   
    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	//fsp_addSearch("insaorg:AuthChange_02_s", false); 
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_authority=ds_output"	// 권한 콤보 
					// +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1"	// args  
					,"fn_afterSearch" //---- 콜백
					,true);
						
     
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

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/




function ds_authority_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	//fn_search();
}

function ds_userList_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	cbo_cdAuthority.index = 0;
	fn_searchMnu();
}
 

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='1'){
	   grd_list2.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_list2.treeinitstatus= "collapse,all";
	   grd_list2.setTreeStatus(0,true);
	}
}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{  
     
    var nstate = ds_list.getColumn(e.row,"YN_USE");
	var nlevel = ds_list.getColumn(e.row,"NO_LEVEL");
	var nRowCnt = ds_list.rowcount;
	var nlevelDown;
			 
	    if(grd_list2.isTreeLeafRow(e.row, true) == true )
		//if(grd_list2.isTreeRootRow(e.row, true) == false)
		{
		    if((ds_list.getColumn(e.row,e.columnid)) == 1){ // 사용으로 선택시...
		        
		      if(e.columnid=="YN_USE"){  // 사용여부 체크시.... 기본적으로 메인메뉴에 셋팅된대로 처리해준다...
				if(Base.isEmpty(cbo_cdAuthority.value))
				{
					var fRow = ds_mnMaster.findRow("CD_PROGRAM",ds_list.getColumn(e.row,"CD_PROGRAM"));
					ds_list.setColumn(e.row,"BTN_VIEW",  ds_mnMaster.getColumn(fRow,"BTN_VIEW"));
					ds_list.setColumn(e.row,"BTN_NEW",   ds_mnMaster.getColumn(fRow,"BTN_NEW"));
					ds_list.setColumn(e.row,"BTN_DEL",   ds_mnMaster.getColumn(fRow,"BTN_DEL"));
					ds_list.setColumn(e.row,"BTN_SAVE",  ds_mnMaster.getColumn(fRow,"BTN_SAVE"));
					ds_list.setColumn(e.row,"BTN_PRT",   ds_mnMaster.getColumn(fRow,"BTN_PRT"));
					ds_list.setColumn(e.row,"BTN_EXCEL", ds_mnMaster.getColumn(fRow,"BTN_EXCEL"));
					
					ds_list.setColumn(e.row,"BTN_YN_01", ds_mnMaster.getColumn(fRow,"BTN_YN_01"));
					ds_list.setColumn(e.row,"BTN_YN_02", ds_mnMaster.getColumn(fRow,"BTN_YN_02"));
					ds_list.setColumn(e.row,"BTN_YN_03", ds_mnMaster.getColumn(fRow,"BTN_YN_03"));
					ds_list.setColumn(e.row,"BTN_YN_04", ds_mnMaster.getColumn(fRow,"BTN_YN_04"));
					ds_list.setColumn(e.row,"BTN_YN_05", ds_mnMaster.getColumn(fRow,"BTN_YN_05"));
					ds_list.setColumn(e.row,"BTN_YN_06", ds_mnMaster.getColumn(fRow,"BTN_YN_06"));
					ds_list.setColumn(e.row,"BTN_YN_07", ds_mnMaster.getColumn(fRow,"BTN_YN_07"));
					ds_list.setColumn(e.row,"BTN_YN_08", ds_mnMaster.getColumn(fRow,"BTN_YN_08"));
					ds_list.setColumn(e.row,"BTN_YN_09", ds_mnMaster.getColumn(fRow,"BTN_YN_09"));
					ds_list.setColumn(e.row,"BTN_YN_10", ds_mnMaster.getColumn(fRow,"BTN_YN_10"));
					ds_list.setColumn(e.row,"BTN_YN_11", ds_mnMaster.getColumn(fRow,"BTN_YN_11"));
					ds_list.setColumn(e.row,"BTN_YN_12", ds_mnMaster.getColumn(fRow,"BTN_YN_12"));
					ds_list.setColumn(e.row,"BTN_YN_13", ds_mnMaster.getColumn(fRow,"BTN_YN_13"));
					ds_list.setColumn(e.row,"BTN_YN_14", ds_mnMaster.getColumn(fRow,"BTN_YN_14"));
					ds_list.setColumn(e.row,"BTN_YN_15", ds_mnMaster.getColumn(fRow,"BTN_YN_15"));
					ds_list.setColumn(e.row,"BTN_YN_16", ds_mnMaster.getColumn(fRow,"BTN_YN_16"));
					ds_list.setColumn(e.row,"BTN_YN_17", ds_mnMaster.getColumn(fRow,"BTN_YN_17"));
					ds_list.setColumn(e.row,"BTN_YN_18", ds_mnMaster.getColumn(fRow,"BTN_YN_18"));
					ds_list.setColumn(e.row,"BTN_YN_19", ds_mnMaster.getColumn(fRow,"BTN_YN_19"));
					ds_list.setColumn(e.row,"BTN_YN_20", ds_mnMaster.getColumn(fRow,"BTN_YN_20")); 
																					 
					var startRow = e.row -1;
					for(var i=startRow;i>=0;i--)  // 선택시, 상위자동으로 체크되게...
					{
							if(ds_list.getColumn(i,"NO_LEVEL")!=nlevel && nlevel>ds_list.getColumn(i,"NO_LEVEL") ){
								ds_list.setColumn(i,"YN_USE",nstate);
								//ds_list.setColumn(i,"BTN_VIEW",nstate);
								nlevel = ds_list.getColumn(i,"NO_LEVEL");
							}
					}	
							  
							  
				 }// end of if(Base.isEmpty(cbo_cdAuthority.valu))
				 else
				 {
					var fRow = ds_copy.findRow("CD_PROGRAM",ds_list.getColumn(e.row,"CD_PROGRAM"));
					ds_list.setColumn(e.row,"BTN_VIEW",  ds_copy.getColumn(fRow,"BTN_VIEW"));
					ds_list.setColumn(e.row,"BTN_NEW",   ds_copy.getColumn(fRow,"BTN_NEW"));
					ds_list.setColumn(e.row,"BTN_DEL",   ds_copy.getColumn(fRow,"BTN_DEL"));
					ds_list.setColumn(e.row,"BTN_SAVE",  ds_copy.getColumn(fRow,"BTN_SAVE"));
					ds_list.setColumn(e.row,"BTN_PRT",   ds_copy.getColumn(fRow,"BTN_PRT"));
					ds_list.setColumn(e.row,"BTN_EXCEL", ds_copy.getColumn(fRow,"BTN_EXCEL"));
					
					ds_list.setColumn(e.row,"BTN_YN_01", ds_copy.getColumn(fRow,"BTN_YN_01"));
					ds_list.setColumn(e.row,"BTN_YN_02", ds_copy.getColumn(fRow,"BTN_YN_02"));
					ds_list.setColumn(e.row,"BTN_YN_03", ds_copy.getColumn(fRow,"BTN_YN_03"));
					ds_list.setColumn(e.row,"BTN_YN_04", ds_copy.getColumn(fRow,"BTN_YN_04"));
					ds_list.setColumn(e.row,"BTN_YN_05", ds_copy.getColumn(fRow,"BTN_YN_05"));
					ds_list.setColumn(e.row,"BTN_YN_06", ds_copy.getColumn(fRow,"BTN_YN_06"));
					ds_list.setColumn(e.row,"BTN_YN_07", ds_copy.getColumn(fRow,"BTN_YN_07"));
					ds_list.setColumn(e.row,"BTN_YN_08", ds_copy.getColumn(fRow,"BTN_YN_08"));
					ds_list.setColumn(e.row,"BTN_YN_09", ds_copy.getColumn(fRow,"BTN_YN_09"));
					ds_list.setColumn(e.row,"BTN_YN_10", ds_copy.getColumn(fRow,"BTN_YN_10"));
					ds_list.setColumn(e.row,"BTN_YN_11", ds_copy.getColumn(fRow,"BTN_YN_11"));
					ds_list.setColumn(e.row,"BTN_YN_12", ds_copy.getColumn(fRow,"BTN_YN_12"));
					ds_list.setColumn(e.row,"BTN_YN_13", ds_copy.getColumn(fRow,"BTN_YN_13"));
					ds_list.setColumn(e.row,"BTN_YN_14", ds_copy.getColumn(fRow,"BTN_YN_14"));
					ds_list.setColumn(e.row,"BTN_YN_15", ds_copy.getColumn(fRow,"BTN_YN_15"));
					ds_list.setColumn(e.row,"BTN_YN_16", ds_copy.getColumn(fRow,"BTN_YN_16"));
					ds_list.setColumn(e.row,"BTN_YN_17", ds_copy.getColumn(fRow,"BTN_YN_17"));
					ds_list.setColumn(e.row,"BTN_YN_18", ds_copy.getColumn(fRow,"BTN_YN_18"));
					ds_list.setColumn(e.row,"BTN_YN_19", ds_copy.getColumn(fRow,"BTN_YN_19"));
					ds_list.setColumn(e.row,"BTN_YN_20", ds_copy.getColumn(fRow,"BTN_YN_20")); 
			   
			        var startRow = e.row -1;
					for(var i=startRow;i>=0;i--)  // 선택시, 상위자동으로 체크되게...
					{
							if(ds_list.getColumn(i,"NO_LEVEL")!=nlevel && nlevel>ds_list.getColumn(i,"NO_LEVEL") ){
								ds_list.setColumn(i,"YN_USE",nstate);
								//ds_list.setColumn(i,"BTN_VIEW",nstate);
								nlevel = ds_list.getColumn(i,"NO_LEVEL");
							}
					}			  
				 }
			   } 
			} // ~ end of 사용
			
			else {	
		    //  ds_list.setColumn(e.row,"BTN_VIEW",nstate);	
		    	      
		      if(e.columnid=="YN_USE"){  // 사용여부 체크시.... 기본적으로 메인메뉴에 셋팅된대로 처리해준다...
		      
		        ds_list.setColumn(e.row,"BTN_VIEW",  "0");
		        ds_list.setColumn(e.row,"BTN_NEW",   "0");
		        ds_list.setColumn(e.row,"BTN_DEL",   "0");
		        ds_list.setColumn(e.row,"BTN_SAVE",  "0");
		        ds_list.setColumn(e.row,"BTN_PRT",   "0");
		        ds_list.setColumn(e.row,"BTN_EXCEL", "0"); 
		        ds_list.setColumn(e.row,"BTN_YN_01", "0");
		        ds_list.setColumn(e.row,"BTN_YN_02", "0");
		        ds_list.setColumn(e.row,"BTN_YN_03", "0");
		        ds_list.setColumn(e.row,"BTN_YN_04", "0");
		        ds_list.setColumn(e.row,"BTN_YN_05", "0");
		        ds_list.setColumn(e.row,"BTN_YN_06", "0");
		        ds_list.setColumn(e.row,"BTN_YN_07", "0");
		        ds_list.setColumn(e.row,"BTN_YN_08", "0");
		        ds_list.setColumn(e.row,"BTN_YN_09", "0");
		        ds_list.setColumn(e.row,"BTN_YN_10", "0");
		        ds_list.setColumn(e.row,"BTN_YN_11", "0");
		        ds_list.setColumn(e.row,"BTN_YN_12", "0");
		        ds_list.setColumn(e.row,"BTN_YN_13", "0");
		        ds_list.setColumn(e.row,"BTN_YN_14", "0");
		        ds_list.setColumn(e.row,"BTN_YN_15", "0");
		        ds_list.setColumn(e.row,"BTN_YN_16", "0");
		        ds_list.setColumn(e.row,"BTN_YN_17", "0");
		        ds_list.setColumn(e.row,"BTN_YN_18", "0");
		        ds_list.setColumn(e.row,"BTN_YN_19", "0");
		        ds_list.setColumn(e.row,"BTN_YN_20", "0");
		      }  
		  }	
		}	
		else { 
		    //밑으로체크 
		      nstate = ds_list.getColumn(e.row,e.columnid);
			for(var i=e.row+1;i<ds_list.getRowCount();i++){
				if(ds_list.getColumn(i,"NO_LEVEL")!=nlevel && nlevel<ds_list.getColumn(i,"NO_LEVEL") ){
				   ds_list.setColumn(i,e.columnid,nstate);
				   ds_list.setColumn(i,"BTN_VIEW",nstate);
			  }else{
				break;
			  }
			}
		 
		 }	
			 
			 
	/* 
	if(e.columnid == "YN_USE"){
		if(grd_list2.isTreeRootRow(e.row, true) == false)
		{
			var nstate = ds_list.getColumn(e.row,"YN_USE");
			var nlevel = ds_list.getColumn(e.row,"NO_LEVEL");
			 
		    if((ds_list.getColumn(e.row,e.columnid)) == 1){ // 선택시, 상위자동으로 체크되게...
				var startRow = e.row -1;
				for(var i=startRow;i>=0;i--)
				{
						if(ds_list.getColumn(i,"NO_LEVEL")!=nlevel && nlevel>ds_list.getColumn(i,"NO_LEVEL") ){
							ds_list.setColumn(i,"YN_USE",nstate);
							nlevel = ds_list.getColumn(i,"NO_LEVEL");
						}
				}
			}	
		}
	} */
}
  

function div_search_edt_noEmp_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var n = e.keycode; 		
	if (obj.value != "" && n == 13)	 
	{
		fn_search();
	}
}

function div_search_edt_nmKorname_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var n = e.keycode; 		
	if (obj.value != "" && n == 13)	 
	{
		fn_search();
	}
}

function ds_authority_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_authority.insertRow(0)
	ds_authority.setColumn(0,"권한명","- 전체 -");	
    ds_authority.setColumn(0,"권한코드","");
    div_search.cbo_cdAuthority.index=0;
    cbo_cdAuthority.index=0;
}
 
 //var fv_copy_uID;
 //var fv_paste_uID;
 //var fv_del_uID;
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	// 복사할 원사원코드 
	var oArgs = ""  
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_w1", oArgs);	
			if(!Base.isEmpty(rtn))
			{	fv_copy_uID ='';			
				fv_copy_uID = rtn[0];
				div_search.edt_FPnm.value = rtn[1];
				div_search.Button01.setFocus();
			} 	
}

function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	// 복사 붙여넣을 사원코드 
	var oArgs = ""  
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_w2", oArgs);	
			if(!Base.isEmpty(rtn))
			{	fv_paste_uID = '';			
				fv_paste_uID = rtn[0];
				div_search.edt_FPnm2.value = rtn[1];
				div_search.Button02.setFocus();
			} 
}

function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	// 권한 삭제할 사원코드 
	var oArgs = ""  
    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_w3", oArgs);	
			if(!Base.isEmpty(rtn))
			{	fv_del_uID = '';			
				fv_del_uID = rtn[0];
				div_search.edt_FPnm3.value = rtn[1];
				div_search.Button04.setFocus();
			} 
}
function fn_save_copyAuth(GBN)
{ 
   var CopyUID;
   
   if(GBN=='C'){
    if(Base.isEmpty(fv_copy_uID)) return; 
    if(Base.isEmpty(fv_paste_uID)) return; 
    
    CopyUID = fv_copy_uID;  // 복사할 사원권한
    //var PasteAuth = Combo02.value; // 복사될 권한          
   }
   else {  // 권한삭제..D
    if(Base.isEmpty(fv_del_uID)) return;
      CopyUID = fv_del_uID;  // 삭제할 사원권한
   }
   
    if(comSys.showMsg("C0001","Q"))
    {                 
        ds_input2.addRow();
        ds_input2.setColumn(0,"GBN",GBN);
        ds_input2.setColumn(0,"copy_uID",CopyUID);
        ds_input2.setColumn(0,"paste_uID",fv_paste_uID);
        
		fsp_clear();
		fsp_addMulti("company:EmpAuthPgm_CopyAuth", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input2"	// inDs
			,""// outDs
			,""  //"COPY_AUTH="+CopyAuth+" PASTE_AUTH="+PasteAuth		// args 
			,"fn_afterAuthSave"
			,false
		);
	}
}

function div_search_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_copyAuth('C');
}

function div_search_Button04_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_copyAuth('D');
}

//권한복사 combo값에 따라 권한 가져오기
function cbo_cdAuthority_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var cdAuthGrop = cbo_cdAuthority.value;
    
	fsp_clear();
	fsp_addSearch("company:AuthGroupMenuList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_copy=ds_output"	// outDs
		,"GBN=s CD_AUTHGROP="+cdAuthGrop	// args 
		,"fn_afterSearch"
		,true
	);   
}
