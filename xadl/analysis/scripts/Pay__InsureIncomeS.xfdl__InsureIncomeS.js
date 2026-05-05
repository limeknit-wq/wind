// /********************************************************************************
//  * Name			: InsureIncomeS.xfdl
//  * Title			: 지사수수료 원수사별조회 내역
//  * Desc			: 지사수수료 원수사별조회 내역
//  * 작성자		: 손혜진
//  * 작성일		: 2016.02.03
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sDate;
 var fv_deptLevel = 3; 
 var fv_WorkGbn;         //fv_WorkGbn : 01(조회), 02(구간조회)
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
    //화면상에서는 색깔을 넣었지만(개발시 해당 컴포넌트 알리기 위함), 실행시에는 색깔 제외
    Div00.style.background = '#f9f9f7';
    
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
 	        {code:"IS01",  dsName:"ds_Insure", selecttype:"S",targetObj:div_search.cbo_Insure} //보험사 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	ds_Insure.filter("STR_RELATION2 == 'L'");	
	ds_Insure.updateSortGroup("S:+NO_SORT");
	div_search.cbo_Insure.index=0;
		
    //계약구분 가져오기
	fn_getContractCD();
			
	//밸리데이션 설정
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    div_search.exOrg_dept.exFn_compoClear();          //조직콤포넌트 초기화
    
   //집계, 상세 컬럼 조회      
   fn_ColSearch("ds_basicCode" ,"DTL","01"); 
     
   // 기본적으로 전월 셋팅.//////////////////////
   div_search.cp_monthCal00.setData(gv_LastMonth);
   /////////////////////////////////////////////////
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
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	//보험사 선택필수
	var sIS = div_search.cbo_Insure.value;
	
	if (Base.isEmpty(sIS))
    {
        alert("보험사를 선택하세요");
        return;
    }	
   
   // 데이터셋 초기화..
   ds_susuBasic_mst.clearData();
   
   fv_WorkGbn = "01";     //fv_WorkGbn : 01(조회), 02(구간조회)
   fn_DataSearch("ds_susuBasic_mst","DTL",fv_WorkGbn);
}

/**
* 계약구분 가져오기
*/
function fn_getContractCD(){

    fsp_clear();
	fsp_addSearch("company:CommonCode_01_s", false);

	// connect the server 
	fsp_callService(
		 ""
		,""
		,""	                    // inDs
		,"ds_IS74=ds_output"    // outDs
		,"MOD=CONT CL_CODE=IS74"  // args 
		,"fn_afterContractSearch" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"Contract"  //서비스요청 ID	
	);  
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterDataSearch() 
{ 
	exGrd_detail.createFormat(); //데이터셋을 기준으로 상세그리드를 재생성
	
	RowCnt = ds_basicCode.rowcount-1;	
	
	for(var i=0;i<=RowCnt; i++){
		
		//증권번호 텍스트 처리
		if (exGrd_detail.getCellProperty("head", i, "text") == "증권번호"){
			exGrd_detail.setCellProperty("body", i, "displaytype", "text");
		}
				
	    exGrd_detail.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"항목명"));
	    	    
 	    //exGrd_detail.setCellProperty("body", i, "background",  "expr(Column0==''합    계''?''#BAD8CA'':'''')");
 	    //exGrd_detail.setCellProperty("body", i, "background2", "expr(Column0==''합    계''?''#BAD8CA'':'''')");
	    	    
	    //업적년월, 점포코드, 점포명, 증권번호 -> TEXT(Excel 변환시 제대로 표현)
	    if (i <= 3) {
	      exGrd_detail.setCellProperty("body", i, "displaytype", "text");
	    }  
	    
	    if (i >= 9) {
	       exGrd_detail.setCellProperty("body", i, "align", "right");
	    }
	}
}

