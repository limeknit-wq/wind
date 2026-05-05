// /********************************************************************************
//  * Name			: BranchHaveOfficeMachineMgt.xfdl
//  * Title			: 전산기기 보유등록
//  * Desc			: 전산기기 보유등록
//  * 작성자		: 
//  * 작성일		: 2016.06.01
//  * 변경사항	:  
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = '0000000001'; // 회사전체..코드
 
var fv_sDate;

  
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

	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
    
// 	//공통코드 설정
// 	var param = [
// 	
// 	          {code:"IS21", dsName:"ds_IS133", selecttype:"B",targetObj:exGrid00, bindcolumn:"점포구분", edit: "false"} // 점포구분 	         
// 	         ,{code:"IS65", dsName:"ds_IS65",  targetObj:exGrid00, bindcolumn:"지사등급", edit: "false"} // 점포평가기준
// 	         ,{code:"IS140", dsName:"ds_IS140",  selecttype:"A",targetObj:div_search.cbo_cdType01, bindcolumn:"NM_CODE", edit: "false"} // 점포평가기준
// 	         //,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:div_search.cbo_cdType,bindcolumn:"보험사코드",edit:"false"}  
// 	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부
// 
// 		];
// 		
// 	//공통코드 가져오기
// 	gfn_comCode(param);
	
	fn_searchDept();
	
	//ds_list.keystring = "G:지점";		//,S:M01_MANAGE
	
	Div00.cp_multiFileUpDown00.fn_init();
	Div00.cp_multiFileUpDown00.grd_fileGrid.nodatatext = '';
	//Div00.cp_multiFileUpDown00.grd_fileGrid.tooltiptext = '111';
	
	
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
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sAddress   = div_search.edt_address.value; 
	
	if (Base.isEmpty(sAddress)) sAddress = '';
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "주소", sAddress);

	
	//trace('점포코드='+sDeptCd+' 보험사코드='+sISR+' 전산기기코드='+sHW);
	
	//trace(ds_input.saveXML());

	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_inspect_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs
		,"MOD=OrgCmpPgm_CheckDept"						// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 행추가
 */
function fn_new()
{

	var nRow = ds_list.addRow();
	ds_list.setColumn(ds_list.rowcount-1,"등록사원코드",gv_userId);
	ds_file.clearData();
	
	//trace(ds_list.saveXML());
}


/**
 * 행삭제
 */
function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.deleteRow(exGrid00.currentrow);
}


 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}


/**
 * 저장 호출
 */
function fn_save()
{

	if(!comSys.isDsUpdateChk(ds_list) && !comSys.isDsUpdateChk(ds_file))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    if(comSys.showMsg("C0001","Q"))
    {
		//trace(ds_list.saveXML());
		
		if(comSys.isDsUpdateChk(ds_list))
		{
			fsp_clear();
			fsp_addSave(
				"insaorg:OrgCmpPgm_inspect_iu"				// insert
				, "insaorg:OrgCmpPgm_inspect_iu"			// update
				, "insaorg:OrgCmpPgm_inspect_d"				// delete
				, ""										// flag column 명
				, ""										// key sql id
				, 0											// key 증가 값
				, "" 
				, 0 
				, "N"										// 실행타입
			);
					
			// 서버 호출 
			fsp_callService(
				""
				,""
				,"ds_input=ds_list:U"						// inDs
				,""											// outDs
				,""											// args 
				,"fn_afterSave"
				,false
				,false
				,true
				,""
			);
		}
		
		if(comSys.isDsUpdateChk(ds_file))
		{
			fv_sCdDept = ds_list.getColumn(ds_list.rowposition, "점포코드");
			
			if (fv_sCdDept == '' || new String(fv_sCdDept).valueOf() == "undefined") return;
			
			fsp_clear();
			fsp_addSave(
				"insaorg:OrgCmpPgm_inspect_file_i"	// insert
				, "insaorg:OrgCmpPgm_inspect_file_i"	// update
				, "insaorg:OrgCmpPgm_inspect_file_d"	// delete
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
				,"ds_input=ds_file:U"	// inDs
				,""						// outDs
				,"점포코드="+fv_sCdDept+" 등록사원코드="+gv_userId				// args 
				,"fn_afterSaveFile"
				,false
			);
		}
	}	
}


