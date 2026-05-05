// /********************************************************************************
//  * Name			: FPInComeCalcDataPgm.xfdl
//  * Title			: FP수수료 정산자료(본사)
//  * Desc			: FP수수료 정산자료(본사)
//  * 작성자		: S.H.J
//  * 작성일		: 2016.04.12
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_sDate, fv_sDateY;
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크
 var moncopy_seaching = false;
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 var checkStatus = false;
 var sTime = '';
 var eTime = '';
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	if ( div_search_fpext.btn_07.enable == false ) div_search_fpext.btn_07.visible = false;
	
// 	
//     //공통코드 설정
// 	var param = [
// 			 {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.cbo_Insure} //원수사
// 			 ,{code:"IS22", dsName:"ds_IS22",selecttype:"A",targetObj:div_search.cbo_bojong} //보종
// 			 
// 			 
// 			 ,{code:"IS01", dsName:"ds_IS01_1",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"} 
// 			 ,{code:"IS22", dsName:"ds_IS22_1",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"BOJONG_CODE",edit:"false"}
// 			 ,{code:"IS73", dsName:"ds_IS73",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"LONGSHORT_GB",edit:"false"}	//장단구분
// 			 ,{code:"IS74", dsName:"ds_IS74",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"CONTRACT_GB",edit:"false"}  	//계약구분
// 			 ,{code:"IS75", dsName:"ds_IS75",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"CONTRACT_ST",edit:"false"}	//계약상태
// 			 ,{code:"IS39", dsName:"ds_IS39",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"PAY_METHOD",edit:"false"}	//납입방법
// 			 
// 			 ,{code:"IS01", dsName:"ds_IS01_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
// 			 ,{code:"IS22", dsName:"ds_IS22_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"BOJONG_CODE",edit:"false"}
// 			 ,{code:"IS73", dsName:"ds_IS73_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"LONGSHORT_GB",edit:"false"}
// 			 ,{code:"IS74", dsName:"ds_IS74_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"CONTRACT_GB",edit:"false"}
// 			 ,{code:"IS39", dsName:"ds_IS39_2",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"PAY_METHOD",edit:"false"}
// 			 
// 			 ,{code:"IS01", dsName:"ds_IS01_3",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
// 			 ,{code:"IS22", dsName:"ds_IS22_3",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"BOJONG_CODE",edit:"false"}
// 			 ,{code:"IS73", dsName:"ds_IS73_3",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"LONGSHORT_GB",edit:"false"}
// 			 ,{code:"IS39", dsName:"ds_IS39_3",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"PAY_METHOD",edit:"false"}
// 			 
// 			 ,{code:"IS01", dsName:"ds_IS01_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
// 			 ,{code:"IS22", dsName:"ds_IS22_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"BOJONG_CODE",edit:"false"}
// 			 ,{code:"IS73", dsName:"ds_IS73_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"LONGSHORT_GB",edit:"false"}
// 			 ,{code:"IS74", dsName:"ds_IS74_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"CONTRACT_GB",edit:"false"}
// 			 ,{code:"IS75", dsName:"ds_IS75_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"CONTRACT_ST",edit:"false"}
// 			 ,{code:"IS39", dsName:"ds_IS39_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"PAY_METHOD",edit:"false"}
// 			 
// 			 ,{code:"IS01", dsName:"ds_IS01_5",targetObj:Tab00.tabpage5.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
// 			 ,{code:"IS74", dsName:"ds_IS74_5",targetObj:Tab00.tabpage5.exGrid00,bindcolumn:"CONTRACT_GB",edit:"false"}
// 			
// 			 ,{code:"IS01", dsName:"ds_IS01_6",targetObj:Tab00.tabpage6.exGrid00,bindcolumn:"ISRCORPCD",edit:"false"}
// 			 ,{code:"IS22", dsName:"ds_IS22_6",targetObj:Tab00.tabpage6.exGrid00,bindcolumn:"BOJONG_CODE",edit:"false"}
// 			 ,{code:"IS74", dsName:"ds_IS74_6",targetObj:Tab00.tabpage6.exGrid00,bindcolumn:"PAY_GB",edit:"false"}		//구분
// 			 ,{code:"IS39", dsName:"ds_IS39_6",targetObj:Tab00.tabpage6.exGrid00,bindcolumn:"PAY_METHOD",edit:"false"}
// 		];
// 		
// 		
// 	//공통코드 가져오기
// 	gfn_comCode(param);	
// 	

	// 기본적으로 전월 셋팅.//////////////////////
    div_search_fpext.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    


	fn_setControlDisplay("T");
	
	fn_ableCalc("LOAD");
	
	fn_commonBtnControl("T","F","F");
	
	fv_btnYN_excel ='T';  // 그리드에 엑셀 받기기능 추가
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
	var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_person_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_person=ds_output"	// outDs
			,"CD_DEPT="+sDeptCd+" 업적년월="+sYYMM// args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_pay))
	{
		comSys.showMsg("I0010","I"); 
		return;
	}  

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		//수수료 항목 저장
		fsp_clear();
		fsp_addSave(
			  "pay:FPInComeCalcPgm_accitem_iu"	// insert
			, "pay:FPInComeCalcPgm_accitem_iu"	// update
			, "pay:FPInComeCalcPgm_accitem_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_pay:U" 	// inDs
			,""							// outDs
			,"NO_REGIST="+gv_userId						// args 
			,"fn_afterSave"
			,false
			,false
			,true
			,""
		);
		
	}
}

/**
 * 삭제 호출
 */
function fn_delete()
{
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
	var sNO_EMP	= ds_person.getColumn(ds_person.rowposition,"사원코드");
	var sNm_EMP	= ds_person.getColumn(ds_person.rowposition,"사원명");
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(Base.isEmpty(sNO_EMP))
	{
		comSys.showMsg("삭제할 사원을 선택하세요!","E"); 
		return;
	}
	
	if(comSys.showMsg(" [" + sNm_EMP + "] 사원의 [" + sYYMM+ "] 업적 데이터를 삭제하시겠습니까?","Q"))
	{
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_Delete", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sYYMM+" 점포코드="+sDeptCd+" 사원코드="+sNO_EMP+" 등록사원코드="+gv_userId // args 
			,"fn_afterDelete"
			,true
			);
	}
	
}


