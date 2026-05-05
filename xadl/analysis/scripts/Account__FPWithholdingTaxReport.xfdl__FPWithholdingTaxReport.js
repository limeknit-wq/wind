/********************************************************************************
 * Name			: FPWithholdingTaxReport.xfdl
 * Title	    : FP원천징수 신고
 * Desc			: FP원천징수 신고
 * 작성자		: 손혜진
 * 작성일		: 2016.08.04
 * 변경사항	:  
 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_edit = "F"; //편집 가능 여부
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//밸리데이션 설정
	
	//exGrid00.valid = "보험사코드|required^보험상품코드|required^보험상품명|required";
    
	//Excel2받기 권한설정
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
 	var sCdCode = fn_ogranLastVal();
	var	sFPcd = comSys.transNullToEmpty(div_search.edt_FPcd.value);
	var sDataS = div_search.cp_monthCal00.getData();

		 
		 
		 ds_input.setColumn(0,"점포코드",sCdCode);
		 ds_input.setColumn(0,"업적년월",sDataS);
		 ds_input.setColumn(0,"사원코드",sFPcd);
		 
		
		  
		fsp_clear();
		fsp_addSearch("account:FPWithholdingTaxReport_s", false);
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
    
    
    //밸리데이션 체크
   if(!comValid.isValid(exGrid00)) return;


    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		fsp_clear();
		fsp_addSave(
			"account:FPWithholdingTaxReport_i"	// insert
			, "account:FPWithholdingTaxReport_u"	// update
			, "account:FPWithholdingTaxReport_d" // delete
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
			,"ds_input=ds_list:U" 	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	    
	fn_closeInfo();
	
	var sDate = div_search.cp_monthCal00.getData();
	var nRow = ds_list.addRow();
	
	ds_list.setColumn(nRow,"ACCYYMM",sDate);
	ds_list.setColumn(nRow,"ADD_AMOUNT",0);
	ds_list.setColumn(nRow,"GOD_AMOUNT",0);
	ds_list.setColumn(nRow,"ACC_AMOUNT",0);
	ds_list.setColumn(nRow,"ACC_TAX",0);
	ds_list.setColumn(nRow,"ADD_NOTAX",0);
	ds_list.setColumn(nRow,"SND_AMOUNT",0);
	ds_list.setColumn(nRow,"ADD_TAX",0);
	ds_list.setColumn(nRow,"GOD_TAX",0);
	ds_list.setColumn(nRow,"TOT_AMOUNT",0);
	// 총지급수수료
	ds_list.setColumn(nRow,"SND_TOTAL",0); 
	// 점포시상귀속
	ds_list.setColumn(nRow,"BRGOD_AMOUNT",0);  
}		

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{

	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
	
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

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_tmp_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "원천징수추가수수료업로드", "원천징수추가수수료", false);
	//comSys.ExportMultSheet("설계사신용등록_양식", "Grid00::Sheet1::TITLE1,Grid01::참고::TITLE2"); //Sheet1 여러개일 때
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{

	fn_closeInfo();
	
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
    
}

/**
 * 조회
 */
function fn_closeInfo()
{
 	var sCdCode = fn_ogranLastVal();
	var sDataS = div_search.cp_monthCal00.getData();

	var sDate = div_search.cp_monthCal00.getData();

	ds_input.setColumn(0,"업적년월",sDataS);
	ds_input.setColumn(0,"점포코드",sCdCode);
	
	
	fsp_clear();
	fsp_addSearch("account:FPWithholdingTaxReport_closeInfo", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_in_close=ds_input"	// inDs
		,"ds_chkYN=ds_out_close"	// outDs
		,""// args 
		,"fn_afterCloseInfo"
		,true
		);
}

