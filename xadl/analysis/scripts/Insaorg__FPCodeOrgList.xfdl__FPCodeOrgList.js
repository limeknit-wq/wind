// /********************************************************************************
//  * Name			: FPCodeOrgList.xfdl
//  * Title			: 사용인코드_사업단(보험사)
//  * Desc			: 
//  * 작성자		: 강지영
//  * 작성일		: 2022.03.20
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_deptLevel = 5;
 var pv_sEmpCode;
 
 //로그인정보
 var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
 var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
 var fv_OrgAuthCode 			= gv_orgAuthCode;//권한코드
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
			
			{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} 
			  // 보험사
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
	
	if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	
    div_search.cbo_insure.index=0;
    
   	//FP일경우 신청인fp 고정
	if(fv_OrgAuthCode == "99"){
		div_search.edt_SawonCd.value = fv_NO_EMP;
		div_search.edt_SawonNm.value = fv_NM_KORNAME;
		div_search.edt_SawonCd.enable = false;
		div_search.edt_SawonNm.enable = false;
		div_search.edt_FPcd.enable = false;
	}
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
 
 //조회
function fn_search()
{
	 var sDeptCd = fn_ogranLastVal();
	 var sFPcd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	 var sSawonCd = comSys.transNullToEmpty(div_search.edt_SawonCd.value);
	 var sSawonNm = comSys.transNullToEmpty(div_search.edt_SawonNm.value);
	 var sCodeGbn = comSys.transNullToEmpty(div_search.rdo_codeGbn.value);
	 var sInsureCd = comSys.transNullToEmpty(div_search.cbo_insure.value);
	 var sJJGbn = comSys.transNullToEmpty(div_search.Combo00.value);
	 
	 ds_input.clearData();
	 var nRow = ds_input.addRow();
	 ds_input.setColumn(0,"점포코드",sDeptCd); // CD_DEPT 담기
	 ds_input.setColumn(0,"사용인코드",sFPcd); // CD_DEPT 담기
	 ds_input.setColumn(0,"사원코드",sSawonCd); // CD_DEPT 담기
	 ds_input.setColumn(0,"사원명",sSawonNm); // CD_DEPT 담기
	 ds_input.setColumn(0,"신구구분",sCodeGbn); // 신구구분 코드구분 담기
	 ds_input.setColumn(0,"보험사코드",sInsureCd); // 보험사코드 담기
	 ds_input.setColumn(0,"재직구분명",sJJGbn); // 재직구분 담기


	
	fsp_clear();
	fsp_addSearch("insaorg:P_FPCodeOrgList_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }

}

 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
    // sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
      sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
    var sEmpCode = ds_list.getColumn(ds_list.rowposition,"사원코드");
    
    
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain.xfdl", "sawonView", oArgs);	
   
    /*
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
     */
}

function ds_list_onload(obj:Dataset, e:DSLoadEventInfo)
{
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

//excel2 다운로드
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
	
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
    if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
        gfn_excel_down_csv("사용인코드리스트("+Base.date.getDate()+")",ds_list);
	}
}


function div_search_sta_recruitFP03_onclick(obj:Static,  e:ClickEventInfo)
{
	
}