/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var sYYMM 		=	ds_person.getColumn(ds_person.rowposition,"업적년월");
    var sNo_emp 	=	ds_person.getColumn(ds_person.rowposition,"사원코드");
    var	sCD_DEPT	=	ds_person.getColumn(ds_person.rowposition,"점포코드");
    var	sNm_emp		=	ds_person.getColumn(ds_person.rowposition,"사원명");
    
    if(Base.isEmpty(sNo_emp)){
		alert("정산대상을 선택하세요");
		return;
    }
    
	var nRow = ds_pay.addRow();
	
	ds_pay.setColumn(nRow,"ACCYYMM",sYYMM);
	ds_pay.setColumn(nRow,"NO_EMP",sNo_emp);
	ds_pay.setColumn(nRow,"CD_BRANCH",sCD_DEPT);
	ds_pay.setColumn(nRow,"NM_KORNAME",sNm_emp);
	ds_pay.setColumn(nRow,"ACCITEMCODE","F9990");
	ds_pay.setColumn(nRow,"ACCITEMNAME","사용자정의 수수료90");
	
	
	ds_pay.setColumn(nRow, "CVT_AMOUNT","0");
    ds_pay.setColumn(nRow, "K_PREMIUM","0");
    ds_pay.setColumn(nRow, "CAL_AMOUNT","0");
    ds_pay.setColumn(nRow, "ADD_AMOUNT","0");
    ds_pay.setColumn(nRow, "PAY_AMOUNT","0");
	
	ds_pay.setColumn(nRow,"TAX_YN","0");
	ds_pay.setColumn(nRow,"DDT_YN","0");
	ds_pay.setColumn(nRow,"USE_YN","T");
	
	ds_pay.setColumn(nRow,"EDIT_YN1","T");
	ds_pay.setColumn(nRow,"EDIT_YN2","T");
	ds_pay.setColumn(nRow,"EDIT_YN3","T");
	
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var tItem = ds_pay.getColumn(ds_pay.rowposition, "ACCITEMCODE");
	
	if ( tItem.substring(0,3) == "F99" || tItem.substring(0,3) == "F98" )
    {
        ds_pay.deleteRow(ds_pay.rowposition);
    }
    else
    {//2016.03.24 본사는 삭제 가능하도록
		//G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
        //if (fv_sAuth == "00008" ||
        //    fv_sAuth == "00030" )
        if  ( gv_orgAuthCode == '00' )
        {
            ds_pay.deleteRow(ds_pay.rowposition);
        }
        else
        {
            alert("사용자 정의 수수료만 삭제 가능합니다.");
            return;
        }
    }
}

/**
 * 전월복사
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
	
	ds_input2.setColumn(0,'업적년월',ds_person.getColumn(ds_person.rowposition,'업적년월'));
	ds_input2.setColumn(0,'사원코드',ds_person.getColumn(ds_person.rowposition,'사원코드'));
	
	//trace(ds_input.saveXML());
		
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_premon_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input2"	// inDs
			,"ds_premon=ds_output"	// outDs
			,""						// args 
			,"fn_afterMomCopy"
			,true
			);
}

/**
 * 정산가능여부체크
 */
function fn_ableCalc(sTs)
{
	var sDeptCd;
	if (sTs == "LOAD"){
		sDeptCd = '0000000001'; 
	} else {
		sDeptCd = fn_ogranLastVal(); 
	}
	var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
	
	ds_input.setColumn(0,'업적년월',sYYMM);
	ds_input.setColumn(0,'점포코드',sDeptCd);
	ds_input.setColumn(0,'등록사원코드',gv_userId);
		
	fsp_clear();
	fsp_addSearch("pay:FPInComeCalcPgm_calc_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_calc=ds_output"	// outDs
		,""						// args 
		,"fn_afterableCalc"
		,true
	);

}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
        comSys.ExportMultSheet("FP수수료산출(본사)", "Tab00.tabpage1.exGrid00::신계약환수부활::TITLE1,Tab00.tabpage2.exGrid00::생손보유지::TITLE2,Tab00.tabpage3.exGrid00::화재일반::TITLE3,Tab00.tabpage4.exGrid00::자동차::TITLE4,Div01.exGrid01::수수료내역::TITLE5");    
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
	Div00.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_person);
	
	//정산여부 체크
	fn_ableCalc();
}

function fn_afterSearch2(ErrorCode, ErrorMsg)
{	
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case "0":
			sta_gridListCnt01.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case "1":
			sta_gridListCnt01.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case "2":
			sta_gridListCnt01.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case "3":
			sta_gridListCnt01.text = comSys.getGridRowCntText(ds_tab03);
			break;
		}
	
	Div01.sta_gridListCnt.text = comSys.getGridRowCntText(ds_pay);
	
	if (ds_total.rowcount == 0) 
	{
		ds_total.addRow();
		ds_total.setColumn(0,"지점명",ds_person.getColumn(ds_person.rowposition,"점포명"));
		ds_total.setColumn(0,"NO_EMP",ds_person.getColumn(ds_person.rowposition,"사원코드"));
		ds_total.setColumn(0,"NM_KORNAME",ds_person.getColumn(ds_person.rowposition,"사원명"));
		ds_total.setColumn(0,"PAY_TOTAL",0);
		ds_total.setColumn(0,"ADD_TOTAL",0);
		ds_total.setColumn(0,"ASSESSMENT",0);
		ds_total.setColumn(0,"TAX_AMOUNT",0);
		ds_total.setColumn(0,"FREE_TOTAL",0);
		
		ds_total.setColumn(0,"FORWARD_AMOUNT",0);
		ds_total.setColumn(0,"REALPAY_AMOUNT",0);
	}
	
}




/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("Save ErrorMsg="+ErrorMsg);
    }
    else
    {
		comSys.showMsg("I0004","I");
        
        fn_searchDetail();
    }
    
}

/**
 * 삭제 콜백
 */

function fn_afterDelete(ErrorCode, ErrorMsg)
{	
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("Save ErrorMsg="+ErrorMsg);
    }else {
		comSys.showMsg("삭제처리가 완료되었습니다","I",["삭제"]);   
		
		fn_searchDetail();
    }
}

