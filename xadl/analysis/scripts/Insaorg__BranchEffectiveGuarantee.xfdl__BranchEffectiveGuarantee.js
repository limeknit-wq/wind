// /********************************************************************************
//  * Name			: BranchEffectiveGuarantee.xfdl
//  * Title			: 점포입보(담보물)관리
//  * Desc			: 점포입보(담보물)관리
//  * 작성자		: 
//  * 작성일		: 2016.06.14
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
    
	//공통코드 설정
	var param = [
	
	          {code:"IS68", dsName:"ds_IS68", selecttype:"A",targetObj:div_search.cbo_cdType, bindcolumn:"유효담보코드", edit: "false"}
	          ,{code:"IS68", dsName:"ds_IS68a", targetObj:exGrid00, bindcolumn:"유효담보코드", edit: "false"}
	          ,{code:"IS173", dsName:"ds_IS173", selecttype:"A",targetObj:div_search.cbo_cdType01, edit: "false"}
	          ,{code:"IS173", dsName:"ds_IS173a", targetObj:exGrid00, bindcolumn:"담보종류여부",edit: "false"}
	          ,{code:"IS158", dsName:"ds_IS158", selecttype:"A",targetObj:div_search.cbo_cdType02, bindcolumn:"담보목적", edit: "false"}
	          ,{code:"IS158", dsName:"ds_IS158a", targetObj:exGrid00, bindcolumn:"담보목적", edit: "false"}
	          ,{code:"IS10", dsName:"ds_IS10", targetObj:exGrid00, bindcolumn:"직책", edit: "false"} 
	          ,{code:"IS114", dsName:"ds_IS114", targetObj:exGrid00, bindcolumn:"담보물소유자", edit: "false"}
	          ,{code:"IS115", dsName:"ds_IS115", targetObj:exGrid00, bindcolumn:"담보유형", edit: "false"}
	         //,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:div_search.cbo_cdType,bindcolumn:"보험사코드",edit:"false"}  
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	fn_searchDept();
	
	//ds_list.keystring = "G:지점";		//,S:M01_MANAGE
	
	ds_IS10.filterstr = "CD_CODE == 'C00' || CD_CODE == 'E00'";
	
	ds_IS173.updateSortGroup("S:+NO_SORT");
	ds_IS173a.updateSortGroup("S:+NO_SORT");

	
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
	if (Base.isEmpty(sDeptCd)) sDeptCd = ''; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	
	var sCDQUARANTEE = div_search.cbo_cdType.value;
	var sYNEXPIRE = div_search.cbo_cdType01.value;
	var sQRTPURPOSE = div_search.cbo_cdType02.value;
	

	if (new String(sCDQUARANTEE).valueOf() == "undefined") sCDQUARANTEE = '';
	if (new String(sYNEXPIRE).valueOf() == "undefined") sYNEXPIRE = '';
	if (new String(sQRTPURPOSE).valueOf() == "undefined") sQRTPURPOSE = '';
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "유효담보코드", sCDQUARANTEE);
	ds_input.setColumn(0, "담보종료여부", sYNEXPIRE);
	ds_input.setColumn(0, "담보목적", sQRTPURPOSE);

	
	//trace('점포코드='+sDeptCd);
	
	//trace(ds_input.saveXML());

	fsp_clear();
	fsp_addSearch("insaorg:BranchEffectiveGuarantee_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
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
	ds_list.setColumn(ds_list.rowcount-1,"담보액",0);
	ds_list.setColumn(ds_list.rowcount-1,"거래금액",0);
	ds_list.setColumn(ds_list.rowcount-1,"매매금액",0);
	ds_list.setColumn(ds_list.rowcount-1,"담보순위",0);
	ds_list.setColumn(ds_list.rowcount-1,"선순위설정금액",0);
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
 * 행복사
 */
function btn_add00_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.insertRow(exGrid00.currentrow+1)
	ds_list.copyRow(exGrid00.currentrow,ds_list,exGrid00.currentrow-1) 
	ds_list.setColumn(exGrid00.currentrow, "일련번호", "")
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
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
	if(comSys.showMsg("C0001","Q"))
	{	
		//trace(ds_list.saveXML());
		
		fsp_clear();
		fsp_addSave(
			"insaorg:BranchEffectiveGuarantee_iu"		// insert
			, "insaorg:BranchEffectiveGuarantee_iu"		// update
			, "insaorg:BranchEffectiveGuarantee_d"		// delete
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
}


function fn_searchDept()
{
	fsp_clear();
	fsp_addSearch("insaorg:BranchEffectiveGuarantee_dept", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_dept=ds_output"	// outDs
		,"점포레벨=2"	// args 
		,"fn_afterSearchDept"
		,true
		);
		
	fsp_clear();
	fsp_addSearch("insaorg:BranchEffectiveGuarantee_dept", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""    // inDs
		,"ds_dept1=ds_output"	// outDs
		,"점포레벨=5"	// args 
		,"fn_afterSearchDept1"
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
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

function fn_afterSearchDept1(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["조회"]);   
        trace("Dept ErrorMsg="+ErrorMsg);
    }
}

/**
 * 저장 콜백
 */
 
 function fn_afterSave(ErrorCode, ErrorMsg)
 {
	//trace(ds_list.saveXML());
	
	//trace("ErrorCode="+ErrorCode+" ErrorMsg="+ErrorMsg);
	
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
      sDeptCd = '0000000001';  /// 회사전체...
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
	var bSucc;
	var nToggle = ds_list.getColumn(e.row,"체크");
	
	if(nToggle == "0"){
		ds_list.setColumn(e.row, "폰트", "Gulim,9");
		ds_list.setColumn(e.row, "색상", "black");
	} else {
		ds_list.setColumn(e.row, "폰트", "Gulim,9,bold");
		ds_list.setColumn(e.row, "색상", "blue");
	}
}

function fn_customListCheck(nRowNo, nCheckGubun)
{
	var bSucc;
	ds_list.setColumn(nRowNo,"체크", nCheckGubun);
	
	if(nCheckGubun == "0"){
		ds_list.setColumn(nRowNo, "폰트", "Gulim,9");
		ds_list.setColumn(nRowNo, "색상", "black");
	} else {
		ds_list.setColumn(nRowNo, "폰트", "Gulim,9,bold");
		ds_list.setColumn(nRowNo, "색상", "blue");
	}
}

function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	var nCheckGubun = obj.getCellProperty("head", e.cell, "text").replace("bind:", "").replace("expr:", "");
	if(nCheckGubun == "0"){
		nCheckGubun = "1";
	} else {
		nCheckGubun = "0";
	}
	if (e.cell == 0) {
		var nRowCount = ds_list.getRowCount();
		var i;
		for(i = 0; i < nRowCount; i++){
			fn_customListCheck(i, nCheckGubun);
		}
	}
}