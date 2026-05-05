// /********************************************************************************
//  * Name		: InsureIncomeS.xfdl
//  * Title		: 지사수수료 (증권번호)건별조회 내역
//  * Desc		: 지사수수료 (증권번호)건별조회 내역
//  * 작성자		: 백성흠
//  * 작성일		: 2016.04.37
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sDate;
 var fv_deptLevel = 3; 
 var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드
 
 var today = Base.date.getDate();
 
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 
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
 	       //{code:"IS74", dsName:"ds_IS74", selecttype:"",targetObj:div_search.cbo_ConStat} //계약구분 	       
 	       //{code:"IS01", dsName:"ds_IS01",targetObj:exGrd_detail,bindcolumn:"보험사명",edit:"false"} //계약구분 (default 전체값을 없애기 위해서)
		];
	//공통코드 가져오기
	//gfn_comCode(param);		

			
    //계약구분 가져오기
	fn_getContractCD();
	
	//보험사 가져오기
	fn_getInSureCD();	
		
	//밸리데이션 설정
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화   
    
    div_search.cp_periodCal00.setData(["19000101",today.substring(0,6)+LastDateNum(today)]);  
      
      // 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    
    div_search.cp_periodMonthCal00.cal_from.value = gv_LastMonth;
    div_search.cp_periodMonthCal00.cal_to.value = gv_LastMonth;
    /////////////////////////////////////////////////
    
    //시스템관리자, 본사팀장, 본사사무직원인 경우 수정 가능 항목 설정
    //G99시스템관리자=00008,G00본사팀장=00030,G01본사팀원=00030
    //if (fv_sAuth == "00008" ||
    //    fv_sAuth == "00030" ||
    //    fv_sAuth == "00025")
//     if ( gv_orgAuthCode == '00' )
//     {
//         div_search.cb_ISRALL.visible = true;
// 		
//     }
//     else
//     {
		
		//본사아닐경우 원장건수~성적합계 삭제 170518 송
// 		this.exGrd_detail.deleteContentsCol("body",39, false);
// 		this.exGrd_detail.deleteContentsCol("body",38, false);
// 		this.exGrd_detail.deleteContentsCol("body",37, false);
// 		this.exGrd_detail.deleteContentsCol("body",36, false);
// 		this.exGrd_detail.deleteContentsCol("body",35, false);
// 		this.exGrd_detail.deleteContentsCol("body",34, false);
// 		this.exGrd_detail.deleteContentsCol("body",33, false);
// 		this.exGrd_detail.deleteContentsCol("body",32, false);
		
		
		//div_search.cb_ISRALL.visible = false;
		//div_search.cb_ISRALL.isChecked = false;
		
/*    }*/
    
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
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	//보험사 선택필수
	var sIS = div_search.cbo_Insure.value;;
	
	//var sChk = div_search.cb_ISRALL.isChecked();
	
// 	if ( sChk == true ) {
// 		sIS = 'ISR000';
// 	} else {
// 		sIS = div_search.cbo_Insure.value;
// 	}

	if (Base.isEmpty(sIS))
    {
        alert("보험사를 선택하세요");
        return;
    }
    	
    //생보전체, 손보전체, 모두 인 경우 지점선택 필수
//     if ( sIS == 'ISR000' || sIS == 'ISR100' || sIS == 'ISR200' )
//     {
// 		var aData = div_search.exOrg_dept.getData();
// 		
// 		if (Base.isEmpty(aData[2].code))
// 		{
// 			alert("지점을 선택하세요.");
// 			return;
// 		}
//     }
   
   // 데이터셋 초기화..
   GridClear();
   
   fn_DataSearch("ds_susuBasic_mst","01");  //조회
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
		,"fn_afterDataSearch"	  // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"Contract"  //서비스요청 ID	
	);  
}