/**
 * 전월 복사
 */
function fn_afterMomCopy(ErrorCode, ErrorMsg)
{
	moncopy_seaching = true;
	for(var i=0;i<ds_premon.rowcount;i++)
	{
		ds_pay.addRow();
		ds_pay.setColumn(ds_pay.rowcount-1,"ACCYYMM",ds_person.getColumn(ds_person.rowposition,"업적년월"));
		ds_pay.setColumn(ds_pay.rowcount-1,"CD_BRANCH",ds_person.getColumn(ds_person.rowposition,"점포코드"));
		ds_pay.setColumn(ds_pay.rowcount-1,"NO_EMP",ds_person.getColumn(ds_person.rowposition,"사원코드"));
		ds_pay.setColumn(ds_pay.rowcount-1,"NM_KORNAME",ds_person.getColumn(ds_person.rowposition,"사원명"));
		ds_pay.setColumn(ds_pay.rowcount-1,"ACCITEMCODE","F9990");
			
		ds_pay.setColumn(ds_pay.rowcount-1,"ACCITEMNAME",ds_premon.getColumn(i,"ACCITEMNAME"));
		ds_pay.setColumn(ds_pay.rowcount-1,"CVT_AMOUNT",ds_premon.getColumn(i,"CVT_AMOUNT"));
		ds_pay.setColumn(ds_pay.rowcount-1,"K_PREMIUM",ds_premon.getColumn(i,"K_PREMIUM"));
		ds_pay.setColumn(ds_pay.rowcount-1,"CAL_AMOUNT",ds_premon.getColumn(i,"CAL_AMOUNT"));
		ds_pay.setColumn(ds_pay.rowcount-1,"ADD_AMOUNT",ds_premon.getColumn(i,"ADD_AMOUNT"));
		ds_pay.setColumn(ds_pay.rowcount-1,"PAY_AMOUNT",ds_premon.getColumn(i,"PAY_AMOUNT"));
		ds_pay.setColumn(ds_pay.rowcount-1,"TAX_YN",ds_premon.getColumn(i,"TAX_YN"));
		ds_pay.setColumn(ds_pay.rowcount-1,"DDT_YN",ds_premon.getColumn(i,"DDT_YN"));
		ds_pay.setColumn(ds_pay.rowcount-1,"USE_YN",ds_premon.getColumn(i,"USE_YN"));
		ds_pay.setColumn(ds_pay.rowcount-1,"EDIT_YN1",ds_premon.getColumn(i,"EDIT_YN1"));
		ds_pay.setColumn(ds_pay.rowcount-1,"EDIT_YN2",ds_premon.getColumn(i,"EDIT_YN2"));
		ds_pay.setColumn(ds_pay.rowcount-1,"EDIT_YN3",ds_premon.getColumn(i,"EDIT_YN3"));
	}
	
	//총액 재계산
	fn_FinalAccReCalc();
	
	moncopy_seaching = false;
}

/**
 * 정산가능여부 콜백
 */
function fn_afterableCalc(ErrorCode, ErrorMsg)
{
	if(ErrorCode > -1)
	{
		//trace(ds_calc.saveXML());
		
		fn_setAccountControlDisplay();
	}
}

/**
 * 마감 가능 상태 체크 & 송금 가능상태 체크
 */
function fn_aftercloseCheck(ErrorCode, ErrorMsg)
{
	if(ErrorCode > -1)
	{
		var sClose 	=	ds_close.getColumn(0,"ABL_CLOSE");
		
		if (sClose == 'F')
		{
			comSys.showMsg("본사정산이 완료되지 않았거나 송금 가능상태가 아니라 현재 마감할 수 없습니다.","I");
			return;
		} else {
		
			var sDeptCd = fn_ogranLastVal(); 
			ds_input.setColumn(0,'점포코드',sDeptCd);

			
			//송금 가능 상태 체크
			fsp_clear();
			fsp_addSearch("pay:FPInComeCalcPgm_trans_s", false);
			// connect the server 
			fsp_callService(
				""
				,""
				,"ds_input=ds_input"	// inDs
				,"ds_close=ds_output"	// outDs
				,""						// args 
				,"fn_afterTranscheck"
				,true
				);
		
		}
	}
}

function fn_afterBatch(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["FP단위정산"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    else
    {
        comSys.showMsg("FP단위정산이 완료되었습니다. \n\n재조회 합니다.","I");
        
        fn_search();
        
    }
}

function fn_afterFPaccountBatchAll(ErrorCode, ErrorMsg)
{

	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    else
    {
		var objDate = new Date();
		eTime = objDate.toFormatString("%Y-%m-%d %H:%M:%S");
		
        comSys.showMsg("전체 배치 작업이 완료되었습니다.\n\n시작시간 : "+sTime+"\n\n종료시간 : "+eTime,"I");        
    }
    
}

function fn_afterBatchJisa(ErrorCode, ErrorMsg)
{

	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        trace("ErrorMsg="+ErrorMsg);
    }
    else
    {
        comSys.showMsg("추가 정산 작업이 완료되었습니다.","I");        
    }
    
}


