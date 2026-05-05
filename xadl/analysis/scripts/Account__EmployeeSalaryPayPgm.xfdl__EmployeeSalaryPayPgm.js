/********************************************************************************
 * Name			: EmployeeSalaryPayPgm.xfdl
 * Title		: 내근직 급여
 * Desc			: 내근직급여
 * 작성자		: 손혜진
 * 작성일		: 2016.04.19
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

var fv_deptLevel = 3;
var fv_Date;

var fv_TabGbn = "";
 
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
	
// 	//밸리데이션 설정
// 	
// 	Tab00.tabpage1.exGrid00.valid = "DOC_TYPE|required^DOC_NUMBER|required^RLT_ORGAN|required^DOC_TITLE|required";
// 	Tab00.tabpage2.exGrid00.valid = "DOC_TYPE|required^CLASS_DOC1|required^CLASS_DOC2|required^CLASS_DOC3|required";
// 	Tab00.tabpage3.exGrid00.valid = "DOC_NUMBER|required^DOC_TITLE|required^APP_NO_EMP|required";
    
	//공통코드 설정
	var param = [
			
			{code:"IS172", dsName:"ds_IS172", selecttype:"A", targetObj:div_search.cbo_confirm} // 상태
	        ,{code:"IS10", dsName:"ds_IS10", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"CD_JOBRES",edit:"false"} // 상태
	        ,{code:"IS172", dsName:"ds_IS172_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"YN_CONFIRM"} // 상태

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	//Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	 
    if(gv_orgAuthCode != '00'){
		Tab00.tabpage1.exGrid00.deleteContentsCol("left", 5, false); //주민번호는 본사에서만 보이게
		//exGrid00.deleteContentsCol(2);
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

	fv_TabGbn  = Tab00.tabindex;
	
	var sDeptCd = fn_ogranLastVal();
		fv_Date = div_search.cp_monthCal00.getData();
	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);
 	var sConfirm  = comSys.transNullToEmpty(div_search.cbo_confirm.value);
	
	
	var sOutds = "";
	
		ds_input.setColumn(0,"TABINDEX",fv_TabGbn); 
		ds_input.setColumn(0,"CD_DEPT",sDeptCd); 
		ds_input.setColumn(0,"PAY_YYMM",fv_Date); 	
		ds_input.setColumn(0,"YN_SEND",sStatus); 	
		ds_input.setColumn(0,"YN_CONFIRM",sConfirm);
	 
	 
	 switch(fv_TabGbn){
		case "0":
			sOutds = "ds_tab00=ds_output";
			break;
		case "1":
			sOutds = "ds_tab01=ds_output";
			break;
		default:;
		
		}
		
		fsp_clear();
		fsp_addSearch("account:EmployeeSalaryPayPgm_s", false);
		// connect the server 
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds	// outDs
			,"" // args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var sUPgbn = div_search.chk_update.value;
	var sDsGbn,sInds; //업데이트체크 ds구분, ds_input  
		fv_TabGbn = Tab00.tabindex;
	 
	 switch(fv_TabGbn){
		case "0":
			sDsGbn = comSys.isDsUpdateChk(ds_tab00);
			sInds = "ds_input=ds_tab00:U";	
			break;
		case "2":
			sDsGbn = comSys.isDsUpdateChk(ds_tab02);
			sInds = "ds_input=ds_tab01:U";
			break;
		default:;
		}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!sDsGbn)
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
    
    
    //밸리데이션 체크
   if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;
   if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
   
 

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "account:EmployeeSalaryPayPgm_iu"	// insert
			, "account:EmployeeSalaryPayPgm_iu"	// update
			, "account:EmployeeSalaryPayPgm_d" // delete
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
			,sInds 	// inDs
			,""	// outDs
			,"OVER_WRITE="+sUPgbn	// args 
			,"fn_afterSave"
			,false
		);
	}
}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(obj.name == "btn_01"){	
		ds_tab00.enableevent = false;
		ds_tab00.deleteRow(ds_tab00.rowposition);
		ds_tab00.enableevent = true;
	}else if(obj.name == "btn_12"){
		//저장하시겠습니까 질의
		if(comSys.showMsg("전체삭제하시겠습니까?","Q"))
		{
			ds_tab00.enableevent = false;
			ds_tab00.deleteAll();
			ds_tab00.enableevent = true;
		}
	}
	
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	fv_TabGbn	= Tab00.tabindex;   
	var sGrid	= "";
	
	switch(fv_TabGbn){
		case "0":
			sGrid = Tab00.tabpage1.exGrid00;

			break;
		case "1":
			sGrid = Tab00.tabpage2.exGrid00;
			break; 
		}


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sGrid, "","Sheet1",false);   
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
	fv_TabGbn = Tab00.tabindex;
	
	switch(fv_TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		}

}

/**
 * 엑셀 업로드 콜백
 */
