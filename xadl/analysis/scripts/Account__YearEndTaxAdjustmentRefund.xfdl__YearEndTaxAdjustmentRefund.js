// /********************************************************************************
//  * Name			: YearEndTaxAdjustmentRefund.xfdl
//  * Title			: 연말정산 환급금
//  * Desc			: 연말정산 환급금
//  * 작성자		: S.H.J
//  * 작성일		: 2016.07.11
//  * 변경사항	:  

//  엑셀 업로드시 주민번호로 소속정보 조회하기..
//  20170412 s 임경숙 차장님 요청으로 마감체크해서 값 수정 못하게 수정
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
				
				{code:"IS629", dsName:"ds_IS629", selecttype:"A",targetObj:div_search.cbo_State}
				,{code:"IS629", dsName:"ds_IS629_2",targetObj:exGrid00,bindcolumn:"송금상태",edit:false}
				,{code:"IS10", dsName:"ds_IS10",targetObj:exGrid00,bindcolumn:"직책코드" ,edit: false}
				,{code:"HU105", dsName:"ds_HU105",targetObj:exGrid00,bindcolumn:"퇴직여부",edit: false}
				,{code:"IS46", dsName:"ds_codelist2",targetObj:exGrid00 ,bindcolumn:"은행코드",edit:false}
			 	 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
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
	 var sDeptCd  = fn_ogranLastVal(); 
	 var sYear = div_search.cp_yearCal00.cal_Year.text;
	 var sState = comSys.transNullToEmpty(div_search.cbo_State.value);
		 
		ds_input.setColumn(0,"송금상태",sState);
		
		fsp_clear();
		fsp_addSearch("account:YearEndTaxAdjustmentRefund_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_list=ds_output"	// outDs
			,"점포코드="+sDeptCd+" 년도="+sYear+" 송금상태="+sState// args 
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
			"account:YearEndTaxAdjustmentRefund_i"	// insert
			, "account:YearEndTaxAdjustmentRefund_u"	// update
			, "account:YearEndTaxAdjustmentRefund_d" // delete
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
 * 행삭제
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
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

/**
 * 엑셀업로드 원수사 매칭
 */
function fn_afterSearch2(ErrorCode, ErrorMsg, TrId)
{	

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
		ds_list.updatecontrol = false;
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
    
   
}

/**
 * 20170407 s 엑셀 매칭
 */
function fn_excelMatchingData(){

	fsp_clear();
	fsp_addSearch("account:YearEndTaxAdjustmentRefund_excel", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_excelMatching=ds_out_excel"	// outDs
		,""// args 
		,"fn_afterExcelMatchingData"
		,true   //isErrorNotCall
		);
	
}

function fn_afterExcelMatchingData(){

	fnc_exUpload(ds_list);
	
}

function fn_excelMatching(){

	var sRTNTAX_SO 	= 0;
	var sRTNTAX_JI 	= 0;
	var sCHARGE_AMT = 0;
	 for(var i=0;i< ds_list.getRowCount();i++){
	 	
	 	ds_list.setRowType(i,2);
	 	
	 	ds_excelMatching.filter( "주민번호 == '" + ds_list.getColumn(i,"주민번호") + "'" );
	 	
	 	ds_list.setColumn(i,"본부",ds_excelMatching.getColumn(0,"본부"));
	 	ds_list.setColumn(i,"본부명",ds_excelMatching.getColumn(0,"단축본부명"));
	 	
	 	ds_list.setColumn(i,"지사",ds_excelMatching.getColumn(0,"지사"));
	 	ds_list.setColumn(i,"지사명",ds_excelMatching.getColumn(0,"지사명"));
	 	
	 	ds_list.setColumn(i,"지점",ds_excelMatching.getColumn(0,"점포코드"));
	 	ds_list.setColumn(i,"지점명",ds_excelMatching.getColumn(0,"지점명"));
	 	
	 	ds_list.setColumn(i,"사원코드",ds_excelMatching.getColumn(0,"사원코드"));
	 	ds_list.setColumn(i,"사원명",ds_excelMatching.getColumn(0,"사원명"));
	 	ds_list.setColumn(i,"직책코드",ds_excelMatching.getColumn(0,"직책코드"));
	 	ds_list.setColumn(i,"퇴직여부",ds_excelMatching.getColumn(0,"퇴직여부"));
	 	ds_list.setColumn(i,"계좌번호",ds_excelMatching.getColumn(0,"계좌번호"));
	 	ds_list.setColumn(i,"은행코드",ds_excelMatching.getColumn(0,"은행"));
	 	ds_list.setColumn(i,"예금주",ds_excelMatching.getColumn(0,"예금주"));
	 	 
		sRTNTAX_SO = ds_list.getColumn(i,"환급세액소득세");
	 	sRTNTAX_JI = ds_list.getColumn(i,"환급세액지방소득세");
	 	
	 	ds_list.setColumn(i,"환급계",sRTNTAX_SO+sRTNTAX_JI);
	 	
	 	ds_list.setColumn(i,"공제요청액",0);
	 	
	 	sCHARGE_AMT = ds_list.getColumn(i,"수수료공제");
	 	 
	 	if(Base.isEmpty(sCHARGE_AMT)){
			ds_list.setColumn(i,"수수료공제",0);
	 	}
	 	
	 	
	 	ds_list.setColumn(i,"송금상태","F");
	 	
	 }
	 
	 ds_list.updatecontrol = true;
	
}


/**
 * 보류 => 지급, 지급 => 완료
 */
function fn_Batch(obj:Button){

	if(comSys.showMsg(obj.text+" 일괄처리 하시겠습니까?","Q"))
    {	
	
		var sData = "";
		
		for (var i=0; i<ds_list.getRowCount(); i++) {
			
			sData = ds_list.getColumn(i,"송금상태");
			
			if(obj.name == 'btn_02'&&sData == 'F'){
			
				ds_list.setColumn(i,"송금상태","T");
	
				
			}else if(obj.name == 'btn_03'&&sData == 'T'){
			
				ds_list.setColumn(i,"송금상태","W");
				
			}
		
		}
		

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
	fn_excelMatchingData();
}

/**
 * 엑셀 양식받기
 */
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(Grid00, "원천징수환급금_양식", "원천징수환급금_양식", false);
	//comSys.ExportMultSheet("상품코드_양식", "Grid00::Sheet1::TITLE1,Grid01::참고::TITLE2"); //Sheet1 여러개일 때
}

/**
 * 주민번호 뒷자리 보기 닫기
 */
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{

	switch(obj.value){
		case "A":
			exGrid00.setCellProperty( "body", 5, "mask", "expr:주민번호 == '' ? '' :'######-#######'");
			break;
		case "B":
			exGrid00.setCellProperty( "body", 5, "mask", "expr:주민번호 == '' ? '' :'######-{#######}'");
			break;
	}
	

}


function ds_list_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{

	if(e.columnid == "공제요청액" || e.columnid == "수수료공제"){
	
		var sReturn 	= ds_list.getColumn(e.row,"환급계");
		var sDEDUCT_AMT = ds_list.getColumn(e.row,"공제요청액");
		var sCHARGE_AMT = ds_list.getColumn(e.row,"수수료공제");
		
		ds_list.setColumn(e.row,"최종송금액",sReturn-sDEDUCT_AMT-sCHARGE_AMT);
		
	}
}


function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_list.getRowType(ds_list.rowposition);

	

	if(e.col==5 || e.col==6 || e.col==7  ){	// 6번째...col => 더블클릭시, 사원변경가능하게..

       if (gv_orgAuthCode == '00'){ // 본사일때만, 사원변경가능하게

		  fn_sawonSearch("ds_list");

	   }

	   else return;

  }  

}