function fn_afterCloseInfo(){


	var sYN_A = ds_chkYN.getColumn(0,"YN_CLOSE_BANK");  // 계좌이체...마감
	var sYN_W = ds_chkYN.getColumn(0,"YN_CLOSE_WONCHUN");  // 원천징수...마감
	    
   // if (gv_orgAuthCode == "00"){  // 본사는 다 풀어놓는다...

   //     sYN_A = 'T';   // 계좌이체는 T
   //     sYN_W = 'F';   // 원천징수는 F  일때, 원천징수쪽 수정가능하게..
   // }    
    
 	if(sYN_W == 'F' ){
	
		btn_01.visible = true;
		btn_02.visible = true;
		btn_03.visible = true;
		btn_04.visible = true;
		fv_edit = 'T';
		pdp_commonBtn.btn_save.visible=true;
		var bindlist1 = form.components;	
			for(var i=0; i<bindlist1.length;i++){
				if(bindlist1[i] == "[object Div]"){	
					var bindlist2 = bindlist1[i].components;
					for(var j=0; j<bindlist2.length;j++){
						if(bindlist2[j] == "[object Button]"){				
							if (bindlist2[j].text == "저장"){
								bindlist2[j].enable = true;
							}
						}
					}
				}
			}
	}
	else {
	    btn_01.visible = false;
		btn_02.visible = false;
		btn_03.visible = false;
		btn_04.visible = false;
		fv_edit = 'F';
		//pdp_commonBtn.btn_save.visible=false;
		 var bindlist1 = form.components;	
			for(var i=0; i<bindlist1.length;i++){
				if(bindlist1[i] == "[object Div]"){	
					var bindlist2 = bindlist1[i].components;
					for(var j=0; j<bindlist2.length;j++){
						if(bindlist2[j] == "[object Button]"){				
							if (bindlist2[j].text == "저장"){
								bindlist2[j].enable = false;
							}
						}
					}
				}
			}
	}
	
		
		


		/*
        btn_01.visible = true;
		btn_02.visible = true;
		btn_03.visible = true;
		btn_04.visible = true;
		fv_edit = 'T';
		*/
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
		//trace("aData["+i+"].code="+aData[i].code);
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
     sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(sGbn){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01_wonchon.xfdl", "SawonList_p01_wonchon", oArgs);	

		if(!Base.isEmpty(rtn))
		{	
			if(sGbn == 'ds_list'){
				ds_list.setColumn(ds_list.rowposition,"NO_EMP",rtn[0]);
				ds_list.setColumn(ds_list.rowposition,"NM_KORNAME",rtn[1]);
				ds_list.setColumn(ds_list.rowposition,"CD_BRANCH",rtn[9]);
				ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);
				ds_list.setColumn(ds_list.rowposition,"NO_RES",rtn[18]);
			}
			else{
				div_search.edt_FPcd.value = rtn[0];
				div_search.edt_FPnm.value = rtn[1];
			}
			
		} 
} 

/**
 * Excel Upload 함수
 */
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
		fn_SawonInfo();
	}
    
    this.setWaitCursor(false, true);
    

}

/**
 * 엑셀 매칭
 */
function fn_SawonInfo(){

	var sNo_Emp = '';
	var sDate 	= '';
	var varADD_AMOUNT   = 0; // 지원비
	var varGOD_AMOUNT   = 0; // 시상금액(보험사)
	var varBRGOD_AMOUNT = 0; // 시상금액(점포)
	
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
		sNo_Emp = comSys.transNullToEmpty(ds_list.getColumn(i,"NO_EMP"));
		sDate = ds_list.getColumn(i,"ACCYYMM");
	 
	    varADD_AMOUNT   = comSys.transNullToEmpty(ds_tmp_list.lookup("사원코드",sNo_Emp,"ADD_AMOUNT"));
	    varGOD_AMOUNT   = comSys.transNullToEmpty(ds_tmp_list.lookup("사원코드",sNo_Emp,"GOD_AMOUNT"));
	    varBRGOD_AMOUNT = comSys.transNullToEmpty(ds_tmp_list.lookup("사원코드",sNo_Emp,"BRGOD_AMOUNT")); 
	    
	    if (varADD_AMOUNT != ''){  // 지원비 등록
	        ds_list.setColumn(i,"ADD_AMOUNT",varADD_AMOUNT); 
	    }
	    if (varGOD_AMOUNT != ''){  // 시상금액(보험사)
	        ds_list.setColumn(i,"GOD_AMOUNT",varGOD_AMOUNT); 
	    }
	    if (varBRGOD_AMOUNT != ''){  // 시상금액(점포)
	        ds_list.setColumn(i,"BRGOD_AMOUNT",varBRGOD_AMOUNT); 
	    }
	 
	}  
	   /*
		if(!Base.isEmpty(sNo_Emp)){
		     	fsp_clear();
				fsp_addSearch("account:FPWithholdingTaxReport_excel", false);
				// connect the server 
				fsp_callService(
					""
					,""
					,""	// inDs
					,"ds_excel=ds_output"	// outDs
					,"업적년월="+sDate+" 사원코드="+sNo_Emp// args 
					,"fn_afterExcel"
					,true   //isErrorNotCall
					,false  //isNotShow
					,true  //isSync
					,i  //서비스요청 ID
					);
			}
		}
*/
}