function fn_afterSearch2(ErrorCode, ErrorMsg, TrId)
{	

		var sCD_DEPT, sNM_DEPT, sNM_EMP, sCD_JOBS, sDT_COENT, sDT_RETIRE, sNO_RES
			, sNM_BANK, sACCOUNTNUM, sDEPOSITOR, sBASE_SALARY, sNOTAX_FOOD, sNOTAX_CAR
			, sBONUS_AMT, sPREPAY_AMT, sETC_AMT, sPS_FOURINS1, sPS_FOURINS2, sPS_FOURINS3
			, sPS_FOURINS4, sTAX_INCOME, sTAX_AREA, sTAX_RURAL, sRTNTAX_INCOME, sRTNTAX_AREA
			, sETC_DEDUCT, sCP_FOURINS1, sCP_FOURINS2, sCP_FOURINS3, sCP_FOURINS4, sCP_FOURINS5
			, sRETIRE_FUND, sADD_DEDUCT, sPAY_TOTAL, sPERS_TOTAL, sCORP_TOTAL, sDEDUCT_TOTAL, sSALARY_AMOUNT
			
	    
		sCD_DEPT 		= ds_sawon.getColumn(0,"점포코드");
		sNM_DEPT		= ds_sawon.getColumn(0,"점포명");
		
		sNM_EMP			= ds_sawon.getColumn(0,"사원명");
		
		sDT_COENT 		= ds_sawon.getColumn(0,"입사일자");
		sDT_RETIRE 		= ds_sawon.getColumn(0,"퇴직일자");
		
		sCD_JOBS 		= ds_sawon.getColumn(0,"직책코드");
		sNO_RES 		= ds_sawon.getColumn(0,"주민번호");
		
		sNM_BANK 		= ds_sawon.getColumn(0,"은행명");
		sACCOUNTNUM 	= ds_sawon.getColumn(0,"계좌번호");
		sDEPOSITOR 		= ds_sawon.getColumn(0,"예금주");
		
		sBASE_SALARY 	= ds_sawon.getColumn(0,"BASE_SALARY");
		sNOTAX_FOOD		= ds_sawon.getColumn(0,"NOTAX_FOOD");
		sNOTAX_CAR 		= ds_sawon.getColumn(0,"NOTAX_CAR");
		sBONUS_AMT 		= ds_sawon.getColumn(0,"BONUS_AMT");
		sPREPAY_AMT 	= ds_sawon.getColumn(0,"PREPAY_AMT");
		sETC_AMT 		= ds_sawon.getColumn(0,"ETC_AMT");
		sPS_FOURINS1	= ds_sawon.getColumn(0,"PS_FOURINS1");
		sPS_FOURINS2	= ds_sawon.getColumn(0,"PS_FOURINS2");
		sPS_FOURINS3	= ds_sawon.getColumn(0,"PS_FOURINS3");
		sPS_FOURINS4	= ds_sawon.getColumn(0,"PS_FOURINS4");
		sTAX_INCOME 	= ds_sawon.getColumn(0,"TAX_INCOME");
		sTAX_AREA		= ds_sawon.getColumn(0,"TAX_AREA");
		sTAX_RURAL		= ds_sawon.getColumn(0,"TAX_RURAL");
		sRTNTAX_INCOME 	= ds_sawon.getColumn(0,"RTNTAX_INCOME");
		sRTNTAX_AREA	= ds_sawon.getColumn(0,"RTNTAX_AREA");
		sETC_DEDUCT		= ds_sawon.getColumn(0,"ETC_DEDUCT");	
		sCP_FOURINS1	= ds_sawon.getColumn(0,"CP_FOURINS1");
		sCP_FOURINS2	= ds_sawon.getColumn(0,"CP_FOURINS2");	
		sCP_FOURINS3	= ds_sawon.getColumn(0,"CP_FOURINS3");	
		sCP_FOURINS4	= ds_sawon.getColumn(0,"CP_FOURINS4");	
		sCP_FOURINS5	= ds_sawon.getColumn(0,"CP_FOURINS5");	
		sRETIRE_FUND	= ds_sawon.getColumn(0,"RETIRE_FUND");	
		sADD_DEDUCT		= ds_sawon.getColumn(0,"ADD_DEDUCT");
		sPAY_TOTAL		= ds_sawon.getColumn(0,"PAY_TOTAL");
		sPERS_TOTAL		= ds_sawon.getColumn(0,"PERS_TOTAL");	
		sCORP_TOTAL		= ds_sawon.getColumn(0,"CORP_TOTAL");
		sDEDUCT_TOTAL	= ds_sawon.getColumn(0,"DEDUCT_TOTAL");	
		sSALARY_AMOUNT	= ds_sawon.getColumn(0,"SALARY_AMOUNT");	
        
	
		ds_tab00.setColumn(TrId,"YN_SEND","F");
		
		ds_tab00.setColumn(TrId,"CD_BRANCH",sCD_DEPT);
		ds_tab00.setColumn(TrId,"지점명",sNM_DEPT);
		
		ds_tab00.setColumn(TrId,"NM_KORNAME",sNM_EMP);
		
		ds_tab00.setColumn(TrId,"DT_COENT",sDT_COENT);
		ds_tab00.setColumn(TrId,"DT_RETIRE",sDT_RETIRE);
		
		ds_tab00.setColumn(TrId,"CD_JOBRES",sCD_JOBS);
		ds_tab00.setColumn(TrId,"NO_RES",sNO_RES);
		
		ds_tab00.setColumn(TrId,"BANK_NAME",sNM_BANK);
		ds_tab00.setColumn(TrId,"ACCOUNTNUM",sACCOUNTNUM);
		ds_tab00.setColumn(TrId,"DEPOSITOR",sDEPOSITOR);
		
		ds_tab00.setColumn(TrId,"BASE_SALARY",sBASE_SALARY);
		ds_tab00.setColumn(TrId,"NOTAX_FOOD",sNOTAX_FOOD);
		ds_tab00.setColumn(TrId,"NOTAX_CAR",sNOTAX_CAR);
		ds_tab00.setColumn(TrId,"BONUS_AMT",sBONUS_AMT);
		ds_tab00.setColumn(TrId,"PREPAY_AMT",sPREPAY_AMT);
		ds_tab00.setColumn(TrId,"ETC_AMT",sETC_AMT);
		ds_tab00.setColumn(TrId,"PS_FOURINS1",sPS_FOURINS1);
		ds_tab00.setColumn(TrId,"PS_FOURINS2",sPS_FOURINS2);
		ds_tab00.setColumn(TrId,"PS_FOURINS3",sPS_FOURINS3);
		ds_tab00.setColumn(TrId,"PS_FOURINS4",sPS_FOURINS4);
		ds_tab00.setColumn(TrId,"TAX_INCOME",sTAX_INCOME);
		ds_tab00.setColumn(TrId,"TAX_AREA",sTAX_AREA);
		ds_tab00.setColumn(TrId,"TAX_RURAL",sTAX_RURAL);
		ds_tab00.setColumn(TrId,"RTNTAX_INCOME",sRTNTAX_INCOME);
		ds_tab00.setColumn(TrId,"RTNTAX_AREA",sRTNTAX_AREA);
		ds_tab00.setColumn(TrId,"ETC_DEDUCT",sETC_DEDUCT);
		ds_tab00.setColumn(TrId,"CP_FOURINS1",sCP_FOURINS1);
		ds_tab00.setColumn(TrId,"CP_FOURINS2",sCP_FOURINS2);
		ds_tab00.setColumn(TrId,"CP_FOURINS3",sCP_FOURINS3);
		ds_tab00.setColumn(TrId,"CP_FOURINS4",sCP_FOURINS4);
		ds_tab00.setColumn(TrId,"CP_FOURINS5",sCP_FOURINS5);
		ds_tab00.setColumn(TrId,"RETIRE_FUND",sRETIRE_FUND);
		ds_tab00.setColumn(TrId,"ADD_DEDUCT",sADD_DEDUCT);
		ds_tab00.setColumn(TrId,"PAY_TOTAL",sPAY_TOTAL);
		ds_tab00.setColumn(TrId,"PERS_TOTAL",sPERS_TOTAL);
		ds_tab00.setColumn(TrId,"CORP_TOTAL",sCORP_TOTAL);
		ds_tab00.setColumn(TrId,"DEDUCT_TOTAL",sDEDUCT_TOTAL);
		ds_tab00.setColumn(TrId,"SALARY_AMOUNT",sSALARY_AMOUNT);
}