/*
	마감
*/
function fn_afterTranscheck(ErrorCode, ErrorMsg)
{

	if(ErrorCode > -1)
	{
	
		if(comSys.showMsg("마감전에 FP수수료 계좌이체 요청 작업이 선행되어야 합니다.\n\n 계좌이체 요청 후 마감 처리 하시겠습니까?","Q"))
		{
			var send_ok = false;
			send_ok = fn_FPTrans_Pop(ds_input);
			
			//trace(send_ok);
			
			if (send_ok != 'true')
			{
				comSys.showMsg("FP수수료 계좌이체 요청이 실패해 마감할 수 없습니다. 본사의 문의 하시기 바랍니다.","I");
				return;
			}
			
			if(comSys.showMsg("마감 후 정산자료 수정은 본사에 마감해제 요청 후 가능합니다.\n\n 마감 처리 하시겠습니까?","Q"))
			{
				var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
				var sDeptCd = fn_ogranLastVal(); 
				ds_input4.setColumn(0,'점포코드',sDeptCd);
				ds_input4.setColumn(0,'업적년월',sYYMM);
				ds_input4.setColumn(0,'작업자',gv_userId);
				ds_input4.setColumn(0,'마감여부','T');
				
				//trace(ds_input4.saveXML());

				
				//수수료 항목 저장
				fsp_clear();
// 				fsp_addSave(
// 					  "pay:FPInComeCalcPgm_close_iu"	// insert
// 					, "pay:FPInComeCalcPgm_close_iu"	// update
// 					, "" 	// delete
// 					, ""	// flag column 명
// 					, ""	// key sql id
// 					, 0		// key 증가 값
// 					, "" 
// 					, 0 
// 					, "N"	// 실행타입 //프로시저는 N:normal
// 				);
				fsp_addMulti("pay:FPInComeCalcPgm_close_iu", "", 0, "", "N");
				// 서버 호출 
				fsp_callService(
					""
					,""
					,"ds_input=ds_input4" 		// inDs
					,""							// outDs
					,""							// args 
					,"fn_afterClose"
					,false
					,false
					,true
					,""
				);

			}
			
		}
	}

}

function fn_afterClose(ErrorCode, ErrorMsg)
{
	if(ErrorCode > -1)
	{
		comSys.showMsg("마감 처리가 완료되었습니다.","I");
		
		fn_search();
	}
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/


/**
 * 해당 탭 수수료 지급 이력 팝업불러오기
 */
function fn_TabPage_grd_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
	var sTabindex = Tab00.tabindex;
	
	switch(sTabindex){
		case 0:
			fn_FPpayHis_Pop(ds_tab00);
			break;
		case 1:
			fn_FPpayHis_Pop(ds_tab01);
			break;
		case 2:
			fn_FPpayHis_Pop(ds_tab02);
			break;
		case 3:
			fn_FPpayHis_Pop(ds_tab03);
			break;
	}
}


/**
 * 팝업띄우기 함수
 */
function fn_FPpayHis_Pop(obj:Dataset){
	
	var sPop = "";
	var oArgs = "";
	
	
	switch(obj.name){
		case "ds_pay":
			sPop = "Pay::FPPayStandardList_p01.xfdl";
			oArgs = {pv_sYYMM:obj.getColumn(obj.rowposition,"ACCYYMM"),
					 pv_sNoEmp:obj.getColumn(obj.rowposition,"NO_EMP"),
					 pv_sNmEmp:obj.getColumn(obj.rowposition,"NM_KORNAME")};
			break;
		default:
			sPop = "Pay::FPPayHis_p01.xfdl";
			oArgs = {pv_sYYMM:obj.getColumn(obj.rowposition,"ACCYYMM"),
					 pv_sNoEmp:obj.getColumn(obj.rowposition,"NO_EMP"),
					 pv_sNmEmp:obj.getColumn(obj.rowposition,"NM_KORNAME"),
					 pv_sISRCd:obj.getColumn(obj.rowposition,"ISRCORPCD"),
					 pv_sISRNm:obj.getColumn(obj.rowposition,"ISRCORPNM"),
					 pv_sConNO:obj.getColumn(obj.rowposition,"CONTACTNO")}; 
			
	}
		            
    comSys.openPopup(sPop, "FP_Pay_p01", oArgs);	
   
}

function fn_FPTeamOVHis_Pop(obj:Dataset){
	var sPop = "";
	var oArgs = "";

	sPop = "Pay::FPPayStandardList_p02.xfdl";
	oArgs = {pv_sYYMM:obj.getColumn(obj.rowposition,"ACCYYMM"),
			pv_sNoEmp:obj.getColumn(obj.rowposition,"NO_EMP")};
	comSys.openPopup(sPop, "FP_Pay_p02", oArgs);
}

function fn_FPTrans_Pop(obj:Dataset){
	var sPop = "";
	var oArgs = "";
 	var aData = div_search_fpext.exOrg_dept_fpext.getData();

	sPop = "Pay::FPTransferRequest_p01.xfdl";
	oArgs = {pv_sYYMM:obj.getColumn(0,"업적년월"),
			pv_sNoDept:obj.getColumn(0,"점포코드"),
			pv_sDeptLv1:aData[0].data,
			pv_sDeptLv2:aData[1].data,
			pv_sDeptLv3:aData[2].data};
	
	var rtn = comSys.openPopup(sPop, "FP_Pay_p03", oArgs);
    
    //trace(rtn);
    
    if(!Base.isEmpty(rtn))
    {
		return rtn;		//여기
    }
}
/**
 * 전체 체크
 */
 var gv_IsGridCheckAll = 0;
function gf_SetGridCheckAll(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	
	var v_Colid = obj.getCellProperty("body", e.col, "text").replace("bind:", "");
 	
 	gv_IsGridCheckAll = (gv_IsGridCheckAll ? 0 : 1);
// 	
// 	obj.setCellProperty( "Head", e.col, "expr", gv_IsGridCheckAll);
// 
// 	dsObj.enableevent = false;
// 	
 	for (var i=0; i<dsObj.getRowCount(); i++) {
 		dsObj.setColumn(i, v_Colid, gv_IsGridCheckAll);
 	}
	
// 	if(e.col == 1 && gv_IsGridCheckAll==0){
// 		for (var i=0; i<dsObj.getRowCount(); i++) {
// 			dsObj.setColumn(i, "데이터변경상태", "F");
// 		}
// 	}
// 	
// 	if(e.col == 1 && gv_IsGridCheckAll == 1){
// 		for (var i=0; i<dsObj.getRowCount(); i++) {
// 			dsObj.setColumn(i, "데이터변경상태", "T");
// 		}
// 	}
	
	obj.setCellProperty( "Head", e.cell, "expr", gv_IsGridCheckAll);
	//dsObj.enableevent = true;
				
}


