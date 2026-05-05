/********************************************************************************
 * Name			: FPPayReport.xfdl
 * Title		: 본사신고 최종 지급조서
 * Desc			: 본사신고 최종 지급조서
 * 작성자		: S.H.J
 * 작성일		: 2016.03.09
 * 변경사항	: 2016.11.25 BSPARK FP권한 설정 - 사원FP 정보 자동 입력, 조회버튼 비활성화, 건별포함 체크
				  2017.01.24 전체조회 되게끔..
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 4;
var fv_CD_DEPT =    comSys.getUserInfo('지점');
var fv_AuthYN =""; // 마켓팅 사원여부
var fv_ShowYN =""; 	// 세부건별여부
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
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
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
	//trace(fv_OrgAuthCode);
	
	if(fv_OrgAuthCode == "00"){ // 마켓팅 사원여부
		
		fv_AuthYN ="T";
		
	}else{
	
			fv_AuthYN ="F";
			
	}
	
	//2016.11.25
	if(gv_orgAuthCode == "99"){		//FP
		div_search.btn_FPsc.visible = false;
		ds_info.setColumn(0,"NO_EMP",gv_userId);
		ds_info.setColumn(0,"NM_EMP",gv_userName);
		div_search.CheckBox00.value = 'T';
	}
	
	//Excel2다운권한설정
	if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	

}
 
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
  /**
 * 조회
 */
function fn_search()
{

//	var aData = div_search.exOrg_dept.getData();
	var sNo_emp = div_search.edt_FPcd.value;
// 	if (Base.isEmpty(sNo_emp)&&Base.isEmpty(aData[0].code))
//        {
//             alert("조회할 조직을 선택하세요");
//             return;
//         }
// 

	var sDeptCd = fn_ogranLastVal();
	var sDate = div_search.cp_monthCal00.getData();
 	var sFPcd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
 	var sYN = div_search.CheckBox01.value;

	 
		ds_input.setColumn(0,"ACCYYMM",sDate);
		ds_input.setColumn(0,"CD_DEPT",sDeptCd);
		ds_input.setColumn(0,"NO_EMP",sFPcd);
		ds_input.setColumn(0,"퇴직여부",sYN);

		fsp_clear();
		fsp_addSearch("pay:FPPayReport_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""// args 
			,"fn_afterSearch"
			,true
			);
			
}
 
 
 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 



/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 사원찾기 팝업창
 */
function fnc_grd_btn_click(obj:Button,  e:ClickEventInfo)
{
		var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			if(!Base.isEmpty(rtn))
			{	
				ds_info.setColumn(0,"NO_EMP",rtn[0]);
				ds_info.setColumn(0,"NM_EMP",rtn[1]);
	
			} 
}

/**
 * 건별 조회
 */
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sDate = ds_list.getColumn(ds_list.rowposition,"ACCYYMM");
 	var sFPcd = ds_list.getColumn(ds_list.rowposition,"사원코드");
 	
		fsp_clear();
		fsp_addSearch("pay:FPPayReport_detail_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_detail=ds_output"	// outDs
			,"ACCYYMM="+sDate+" NO_EMP="+sFPcd// args 
			,""
			,true
			);
}


/**
 * 명세출력
 */
function fn_reportPrint(obj:Button,  e:ClickEventInfo)
{
 
	if(ds_list.rowcount == 0) return;
	
	
	var sNO_EMP = "";    //계약상태
	
	
	if(obj.name == "btn_01"){
	
		sNO_EMP = ds_list.getColumn(ds_list.rowposition,"사원코드");
		sMoney = ds_list.getColumn(ds_list.rowposition,"PAY_TOTAL");
		
		/*if(sMoney <= 0){
			alert("명세 내역이 없습니다.");
			return;
		}*/
	
	}else if(obj.name == "btn_02"){
		
		
		
		//계약상태값 체크 (시작) ----------------------------------------
		var chk_Obj;
		//var chkPay = 0;
		for(var i = 0; i < ds_list.getRowCount(); i++){
			chk_Obj = ds_list.getColumn(i,"사원코드");
			//chkPay  = ds_list.getColumn(i,"PAY_TOTAL");
			
			if (chk_Obj.value != false){// && chkPay > 0){           
			   if (sNO_EMP == ""){
				  sNO_EMP = chk_Obj 
			   }   
			   else{
				  sNO_EMP = sNO_EMP + ","+chk_Obj 
			   }   
			}
		}
		//계약상태값 체크 (끝) ----------------------------------------
		
		if(Base.isEmpty(sNO_EMP)){
			alert("명세 내역이 없습니다.");
			return;
		}
		
	}
	
	fv_ShowYN = div_search.CheckBox00.value;

	var oArgs = {  
				 pv_Arg1:div_search.cp_monthCal00.getData(),
				  pv_Arg2:sNO_EMP,
				  pv_Arg3:fv_AuthYN,
				  pv_Arg4:fv_ShowYN
				 };  
				 
	var rtn = comSys.openPopup("Report::Report_FPPayReport_p01.xfdl", "Report_FPPayReport_p01", oArgs,"resizable=true,modeless=true");	
	
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function div_search_btn_recruitFP00_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
}