/**
 * 송금파일 콜백
 */
function fn_afterSearch3(ErrorCode, ErrorMsg)
{	

if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
   }
}


/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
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
      sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
   
 } 
 
 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();

	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		//fv_saveBtn.enable = true;
	}
    
    this.setWaitCursor(false, true);
    
    fn_SawonData();
}


/**
 * 엑셀 업로드시 사원 정보 가져오기
 */
function fn_SawonData()
{
	var sNo_Emp = '';
	
	for (var i=0; i<ds_tab00.getRowCount(); i++) {
		sNo_Emp = ds_tab00.getColumn(i,"NO_EMP");
	

		     	fsp_clear();
				fsp_addSearch("account:EmployeeSalaryPayPgm_Sawon_s", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_sawon=ds_output"	// outDs
					,"NO_EMP="+sNo_Emp// args 
					,"fn_afterSearch2"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,i  //서비스요청 ID
					);
			}
}



 /**
 * 마감 체크
 */
function fn_CloseCheck(sBtn)
{	
		fv_Date = div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSearch("account:EmployeeSalaryPayPgm_close_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_close=ds_output"	// outDs
			,"PAY_YYMM="+fv_Date// args 
			,"fn_Batch"
			,true
			,false  //isNotShow
			,true  //isSync
			,sBtn  //서비스요청 ID
			);
}