function fn_afterExcel(ErrorCode, ErrorMsg, TrId){

	var sCD_DEPT = ds_excel.getColumn(0,"점포코드");
	var sNM_DEPT = ds_excel.getColumn(0,"점포명");
	//var sNO_EMP = ds_excel.getColumn("사원코드");
	var sNM_EMP = ds_excel.getColumn(0,"사원명");
	var sNO_RES = ds_excel.getColumn(0,"주민번호");
	//var sACC_AMOUNT = ds_excel.getColumn(0,"ACC_AMOUNT");
	//var sACC_TAX = ds_excel.getColumn(0,"ACC_TAX");
	//var sADD_NOTAX = ds_excel.getColumn(0,"ADD_NOTAX");
	//var sSND_AMOUNT = ds_excel.getColumn(0,"SND_AMOUNT");
    //var RGOD_AMOUNT = ds_excel.getColumn(0, "RGOD_AMOUNT")                              
	  
	
	ds_list.setColumn(TrId,"CD_BRANCH",sCD_DEPT);
	ds_list.setColumn(TrId,"지점명",sNM_DEPT);
	//ds_list.setColumn(TrId,"NO_EMP",);
	ds_list.setColumn(TrId,"NM_KORNAME",sNM_EMP);
	ds_list.setColumn(TrId,"NO_RES",sNO_RES);
	//ds_list.setColumn(TrId,"ACC_AMOUNT",sACC_AMOUNT);
	//ds_list.setColumn(TrId,"ACC_TAX",sACC_TAX);
	//ds_list.setColumn(TrId,"ADD_NOTAX",sADD_NOTAX);
	//ds_list.setColumn(TrId,"SND_AMOUNT",sSND_AMOUNT);
	
	//ds_list.setColumn(TrId,"RGOD_AMOUNT",RGOD_AMOUNT);                     
	                     

}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
 * 사원찾기
 */
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getRowType(ds_list.rowposition);
	
	if(e.col==4 && nRow==2){	// 4번째...col

		fn_sawonSearch("ds_list");
		
  }  
}

function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_sawonSearch();
}

/**
 * 자료생성
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData();
	 
	var sDeptCd = fn_ogranLastVal();
	
	
	var aData = div_search.exOrg_dept.getData();
		
	var sNM = "";	
	
		if(!Base.isEmpty(aData[0].code)&&Base.isEmpty(aData[1].code)&&Base.isEmpty(aData[2].code)){
			
			sNM = "선택하신 본부의 자료생성을 하시겠습니까?";
			
		}else if(!Base.isEmpty(aData[1].code)&&Base.isEmpty(aData[2].code))
		{
			sNM = "선택하신 지사의 자료생성을 하시겠습니까?";
			
		}else if(!Base.isEmpty(aData[2].code))
		{
			sNM = "선택하신 지점의 자료생성을 하시겠습니까?";
			
		}else{
		
			sNM = "전체 자료생성을 하시겠습니까?";
			
		}
		
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sDate+"' "+sNM,"Q"))
    {
		fsp_clear();
		fsp_addSingle("account:FPWithholdingTaxReport_batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sDate+" 점포코드="+sDeptCd	// args 
			,"fn_search"
			,false
		);
	}
}

 /**
 * 주민번호 뒷자리 보기 닫기
 */
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{

	switch(obj.value){
		case "A":
			exGrid00.setCellProperty( "body", 6, "mask", "expr:NO_RES == '' ? '' :'######-#######'");
			break;
		case "B":
			exGrid00.setCellProperty( "body", 6, "mask", "expr:NO_RES == '' ? '' :'######-{#######}'");
			break;
	}
	
	
}

 

