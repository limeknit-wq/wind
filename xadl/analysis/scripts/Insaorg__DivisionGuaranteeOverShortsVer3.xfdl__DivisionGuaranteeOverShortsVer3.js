// /********************************************************************************
//  * Name			: DivisionGuaranteeOverShortsVer3.xfdl
//  * Title			: 지사입보현황
//  * Desc			: 지사입보현황
//  * 작성자		: 
//  * 작성일		: 2016.06.22
//  * 변경사항		:  
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_sCdDept = "";
var fv_deptLevel = 2;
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
	
	          {code:"IS21", dsName:"ds_IS21",targetObj:cbo_hiden1, edit: false}

	         //,{code:"IS01" ,dsName:"ds_IS01",    selecttype:"S",targetObj:div_search.cbo_cdType,bindcolumn:"보험사코드",edit:"false"}  
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	fn_searchDept();
	
	//ds_list.keystring = "G:지점";		//,S:M01_MANAGE
	
	//ds_IS10.filterstr = "CD_CODE == 'C00' || CD_CODE == 'E00'";

	//trace(ds_IS21.saveXML());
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
	
	
	var sACCYYMM = div_search.cp_monthCal00.cal_Month.value;
	var sACCYYMMn = new String(sACCYYMM);
	sACCYYMMn = sACCYYMMn.substring(0,6);
	

	if (new String(sACCYYMMn).valueOf() == "undefined") sACCYYMMn = '';

	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "업적산출년월", sACCYYMMn);

	
	//trace('점포코드='+sDeptCd+' 업적산출년월='+sACCYYMMn);
	
	//trace(ds_input.saveXML());

	fsp_clear();
	fsp_addSearch("insaorg:DivisionGuaranteeOverShortsVer3_s", false);
	fsp_addSearch("insaorg:DivisionGuaranteeOverShortsVer3_s1", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"
			+" ds_result=ds_output1"// outDs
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
			""												// insert
			, "insaorg:DivisionGuaranteeOverShortsVer3_u"	// update
			, "insaorg:DivisionGuaranteeOverShortsVer3_d"	// delete
			, ""											// flag column 명
			, ""											// key sql id
			, 0												// key 증가 값
			, "" 
			, 0 
			, "N"											// 실행타입
		);
				
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"							// inDs
			,""												// outDs
			,"등록사원코드="+gv_userId					// args 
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
	//sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	//trace(ds_list.saveXML());
	
	var strDate = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y-%m");
	
	//exGrid00.setCellProperty( "Head", 11, "text", "입보금 산출내역("+strDate+")");
	
	var sOneCheck = div_search.CheckBox00.isChecked();
	var sTwoCheck = div_search.CheckBox01.isChecked();
	var sThreeCheck = div_search.CheckBox02.isChecked();
		
	if (sOneCheck == false && sTwoCheck == false && sThreeCheck == true)
	{
		exGrid00.setCellProperty( "Head", 9, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == false && sTwoCheck == true && sThreeCheck == true)
	{
		exGrid00.setCellProperty( "Head", 10, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == true && sTwoCheck == false && sThreeCheck == true)
	{
		exGrid00.setCellProperty( "Head", 10, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == true && sTwoCheck == true && sThreeCheck == true)
	{
		exGrid00.setCellProperty( "Head", 7, "text", "입보금 산출내역("+strDate+")");
	}
}

function fn_afterSearchDept(ErrorCode, ErrorMsg)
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
		
		fn_search();
    }

 }
 
 /**
 * 평가생성  콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["생성"]);   
        trace("생성 ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I",["생성"]);
		
		fn_search();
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
   var sFileName = '지점입보현황'; // 파일명
  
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



function CheckBox_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{

	var sOneCheck = div_search.CheckBox00.isChecked();
	var sTwoCheck = div_search.CheckBox01.isChecked();
	var sThreeCheck = div_search.CheckBox02.isChecked();
	
	var strDate = div_search.cp_monthCal00.cal_Month.value.toFormatString("%Y-%m");
		
	if (sOneCheck == false && sTwoCheck == false && sThreeCheck == false)
	{
		exGrid00.formatid = "1";
	}
	else if (sOneCheck == false && sTwoCheck == false && sThreeCheck == true)
	{
		exGrid00.formatid = "2";
		exGrid00.setCellProperty( "Head", 5, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == false && sTwoCheck == true && sThreeCheck == false)
	{
		exGrid00.formatid = "3";
	}
	else if (sOneCheck == false && sTwoCheck == true && sThreeCheck == true)
	{
		exGrid00.formatid = "4";
		exGrid00.setCellProperty( "Head", 6, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == true && sTwoCheck == false && sThreeCheck == false)
	{
		exGrid00.formatid = "5";
	}
	else if (sOneCheck == true && sTwoCheck == false && sThreeCheck == true)
	{
		exGrid00.formatid = "6";
		exGrid00.setCellProperty( "Head", 6, "text", "입보금 산출내역("+strDate+")");
	}
	else if (sOneCheck == true && sTwoCheck == true && sThreeCheck == false)
	{
		exGrid00.formatid = "7";
	}
	else if (sOneCheck == true && sTwoCheck == true && sThreeCheck == true)
	{
		exGrid00.formatid = "default";
		exGrid00.setCellProperty( "Head", 7, "text", "입보금 산출내역("+strDate+")");
	}	
	
}


function fn_batch(obj:Button,  e:ClickEventInfo)
{
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = ''; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var qMessage;
	
	//trace(obj.name);
	
	if (obj.name == 'btn_01')
	{
		qMessage = '입보자료가 존재하는 미등록건을 생성 하시겠습니까?';
	}
	else if (obj.name == 'btn_02')
	{
		qMessage = '입보자료가 존재하면 기 등록자료를 삭제하고 생성됩니다.\n\n생성 하시겠습니까?';
	}
	else if (obj.name == 'btn_03')
	{
		if (sDeptCd=='')
		{
			comSys.showMsg("선택된 본부 정보가 없습니다.","w");
			return;
		}
		else
		{
			qMessage = '개별생성은 현재 지사/지점에 대해 생성됩니다. \n\n개별 생성 하시겠습니까?';
		}
	}
	
	if(comSys.showMsg(qMessage,"Q"))
	{	
		//trace(ds_list.saveXML());
		
		if (obj.name == 'btn_01')
		{
			ds_input2.setColumn(0,"점포코드","");
			ds_input2.setColumn(0,"MODE","R");
		}
		else
		{
			ds_input2.setColumn(0,"점포코드",sDeptCd);
			ds_input2.setColumn(0,"MODE","N");
		}
		
		var sACCYYMM = div_search.cp_monthCal00.cal_Month.value;
		var sACCYYMMn = new String(sACCYYMM);
		sACCYYMMn = sACCYYMMn.substring(0,6);

		if (new String(sACCYYMMn).valueOf() == "undefined") sACCYYMMn = '';
		
		ds_input2.setColumn(0, "업적산출년월", sACCYYMMn);
		ds_input2.setColumn(0,"등록사원코드",gv_userId);
		
		trace(ds_input2.saveXML());
		
		fsp_clear();
		fsp_addMulti("insaorg:DivisionGuaranteeOverShortsVer3_batch", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input2:U"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterBatch"
			,false
			,false
			,true
			,""
		)
	}
}

//지사 입보현황 상세
function detailPopup(sDeptCD, sYYMM)
{
	//trace("sDeptCD="+sDeptCD+" sYYMM="+sYYMM);
	
	var oArgs = {sDeptCD:sDeptCD,sYYMM:sYYMM};  
	var rtn = comSys.openPopup("Insaorg::DivisionGuaranteeOverShortsVer3_p01.xfdl", "DivisionGuaranteeOverShortsVer3_p01", oArgs, "resizable=true");
}

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	//trace(e.row+" "+e.col);
	
	var sACCYYMM = div_search.cp_monthCal00.cal_Month.value;
	var sACCYYMMn = new String(sACCYYMM);
	sACCYYMMn = sACCYYMMn.substring(0,6);
	
	//trace("pv_sCdDept="+pv_sCdDept+" fv_sCdDept="+fv_sCdDept+" sACCYYMMn="+sACCYYMMn);
	var sDeptCD = ds_list.getColumn(e.row, "지사");
	
	detailPopup(sDeptCD, sACCYYMMn);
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