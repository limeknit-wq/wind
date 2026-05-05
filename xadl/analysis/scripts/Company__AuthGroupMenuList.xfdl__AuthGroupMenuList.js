/********************************************************************************
 * Name			: AuthGroupMenuList.xfdl
 * Title		: 권한그룹별메뉴관리
 * Desc			: 권한그룹별메뉴관리
 * 작성자		: 양경호
 * 작성일		: 2016.1.7
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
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
	         {code:"SY13", dsName:"ds_sy13",targetObj:grd_list,bindcolumn:"CD_PROGRAMGBN"} 
			//,{code:"SY00", dsName:"ds_authority"}
		];
	
	
	// 권한콤보셋팅
	fnc_getComboData();	
	//공통코드 가져오기
	gfn_comCode(param);	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
    sta_gridListCnt1.text = comSys.getGridRowCntText(ds_authority);
    //fn_search();
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search()
{
    var cdAuthGrop = ds_authority.getColumn(ds_authority.rowposition,"권한코드");//
    
	fsp_clear();
	fsp_addSearch("company:AuthGroupMenuList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list=ds_output"	// outDs
		,"GBN=s CD_AUTHGROP="+cdAuthGrop	// args 
		,"fn_afterSearch"
		,true
	);    
}


/**
 * 수정 호출
 */
function fn_edit()
{
   alert("수정");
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
        var cdAuthGrop = ds_authority.getColumn(ds_authority.rowposition,"권한코드");
		fsp_clear();
		fsp_addMulti("company:AuthGroupMenuList_01_iu", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""// outDs
			,"CD_AUTHORITY="+cdAuthGrop+" REG_NOEMP="+gv_userId		// args 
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
   
if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 

    var cdAuthGrop = ds_authority.getColumn(ds_authority.rowposition,"권한코드");
	fsp_clear();
	fsp_addSearch("company:AuthGroupMenuList_01_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_list_excel=ds_output"	// outDs
		,"GBN=x CD_AUTHGROP="+cdAuthGrop	// args 
		,"fn_afterSearchExcel"
		,true
	);    
	
    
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

/**
 * 그룹권한 복사 저장 호출
 */
function fn_save_copyAuth(GBN)
{ 
   var CopyAuth;
   
   if(GBN=='C'){
    if(Base.isEmpty(Combo01.value)) return; 
    if(Base.isEmpty(Combo02.value)) return; 
    CopyAuth = Combo01.value;  // 복사할 권한
    var PasteAuth = Combo02.value; // 복사될 권한          
   }
   else {  // 권한삭제..D
    if(Base.isEmpty(Combo03.value)) return;
    CopyAuth = Combo03.value;  // 삭제할 권한
   }
   
    if(comSys.showMsg("C0001","Q"))
    {                 
        ds_input.addRow();
        ds_input.setColumn(0,"GBN",GBN);
        ds_input.setColumn(0,"COPY_AUTH",CopyAuth);
        ds_input.setColumn(0,"PASTE_AUTH",PasteAuth);
        
		fsp_clear();
		fsp_addMulti("company:AuthGroupMenuList_CopyAuth", "", 0, "", "B");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,""// outDs
			,""  //"COPY_AUTH="+CopyAuth+" PASTE_AUTH="+PasteAuth		// args 
			,"fn_afterAuthSave"
			,false
		);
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
	
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_authority);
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
function fn_afterSearchExcel(ErrorCode, ErrorMsg) 
{
    comSys.exportExcel2(exGrid00, "","Sheet1",false);   
}
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    trace("ErrorCode ==>"+ErrorCode);
    if(ErrorCode < 0)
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
function fn_aftergetCombo(){
 
  ds_auth_copy.copyData(ds_authority);
  ds_auth_paste.copyData(ds_authority);
  ds_auth_del.copyData(ds_authority);
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 권한, 조직권한 가져오기.
function fnc_getComboData(){
    
    var gbn = comSys.transNullToEmpty(Combo00.value);
    
    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false); 
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_authority=ds_output"	// 권한 콤보 
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2 회사구분="+gbn	// args  
					,"fn_aftergetCombo" //---- 콜백
					,true);
						
     
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function ds_authority_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_search();
}

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value=='0'){
	   grd_list2.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_list2.treeinitstatus= "collapse,all";
	   grd_list2.setTreeStatus(0,true);
	}
}

function Radio00_canitemchange(obj:Radio, e:ItemChangeEventInfo)
{
   if(obj.value=='0'){
	   grd_list2.treeinitstatus= "expand,all"; 
	} // 접기
	else {
	   grd_list2.treeinitstatus= "collapse,all";
	   grd_list2.setTreeStatus(0,true);
	}
}

function ds_orgAuth_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_orgAuth.insertRow(0)
	ds_orgAuth.setColumn(0,"조직권한","::조직권한선택::");	
    ds_orgAuth.setColumn(0,"권한분류","");
    Combo00.index=0;
	
}

function Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{

  //trace("obj.value==>"+obj.value);
  
	// ds_authority.filterstr= "회사구분 == '공용' "; //+comSys.transNullToEmpty(obj.value);
	
	//ds_authority.filter("회사구분=='공용'");//+obj.value;
	ds_authority.clearData();
	
	fnc_getComboData(); 
	
}

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{

    var nstate = ds_list.getColumn(e.row,"YN_USE");
	var nlevel = ds_list.getColumn(e.row,"NO_LEVEL");
	var nRowCnt = ds_list.rowcount;
	var nlevelDown;
			 
	    if(grd_list2.isTreeLeafRow(e.row, true) == true){
		
		    if((ds_list.getColumn(e.row,e.columnid)) == 1){ 
		        
		      if(e.columnid=="YN_USE"){
		        ds_list.setColumn(e.row,"BTN_VIEW",nstate);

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
			 
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_copyAuth('C');
}

function Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_copyAuth('D');
}
