// /********************************************************************************
//  * Name			: FPWithHoldingReportCurr.xfdl
//  * Title			: FP원천징수 신고 현황
//  * Desc			: FP원천징수 신고 현황
//  * 작성자		: 손혜진
//  * 작성일		: 2016.08.19
//  * 변경사항	:  

// 마감로직 추가해주기..
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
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
    
	//공통코드 설정
	var param = [
			
			 
	        {code:"IS10", dsName:"ds_IS10", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"직책",edit:"false"} // 상태
	        

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	
	fn_searchInfo();
	
	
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
 	var sCdCode = fn_ogranLastVal();
	var	sFP = comSys.transNullToEmpty(div_search.edt_FPnm.value);
	var sDataS = div_search.cp_periodMonthCal00.getData()[0];
	var sDataE = div_search.cp_periodMonthCal00.getData()[1];

	var sTabGbn = Tab00.tabindex;	 
	
	var sDS = "";
	switch(sTabGbn){
		case 0: 
			sDS = "ds_list=ds_output"
			ds_input.setColumn(0,"사원명",sFP);
			break;
		case 1: 
			sDS = "ds_tab01=ds_output"
			break;
	}
	 
		 
		 ds_input.setColumn(0,"점포코드",sCdCode);
		 ds_input.setColumn(0,"업적년월",sDataS);
		  
		fsp_clear();
		fsp_addSearch("account:FPWithHoldingReportCurr_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sDS	// outDs
			,"TABINDEX="+sTabGbn+" 시작년월="+sDataS+" 종료년월="+sDataE// args 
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
   if(!comValid.isValid(Tab00.tabpage1.exGrid00)) return;


    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			""	// insert
			, "account:FPWithHoldingReportCurr_u"	// update
			, "account:FPWithHoldingReportCurr_d" // delete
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
      comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","Sheet1",false);   
   }

}

/**
 * 엑셀 업로드
 */

function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_list);
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "FP원천징수신고자료_양식", "FP원천징수신고자료_양식", false);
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
     sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
     
     // 마감처리할것..
     fn_chkMagam();
}

 

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
		ds_list.updatecontrol = true;
        comSys.showMsg("I0004","I");
        
        fn_search();
        
    }
}

function fn_after_proc(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
		//ds_list.updatecontrol = true;
        
        comSys.showMsg("I0004","I",["위험충당금 추출완료"]);
       // fn_search();
        
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

function fn_chkMagam() // 마감체크...
{ 	 
	var sDataS = div_search.cp_periodMonthCal00.getData()[0];
	var sDataE = div_search.cp_periodMonthCal00.getData()[1];
 	   
		fsp_clear();
		fsp_addSearch("company:CloseMasterPgm_s", false);
		// connect the server 
		
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_chk_magam=ds_output_CMP"	// outDs
			,"TAB_ID=tabpage4_magam 시작날짜="+sDataS+" 종료날짜="+sDataE // args 
			,"fn_afterMagam"
			,true
			);
}


function fn_afterMagam(ErrorCode, ErrorMsg)  // 마감여부에 따라 처리..
{ 
    var chkMagam = ds_chk_magam.getColumn(0,"마감여부");
    
    if (chkMagam == 'T'){
        pdp_commonBtn.btn_save.enable=false;
        btn_04.enable=false;
        btn_01.enable=false;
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
    else {
        pdp_commonBtn.btn_save.enable=true;
        btn_04.enable=true;
        btn_01.enable=true;
        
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
      
      
}
// 엑셀매칭정보 불러오기
function fn_searchInfo() {
	fsp_clear();
	fsp_addSearch("account:FPWithHoldingReportCurr_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_excel=ds_output_excel"// outDs
		,""// args
		,""
		,true   //isErrorNotCall
		);
} 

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

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

		if(!Base.isEmpty(rtn))
		{	
			if(sGbn == 'ds_list'){
				ds_list.setColumn(ds_list.rowposition,"NO_EMP",rtn[0]);
				ds_list.setColumn(ds_list.rowposition,"NM_KORNAME",rtn[1]);
				ds_list.setColumn(ds_list.rowposition,"CD_BRANCH",rtn[9]);
				ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);
				ds_list.setColumn(ds_list.rowposition,"NO_RES","");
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

	ds_list.updatecontrol = false;
	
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
	var sNO_RES = '';
	
	
	
	for (var i=0; i<ds_list.getRowCount(); i++) {
	
	 sJUMIN = comSys.transNullToEmpty(ds_list.getColumn(i,"NO_RES"));
		
		if(ds_list.getRowLevel(i) == 0 && !Base.isEmpty(sJUMIN)){

			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			ds_excel.filter( "주민번호 == '" + ds_list.getColumn(i,"NO_RES") + "'" );
			
			ds_list.setColumn(i,"NO_EMP",ds_excel.getColumn(0,"사원코드"));
			ds_list.setColumn(i,"CD_BRANCH",ds_excel.getColumn(0,"점포코드"));
			ds_list.setColumn(i,"NM_BRANCH",ds_excel.getColumn(0,"점포명"));
			ds_list.setColumn(i,"DZ_CODE",ds_excel.getColumn(0,"DZ_CODE"));

			 
		}
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 주민번호 뒷자리 보기 닫기
 */
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{

	switch(obj.value){
		case "A":
			exGrid00.setCellProperty( "body", 5, "mask", "expr:NO_RES == '' ? '' :'######-#######'");
			break;
		case "B":
			exGrid00.setCellProperty( "body", 5, "mask", "expr:NO_RES == '' ? '' :'######-{#######}'");
			break;
	}
	
	
}
 
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate   = cp_monthCal00.getData();	//  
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
		
			sNM = "전체 [위험충당금] 자료생성을 하시겠습니까?";
			
		}
		
	//저장하시겠습니까 질의
    if(comSys.showMsg("'"+sDate+"' "+sNM,"Q"))
    {
		fsp_clear();
		fsp_addSingle("account:FPWithHoldingReportCurr_Proc", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""	// inDs
			,""	// outDs
			,"업적년월="+sDate+" 점포코드="+sDeptCd	// args 
			,"fn_after_proc"
			,false
		);
	}
}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	if(e.postindex == 1){
		btn_02.visible = false;
		btn_03.visible = false;
	}else{
		btn_02.visible = true;
	    btn_03.visible = true;
	}   
}