function fn_sawonSearch(sGbn){
	var oArgs = "" 
    var rtn = comSys.openPopup("Insaorg::SawonList_p01_wonchon.xfdl", "SawonList_p01_wonchon", oArgs);	
	if(!Base.isEmpty(rtn))
	{	
		if(sGbn == 'ds_list'){
			ds_list.setColumn(ds_list.rowposition,"사원코드",rtn[0]);
			ds_list.setColumn(ds_list.rowposition,"사원명",rtn[1]);
			ds_list.setColumn(ds_list.rowposition,"본부",rtn[5]);
			ds_list.setColumn(ds_list.rowposition,"본부명",rtn[6]);
			ds_list.setColumn(ds_list.rowposition,"지사",rtn[7]);
			ds_list.setColumn(ds_list.rowposition,"지사명",rtn[8]);
			ds_list.setColumn(ds_list.rowposition,"지점",rtn[9]);
			ds_list.setColumn(ds_list.rowposition,"지점명",rtn[10]);
			ds_list.setColumn(ds_list.rowposition,"주민번호",rtn[18]);
			ds_list.setColumn(ds_list.rowposition,"직책코드",rtn[13]);
			ds_list.setColumn(ds_list.rowposition,"퇴직여부",rtn[15]);
		}
		else{
			div_search.edt_FPcd.value = rtn[0];
			div_search.edt_FPnm.value = rtn[1];
		}
	} 
}

/**
 * 송금 출력 처리
 */
function fn_transfer()
{
	var sDeptCd  = fn_ogranLastVal(); 
	var sYear = div_search.cp_yearCal00.cal_Year.text;
	var sState = comSys.transNullToEmpty(div_search.cbo_State.value);
		 
	ds_input.setColumn(0,"송금상태",sState);
	
	fsp_clear();
	fsp_addSearch("account:YearEndTaxAdjustmentRefund_send", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list_tran=ds_output"	// outDs
		,"점포코드="+sDeptCd+" 년도="+sYear+" 송금상태="+sState// args 
		,"fn_afterSend"
		,true
	);
}

function fn_afterSend(){
	comSys.exportExcel2(exGrid01, "계좌이체요청_송금파일","계좌이체요청_송금파일",false);   
}
