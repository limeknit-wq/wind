// /********************************************************************************
//  * Name			: IncomeCalItemMaster.xfdl
//  * Title			: 지사소득정산항목등록
//  * Desc			: 지사소득정산항목등록
//  * 작성자		: 손혜진
//  * 작성일		: 2016.02.22
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 var bMainUpdate = false;  //그리드 수정상태 표시
 var bDetailUpdate = false;
 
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
// 	var param = [
// 			 {code:"IS302", dsName:"ds_IS302",targetObj:exGrd_detail,bindcolumn:"RPT_INITEMCD_TOT",edit:"false"} 		 
// 
// 		];
// 		
// 		
// 	//공통코드 가져오기
// 	gfn_comCode(param);	
	
	fn_getWSSCD();
	
	//밸리데이션 설정
	
	exGrd_main.valid = "ISRCORPCD|required^INITEMGBCD|required^INITEMGBNM|required^SORTNUM|min:1";
	exGrd_detail.valid = "INITEMCD|required^INITEMNM|required^CSDBFAF|required^SORTNUM|min:1";
	
	fv_btnYN_excel ='T';
	
	// 기본적으로 전월 셋팅.//////////////////////
    Div00.Tab00.tabpage1.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
    
    // 20170421 s 작업 가능한 원수사 리스트를 받아 온다.
    get_my_work_wonsusa();
    
	btn_01.enable = false;
	btn_02.enable = false;
	btn_03.enable = false;
	btn_04.enable = false;
	Div00.btn_03.enable = false;
	Div00.btn_04.enable = false;
	Div00.btn_ok.enable = false;

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 조회 호출
 */
function fn_search()
{	
	var sISR = div_search.cbo_WSS.text;
	
	if (sISR == "-선택-"){
		comSys.showMsg("보험사를 선택하세요","I")
		return;
	}
	
	var gbnWSS,gbnCode,gbnName, gbnCDName;
		gbnWSS = comSys.transNullToEmpty(div_search.cbo_WSS.value);
		gbnCode = comSys.transNullToEmpty(div_search.edt_gbnCD.value);
		gbnName = comSys.transNullToEmpty(div_search.edt_gbnNM.value);
	
	ds_main.enableevent=false; 
    ds_main.clearData();
    ds_main.enableevent=true; 
    
    ds_detail.enableevent=false; 
    ds_detail.clearData();
    ds_detail.enableevent=true; 
    
    ds_SQL.enableevent=false; 
	ds_SQL.clearData();
	ds_SQL.enableevent=true; 
	
	ds_column.enableevent=false; 
	ds_column.clearData();
	ds_column.enableevent=true; 
	
	ds_payul00.enableevent=false; 
	ds_payul00.clearData();
	ds_payul00.enableevent=true; 
	
	ds_income_result.enableevent=false; 
	ds_income_result.clearData();
	ds_income_result.enableevent=true; 
		
		 
// 	ds_SQL.clearData();
// 	ds_column.clearData();
// 	ds_payul00.clearData();
// 	ds_income_result.clearData();

	var sISRnm = div_search.cbo_WSS.text; //보여지는 보험사명
	if (sISRnm == "ABL생명")
	{
		sISRnm = '알리안츠생명';
	}
	else if (sISRnm == "DB손보")
	{
		sISRnm = '동부화재';
	}
  
		
    var sTblNm = "RAW_"+sISRnm; // 보험사명        
	//var sInsuCode = div_search.cbo_WSS.value; // 보험사코드
	
	fsp_clear();
	fsp_addSearch("company:IncomeCalItemMaster_s", false); 
	fsp_addSearch("company:IncomeCalItemMaster_tbl_s", false); 
	fsp_addSearch("company:IncomeCalItemMaster_rpt_s", false);
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_main=ds_output"	   // outDs
					 +" ds_tbl=ds_output_tbl"  // 테이블명
					 +" ds_rptList00=ds_output_rpt" // :상세내역항목, 총괄내역항목, 출금자료항목...
					//+" ds_payul00=ds_output_rate " //  지급율
					,"gbn=main ISRCORPCD="+gbnWSS+" INITEMGBCD="+gbnCode+" INITEMGBNM="+gbnName	// args 
					+" 보험사명="+sTblNm
					+" 보험사코드="+gbnWSS
					,"fn_afterSearch" //---- 콜백
					,true);
						
}

