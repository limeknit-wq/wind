// /********************************************************************************
//  * Name			: JisaPayListMasterViewPoint.xfdl
//  * Title			: 지사수수료 내역 총괄(시점별) 
//  * Desc			: 지사수수료 내역 총괄(시점별) 
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.22
//  * 변경사항	:  BSPARK
//					조회 버튼 - F2 키 연동
//					생보/손보 분리
//					엑셀출력용 추가
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_deptLevel = 4;
 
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
				
			{code:"IS01", dsName:"ds_IS01",  selecttype:"A",targetObj:div_search.cbo_insure}
			,{code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid00, bindcolumn:"보험사코드"}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;
	
	
	fn_getWSSCD();
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    //Excel2받기 권한설정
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
	if (Base.isEmpty(sDeptCd)) sDeptCd = '';
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sTYPE   = div_search.cbo_gbn.value;
	
	ds_input.setColumn(0, "점포코드", sDeptCd);
	ds_input.setColumn(0, "업적년월", sYYMM);
	ds_input.setColumn(0, "구분", sTYPE);
	
	//trace(ds_input.saveXML());
		
		fsp_clear();
		fsp_addSearch("pay:DivisionPremiumAccountResult_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,""						// args 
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
      comSys.exportExcel2(exGrid02, "","Sheet1",false);   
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
   
   ds_list2.copyData(ds_list);
   ds_list3.copyData(ds_list);
   
   ds_list.filter("G_SORT == 0 || G_SORT == 1 ");
   
   ds_list2.filter("G_SORT == 2 || G_SORT == 3 ");
   
   tempDept = fn_ogranLastVal();
}

 /**
 * 자료생성  콜백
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
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = '0000000001';  /// 회사전체...0000000001
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 /**
 * 관리자용 원수사 가져오기
 */
function fn_getWSSCD(){

    fsp_clear();
	fsp_addSearch("company:IncomeCalItemMaster_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_WSSCD=ds_output_insure"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}


 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 

function fn_batch(obj:Button,  e:ClickEventInfo)
{
	var sDeptCd   = fn_ogranLastVal(); 
	//if (Base.isEmpty(sDeptCd)) sDeptCd = '0000000001'; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var qMessage = '기 등록된 자료를 삭제하고 새로 생성합니다. \n\n생성 하시겠습니까?';
		
	if(comSys.showMsg(qMessage,"Q"))
	{	
		var sISRCORPNM = div_search.cbo_insure.value;
		if (Base.isEmpty(sISRCORPNM)) sISRCORPNM = '';
		
		var sYYMM 	= div_search.cp_monthCal00.getData();
		
		ds_input2.setColumn(0,"업적년월", sYYMM);
		ds_input2.setColumn(0,"등록사원코드",gv_userId);
		ds_input2.setColumn(0,"보험사코드",sISRCORPNM);

 		//trace(ds_input2.saveXML());
		
		fsp_clear();
		fsp_addSingle("pay:DivisionPremiumAccountResult_batch", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input2"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterBatch"
			,false
			,false
			,false
			,""
		)
	}
}

function fn_detailPopup1(obj:Grid, e:GridClickEventInfo)
{
	fn_detail_Pop(ds_list);
}

function fn_detailPopup2(obj:Grid, e:GridClickEventInfo)
{
	fn_detail_Pop(ds_list2);
}

/**
 * 팝업띄우기 함수
 */
function fn_detail_Pop(obj:Dataset){
	
	var sPop = "";
	var oArgs = "";
	var sOption = "";
	var sInSureGbn = "";		
	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sISRCORPNM = "";
	var sISRCORPCD = "";
	
	var aData = div_search.exOrg_dept.getData();
	
	trace(aData[2].code);
		
	switch(obj.name){
		case "ds_list":
			
			if ( ds_list.getColumn(ds_list.rowposition,"ISRCORPNM") == "총합계") {
				sISRCORPCD = "ISR000";
				sInSureGbn = "C";		//생손보
			} else {
				sISRCORPCD = ds_list.getColumn(ds_list.rowposition,"ISRCORPCD")
				sInSureGbn = "L";		//생보
			}
			
			sISRCORPNM = ds_list.getColumn(ds_list.rowposition,"ISRCORPNM");


			break;
		default:
			
			sInSureGbn = "N";		//손보
			sISRCORPNM = ds_list2.getColumn(ds_list2.rowposition,"ISRCORPNM");
			sISRCORPCD = ds_list2.getColumn(ds_list2.rowposition,"ISRCORPCD");
			
	}
	
	if ( aData[2].code == "" && (sISRCORPCD == "ISR000" || sISRCORPCD == "ISR100" || sISRCORPCD == "ISR200" )) {
	
		comSys.showMsg(" [" + sISRCORPNM + "] 건별 데이터는 지점 선택시에만 가능합니다.","W");  
		return;
		
	}
	
	

	sPop = "Pay::IncomeContractPgm_p02.xfdl";
	oArgs = {pv_sYYMM:sYYMM,
			 pv_sInSureGbn:sInSureGbn,
			 pv_sDeptCd:sDeptCd,
			 pv_sISRCd:sISRCORPCD,
			 pv_sISRNm:sISRCORPNM};
	sOption = "resizable=true";
	
	//trace(sYYMM + ' ' + sInSureGbn + ' ' + sDeptCd + ' ' + sISRCORPCD + ' ' + sISRCORPNM);
		            
    comSys.openPopup(sPop, "IncomeContractPgm_p02", oArgs, sOption);
   
}


/*
	조직 변경시 데이터셋 클리어
*/
var tempDept = '';

function div_search_exOrg_dept_onkillfocus(obj:exOrgan, e:KillFocusEventInfo)
{
	var sDeptCd = fn_ogranLastVal();
	
	if ( tempDept != sDeptCd ) {
		ds_list.clearData();
		ds_list2.clearData();
	}
	
	tempDept = sDeptCd;
}

function div_search_exOrg_dept_onsetfocus(obj:exOrgan, e:SetFocusEventInfo)
{
	var sDeptCd = fn_ogranLastVal();
	
	if ( tempDept != sDeptCd ) {
		ds_list.clearData();
		ds_list2.clearData();
	}
	
	tempDept = sDeptCd;
}



function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid02;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