/**
* 보험사 가져오기
*/
function fn_getInSureCD(){

    fsp_clear();
	fsp_addSearch("pay:InComeContractPgm_Insure_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	   // inDs
		,"ds_InsureCD=ds_output"   // outDs
		,""	// args 
		,"fn_afterDataSearch"	  // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false   //isSync
		,"InSure"  //서비스요청 ID	
	);   	 
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterDataSearch(ErrorCode, ErrorMsg, TrId) 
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
			objChk.cursor 	 = 'hand';
			if (ds_IS74.getColumn(i,"CD_CODE") == 'C13'){
			   sRight = sRight+80;		   
			} else if (ds_IS74.getColumn(i,"CD_CODE") == 'C15'){
			   sRight = sRight+80;	
			} else {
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
     
    //if ( gv_orgAuthCode == '00' )
    //{ 
       	ds_InsureCD.insertRow(0);
		ds_InsureCD.setColumn(0, "ISRCORPCD", "ISR000");
		ds_InsureCD.setColumn(0, "ISRCORPNM", "전체");
		ds_InsureCD.setColumn(0, "STR_RELATION2", "L");
		ds_InsureCD.setColumn(0, "NO_SORT", "000");
		
		ds_InsureCD.insertRow(1);
		ds_InsureCD.setColumn(1, "ISRCORPCD", "ISR000");
		ds_InsureCD.setColumn(1, "ISRCORPNM", "전체");
		ds_InsureCD.setColumn(1, "STR_RELATION2", "N");
		ds_InsureCD.setColumn(1, "NO_SORT", "000");
		
        ds_InsureCD.insertRow(2);
		ds_InsureCD.setColumn(2, "ISRCORPCD", "ISR100");
		ds_InsureCD.setColumn(2, "ISRCORPNM", "생보전체");
		ds_InsureCD.setColumn(2, "STR_RELATION2", "L");
		ds_InsureCD.setColumn(2, "NO_SORT", "100");
		
		ds_InsureCD.insertRow(3);
		ds_InsureCD.setColumn(3, "ISRCORPCD", "ISR200");
		ds_InsureCD.setColumn(3, "ISRCORPNM", "손보전체");
		ds_InsureCD.setColumn(3, "STR_RELATION2", "N");
		ds_InsureCD.setColumn(3, "NO_SORT", "200");
    //}
    
   	ds_InsureCD.filter("STR_RELATION2 == 'L'");	
   	ds_InsureCD.updateSortGroup("S:+NO_SORT");	
	div_search.cbo_Insure.index = 0;
   }
   
   ds_susuBasic_mst.keystring = "";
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
 

//데이터 조회
function fn_DataSearch(sDs,sWorkC){
	
	var strDat  = div_search.cp_monthCal00.getData();  // 마감일자..
	var sDeptCd = fn_ogranLastVal();
	var sInSureGbn = comSys.transNullToEmpty(div_search.Radio00.value);  //전체(A),생보(L),손보(N)
	var sInSureCd  = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	var sSawonCd  = comSys.transNullToEmpty(div_search.edt_procSw_cd.value);
	
// 	var sChk = div_search.cb_ISRALL.isChecked();
// 	
// 	//보험사 전체선택인 경우
// 	if ( sChk == true ) {
// 		sInSureGbn = 'C';
// 		sInSureCd = 'ISR000';
// 	}
	
	var sTime_S = comSys.transNullToEmpty(div_search.edt_Time_s.text);  //시작 회차
 	var sTime_E = comSys.transNullToEmpty(div_search.edt_Time_e.text);  //종료 회차
 	
	var sYYMM_S = div_search.cp_periodMonthCal00.getData()[0];  //조회 시작년월
	var sYYMM_E = div_search.cp_periodMonthCal00.getData()[1];  //조회 종료년월
	
	var sDate_S = div_search.cp_periodCal00.getData()[0];  //계약 시작년월
	var sDate_E = div_search.cp_periodCal00.getData()[1];  //계약 종료년월
	 	
 	var sContractNo = comSys.transNullToEmpty(div_search.edt_ContractNo.text);  //증권번호
 	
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
 	
	
	if ( sInSureCd == 'ISR000' || sInSureCd == 'ISR100' || sInSureCd == 'ISR200') {
		//타임아웃 설정 30분
		application.httptimeout = 1800;
	}
 	
 	ds_input.setColumn(0,"업적년월",strDat);
 	ds_input.setColumn(0,"점포코드",sDeptCd);
 	ds_input.setColumn(0,"보험사구분",sInSureGbn);
 	ds_input.setColumn(0,"보험사코드",sInSureCd);
 	ds_input.setColumn(0,"시작회차",sTime_S);
 	ds_input.setColumn(0,"종료회차",sTime_E);
 	ds_input.setColumn(0,"계약시작일자",sDate_S);
 	ds_input.setColumn(0,"계약종료일자",sDate_E);
 	ds_input.setColumn(0,"증권번호",sContractNo);
 	ds_input.setColumn(0,"조회시작년월",sYYMM_S);
 	ds_input.setColumn(0,"조회종료년월",sYYMM_E);
 	ds_input.setColumn(0,"계약상태",sContStat);
 	ds_input.setColumn(0,"조회구분",sWorkC);
 	ds_input.setColumn(0,"작업자",fv_sNoEmp);
 	ds_input.setColumn(0,"작업자",fv_sNoEmp);
 	ds_input.setColumn(0,"권한",gv_orgAuthCode);
 	ds_input.setColumn(0,"FP사원",sSawonCd);
   	
 	
 	//sWorkC : 01(조회), 02(구간조회)
	fsp_clear();
	fsp_addSearch("pay:P_InComeContractPgm_s", false);
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,sDs+"=ds_output"	// outDs
		,""//"업적년월="+strDat+" 점포코드="+sDeptCd+" 보험사구분="+sInSureGbn+" 보험사코드="+sInSureCd+" 시작회차="+sTime_S+" 종료회차="+sTime_E
	//	+" 계약시작일자="+sDate_S+" 계약종료일자="+sDate_E+" 증권번호="+sContractNo+" 조회시작년월="+sYYMM_S+" 조회종료년월="+sYYMM_E
	//	+" 계약상태="+sContStat+" 조회구분="+sWorkC+" 작업자="+fv_sNoEmp
		,"fn_afterDataSearch" // 데이터셋 후처리..
		,false   //isErrorNotCall (false:에러가 발생한 경우 -> 호출함)
		,false   //isNotShow
		,false
	);
				
}

