/********************************************************************************
 * Name			: JisaPayingInCheck.xfdl
 * Title			: 수수료 입금내역 확인(지사별)
 * Desc			: 수수료 입금내역 확인(지사별)
 * 작성자		: S.H.J
 * 작성일		: 2016.05.10
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_Date;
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
				
			{code:"IS89", dsName:"ds_IS89",  selecttype:"A",targetObj:div_search.cbo_type01}
			,{code:"IS130", dsName:"ds_IS130",  selecttype:"A",targetObj:div_search.cbo_type02}
			
			,{code:"IS89", dsName:"ds_IS89_2", targetObj:exGrid00, bindcolumn:"CD_PAYTYPE"}
			,{code:"IS130", dsName:"ds_IS130_2", targetObj:exGrid00, bindcolumn:"YN_SEND"}

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	// 보험사
	fn_getWSSCD();
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2 다운 권한 명령
     if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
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
 
/**
 * 조회
 */
function fn_search()
{
	var sDeptCd = fn_ogranLastVal();
		fv_Date = div_search.cp_monthCal00.getData();
	var sISRCORPCD = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	//var sCount	= comSys.transNullToEmpty(div_search.cbo_count00.value);
	var sPayType = comSys.transNullToEmpty(div_search.cbo_type01.value);
	var sSENDTYPE	= comSys.transNullToEmpty(div_search.cbo_type02.value);
	
	
		ds_input.setColumn(0,"점포코드",sDeptCd);
		ds_input.setColumn(0,"ACCYYMM",fv_Date);
		ds_input.setColumn(0,"ISRCORPCD",sISRCORPCD);
		ds_input.setColumn(0,"PAYCHASU","");
		ds_input.setColumn(0,"CD_PAYTYPE",sPayType);
		ds_input.setColumn(0,"CD_SENDTYPE",sSENDTYPE);
		 
		
		fsp_clear();
		fsp_addSearch("account:PayWithdrawPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_Master=ds_output"	// outDs
			,""// args 
			,"fn_afterSearch"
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

	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_Master);
	
	fn_getTotal();
	 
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
 
 /**
 * 원수사 가져오기
 */
function fn_getWSSCD(){

    fsp_clear();
	fsp_addSearch("account:PayWithdrawPgm_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_WSSCD=ds_output"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}

 /**
 * 총액
 */
function fn_getTotal(){

	var sData = fn_ogranLastVal();
	var aData = div_search.exOrg_dept.getData();
	
	if (Base.isEmpty(aData[1].code))
       {	
            ds_input.setColumn(0,"CD_DIVISION",sData);
            ds_input.setColumn(0,"점포코드",sData);
            
        }else{
			
			ds_input.setColumn(0,"CD_DIVISION",sData);
        }
        
	fsp_clear();
	fsp_addSearch("pay:JisaPayingInCheck_total_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_sum=ds_output"	// outDs
		,""	// args 
		,""
		,true
	);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//지점선택필수
	var aData = div_search.exOrg_dept.getData();
	if (Base.isEmpty(aData[2].code))
       {
            alert("지점을 선택하세요");
            return;
        }
	
	var oArgs = {pv_sYYMM:div_search.cp_monthCal00.getData(),
	             pv_sCD_DEPT:aData[2].code,
	             pv_sNM_DEPT:aData[2].data};  
	             

    var rtn = comSys.openPopup("Pay::RecruitingPay_p01.xfdl", "RecruitingPay_p01", oArgs);	
    
}
 
 /**
 * 점포별 공제조회
 */
function fn_searchDeduct()
{
	var sDeptCd = fn_ogranLastVal();
	
	var oArgs = {pv_YYMM:div_search.cp_monthCal00.getData(),
				 pv_DEPT:sDeptCd
				};  
	            
    var rtn = comSys.openPopup("Pay::JisaDeductPgm.xfdl", "JisaDeductPgm", oArgs);	
}
 
// 엑셀2
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00; 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function div_detail00_stc_boardId02_onclick(obj:Static,  e:ClickEventInfo)
{
	var sDeptCd = fn_ogranLastVal();

	var aData = div_search.exOrg_dept.getData();
	
	var oArgs = {pv_YYMM:div_search.cp_monthCal00.getData(),
				 pv_DEPT:sDeptCd,
				 pv_NM: aData[1].data
				};  
	            
    var rtn = comSys.openPopup("Pay::JisaPayingInCheck_p01.xfdl", "JisaPayingInCheck_p01", oArgs);	
	
}