function fn_afterContractSearch(ErrorCode, ErrorMsg, TrId) 
{
   if (TrId == 'Contract'){
		//동적으로 체크박스 생성 (시작)  ----------------------------------    
		//Div00 위치가 변동되면.. 반드시.. left,right,top,bottom 위치값 변경해야 함.
		var sleft  = 0;
		var sRight = 50;
			
		for(var i = 0; i < ds_IS74.getRowCount(); i++){
			var objChk = new CheckBox();
			
			if (i == 0) {
			   objChk.init("chkBox"+i, sleft, 5, sRight, 18 );
			}
			else {
			   objChk.init("chkBox"+i, sleft, 5, sRight, 18 );		
			}
			
			Div00.addChild( "chkBox"+i, objChk); 
			objChk.show();
			objChk.truevalue = ds_IS74.getColumn(i,"CD_CODE");
			objChk.value     = ds_IS74.getColumn(i,"CD_CODE");
			objChk.text      = ds_IS74.getColumn(i,"NM_CODE");
			if (ds_IS74.getColumn(i,"CD_CODE") == 'C13'){
			   sRight = sRight+80;		   
			} else if (ds_IS74.getColumn(i,"CD_CODE") == 'C15'){
			   sRight = sRight+80;				
			}else {
			   if (i == 0) {
				 sRight = sRight;
			   }
			   else {
				 sRight = sRight+55;
			   }
			}
			sleft = sleft + 200;		
		}	
		//동적으로 체크박스 생성 (끝)  ----------------------------------	   
   }
   else if (TrId == 'InSure') {
   	ds_InsureCD.filter("STR_RELATION2 == 'L'");		
	div_search.cbo_Insure.index = 0;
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
 

// 컬럼조회
function fn_ColSearch(sDs,sWorkC,sWorkGbn){
	
	var strDat = div_search.cp_monthCal00.getData();  // 마감일자..
	var sDeptCd = fn_ogranLastVal();
	var sIS = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	var sYYMM_S = "";      //조회 시작년월
	var sYYMM_E = "";      //조회 종료년월
	var sContractNo = "";  //증권번호
		
	//sWorkGbn : 01(조회), 02(구간조회) -> DEFAULT : 01
	fsp_clear();
	fsp_addSearch("pay:P_InsureIncomeS_s", false);
	fsp_callService(
		""
		,""
		,""	// inDs
		,sDs+"=ds_output"	// outDs
		,"업적년월="+strDat+" 점포코드="+sDeptCd+" 보험사코드="+sIS+" 작업용도=COL 작업내용="+sWorkC+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 조회구분="+sWorkGbn
		,"" // 데이터셋 후처리..
		,true
	);
}	
	
//데이터 조회
function fn_DataSearch(sDs,sWorkC,sWorkGbn)
{	
	var strDat = div_search.cp_monthCal00.getData();  // 마감일자..
	var sDeptCd = fn_ogranLastVal();
	var sIS = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	var sYYMM_S = div_search.cp_periodMonthCal00.getData()[0];  //조회 시작년월
	var sYYMM_E = div_search.cp_periodMonthCal00.getData()[1];  //조회 종료년월
	var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
	
	var fv_sFPCd = "";
  	
 	var sContStat = "";    //계약상태
 	//계약상태값 체크 (시작) ----------------------------------------
    var chk_Obj;
    for(var i = 0; i < ds_IS74.getRowCount(); i++){
		chk_Obj = eval("Div00.chkBox"+i);
        
		if (chk_Obj.value != false){           
           if (sContStat == "") 
           {
              sContStat = chk_Obj.truevalue;
           }   
           else
           {
              sContStat = sContStat + ","+chk_Obj.truevalue;
           }   
		}
	}
 	//계약상태값 체크 (끝) ----------------------------------------
 	
 	//trace("업적년월="+strDat+" 점포코드="+sDeptCd+" 보험사코드="+sIS+" 작업용도=DAT 작업내용="+sWorkC+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 조회구분="+sWorkGbn+" 계약상태="+sContStat);
 	
 	 		
	//sWorkGbn : 01(조회), 02(구간조회)
	fsp_clear();
	fsp_addSearch("pay:P_InsureIncomeS_s", false);
	fsp_callService(
		""
		,""
		,""	// inDs
		,sDs+"=ds_output"	// outDs
		,"업적년월="+strDat+" 점포코드="+sDeptCd+" 사원코드="+fv_sFPCd+" 보험사코드="+sIS+" 작업용도=DAT 작업내용="+sWorkC+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E+" 조회구분="+sWorkGbn+" 계약상태="+sContStat
		,"fn_afterDataSearch" // 데이터셋 후처리..
		,true
	);
}		

//그리드 클리어
function GridClear(){
   
   for(var j=0;j<ds_susuBasic_mst.colcount;j++){  // 그리드 헤더 초기화..
      exGrd_detail.setCellProperty("head", j, "text", "");
   }
   
   ds_susuBasic_mst.deleteAll();
		
   sta_gridListCnt1.text = "[총 0 건]";

   //집계, 상세 컬럼 조회
   fn_ColSearch("ds_basicCode" ,"DTL","01");   
}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

//보험사 선택시
function div_search_cbo_Insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
  GridClear(); 
}


function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value; 
	ds_Insure.filter("STR_RELATION2 == '"+rdoVal+"' && STR_RELATION4 == 'T'" ); 
	div_search.cbo_Insure.index=0;
		
	GridClear();
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrd_detail, "","Sheet1",false);   
   }	
}

function ds_susuBasic_mst_onload(obj:Dataset, e:DSLoadEventInfo)
{
	sta_gridListCnt1.text = comSys.getGridRowCntText(obj);
}

function div_search_Btn_Gugan_Search_onclick(obj:Button,  e:ClickEventInfo)
{
	//보험사선택필수
	var sIS = div_search.cbo_Insure.value;
    var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
	
    //ISR000(생손보전체),ISR100(생보전체),ISR200(손보전체)
    //증권번호가 없을 경우 보험사 선택해야 함.
    if (Base.isEmpty(sContractNo))  
    {
		if ((Base.isEmpty(sIS)) || (sIS == "ISR000") || (sIS == "ISR100") || (sIS == "ISR200"))
		{
			alert("보험사를 선택하세요.[전체]를 선택할 수 없습니다.");
			return;
		}	
    }
       
   // 데이터셋 초기화..
   ds_susuBasic_mst.clearData();
   
   fv_WorkGbn = "02";     //fv_WorkGbn : 01(조회), 02(구간조회)
   fn_DataSearch("ds_susuBasic_mst","DTL",fv_WorkGbn);
}

function div_search_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
    var chk_Obj;
    for(var i = 0; i < ds_IS74.getRowCount(); i++){
		chk_Obj = eval("Div00.chkBox"+i);

		if (obj.value == true){
           chk_Obj.value = ds_IS74.getColumn(i,"CD_CODE");
		}
		else
		{
		   chk_Obj.value = obj.value;
		}
	}	
}