/**
 * 저장 호출
 */
function fn_save()
{	
    //데이터셋의 데이터가 없으면 취소
    if(ds_main.rowcount == 0) return;
    //if(ds_dstail.rowcount == 0) return;
   
    var sProcGbn = "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_main))
    {	
        sProcGbn = "main";   
    }
	if(comSys.isDsUpdateChk(ds_detail))
	{	
		sProcGbn = "detail";		
	}
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sProcGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    
    //밸리데이션 체크
    
	if(!comValid.isValid(exGrd_main)) return;
	if(!comValid.isValid(exGrd_detail)) return;
   
    var sInds = (sProcGbn == "main") ? "ds_input=ds_main:U" : "ds_input=ds_detail:U";  // 데이터셋 구분해서 넣기
	var sArgs = (sProcGbn == "main") ? "main" : "detail"; //변수 구분
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"10.metlife/company:IncomeCalItemMaster_i"	// insert
			, "10.metlife/company:IncomeCalItemMaster_u"	// update
			, "10.metlife/company:IncomeCalItemMaster_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "B"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,sInds 	// inDs
			,""	// outDs
			,"gbn="+sArgs	// args 
			,"fn_afterSave"
			,false
		);
	}
}

function fn_print(obj:Button,  e:ClickEventInfo)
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
   
	//sta_gridListCnt00.text = comSys.getGridRowCntText(ds_main);
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);     
								// ----------------- 그리드위 조회건수 표시
    
    // 버튼 사용 초기화
	btn_01.enable = true;
	btn_02.enable = true;
    btn_03.enable = true;
	btn_04.enable = true;	
	
	Div00.Tab00.tabpage1.Combo00.index=0;
	
	gbnWSS = comSys.transNullToEmpty(div_search.cbo_WSS.value);
	
	var nRow = ds_work_wonsusa.findRow("보험사코드", gbnWSS);
	var strUpmu = ds_work_wonsusa.getColumn(nRow, "담당업무");
	if(strUpmu == "수수료정산담당자"){
		btn_01.enable = true;
		btn_02.enable = true;
		btn_03.enable = true;
		btn_04.enable = true;
		Div00.btn_03.enable = true;
		Div00.btn_04.enable = true;
		Div00.btn_ok.enable = true;
	} else {
		btn_01.enable = false;
		btn_02.enable = false;
		btn_03.enable = false;
		btn_04.enable = false;
		Div00.btn_03.enable = false;
		Div00.btn_04.enable = false;
		Div00.btn_ok.enable = false;
	}
}

function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fn_search();
       
       //수정상태 초기화
        bMainUpdate = false;  
		bDetailUpdate = false;
        
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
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

// 산출식 구하는 팝업호출 
function fnc_pop(){

	var pv_sInsuCode2  = ds_main.getColumn(ds_main.rowposition,'ISRCORPCD');  // 보험사코드
	var pv_sInsuNm2    = div_search.cbo_WSS.text;    // 보험사명
	var pv_initemGbCd2 = ds_main.getColumn(ds_main.rowposition,'INITEMGBCD'); // 분류코드
	var pv_initemGbNm2 = ds_main.getColumn(ds_main.rowposition,'INITEMGBNM'); // 분류명
	var pv_initemCd2   = ds_detail.getColumn(ds_detail.rowposition,'INITEMCD');   // 항목코드 
    var pv_initemNm2   = ds_detail.getColumn(ds_detail.rowposition,'INITEMNM');   // 항목명 


    var oArgs = {pv_sInsuCode:pv_sInsuCode2,pv_sInsuNm:pv_sInsuNm2,pv_initemGbCd:pv_initemGbCd2,
                 pv_initemGbNm:pv_initemGbNm2,
                 pv_initemCd:pv_initemCd2,pv_initemNm:pv_initemNm2};    
    var rtn = comSys.openPopup("Company::IncomeCalItemMaster_p01.xfdl", "su_p01", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
      //  ds_dept_mst.setColumn(0,"직상점포코드",rtn[0]);
      //  div_detail00.upOrg.value = rtn[1];
    }    
 } 
 