function fn_searchDept()
{
	fsp_clear();
	fsp_addSearch("insaorg:BranchHaveOfficeMachineMgt_dpt", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_dept=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchDept"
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
	if (ds_list.getRowCount() == 0)
	{
		comSys.showMsg("I0011","I",["결과"]);
		return;
	}
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	ds_list.rowposition = 0;
	
	//trace(ds_list.saveXML());
}

function fn_afterSearchDept(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Dept ErrorMsg="+ErrorMsg);
    }
}

function fn_afterSearchFile(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("File ErrorMsg="+ErrorMsg);
    }
}

/**
 * 저장 콜백
 */
 
 function fn_afterSave(ErrorCode, ErrorMsg)
 {
	//trace(ds_list.saveXML());
	
 	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("Save ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I",["저장"]);
    }

 }
 
 function fn_afterSaveFile(ErrorCode, ErrorMsg)
 {
  	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("Save File ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I",["저장"]);
    }
 }
 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
		//trace("aData["+i+"].code="+aData[i].code);
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 

  
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}


function div_search_onkeydown(obj:Combo, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
}

function div_search_onkeydown1(obj:Edit, e:KeyEventInfo)
{
	if (e.keycode == '13'){
	      fn_search();
	   }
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

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//trace(e.row);
	
	if(e.row > -1)
	{
		//trace("Selected row="+e.row);
		
		var tRow = ds_list.getRowType(ds_list.rowposition);
		
		if(e.col==4 && tRow == 2)
		{
			fn_searchDept1();
		}
		else if(e.col==8 && tRow == 2)
		{
			fn_searchAddress();
		}
	}
}

function fn_searchDept1()
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::OrgList_p01.xfdl", "OrgList_p01", oArgs);

	if(!Base.isEmpty(rtn)) {
		ds_list.setColumn(ds_list.rowposition, "점포코드", rtn[0]);
	}
}

function fn_searchAddress()
{
	var oArgs = {};   
    var rtn = comSys.openPopup("com::comAddrPopup.xfdl", "popup1", oArgs);
    
    if(!Base.isEmpty(rtn))
    {
		ds_list.setColumn(ds_list.rowposition, "우편번호", rtn.zipNo);
		ds_list.setColumn(ds_list.rowposition, "주소", rtn.roadFullAddr);

    }
}

// 파일첨부
function btn_addFile_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.cp_multiFileUpDown00.fileInfoSet();
}

// 파일삭제
function btn_delFile_onclick(obj:Button,  e:ClickEventInfo) {
	Div00.cp_multiFileUpDown00.fileDelete("D");
}

// 다운로드
function btn_downFile_onclick(obj:Button,  e:ClickEventInfo) {
	Div00.cp_multiFileUpDown00.fileDownload("OrgCmpPgm_CheckDept");
}

function exGrid00_onselectchanged(obj:Grid, e:GridSelectEventInfo)
{
	if(e.row > -1)
	{
	
		var theDept  = ds_list.getColumn(e.row, "점포코드");
			
		//trace("theDept="+theDept);

		if (theDept == '' || new String(theDept).valueOf() == "undefined")
		{
			ds_file.clearData();
			return;
		}
			
		ds_input.setColumn(0, "점포코드", theDept);

		//trace(ds_input.saveXML());
			
		fsp_clear();
		fsp_addSearch("insaorg:OrgCmpPgm_inspect_file_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_file=ds_output"	// outDs
			,"MOD=s"	// args 
			,"fn_afterSearchFile"
			,true
			);
	}
}