/**
 * 선택된 조직 최종값
 */
 function fn_ogranLastVal()
{

   var aData = div_search_fpext.exOrg_dept_fpext.getData();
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
 * 총소득 재계산
 */
function fn_FinalAccReCalc(obj:Dataset, e:DSColChangeEventInfo)
{
	
	if (moncopy_seaching == false)
	{
		if (e.columnid == "ADD_AMOUNT" || e.columnid == "TAX_YN" || e.columnid == "DDT_YN" )
		{
			ds_pay.setColumn(e.row,"PAY_AMOUNT", Math.floor
                                                      (  ds_pay.getColumn(e.row,"CAL_AMOUNT")
                                                      +  ds_pay.getColumn(e.row,"ADD_AMOUNT") ));
		}
		
		if (e.columnid == "DDT_YN")
		{
			ds_pay.setColumn(e.row,"CAL_AMOUNT", -ds_pay.getColumn(e.row,"CAL_AMOUNT"));
            ds_pay.setColumn(e.row,"ADD_AMOUNT", -ds_pay.getColumn(e.row,"ADD_AMOUNT"));
                    
            ds_pay.setColumn(e.row,"PAY_AMOUNT", Math.floor
                                                       (  ds_pay.getColumn(e.row,"CAL_AMOUNT")
                                                      +   ds_pay.getColumn(e.row,"ADD_AMOUNT") ));
		}
	}
	
    //과세 산출수수료 합, 수수료가감 합
    var vTAXCALSUM = 0;
    var vTAXADDSUM = 0;
    
    for(i=0;i<= ds_pay.rowcount-1; i++){
        if (ds_pay.getColumn(i,"TAX_YN") == "1")
        {
            vTAXCALSUM += parseInt(ds_pay.getColumn(i,"CAL_AMOUNT"));
            vTAXADDSUM += parseInt(ds_pay.getColumn(i,"ADD_AMOUNT")==''?0:ds_pay.getColumn(i,"ADD_AMOUNT"));
        }
    }
    ds_total.setColumn(ds_total.rowposition,"PAY_TOTAL",vTAXCALSUM);
    ds_total.setColumn(ds_total.rowposition,"ADD_TOTAL",vTAXADDSUM);


    //비과세 수수료가감 합
    var vTAXDEDUCTADDSUM = 0;
    for(i=0;i<= ds_pay.rowcount-1; i++){
		
        if (ds_pay.getColumn(i,"TAX_YN") == "0")
        {
            vTAXDEDUCTADDSUM += parseInt(ds_pay.getColumn(i,"ADD_AMOUNT")==''?0:ds_pay.getColumn(i,"ADD_AMOUNT"));
            vTAXDEDUCTADDSUM += parseInt(ds_pay.getColumn(i,"CAL_AMOUNT"));
        }

    }
    ds_total.setColumn(ds_total.rowposition,"FREE_TOTAL",vTAXDEDUCTADDSUM);


    //정산수수료(과세표준)
    var vASSESSMENT = 0;
    vASSESSMENT = vTAXCALSUM + vTAXADDSUM;
    ds_total.setColumn(ds_total.rowposition,"ASSESSMENT",vASSESSMENT);
       
       
    //세금 및 실지급액
    var vIN_TAX = 0;
    var vRE_TAX = 0;
           
    if (Math.floor(vASSESSMENT * 0.03) <= 1000)
    {
        vIN_TAX = 0;
        vRE_TAX = 0;
                     
        ds_total.setColumn(0,"TAX_AMOUNT",vIN_TAX + vRE_TAX);
        ds_total.setColumn(0,"REALPAY_AMOUNT",Math.floor( ds_total.getColumn(0,"ASSESSMENT")
                                                      +   ds_total.getColumn(0,"FREE_TOTAL")
                                                      +   ds_total.getColumn(0,"FORWARD_AMOUNT")
                                                         ));
    }
    else
    {
        vIN_TAX = Math.floor((ds_total.getColumn(0,"ASSESSMENT") * 0.03) / 10) * 10;
        vRE_TAX = Math.floor((vIN_TAX * 0.1) / 10) * 10;
            
        ds_total.setColumn(0,"TAX_AMOUNT",vIN_TAX + vRE_TAX);
        ds_total.setColumn(0,"REALPAY_AMOUNT",Math.floor( ds_total.getColumn(0,"ASSESSMENT")
                                                      -   ds_total.getColumn(0,"TAX_AMOUNT")
                                                      +   ds_total.getColumn(0,"FREE_TOTAL")
                                                      +   ds_total.getColumn(0,"FORWARD_AMOUNT")
                                                         ));
    }
}

//ModifyCheck
function fn_ModifyCheck()
{
  if( comSys.isDsUpdateChk(ds_pay) ){ 	  
      
  	  if(confirm( "수정된 데이터가 있습니다. \n\n저장하시겠습니까?", "Question", "Question")){         
					
		  fn_save();
	  }	  
  } 
}

//정산버튼 표시 설정
//마감설정 반대 개념(미마감이면서 정산버튼활성일 때 정산가능하도록)
function fn_setAccountControlDisplay()
{
		var ableCalc = ds_calc.getColumn(0,'ABL_CALC');
		var displayCloseBtn = ds_calc.getColumn(0,'YN_CLOSEBTN');
		
		//저장, 삭제 버튼, 
		if (ableCalc == "F")		
		{
			div_search_fpext.btn_04.visible = false;		//ButtonBox5
			div_search_fpext.btn_05.visible = false;
			
			//pdp_commonBtn.btn_save.visible = false;
			//pdp_commonBtn.btn_delete.visible = false;
			
			fn_commonBtnControl("T","F","F");
			
			Div01.btn_01.visible = false;
			Div01.btn_02.visible = false;
			Div01.btn_03.visible = false;
			
			div_detail00.MaskEdit05.readonly = true;
			div_detail00.MaskEdit05.style.backgroundColor = "#E6E6E6";
			
			Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "normal");
			Div00.exGrid00.setCellProperty("Head", 1, "edittype", "none");
			Div00.exGrid00.setCellProperty("Head", 1, "expr", "");
			Div00.exGrid00.setCellProperty("Head", 1, "text", "√");
			
			Div01.exGrid01.readonly = true;
			
		}
		else
		{
			//G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
            //if (fv_sAuth == "00008" ||
            //    fv_sAuth == "00030" )
            if ( gv_orgAuthCode == '00' )
            {

                div_search_fpext.btn_04.visible = true;
                div_search_fpext.btn_05.visible = true;
                
                //pdp_commonBtn.btn_save.visible = true;
				//pdp_commonBtn.btn_delete.visible = true;
				
				fn_commonBtnControl("T","T","T");
                
                Div01.btn_01.visible = true;
				Div01.btn_02.visible = true;
				Div01.btn_03.visible = true;

                Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "0");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "");
                
				Div01.exGrid01.readonly = false;
            }
            //2014.12.29
            //산출 기능 활성화, 정산마감, V4정산반영 만 활성화
            //환수, 부? 가감 기능만 활성화
            //2016.04.22 감사, 자문 추가
            //A00대표이사=00001
            //A03감사(비상근)=00004
            //A05자문위원=00006
            //B00본부장=02001본부장A
            //B01본부사무국장=02003본부관리자A
            //C00지사장=04001지사장A
            //C01지사총무=04007지사총무A
            //C02지사관리자=04004지사관리자A
            //E00지점장=05001지점장A
            //E01지점총무=05007지점총무A
            //else if ((fv_sAuth == "00001") ||
            //         (fv_sAuth == "00004") ||
            //         (fv_sAuth == "00006") ||
            //         (fv_sAuth == "02001") ||
            //         (fv_sAuth == "02003") ||
            //         (fv_sAuth == "04001") ||
            //         (fv_sAuth == "04007") ||
            //         (fv_sAuth == "04004") ||
            //         (fv_sAuth == "05001") ||
            //         (fv_sAuth == "05007")  )
             else if ( gv_orgAuthCode == '02' ||
					   gv_orgAuthCode == '04' ||
					   gv_orgAuthCode == '05' )
            {

                div_search_fpext.btn_04.visible = false;
                div_search_fpext.btn_05.visible = true;

                //pdp_commonBtn.btn_save.visible = true;
				//pdp_commonBtn.btn_delete.visible = false;
				
				fn_commonBtnControl("T","T","F");
                
                Div01.btn_01.visible = true;
				Div01.btn_02.visible = true;
				Div01.btn_03.visible = true;

                Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "0");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "");
                
                Div01.exGrid01.readonly = false;
            }
            else 
            {
                div_search_fpext.btn_04.visible = false;		//ButtonBox5
                div_search_fpext.btn_05.visible = false;

                //pdp_commonBtn.btn_save.visible = false;
				//pdp_commonBtn.btn_delete.visible = false;
				
				fn_commonBtnControl("T","F","F");
                
                Div01.btn_01.visible = false;
				Div01.btn_02.visible = false;
				Div01.btn_03.visible = false;
                
                div_detail00.MaskEdit05.readonly = true;
				div_detail00.MaskEdit05.style.backgroundColor = "#E6E6E6";

                Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "normal");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "none");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "√");
                
                Div01.exGrid01.readonly = true;
          
            }

		}
		
		//마감버튼 표시 여부
		//
		if (displayCloseBtn == "T")
		{
			div_search_fpext.btn_06.visible = true;
		}
		else
		{
			div_search_fpext.btn_06.visible = false;
		}
}