// 기등록된, 산출식 가져오기..
function fn_getCalcList(){
		
    var sInsuCode   = ds_main.getColumn(ds_main.rowposition,'ISRCORPCD');    // 보험사코드
    var sINITEMGBCD = ds_main.getColumn(ds_main.rowposition,'INITEMGBCD');   // 분류코드
    var sINITEMCD   = ds_detail.getColumn(ds_detail.rowposition,'INITEMCD'); // 항목코드 
    
    if(!Base.isEmpty(sINITEMCD)){
		fsp_clear();
		fsp_addSearch("company:IncomeCalItemMaster_calc_s", false);
		fsp_addSearch("company:IncomeCalItemMaster_his_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_SQL=ds_output_calc"	// outDs
			 +" ds_SQL_his=ds_output_his"	// outDs
			,"보험사코드="+sInsuCode// args 
			+" 항목구분코드="+sINITEMGBCD
			+" 항목코드="+sINITEMCD
			,""
			,true
		); 
    }	 	 
}

function ds_detail_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{     
     if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return; 
	 
	 //계산식변경여부 체크
	 //fn_ModifyCheck();
	 
     ds_income_result.enableevent=false; 
	 ds_income_result.clearData();
	 ds_income_result.enableevent=true;
      
	 fn_getCalcList();

	 ds_payul01.enableevent=false; 
	 ds_payul01.clearData();
	 ds_payul01.enableevent=true;
	  
	 Div00.Tab00.tabpage2.Combo01.index=0;
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 상세조회하기
 */
function ds_main_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
	
	//계산식변경여부 체크
	//fn_ModifyCheck();
    
	var gbnWWS = ds_main.getColumn(ds_main.rowposition,"ISRCORPCD");
	var gbnCD = ds_main.getColumn(ds_main.rowposition,"INITEMGBCD");
	
	ds_detail.enableevent=false; 
	ds_detail.deleteAll();
	ds_detail.enableevent=true;
	
	ds_income_result.enableevent=false;
	ds_income_result.clearData();
	ds_income_result.enableevent=true;
	
	ds_SQL.enableevent=false;
	ds_SQL.clearData();
	ds_SQL.enableevent=true;

	ds_SQL_his.enableevent=false;
	ds_SQL_his.clearData();
	ds_SQL_his.enableevent=true;
			
	fsp_clear();
	fsp_addSearch("10.metlife/company:IncomeCalItemMaster_s", false);  
	fsp_addSearch("company:IncomeCalItemMaster_rate_s", false);
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_detail=ds_output"	// outDs
					+" ds_payul00=ds_output_rate" //  지급율
					,"gbn='detail' ISRCORPCD="+wrapQuote(gbnWWS)+" INITEMGBCD="+wrapQuote(gbnCD)+" 분류코드='C01'"	// args 							
					,"fn_afterSearch" //---- 콜백
					,true);
}


/**
 * exGrd_main 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	//if(ds_list.rowcount == 0) return;
	if(!comValid.isValid(exGrd_main)) return;
	
	//기본값 셋팅
	var nRow = ds_main.addRow();
	//ds_main.setColumn(nRow,"ISRCORPCD", ds_WSSCD.getColumn(ds_WSSCD.rowposition,"ISRCORPCD"));
	ds_main.setColumn(nRow,"SORTNUM",0);
	ds_main.setColumn(nRow,"USEYN",1);
	bMainUpdate = true;
	
	// 상세정보 행추가, 삭제 제어
	btn_03.enable = false;
	btn_04.enable = false;

}

/**
 * exGrd_detail 행추가
 */