//그리드 클리어
function GridClear(){     
   ds_susuBasic_mst.deleteAll();
   sta_gridListCnt1.text = '[총 0건]';
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";	
    
    var csvdata=  "";
	
	//Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i=0;i<nCount;i++){
		//trace(i+' '+dsNam.getCellText(-1,i));
		
		csvdata= csvdata+ "\""+dsNam.getCellText(-1,i)+"\"";
		if(i!=nCount-1){
			csvdata=csvdata+",";
		}
	}
		
	//body추가
	 csvdata = csvdata + "\n" +  dsNam.getCsvData() 
	 	
	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
    /*
		170517 FileDialog00생성 방법 변경.송하나
		var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
	*/
 	var fdlg = new FileDialog;    
    var virtualFile =  fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;       
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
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
	ds_InsureCD.filter("STR_RELATION2 == '"+rdoVal+"'" ); 
	div_search.cbo_Insure.index=0;
	GridClear(); 
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sISName = div_search.cbo_Insure.text;
   
/*   var sChk = div_search.cb_ISRALL.isChecked();*/
	
// 	if ( sChk == true ) {
// 		sISName = '생손보전체';
// 	}
    
   if (ds_susuBasic_mst.rowcount < 5000 ){
	   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(exGrd_detail, "","Sheet1",false);   
	   }	
   } else {
	   if(comSys.showMsg(" [속도향상] [CSV]화일로 내문서 폴더에 작업을 진행하시겠습니까?  [취소버튼] 선택시 [엑셀Export] 작업됩니다.","Q")){ 
	      excel_down_csv(sISName+"_지사수수료 건별조회("+today+")",exGrd_detail);		  
	   } else {
	     comSys.exportExcel2(exGrd_detail, "","Sheet1",false);   
	   }
   }  	
}


//구간조회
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
   fn_DataSearch("ds_susuBasic_mst","02");  //구간조회  		
}