/**
 * 일괄생성, 전월복사, 추가생성 
 */
function fn_Batch(ErrorCode, ErrorMsg, TrId)
{	
	var sName="";
	fv_Date = div_search.cp_monthCal00.getData();

	switch(TrId){
		case "btn_06":
				sName = "일괄생성"
			break;
		case "btn_05":
				sName = "전월복사"
			break;
		case "btn_04":
				sName = "추가생성"
			break;
			
	}
	
	// 마감 체크
	var sColseCK = ds_close.getColumn(0,"CLOSE_YN");
	var sDate = div_search.cp_monthCal00.getData();
	
	if(sColseCK == 'T'){
		 alert("'"+sDate+"'"+"의 "+sName+"은(는) 마감되었습니다.");
		 return;
	} 
	
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+fv_Date+"'"+" 해당 년월의 "+sName+"을(를) 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSingle("account:EmployeeSalaryPayPgm_Batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"gbn="+TrId+" PAY_YYMM="+fv_Date// args 
			,"fn_afterSave"
			,false
		);
	}
	
	
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_tab00);
	
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_list00, "내근직급여_양식", "Sheet1", false);
}



/**
 * 탭이동시 
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabGbn = Tab00.tabindex;
	
	switch(fv_TabGbn){
		case 0:
			btn_01.visible = true;
			Div00.visible = true;
			Div01.visible = true;
			Div02.visible = true;
			break;
		case 1:
			btn_01.visible = false;
			Div00.visible = false;
			Div01.visible = false;
			Div02.visible = false;
			break;
	}
	
}


/**
 * 일괄 지급,미지급 처리
 */