function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{	
	var gbnWWS = ds_main.getColumn(ds_main.rowposition,"ISRCORPCD");
	var gbnCD = ds_main.getColumn(ds_main.rowposition,"INITEMGBCD");
	var itemCD = ds_detail.getColumn(ds_detail.rowposition,"INITEMCD");
	
	//원수사 선택 필수
	if (Base.isEmpty(gbnWWS)&&Base.isEmpty(gbnCD))
       {
          alert("등록할 분류리스트의 원수사 정보가 없습니다.");
          return;
        }
	ds_SQL.enableevent=false;
	ds_SQL.clearData();
	ds_SQL.enableevent=true;
	
	//기본값 셋팅
	var nRow = ds_detail.addRow();
		
		ds_detail.setColumn(nRow,"ISRCORPCD",ds_main.getColumn(ds_main.rowposition,"ISRCORPCD"));
		ds_detail.setColumn(nRow,"INITEMGBCD",ds_main.getColumn(ds_main.rowposition,"INITEMGBCD"));
		ds_detail.setColumn(nRow,"USEYN",1);
		
	if (Base.isEmpty(itemCD)){
	   // 상세그리드 데이터가 없을때
	   ds_detail.setColumn(nRow,"SORTNUM",101);	
	   ds_detail.setColumn(nRow,"INITEMCD",101);
	   ds_detail.setColumn(nRow,"INITEMNO",101);	   	   
	}else{
		
	  // 500번대를 제외한 항목코드 max값 셋팅..	
	  var sNO = ds_detail.getMax('INITEMNO');
	  ds_detail.setColumn(nRow,"SORTNUM",sNO+1);
	  ds_detail.setColumn(nRow,"INITEMCD",sNO+1);
	  ds_detail.setColumn(nRow,"INITEMNO",sNO+1);
	 //----------------------------------> INITEMCD컬럼에  문자열이 포함됐을때 output에 에러표시 뜸
	}	
	
	// 업데이트 제어
	bDetailUpdate = true;
	
	// 분류 행추가, 삭제 버튼 제어
	btn_01.enable = false;
	btn_02.enable = false;
}

/**
 * exGrd_main 행 삭제하기
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_main.rowcount == 0) return;
	ds_main.enableevent = false;
	ds_main.deleteRow(ds_main.rowposition);
	ds_main.enableevent = true;

	// 분류 행추가, 삭제 제어
	btn_03.enable = true;
	btn_04.enable = true;
	
	bMainUpdate = false;
	
	

}

/**
 * exGrd_detail 행 삭제하기
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_detail.rowcount == 0) return;	
	ds_detail.enableevent = false;
	ds_detail.deleteRow(ds_detail.rowposition);
	ds_detail.enableevent = true;
	
	// 분류 행추가, 삭제 제어
	btn_01.enable = true;
	btn_02.enable = true;
	
	// 업데이트 제어
	bDetailUpdate = false;
}

/**
 * 상세 행 추가or 수정시 제어
 */
function ds_main_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
{	
	if(comSys.isDsUpdateChk(ds_detail)==true){ 
	    if(confirm( "  수정된 데이터가 있습니다. 이동하시겠습니까?", "Question", "Question") == false){
	      return false;
		}		
	}
}

// /**
//  * 메인 행 추가 or 수정시 제어
//  */
// function ds_detail_canrowposchange(obj:Dataset, e:DSRowPosChangeEventInfo)
// {
// 	if(comSys.isDsUpdateChk(ds_main)==true){ 
// 	    if(confirm( "  수정된 데이터가 있습니다. 이동하시겠습니까?", "Question", "Question") == false){
// 	      return false;
// 		}	
// 	} 
// }

function ds_tbl_onload(obj:Dataset, e:DSLoadEventInfo)
{
	
	ds_tbl.insertRow(0)
	ds_tbl.setColumn(0,"테이블명","- 선택 -");	
    ds_tbl.setColumn(0,"테이블명코드","");
    Div00.Tab00.tabpage1.Combo00.index=0;
                    
}

function Div00_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
     fn_getColumnList();
}
// 테이블에 컬럼리스트 가져오기...
function fn_getColumnList(){  

    var sTblNm = Div00.Tab00.tabpage1.Combo01.value;  // 테이블명	
	var sInsuCode = div_search.cbo_WSS.value;         // 보험사코드
	
	Div00.Tab00.tabpage1.Edit01.value = sTblNm;
	
	if(!Base.isEmpty(sTblNm)){
		fsp_clear();
		fsp_addSearch("company:IncomeCalItemMaster_column_s", false);  			 
		// connect the server 	
		fsp_callService("",""
						,""	// inDs
						,"ds_column=ds_output_col"	// outDs							
						,"테이블명="+sTblNm	// args 							
						,"" //---- 콜백
						,true);
    }						
} 

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = ""; // {pv_sCdDept:fv_sCdDept};    
    var rtn = comSys.openPopup("Company::IncomeCalItemMaster_p01.xfdl", "su_p01", oArgs);	
    
    if(!Base.isEmpty(rtn))
    {
      //  ds_dept_mst.setColumn(0,"직상점포코드",rtn[0]);
      //  div_detail00.upOrg.value = rtn[1];
    }    
}
 

function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;	
}