function ds_susuBasic_mst_onload(obj:Dataset, e:DSLoadEventInfo)
{
   sta_gridListCnt1.text = comSys.getGridRowCntText(obj);	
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


function exGrd_detail_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{   
    var iRow = e.row; 
    sYYMM  = ds_susuBasic_mst.getColumn(iRow,"업적년월");
    sConNO = ds_susuBasic_mst.getColumn(iRow,"증권번호");

    sISRCd      = ds_susuBasic_mst.getColumn(iRow,"보험사코드");
    sConSawonCd = ds_susuBasic_mst.getColumn(iRow,"FP코드");  //FP코드 = 계약관리자
    sConGBCd    = ds_susuBasic_mst.getColumn(iRow,"계약구분정보");
    sConInt     = ds_susuBasic_mst.getColumn(iRow,"납입회차");
           
	var oArgs = {pv_sYYMM:sYYMM,pv_sISRCd:sISRCd,pv_sConSawonCd:sConSawonCd,pv_sConGBCd:sConGBCd,pv_sConNO:sConNO,pv_sConInt:sConInt};    
    var rtn = comSys.openPopup("Pay::FPIncomeResultListPgm_p01.xfdl", "FPIncomeResultListPgm_p01", oArgs);	    
}

// function div_search_cb_ISRALL_onclick(obj:CheckBox,  e:ClickEventInfo)
// {
// 	var sChk = div_search.cb_ISRALL.isChecked();
// 	
// 	if ( sChk == true ) {
// 		div_search.Radio00.enable = false;
// 		div_search.cbo_Insure.enable = false;
// 	} else {
// 		div_search.Radio00.enable = true;
// 		div_search.cbo_Insure.enable = true;
// 	}
// 	
// }

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrd_detail; 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

//소계(보기, 숨김)
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	switch(e.postvalue){
		case "숨김":
			ds_susuBasic_mst.keystring = "";
			break;
		case "보기":
			ds_susuBasic_mst.keystring = "G:점포명";
			break;
	}
}


/**********************************************************************************
 ★ 설명
    해당월의 마지막 날짜를 숫자로 구하기 
 ★ parameter 
    1. sDate : yyyyMMdd형태의 날짜 ( 예 : "20121122" )
 ★ return 
    - 성공 = 마지막 날짜 숫자값 ( 예 : 30 )
    - 실패 = -1
**********************************************************************************/
function LastDateNum(sDate)
{
    var nMonth, nLastDate;

	if( IsNull(sDate) )		return -1;
	
	nMonth = parseInt(sDate.substr(4,2), 10);
    if( nMonth == 1 || nMonth == 3 || nMonth == 5 || nMonth == 7  || nMonth == 8 || nMonth == 10 || nMonth == 12 )
		nLastDate = 31;
    else if( nMonth == 2 )  
    {
        if( IsLeapYear(sDate) == true )
			nLastDate = 29;
        else
			nLastDate = 28;
    } 
    else 
		nLastDate = 30;
		
	return nLastDate;
}


////////////////////////////////////////////////////////////////////////////////
// String & Number Start
////////////////////////////////////////////////////////////////////////////////
/*******************************************************************************
 ★ 설명
    입력값이 null에 해당하는 경우 모두를 한번에 체크한다.
 ★ Parameter
    1. sValue : 체크할 문자열( 예 : null 또는 undefined 또는 "" 또는 "abc" )
 ★ return
    - sValue가 "undefined", null, ""인 경우 = true
    - 이외의 경우 = false
******************************************************************************/
function IsNull(sValue)
{
	if( new String(sValue).valueOf() == "undefined")
		return true;
	if( sValue == null )
		return true;
	if( sValue.toString().length == 0 )
		return true;

	return false;
}
////////////////////////////////////////////////////////////////////////////////
// Date Start
////////////////////////////////////////////////////////////////////////////////
/*******************************************************************************
 ★ 설명
    윤년여부 확인
 ★ parameter 
    sDate : yyyyMMdd형태의 날짜 ( 예 : "20121122" )
 ★ return 
    - sDate가 윤년인 경우 = true
    - sDate가 윤년이 아닌 경우 = false
    - sDate가 입력되지 않은 경우 = false
******************************************************************************/  
function IsLeapYear(sDate)
{
    var ret;
    var nY;
    
    if( IsNull(sDate) )		return false;
    
    nY = parseInt(sDate.substring(0,4), 10);

    if ((nY % 4) == 0) 
    {
        if ((nY % 100) != 0 || (nY % 400) == 0) 
            ret = true;
        else 
            ret = false;
    } 
    else 
        ret = false;
  
    return ret;
}

function div_search_btn_initProcSw_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_procSw_cd.value = '';
	div_search.edt_procSw_nm.value = '';
}

function div_search_btn_schProcSw_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
    if(!Base.isEmpty(rtn)) {
		div_search.edt_procSw_cd.value = rtn[0];
		div_search.edt_procSw_nm.value = rtn[1];
	}
}

//복사하기
function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
  if( e.ctrlKey && e.keycode == 67 ){
    gfn_CopyToClipboard(obj,"100");
  }
  else if( e.ctrlKey && e.keycode == 86 ){  
    gfn_CopyToClipboard(obj,"200");
  }
}
