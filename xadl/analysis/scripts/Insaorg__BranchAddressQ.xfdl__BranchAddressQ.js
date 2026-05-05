// /********************************************************************************
//  * Name			: SocietyRegistedBranchList.xfdl
//  * Title			: 점포현황
//  * Desc			: 점포현황
//  * 작성자		: 
//  * 작성일		: 2016.05.17
//  * 변경사항	:  
//  *******************************************************************************/

/**

**/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
var fv_deptCd;
  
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
	
	          {code:"IS01" ,dsName:"ds_IS01",targetObj:Div00.exGrid01, bindcolumn:"보험사코드", edit:"false"}
	         ,{code:"IS126" ,dsName:"ds_IS126",targetObj:Div00.exGrid01, bindcolumn:"임차상태", edit:"false"}
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	ds_IS01.addRow();
	ds_IS01.setColumn(ds_IS01.rowcount-1,"CD_CODE","ISR901");
	ds_IS01.setColumn(ds_IS01.rowcount-1,"NM_CODE","자가(개인)");
	ds_IS01.addRow();
	ds_IS01.setColumn(ds_IS01.rowcount-1,"CD_CODE","ISR902");
	ds_IS01.setColumn(ds_IS01.rowcount-1,"NM_CODE","자가(한국보험금융)");
	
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
	var sBonjumYN = div_search.cbo_cdType.value;
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "직할여부", sBonjumYN);
	
	//trace(ds_input.saveXML());
	
	// 20170330 s 심대성주임 요청 - 새로 조회시 기존 데이터 삭제
	ds_list.clear();
	ds_Lease.clear();
	
	fsp_clear();
	fsp_addSearch("insaorg:BranchAddressQ_s", false);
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
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{	
	trace(fv_deptCd);
	
	ds_Lease.addRow();
	ds_Lease.setColumn(ds_Lease.rowcount-1,"점포코드",fv_deptCd);
}


/**
 * 행삭제
 */
function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_Lease.deleteRow(Div00.exGrid01.currentrow);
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
	
	//trace(ds_list.saveXML());
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_Lease))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    if(comSys.showMsg("C0001","Q"))
    {
		for(var i=0; i<ds_Lease.getRowCount(); i++)
		{
			var regEmp = ds_Lease.getColumn(i,"수정사원코드");
			
			if(Base.isEmpty(regEmp) && gv_userId != regEmp)
			{
				ds_Lease.setColumn(i,"수정사원코드",gv_userId);		
			}
				
		}
		
		trace(ds_Lease.saveXML());
				
		fsp_clear();
		fsp_addSave(
			"insaorg:BranchAddressQ_Lease_iu"	// insert
			, "insaorg:BranchAddressQ_Lease_iu"	// update
			, "insaorg:BranchAddressQ_Lease_d"	// delete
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
			,"ds_input=ds_Lease:U"	// inDs
			,""						// outDs
			,"MOD=i"				// args 
			,"fn_afterSave"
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	ds_list.rowposition = 0;
	
	//trace(ds_list.saveXML());	
	
}

function fn_afterSearchLease(ErrorCode, ErrorMsg)
{
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_Lease);
	
	//trace(ds_Lease.saveXML());	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        trace("SAVE ErrorMsg="+ErrorMsg);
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
   var sFileName = '점포및임차현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}

function exGrid00_oncellclick(obj:Grid, e:GridSelectEventInfo)
{
	if(e.row > -1)
	{
		//trace("Selected row="+e.row);
		
		fv_deptCd  = ds_list.getColumn(e.row, "CD_DEPT");

		ds_input.setColumn(0, "점포코드", fv_deptCd);
		ds_input.setColumn(0, "직할여부", "");
		
		//trace(ds_input.saveXML());
		
		fsp_clear();
		fsp_addSearch("insaorg:BranchAddressQ_Lease_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_Lease=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearchLease"
			,true
			);
		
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