function ds_payul00_onload(obj:Dataset, e:DSLoadEventInfo)
{   
	//ds_payul01.copyData(ds_payul00,true);
	ds_payul02.copyData(ds_payul00,true);
	ds_payul02.insertRow(0)
	ds_payul02.setColumn(0,"INITEMNM","- 선택 -");	
    ds_payul02.setColumn(0,"itmCD","");
    ds_payul02.setColumn(0,"YN_RATE","T");
        
    ds_payul03.copyData(ds_payul00,true);
    ds_payul03.insertRow(0)
	ds_payul03.setColumn(0,"INITEMNM","- 선택 -");	
    ds_payul03.setColumn(0,"itmCD","");
    ds_payul03.setColumn(0,"YN_RATE","T");
    
	ds_payul04.copyData(ds_payul00,true);
	ds_payul04.insertRow(0)
	ds_payul04.setColumn(0,"INITEMNM","- 선택 -");	
    ds_payul04.setColumn(0,"itmCD","");
    ds_payul04.setColumn(0,"YN_RATE","T");
		
 	ds_payul01.filter("YN_RATE=='F'");
 	ds_payul02.filter("YN_RATE=='T'");
    ds_payul03.filter("YN_RATE=='T'");
 	ds_payul04.filter("YN_RATE=='T'");
}
 
function ds_SQL_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
    var sGbn   = obj.getColumn(obj.rowposition,"구분"); 
    var sTblNm = obj.getColumn(obj.rowposition,"테이블명"); 
    
    Div00.Tab00.tabpage1.Combo01.index=0;
        
    ds_column.enableevent=false; 
	ds_column.clearData();
	ds_column.enableevent=true;
    
    ds_income_result.enableevent=false; 
	ds_income_result.clearData();
	ds_income_result.enableevent=true;
    
	switch(sGbn){
		case "01": Div00.Tab00.tabindex=0; 
		    //fn_getColumnList(); 
		    //Div00.Tab00.tabpage1.Combo01.value = sTblNm;
			break;
		case "05": Div00.Tab00.tabindex=1; 			 
			break;
		case "09": Div00.Tab00.tabindex=2; 			 
			break;		
	}		 
}

function Div00_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_SQL.addRow();
	ds_column.enableevent=false; 
	ds_column.clearData();
	ds_column.enableevent=true;
	Div00.Tab00.tabpage1.Combo01.index=0;
	Div00.Tab00.tabpage1.Combo02.index=0;
    Div00.Tab00.tabpage2.Combo02.index=0;
    
    Div00.Tab00.tabpage1.Combo03.index=0;
    Div00.Tab00.tabpage2.Combo03.index=0;
    
    Div00.Tab00.tabpage1.Combo04.index=0;
    Div00.Tab00.tabpage2.Combo04.index=0;
    
}

function Div00_btn_ok_onclick(GUBUN)
{ 
	//trace(ds_SQL.saveXML());
	//return;
	
   // if(ds_SQL.rowcount == 0) return; 
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_SQL)) {
        comSys.showMsg("I0010","I"); 
        return;
    }
    
    var qChk = false;
    
    if (GUBUN == "PASS") qChk = true;
    
    if (qChk == false) {
		if(comSys.showMsg("C0001","Q")) {
			qChk = true;
		}
	}
	
	//trace(ds_SQL.saveXML());
    
    if(qChk == true)
    {
        fsp_clear();
		fsp_addSave(
			"company:IncomeCalItemMaster_rate_i"	// insert 
			, "company:IncomeCalItemMaster_rate_i"	// update
			, "company:IncomeCalItemMaster_rate_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_SQL:U" 	// inDs
			,""	// outDs
			,"NO_EMP="+gv_userId	// args 
			,""
			,false
		);
	}
}

function Div00_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_SQL.rowcount == 0) return;
	ds_SQL.enableevent = false;
	ds_SQL.deleteRow(ds_SQL.rowposition);
	ds_SQL.enableevent = true;
	
	// 분류 행추가, 삭제 제어
	//btn_01.enable = true;
	//btn_02.enable = true;
	
	// 업데이트 제어
	//bDetailUpdate = false;
}