function btn_Pay(obj:Button,  e:ClickEventInfo)
{
	var sYN="";
	
	switch(obj.name){
		case "btn_02":
			sYN = "T";
			break;
		case "btn_03":
			sYN = "F"//ds_tab00.getColumn(i,"ord_YN_SEND");
			break;
			
	}
	
	for (var i=0; i<ds_tab00.getRowCount(); i++) {
		ds_tab00.setColumn(i, "YN_SEND", sYN);
		}
}



/**
 * 마감등록 
 */
function Div01_btn_09_onclick(obj:Button,  e:ClickEventInfo)
{
	fv_Date = div_search.cp_monthCal00.getData();

	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+fv_Date+"'"+" 해당 년월의 마감등록을 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSingle("account:EmployeeSalaryPayPgm_close_iu", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"PAY_YYMM="+fv_Date	// args 
			,""
			,false
		);
	}
	
}


/**
 * 송금파일
 */
function Div01_btn_07_onclick(obj:Button,  e:ClickEventInfo)
{
	
	
	var sDeptCd = fn_ogranLastVal();
		fv_Date = div_search.cp_monthCal00.getData();
	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);
 	var sConfirm  = comSys.transNullToEmpty(div_search.cbo_confirm.value);
 
		ds_input.setColumn(0,"CD_DEPT",sDeptCd); 
		ds_input.setColumn(0,"PAY_YYMM",fv_Date); 	
		ds_input.setColumn(0,"YN_SEND",sStatus); 
		ds_input.setColumn(0,"YN_CONFIRM",sConfirm); 
	
	fsp_clear();
	fsp_addSearch("account:EmployeeSalaryPayPgm_Transfer_s", false);
	// connect the server 
	
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_transfer=ds_output"	// outDs
		,"" // args 
		,"fn_afterSearch3"
		,true
		);
}

/**
 * 일괄생성, 전월복사, 추가생성 
 */
function fn_Btn_Batch(obj:Button,  e:ClickEventInfo)
{	
	fn_CloseCheck(obj.name);
}

function Div00_rdo_subsum_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value == 'T'){
		ds_tab00.keystring = "G:CD_BRANCH,S:+순서2";
	}else{
		ds_tab00.keystring = "";
	}
}

/**
 * 급여명세서 출력
 */
function Div01_btn_08_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_tab00.rowcount == 0) return;
	
	var sYYMM = ds_tab00.getColumn(ds_tab00.rowposition,"PAY_YYMM");
	var sNO_EMP = ds_tab00.getColumn(ds_tab00.rowposition,"NO_EMP");

	fsp_clear();
	fsp_addSearch("account:EmployeeSalaryPayPgm_report", false);
	// connect the server 
	
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_report=ds_out_report"	// outDs
		,"업적년월="+sYYMM+" 사원코드="+sNO_EMP // args 
		,"fn_afterReport"
		,true
		);
}

/**
 * 내근직 급여 리포트 콜백
 */
function fn_afterReport()
{
	var  sAuthYN = "F";
	if(gv_orgAuthCode == '00'){
		sAuthYN = "T";
	}
	
	var oArgs = {  
				 pv_dataset:ds_report,
				 pv_AuthYN:sAuthYN
	            };  
	             
    var rtn = comSys.openPopup("Report::Report_EmployeeSalaryPayPgm_p01.xfdl", "Report_EmployeeSalaryPayPgm_p01", oArgs,"resizable=true,modeless=true");	
}