function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	var row = e.row;
	var STDAMOUNT = 0;

	if (e.columnid == "ADD_AMOUNT")
        {
            //추가수수료 세금
            STDAMOUNT   = comSys.transZeroToEmpty(ds_list.getColumn(row,"ADD_AMOUNT"));
            if (STDAMOUNT < 0)
                ds_list.setColumn(row, "ADD_TAX",0);
            else
                ds_list.setColumn(row, "ADD_TAX", Math.floor(STDAMOUNT * 0.033));

            //총액
            ds_list.setColumn(row,"SND_TOTAL",Math.floor(ds_list.getColumn(row,"ACC_AMOUNT") + comSys.transZeroToEmpty(ds_list.getColumn(row,"ADD_AMOUNT"))));
            //원천세신고액
            ds_list.setColumn(row,"TOT_AMOUNT",Math.floor(ds_list.getColumn(row,"ACC_AMOUNT") + comSys.transZeroToEmpty(ds_list.getColumn(row,"ADD_AMOUNT"))
                                + comSys.transZeroToEmpty(ds_list.getColumn(row,"GOD_AMOUNT")) + comSys.transZeroToEmpty(ds_list.getColumn(row,"BRGOD_AMOUNT"))));
        }
        
        
    else if(e.columnid == "GOD_AMOUNT")  // 보험사시상귀속 ////////////////////////////////////////////////////////
        {
            //물품시상 세금(원수사)
            STDAMOUNT   = comSys.transZeroToEmpty(ds_list.getColumn(row,"GOD_AMOUNT"));
            if (STDAMOUNT < 0)
                ds_list.setColumn(row, "GOD_TAX", 0);
            else
                ds_list.setColumn(row, "GOD_TAX",Math.floor(STDAMOUNT * 0.033));

            //총액
            //ds_list.NameValue(row,"SND_TOTAL") = Math.floor(ds_list.NameValue(row,"ACC_AMOUNT") + ds_list.NameValue(row,"ADD_AMOUNT"));
           //원천세신고액
           ds_list.setColumn(row,"TOT_AMOUNT",  // 귀속확정액..
                       Math.floor(ds_list.getColumn(row,"ACC_AMOUNT")
                     + comSys.transZeroToEmpty(ds_list.getColumn(row,"ADD_AMOUNT"))
                     + comSys.transZeroToEmpty(ds_list.getColumn(row,"GOD_AMOUNT")) 
                     + comSys.transZeroToEmpty(ds_list.getColumn(row,"BRGOD_AMOUNT")))
                     );
 
        }  
        
        
     else if(e.columnid == "BRGOD_AMOUNT")  // 점포시상 ///////////////////////////////////////////////////////////
        {
            //물품시상 세금(점포)
            STDAMOUNT   = comSys.transZeroToEmpty(ds_list.getColumn(row,"BRGOD_AMOUNT"));
            if (STDAMOUNT < 0)
                ds_list.setColumn(row, "BRGOD_TAX",0);
            else
                ds_list.setColumn(row, "BRGOD_TAX",Math.floor(STDAMOUNT * 0.033));

            //총액
            //ds_list.NameValue(row,"SND_TOTAL") = Math.floor(ds_list.NameValue(row,"ACC_AMOUNT") + ds_list.NameValue(row,"ADD_AMOUNT"));
           //원천세신고액
           ds_list.setColumn(row,"TOT_AMOUNT",Math.floor(ds_list.getColumn(row,"ACC_AMOUNT") 
              + comSys.transZeroToEmpty(ds_list.getColumn(row,"ADD_AMOUNT"))
              + comSys.transZeroToEmpty(ds_list.getColumn(row,"GOD_AMOUNT"))
              + comSys.transZeroToEmpty(ds_list.getColumn(row,"BRGOD_AMOUNT"))));
        }  
	
	
	
}

function btn_close(obj:Button,  e:ClickEventInfo)
{

	var aData = div_search.exOrg_dept.getData();
	
	if(Base.isEmpty(aData[2].code)){
		alert("마감할 지점을 선택하세요");
		return;
	}
	
	var sNM_DEPT = aData[2].data;
	var sDate = div_search.cp_monthCal00.getData();
	
	//저장하시겠습니까 질의
    if(comSys.showMsg(sDate+"년월 '"+sNM_DEPT+"' 마감등록을 하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSingle("account:FPWithholdingTaxReport_close", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"ACCYYMM="+sDate+" CD_BRANCH="+aData[2].code	// args 
			,""
			,false
		);
	}
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