function Div00_Tab00_tabpage2_exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
   fn_SettingCalcDB();
   
   // 화면출력용.
    var sText = comSys.transNullToEmpty(Div00.Tab00.tabpage2.TextArea00.value);
    var sGridColumn = ds_payul01.getColumn(ds_payul01.rowposition,'INITEMNM');
    Div00.Tab00.tabpage2.TextArea00.value = sText+' '+sGridColumn;
   
   // DB저장용.
   var sText2 = comSys.transNullToEmpty(Div00.Tab00.tabpage2.TextArea01.value); 
   var sGridColumn2 = ds_payul01.getColumn(ds_payul01.rowposition,'itmCD');
   Div00.Tab00.tabpage2.TextArea01.value = sText2+sGridColumn2;
   
}
 
function fn_calcGbn(){
   var sText = comSys.transNullToEmpty(Div00.Tab00.tabpage2.TextArea00.value);
   var sCalcGbn =  Div00.Tab00.tabpage2.Combo00.value;
   Div00.Tab00.tabpage2.TextArea00.value = sText+' '+sCalcGbn;
}
function fn_calcGbn_DB(){
   var sText2 = comSys.transNullToEmpty(Div00.Tab00.tabpage2.TextArea01.value);
   var sCalcGbn2 =  Div00.Tab00.tabpage2.Combo00.value;
   Div00.Tab00.tabpage2.TextArea01.value = sText2+sCalcGbn2;
}
function Div00_Tab00_tabpage2_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
    fn_calcGbn();
    fn_calcGbn_DB();
 }  
function Div00_Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.Tab00.tabpage2.TextArea00.value="";
	Div00.Tab00.tabpage2.TextArea01.value="";
}

function Div00_Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_calcGbn();
	fn_calcGbn_DB();
}

function Div00_Tab00_tabpage1_exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	 var initemNm  = ds_detail.getColumn(ds_detail.rowposition,"INITEMNM");
	 var sInsuCode  = ds_detail.getColumn(ds_detail.rowposition,"ISRCORPCD");
	 var initemGbCd = ds_detail.getColumn(ds_detail.rowposition,"INITEMGBCD");
	 var initemCd   = ds_detail.getColumn(ds_detail.rowposition,"INITEMCD");
	 
	 var sGbn ="";
	 
     if(ds_SQL.rowcount == 0) {
	 var nRow = ds_SQL.addRow();
	 }
	 
	 var sTbIdx = Div00.Tab00.tabindex; 
	 //trace(sTbIdx);
	 switch (sTbIdx)
     {
       case 0 : sGbn = '01'; 
          Div00.Tab00.tabpage1.Edit00.value = ds_column.getColumn(e.row,"항목명");
	      Div00.Tab00.tabpage1.Edit01.value = Div00.Tab00.tabpage1.Combo01.value;
	      ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
	      //trace(sGbn);
       break;
       case 1 : sGbn = '05'; 
       ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
       break;
       case 2 : sGbn = '09';
       ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
       break;
     }	 
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목명",initemNm);
	 ds_SQL.setColumn(ds_SQL.rowposition,"보험사코드",sInsuCode);
	 ds_SQL.setColumn(ds_SQL.rowposition,"보험사코드",sInsuCode);
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목구분코드",initemGbCd);
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목코드",initemCd);
    
}

function fn_SettingCalcDB(){
	 var initemNm   = ds_detail.getColumn(ds_detail.rowposition,"INITEMNM");
	 var sInsuCode  = ds_detail.getColumn(ds_detail.rowposition,"ISRCORPCD");
	 var initemGbCd = ds_detail.getColumn(ds_detail.rowposition,"INITEMGBCD");
	 var initemCd   = ds_detail.getColumn(ds_detail.rowposition,"INITEMCD");
	 
	 var sGbn ="";
	 
     if(ds_SQL.rowcount == 0) {
	 var nRow = ds_SQL.addRow();
	 }
	 
	 var sTbIdx = Div00.Tab00.tabindex; 
	 
	 switch (sTbIdx)
     {
       case 0 : sGbn = '01'; 
          Div00.Tab00.tabpage1.Edit00.value = ds_column.getColumn(e.row,"항목명");
	      Div00.Tab00.tabpage1.Edit01.value = Div00.Tab00.tabpage1.Combo01.value;
	      ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
	      
       break;
       case 1 : sGbn = '05'; 
       ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
       break;
       case 2 : sGbn = '09';
       ds_SQL.setColumn(ds_SQL.rowposition,"구분",sGbn); 
       break;
     }	 
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목명",initemNm);
	 ds_SQL.setColumn(ds_SQL.rowposition,"보험사코드",sInsuCode);
	 ds_SQL.setColumn(ds_SQL.rowposition,"보험사코드",sInsuCode);
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목구분코드",initemGbCd);
	 ds_SQL.setColumn(ds_SQL.rowposition,"항목코드",initemCd);
	 
	 
}
function Div00_Tab00_tabpage3_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_SettingCalcDB();
	Div00.Tab00.tabpage3.Edit00.visible=true;
}