//화면 컨트롤 표시권한 설정
function fn_setControlDisplay(vClosed)
{
	//마감된경우
    if (vClosed == "T")
    {
		div_search_fpext.btn_04.visible = false;		//ButtonBox5
        div_search_fpext.btn_05.visible = false;		//ButtonBox6
        div_search_fpext.btn_06.visible = false;

        //pdp_commonBtn.btn_save.visible = false;
		//pdp_commonBtn.btn_delete.visible = false;
		
		fn_commonBtnControl("T","F","F");
            
        Div01.btn_01.visible = false;
		Div01.btn_02.visible = false;
		Div01.btn_03.visible = false;
		
		div_detail00.MaskEdit05.readonly = true;
        div_detail00.MaskEdit05.style.backgroundColor = "#E6E6E6";
        
		Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "normal");
		Div00.exGrid00.setCellProperty("Head", 1, "edittype", "none");
		Div00.exGrid00.setCellProperty("Head", 1, "expr", "");
		Div00.exGrid00.setCellProperty("Head", 1, "text", "√");
			
		Div01.exGrid01.readonly = true;

    }
    else
    {
			//G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
            //if (fv_sAuth == "00008" ||
            //    fv_sAuth == "00030" )
            if ( gv_orgAuthCode == '00' )
            {
				div_search_fpext.btn_04.visible = true;
				div_search_fpext.btn_05.visible = true;
				div_search_fpext.btn_06.visible = true;

                //pdp_commonBtn.btn_save.visible = false;
				//pdp_commonBtn.btn_delete.visible = false;
				
				fn_commonBtnControl("T","F","F");				
                
                Div01.btn_01.visible = false;
				Div01.btn_02.visible = false;
				Div01.btn_03.visible = false;

                Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "normal");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "none");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "√");
		
                Div01.exGrid01.readonly = false;
            }

            //2014.12.29
            //산출 기능 활성화, 정산마감, V4정산반영 만 활성화
            //환수, 부? 가감 기능만 활성화
            //2016.04.22 감사, 자문 추가
            //A00대표이사=00001
            //A03감사(비상근)=00004
            //A05자문위원=00006
            //B00본부장=02001본부장A
            //B01본부사무국장=02003본부관리자A
            //C00지사장=04001지사장A
            //C01지사총무=04007지사총무A
            //C02지사관리자=04004지사관리자A
            //E00지점장=05001지점장A
            //E01지점총무=05007지점총무A
            // 2017030s s 본사 차장권한이 들어오면서 화면에서 제대로 캐어하지 못함(00021)
            //else if ((fv_sAuth == "00001") ||
            //         (fv_sAuth == "00004") ||
            //         (fv_sAuth == "00006") ||
            //         (fv_sAuth == "02001") ||
            //         (fv_sAuth == "02003") ||
            //         (fv_sAuth == "04001") ||
            //         (fv_sAuth == "04007") ||
            //         (fv_sAuth == "04004") ||
            //         (fv_sAuth == "05001") ||
            //         (fv_sAuth == "05007") ||
            //         (fv_sAuth == "00021"))
            else if ( gv_orgAuthCode == '02' ||
					  gv_orgAuthCode == '04' ||
					  gv_orgAuthCode == '05' )
            {
                div_search_fpext.btn_04.visible = false;
                div_search_fpext.btn_05.visible = true;
                div_search_fpext.btn_06.visible = true;

                //pdp_commonBtn.btn_save.visible = true;
				//pdp_commonBtn.btn_delete.visible = false;
				
				fn_commonBtnControl("T","T","F");
                
                Div01.btn_01.visible = true;
				Div01.btn_02.visible = true;
				Div01.btn_03.visible = true;
				
				Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "checkbox");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "0");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "");
				
                Div01.exGrid01.readonly = false;
            }
            else 
            {
                div_search_fpext.btn_04.visible = false;
                div_search_fpext.btn_05.visible = false;
                div_search_fpext.btn_06.visible = false;

                //pdp_commonBtn.btn_save.visible = false;
				//pdp_commonBtn.btn_delete.visible = false;
				
				fn_commonBtnControl("T","F","F");
                
                Div01.btn_01.visible = false;
				Div01.btn_02.visible = false;
				Div01.btn_03.visible = false;
                
                div_detail00.MaskEdit05.readonly = true;
				div_detail00.MaskEdit05.style.backgroundColor = "#E6E6E6";

                Div00.exGrid00.setCellProperty("Head", 1, "displaytype", "normal");
				Div00.exGrid00.setCellProperty("Head", 1, "edittype", "none");
				Div00.exGrid00.setCellProperty("Head", 1, "expr", "");
				Div00.exGrid00.setCellProperty("Head", 1, "text", "√");
                
                Div01.exGrid01.readonly = true;
             }
        }
    
}