function ds_tab00_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "BASE_SALARY" 	|| e.columnid == "NOTAX_FOOD" 	|| e.columnid == "NOTAX_CAR" 	|| e.columnid == "BONUS_AMT" 	|| 
	   e.columnid == "PREPAY_AMT" 	|| e.columnid == "ETC_AMT" 		|| e.columnid == "PS_FOURINS1" 	|| e.columnid == "PS_FOURINS2"	||
	   e.columnid == "PS_FOURINS3" 	|| e.columnid == "PS_FOURINS4" 	|| e.columnid == "TAX_INCOME" 	|| e.columnid == "TAX_AREA" 	||
       e.columnid == "TAX_RURAL" 	|| e.columnid == "RTNTAX_INCOME"|| e.columnid == "RTNTAX_AREA" 	|| e.columnid == "ETC_DEDUCT" 	|| 
       e.columnid == "CP_FOURINS1"  || e.columnid == "CP_FOURINS2" 	|| e.columnid == "CP_FOURINS3" 	|| e.columnid == "CP_FOURINS4" 	|| 
       e.columnid == "CP_FOURINS5" 	|| e.columnid == "RETIRE_FUND" 	|| e.columnid == "ADD_DEDUCT" 	|| e.columnid == "PAY_TOTAL" 	||
       e.columnid == "PERS_TOTAL" 	|| e.columnid == "CORP_TOTAL" 	|| e.columnid == "DEDUCT_TOTAL" || e.columnid == "SALARY_AMOUNT" )
       {
			//지급총액
			ds_tab00.setColumn(e.row,"PAY_TOTAL",  ds_tab00.getColumn(e.row,"BASE_SALARY")
                                                + ds_tab00.getColumn(e.row,"NOTAX_FOOD")
                                                + ds_tab00.getColumn(e.row,"NOTAX_CAR"));
            //본인부담합계
            ds_tab00.setColumn(e.row,"PERS_TOTAL",  ds_tab00.getColumn(e.row,"PS_FOURINS1")
                                               + ds_tab00.getColumn(e.row,"PS_FOURINS2")
                                               + ds_tab00.getColumn(e.row,"PS_FOURINS3")
                                               + ds_tab00.getColumn(e.row,"PS_FOURINS4")
                                               + ds_tab00.getColumn(e.row,"TAX_INCOME")
                                               + ds_tab00.getColumn(e.row,"TAX_AREA")
                                               + ds_tab00.getColumn(e.row,"ETC_DEDUCT"));
            //회사부담합계                                           
            ds_tab00.setColumn(e.row,"CORP_TOTAL",ds_tab00.getColumn(e.row,"CP_FOURINS1")
                                               + ds_tab00.getColumn(e.row,"CP_FOURINS2")
                                               + ds_tab00.getColumn(e.row,"CP_FOURINS3")
                                               + ds_tab00.getColumn(e.row,"CP_FOURINS4")
                                               + ds_tab00.getColumn(e.row,"CP_FOURINS5")
                                               + ds_tab00.getColumn(e.row,"RETIRE_FUND")
                                               + ds_tab00.getColumn(e.row,"ADD_DEDUCT"));
            //공제총액                                                
            ds_tab00.setColumn(e.row,"DEDUCT_TOTAL",ds_tab00.getColumn(e.row,"PS_FOURINS1")
                                                 + ds_tab00.getColumn(e.row,"PS_FOURINS2")
                                                 + ds_tab00.getColumn(e.row,"PS_FOURINS3")
                                                 + ds_tab00.getColumn(e.row,"PS_FOURINS4")
                                                 + ds_tab00.getColumn(e.row,"TAX_INCOME")
                                                 + ds_tab00.getColumn(e.row,"TAX_AREA")
                                                 + ds_tab00.getColumn(e.row,"ETC_DEDUCT")
                                                 + ds_tab00.getColumn(e.row,"ADD_DEDUCT"));
            //지사공제총액
			ds_tab00.setColumn(e.row,"BR_DEDUCT_TOTAL", ds_tab00.getColumn(e.row,"PAY_TOTAL")+ ds_tab00.getColumn(e.row,"CORP_TOTAL"));
														
            //차감지급액                                                  
            ds_tab00.setColumn(e.row,"SALARY_AMOUNT",ds_tab00.getColumn(e.row,"PAY_TOTAL")-ds_tab00.getColumn(e.row,"PERS_TOTAL"));
	                                                
	}

}

//Excel2
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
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
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