function ds_tbl_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
   
}

//쿼리검증 및 결과
function Div00_Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
   
   //fn_ModifyCheck();
   
   var sDate       = Div00.Tab00.tabpage1.cp_monthCal00.getData();   
   var sInsureCd   = comSys.transNullToEmpty(ds_SQL.getColumn(ds_SQL.rowposition,"보험사코드"));
   var sInitemgbCd = comSys.transNullToEmpty(ds_SQL.getColumn(ds_SQL.rowposition,"항목구분코드"));
   var sInitemCd   = comSys.transNullToEmpty(ds_SQL.getColumn(ds_SQL.rowposition,"항목코드"));
   var sSeq        = comSys.transNullToEmpty(ds_SQL.getColumn(ds_SQL.rowposition,"일련번호"));
		 
   fsp_clear();
   fsp_addSearch("company:IncomeCalItemMaster_Incomecalc_s", false);
	
   fsp_callService(
		""
		,""
		,""    	// inDs
		,"ds_income_result=ds_output_incal"// outDs
		,"마감년월="+sDate+" 원수사코드="+sInsureCd+" 작업항목구분코드="+sInitemgbCd+" 작업항목코드="+sInitemCd+" 일련번호="+sSeq
		,""     // 데이터셋 후처리..
		,true   //isErrorNotCall	
	); 

}

//ModifyCheck
function fn_ModifyCheck()
{
  if( comSys.isDsUpdateChk(ds_SQL) ){ 	  
      
  	  if(confirm( "수정된 데이터가 있습니다. \n\n저장하시겠습니까?", "Question", "Question")){         
					
		  Div00_btn_ok_onclick("PASS");
	  }	  
  } 
}


function ds_main_onload(obj:Dataset, e:DSLoadEventInfo)
{
	ds_calcType.copyData(ds_main,true);
	ds_calcType.insertRow(0)
	ds_calcType.setColumn(0,"INITEMGBNM","- 선택 -");	
    ds_calcType.setColumn(0,"INITEMGBCD",""); 
    Div00.Tab00.tabpage2.Combo01.index=0;
}

function Div00_Tab00_tabpage2_Combo01_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
	//if(obj.getRowType(e.row) == Dataset.ROWTYPE_INSERT) return;
    
	var gbnWWS = ds_main.getColumn(ds_main.rowposition,"ISRCORPCD");
	var gbnCD = obj.value;
	 
	
	ds_payul01.enableevent=false; 
	ds_payul01.clearData();
	ds_payul01.enableevent=true;
	
 
	fsp_clear(); 
	fsp_addSearch("company:IncomeCalItemMaster_rate_s", false);
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs 
					," ds_payul01=ds_output_rate " //   
					,"gbn=detail ISRCORPCD="+gbnWWS+" 분류코드="+gbnCD 	// args 							
					,"" //---- 콜백
					,true);
}
 

function ds_rptList00_onload(obj:Dataset, e:DSLoadEventInfo)
{ 
	ds_rptList01.copyData(ds_rptList00,true);  
    ds_rptList02.copyData(ds_rptList00,true);  
    ds_rptList03.copyData(ds_rptList00,true); 
    ds_rptList04.copyData(ds_rptList00,true); 
     	
	ds_rptList01.filter("항목구분코드=='R01'");
	ds_rptList02.filter("항목구분코드=='R02'");
    ds_rptList03.filter("항목구분코드=='R03'");  
    ds_rptList04.filter("항목구분코드=='R04'");  
}

function get_my_work_wonsusa()
{
	fsp_clear(); 
	fsp_addSearch("company:StaffInsuranceCharge_s", false);
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs 
					," ds_work_wonsusa=ds_output " //   
					,"사원코드="+gv_userId+" 사원명="+gv_userName 	// args 							
					,"" //---- 콜백
					,true);
}