function fn_commonBtnControl(sSch, sSve, sDte)
{

	var bindlist1 = form.components;
	for(var i=0; i<bindlist1.length;i++){
		if(bindlist1[i] == "[object Div]"){	
			var bindlist2 = bindlist1[i].components;
			for(var j=0; j<bindlist2.length;j++){
				if(bindlist2[j] == "[object Button]"){				
					if (bindlist2[j].text == "조회"){
						if ( sSch == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}						
					} else if (bindlist2[j].text == "저장") {
						//trace(sSve);
						if ( sSve == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}
					} else if (bindlist2[j].text == "삭제") {
						if ( sDte == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}
					}
				}
			}
		}
	}

}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
 * 상세조회
 */
function fn_searchDetail()
{
	var sYYMM 	= div_search_fpext.cp_monthCal00.getData();
	var sNO_EMP	= ds_person.getColumn(ds_person.rowposition,"사원코드");
			
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_Total_s", false);
		fsp_addSearch("pay:FPInComeCalcPgm_Pay_s", false);
		fsp_addSearch("pay:FPInComeCalcPgm_tab00_s", false);
		fsp_addSearch("pay:FPInComeCalcPgm_tab01_s", false);
		fsp_addSearch("pay:FPInComeCalcPgm_tab02_s", false);
		fsp_addSearch("pay:FPInComeCalcPgm_tab03_s", false);
		
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_total=ds_output1"	// outDs
			  +" ds_pay=ds_output2"
			  +" ds_tab00=ds_output3"
			  +" ds_tab01=ds_output4"
			  +" ds_tab02=ds_output5"
			  +" ds_tab03=ds_output6"
			,"ACCYYMM="+sYYMM+" NO_EMP="+sNO_EMP// args 
			,"fn_afterSearch2"
			,true
			);
			
		//버튼활성화
		//2015.04.23 마감여부만 체크
		
		//trace(ds_person.getColumn(ds_person.rowposition,"마감여부"));
		
        if ( ds_person.getColumn(ds_person.rowposition,"마감여부") == "T")
            fn_setControlDisplay("T");
        else
            fn_setControlDisplay("F");
        //정산기능 버튼 매번 체크
        fn_ableCalc();
}


/**
 * 정산대상 전체 선택
 */
function exGrid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	//trace(e.col);
	
	if (e.col == 1 && obj.getCellProperty("Head",1,"edittype") == "checkbox") {
		gf_SetGridCheckAll(obj, e);
	}
}

/**
 * 표준FP수수료 팝업창 불러오기
 */
function exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sFP_Pay = ds_pay.getColumn(ds_pay.rowposition,"ACCITEMNAME");
	
	if(sFP_Pay == "표준FP수수료"){
		fn_FPpayHis_Pop(ds_pay);
	}
	else if(sFP_Pay == "팀장OV"){
		fn_FPTeamOVHis_Pop(ds_pay);
	}
}

/**
 * 탭이동시 해당 데이터셋 건수 반영
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fn_afterSearch2();
}

/**
 * 전체 배치
 */
function fn_FPaccountBatchAll()
{
	if(comSys.showMsg("전체 배치는 시간이 많이 소요됩니다. \n\n마감처리 등 지사에서 FP단위정산을 못하게 환경설정 후 진행해주시기 바랍니다. \n\n진행하시겠습니까?","Q"))
    {
		 var today = Base.date.getDate();
		 var vDay = today.substring(0,8);
		 var strACCYYMM = div_search_fpext.cp_monthCal00.cal_Month.getYear().toString() + div_search_fpext.cp_monthCal00.cal_Month.getMonth().toString();

		 //trace("업적년월="+strACCYYMM+" DT_SCHEDULE="+vDay+" 작업자="+gv_userId);
		
		var objDate = new Date();
		sTime = objDate.toFormatString("%Y-%m-%d %H:%M:%S");
		
		//타임아웃 설정 30분
		application.httptimeout = 1800;
		
		fsp_clear();
		fsp_addSingle("pay:FPInComeCalcPgm_batchAll", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""								// inDs
			,""								// outDs
			,"업적년월="+strACCYYMM+" DT_SCHEDULE="+vDay+" 작업자="+gv_userId	// args
			,"fn_afterFPaccountBatchAll"
			,false
			,false
			,false
			);
    }
}
/**
 * 지사 사용자 수수료 정산
 */
function fn_jisaFPaccount()
{
	// 20170403 s 작업 전에 재차 확인
	if(confirm("추가정산을 확인하셨습니까?\n\n추가정산 시 추가수수료가 지급됩니다.") == false)
	{
		return;
	}
		
	if (ds_person.rowcount == 0)
    {
        comSys.showMsg("I0011","I");
        return;
    }
    
    //trace(ds_person.getColumn(0,"데이터변경상태"));
    
    //선택한 정산대상자가 최소한 한건 존재하는지 체크
    var chkyn = "F";
    
    for(var i=0;i< ds_person.rowcount; i++){
		if (ds_person.getColumn(i,"데이터변경상태") == 1){
			chkyn = "T";
			break;
		}
    }
    
    //trace("데이터변경상태="+chkyn);
    
    if(chkyn == "F") 
    {
        comSys.showMsg("선택된 자료가 없습니다.","W");
        return;
    }
    
    var j = 0;
    ds_person_fsp.clearData();
    for (var i = 0; i<ds_person.rowcount ; i++)
    {
		//trace(ds_person.getColumn(i,"데이터변경상태"));
		
		if (ds_person.getColumn(i,"데이터변경상태") == "1")
		{
			ds_person_fsp.addRow();
			ds_person_fsp.copyRow(j, ds_person, i, "업적년월=업적년월, 점포코드=점포코드, 사원코드=사원코드")
			j = j + 1;
		}
		
    }   
    
    //trace(ds_person_fsp.saveXML());
    
    
    if(comSys.showMsg("정산처리 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addMulti("pay:FPInComeCalcPgm_batchUSR", "", 0, "", "B");
		//fsp_addSingle("pay:FPInComeCalcPgm_batchUSR", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_person_fsp"			// inDs
			,""								// outDs
			,"등록사원코드="+gv_userId	// args
			,"fn_afterBatchJisa"
			,true
			);
    }
}

/**
 * FP수수료 단위정산
 */
function fn_FPaccount()
{
	if (ds_person.rowcount == 0)
    {
        comSys.showMsg("I0011","I");
        return;
    }
    
    //trace(ds_person.getColumn(0,"데이터변경상태"));
    
    //선택한 정산대상자가 최소한 한건 존재하는지 체크
    var chkyn = "F";
    
    for(var i=0;i< ds_person.rowcount; i++){
		if (ds_person.getColumn(i,"데이터변경상태") == 1){
			chkyn = "T";
			break;
		}
    }
    
    //trace("데이터변경상태="+chkyn);
    
    if(chkyn == "F") 
    {
        comSys.showMsg("선택된 자료가 없습니다.","W");
        return;
    }
    
    //trace(ds_person.saveXML());
    
    var j = 0;
    ds_person_fsp.clearData();
    for (var i = 0; i<ds_person.rowcount ; i++)
    {
		//trace(ds_person.getColumn(i,"데이터변경상태"));
		
		if (ds_person.getColumn(i,"데이터변경상태") == "1")
		{
			ds_person_fsp.addRow();
			ds_person_fsp.copyRow(j, ds_person, i, "업적년월=업적년월, 점포코드=점포코드, 사원코드=사원코드")
			j = j + 1;
		}
		
    }    
    
    if(comSys.showMsg("정산처리 하시겠습니까?","Q"))
    {
		fsp_clear();
		//fsp_addMulti("pay:FPInComeCalcPgm_batch", "", 0, "", "N");
		fsp_addMulti("pay:FPInComeCalcPgm_iu", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"ds_input=ds_person_fsp"		// inDs
			,""								// outDs
			,"등록사원코드="+gv_userId	// args
			,"fn_afterBatch"
			,true
			);
    }
}

/**
 * 정산마감
 */
function fn_btnClose()
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(ds_person.rowcount == 0)
    {
        comSys.showMsg("I0011","I");
        return;
    }
    
    if (ds_person.getColumn(ds_person.rowposition,"마감여부") == "T")
    {
		comSys.showMsg("이미 마감된 지점입니다.","I");
		return;
	}
	
	//지점선택필수
 	var aData = div_search_fpext.exOrg_dept_fpext.getData();
 	
	if (Base.isEmpty(aData[2].code))
    {
         comSys.showMsg("등록할 지점을 선택하세요","I");
         return;
    }
    
    var sYYMM 	=	ds_person.getColumn(ds_person.rowposition,"업적년월");
    
	ds_input.setColumn(0,'업적년월',sYYMM);
	ds_input.setColumn(0,'점포코드','');
	ds_input.setColumn(0,'등록사원코드','');
	
	//trace(ds_input);
	
		//마감 가능 상태 체크
		fsp_clear();
		fsp_addSearch("pay:FPInComeCalcPgm_close_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_close=ds_output"	// outDs
			,""						// args 
			,"fn_aftercloseCheck"
			,true
			);
		
	
		
}

//그리드 엔터 입력시 편집모드에서 포커스 상태로 전환
function exGrid01_onenterdown(obj:Grid, e:GridEditEventInfo)
{
	obj.showEditor(false);
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//trace(e.col);
}


function Splitter00_onsplittermoved(obj:Splitter,  e:MouseEventInfo)
{
	if(Splitter00.position2.top < 325){ 
		Splitter00.position2.top = 325; 
		return; 
	} else if(Splitter00.position2.top > 620){ 
		Splitter00.position2.top = 620; 
		return; 
	}
}



function Splitter01_onsplittermoved(obj:Splitter,  e:MouseEventInfo)
{
	if(Splitter01.position2.left < 200){ 
		Splitter01.position2.left = 200; 
		return; 
	} else if(Splitter01.position2.left > 1000){ 
		Splitter01.position2.left = 1000; 
		return; 
	}
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam;
	var sheetNam;
	var tabGbn = Tab00.tabindex;
	
	if (tabGbn == 0){
	    GridNam = Tab00.tabpage1.exGrid00;
	}
	if (tabGbn == 1){
	    GridNam = Tab00.tabpage2.exGrid00;
	}
	if (tabGbn == 2){
	    GridNam = Tab00.tabpage3.exGrid00;
	}
	if (tabGbn == 3){
	    GridNam = Tab00.tabpage4.exGrid00;
	}
	 
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function Div01_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
    var GridNam = Div01.exGrid01;
	var sheetNam = "수수료내역";
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "",sheetNam,false);   
    }
}


