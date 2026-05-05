


/*===============================================================================
 * 1.FORM 변수 선언 영역 //전역변수 선언 , 라이브러리
*=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var cntFirst = 'N';

var today = Base.date.getDate();
var sday = Base.date.getFirstDate(today);

var rdoVal1; 
var rdoVal2; 
var gv_strGbn = "수금";
//var lv_userCode   = gds_userInfo.getColumn(gds_UserInfo.rowposition, 0);
var lv_userCode = gv_userId;
var gv_EmpName     = gv_userName;

var gv_DbGridCnt;  // 입력할 데이터 전체 건수를 5만으로 나웠을때...값

/*===============================================================================
 * 2. Form oninit/onload event 처리 //폼에대한 이벤트 처리
 *=============================================================================*/
   
function fn_onload(obj:Form, e:LoadEventInfo)
{   
	gfn_loadForm(obj);
	
	var param = [ 
		{code:"IS01", dsName:"ds_IS01", 	selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_YN00}	// 보험사코드
		,{code:"HU240", dsName:"ds_HU240", 	selecttype:"A", targetObj:Tab00.tabpage2.div_search.cbo_YN01}	// 오류코드
	];
		
	//공통코드 가져오기
	gfn_comCode(param);	

	// 조회 조건 날짜 셋팅
	Tab00.tabpage2.div_search.cp_periodCal.setData([sday, today]);
	Tab00.tabpage3.div_search.cp_periodCal.setData([sday, today]);
	
	//=================================================================
	
	fn_mkRadio();
}


//화면 젤 위에 생보사
function ds_insureCode_onload(obj:Dataset, e:DSLoadEventInfo)
{
	 var cnt = ds_insureCode.rowcount;	 
	 Static02.visible=false;	 
	 if(cnt==0){
	     Static02.visible=true;
	     Static02.text = "제휴중인 생보사를 추가하세요 !";
	 }
	 else {
	   
	 }
}

//화면 젤 위에 손보사
function ds_insureCode00_onload(obj:Dataset, e:DSLoadEventInfo)
{
	 var cnt = ds_insureCode00.rowcount;	 
	  Static01.visible=false;	 
	 if(cnt==0){
	     Static01.visible=true;
	     Static01.text = "제휴중인 손보사를 추가하세요 !";
	 }
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 function fn_search(obj:Button,  e:ClickEventInfo)
{
	var tabGbn = Tab00.tabindex;
	
	 switch(tabGbn) {
		case "1" :
				var sDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[0];
				var eDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[1];
				
				fnc_getConmst(sDate,eDate,'0');
			break;
		case "2" :
				ds_suList.clearData;
				 ds_suList01.clearData;
				 var sdate = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cp_periodCal.getData()[0]);
				 var edate = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cp_periodCal.getData()[1]);
				 var ordGbn = comSys.transNullToEmpty(Tab00.tabpage3.div_search.Radio00.value);     
				 
				// 신규로 들어온 계약건 가져오기.
				ds_suList.url = "DataURL::Jsp/Contract/select_suList.jsp?"+
								 "gbn=72&gbn1="+sdate+ 
								 "&gbn2="+edate+
								 "&gbn3="+ordGbn+
								 "&cmpNam="    +gv_DB;
				ds_suList.load(true, false); 
			break;
	}
}

//  //tab3_조회
// function Tab00_tabpage3_btn_select_onclick(obj:Button,  e:ClickEventInfo)
// {
//      ds_suList.clearData;
//      ds_suList01.clearData;
// 	 var sdate = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cp_periodCal.getData()[0]);
//      var edate = comSys.transNullToEmpty(Tab00.tabpage3.div_search.cp_periodCal.getData()[1]);
//      var ordGbn = comSys.transNullToEmpty(Tab00.tabpage3.div_search.Radio00.value);     
//      
//     // 신규로 들어온 계약건 가져오기.
//     ds_suList.url = "DataURL::Jsp/Contract/select_suList.jsp?"+
// 					 "gbn=72&gbn1="+sdate+ 
// 					 "&gbn2="+edate+
// 					 "&gbn3="+ordGbn+
// 					 "&cmpNam="    +gv_DB;
//     ds_suList.load(true, false); 
// }
// 
// //tab2 조회
// function btn_select_onclick(obj:Button,  e:ClickEventInfo)
// {
// 	var sDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[0];
// 	var eDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[1];
// 	
// 	fnc_getConmst(sDate,eDate,'0');
// }

function fnc_getConmst(sday,today,gbn){
    
    var strCmbFnd = comSys.transNullToEmpty(Tab00.tabpage2.div_search.cbo_YN02.value);
    var strEdtFnd = comSys.transNullToEmpty(Tab00.tabpage2.div_search.edt_dbName.value); 
    var cb_insure = comSys.transNullToEmpty(Tab00.tabpage2.div_search.cbo_YN00.value); 
    var ordGbn   = "0";      // 신규(0) / 보유(1)
    var iuGbn     = comSys.transNullToEmpty(Tab00.tabpage2.div_search.Radio01.value);     // 오류 10 , 정상 20 
    var errCode   = comSys.transNullToEmpty(Tab00.tabpage2.div_search.cbo_YN01.value); // 오류코드
    if(errCode == '00000') errCode="";
    
    ds_conList90.clearData();
    ds_output_excel.clearData();

    if(iuGbn == 'i'){
       Tab00.tabpage2.Button00.enable = true;
       Tab00.tabpage2.Button02.enable = true;
    } else {
       Tab00.tabpage2.Button00.enable = false;
       Tab00.tabpage2.Button02.enable = false;
    }
   
   var strURL = "DataURL::Jsp/Contract/select_suList.jsp?"+
					 "gbn=74&sdate="+sday+ 
					 "&edate="+today+
					 "&ordGbn="+ordGbn+   // 신규,보유구분.
					 "&iuGbn="+iuGbn+
					 "&sacode="	+lv_userCode+  
					 "&errCode="+errCode+
					 "&edtfnd="+strEdtFnd+
					 "&cb_insure=" +cb_insure+
					 "&cmpNam="    +gv_DB; 
    
   if( gbn == '0' ){
    // 처리건 가져오기.
    ds_conList90.url = strURL;
    ds_conList90.load(true, false);
   }
   else {
    ds_output_excel.url = strURL;
    ds_output_excel.load(true, false); 
   } 
   
}

//탭1 패턴저장
function Tab00_tabpage1_pattern_save_onclick(obj:Button,  e:ClickEventInfo)
{
  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  var chkdate = Tab00.tabpage1.strDate.value; 
      
  if (rdoVal1 || rdoVal2) {  
     if(rdoVal1) jeCode = rdoVal1;
     if(rdoVal2) jeCode = rdoVal2;   
     
     var rowCnt = ds_pattern00.rowcount;
     
    // var ordGbnType = Tab00.tabpage1.Radio00.value;
	 var ordGbn ='사용인코드';
	 //if (ordGbnType=='0') ordGbn ='신계약';
	
    // 패턴저장...
	transaction("save",
	            "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=82&cnt="+rowCnt+"&wrkGbn="+ordGbn+"&jeCode="+jeCode+"&wrkNam="+lv_userCode+"&cmpNam="+gv_DB,
	            "input=ds_pattern00:U", "out_ds=output", "in_var2=2", "fn_callback2", true, 0, false );
   }
}

//생보 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("insaorg:ExtUpSayoungF_s1", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_insureCode=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}

//손보 가져오기
function fn_genDate2(){
	fsp_clear();
	fsp_addSearch("insaorg:ExtUpSayoungF_s2", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_insureCode00=ds_output"	// outDs
		, ""
		, ""
		, true
	);
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

function fn_callback(strSvcId, nErrorCode, strErrorMsg )
{
    var chkdate = Tab00.tabpage1.strDate.value;
    var jeCode = fnc_insuCode();
     
    
	if( strSvcId == "save_001" )
	{    
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		    // 1번째 처리 완료...
            ds_output_list01.clearData();
            
            if(gv_DbGridCnt > 0 ){
              // 2st proc
                 totCnt2 = ds_output_list02.rowcount;
   	             if(confirm(" 두번째 처리, "+totCnt2+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
				    fn_dbproc(2,totCnt2);
				    
				 }
              
             }      
            else { 
                // 최종 매칭처리
				fn_dbproc(100,1);
					
				ds_excel00.clearData(); 
				ds_output_list.clearData();
           }
       }    
	}
    if( strSvcId == "save_002" )  // 두번째 처리..한후에 다시..
	{
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		    // 2번째 처리 완료...
            ds_output_list02.clearData();
            
            if(gv_DbGridCnt > 1 ){
              // 3st proc
                 totCnt3 = ds_output_list03.rowcount;
   	             if(confirm(" 세번째 처리, "+totCnt3+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
				    fn_dbproc(3,totCnt3); 
				 }
              
             }      
             else { 
               // 최종 매칭처리
				fn_dbproc(100,1);
				ds_excel00.clearData(); 
				ds_output_list.clearData();
				
           }
         }
	}
    if( strSvcId == "save_003" )  // 세번째 처리..한후에 다시..
	{
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		    // 3번째 처리 완료...
            ds_output_list03.clearData();
            if(gv_DbGridCnt > 2 ){
              // 4st proc
                 totCnt4 = ds_output_list04.rowcount;
   	             if(confirm(" 네번째 처리, "+totCnt4+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
				    fn_dbproc(4,totCnt4);				    
				 }
              
             }      
             else { 
               // 최종 매칭처리
				fn_dbproc(100,1);
				ds_excel00.clearData(); 
				ds_output_list.clearData();
				
           }
        }
	}
	if( strSvcId == "save_004" )  // 네번째 처리..한후에 다시..
	{
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		    // 4번째 처리 완료...
            ds_output_list04.clearData();
            
            if(gv_DbGridCnt > 3 ){
              // 4st proc
                 totCnt5= ds_output_list05.rowcount;
   	             if(confirm(" 다섯번째 처리, "+totCnt5+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
				    fn_dbproc(5,totCnt5);
				    
				 }
              
             }      
             else { 
             // 최종 매칭처리
				fn_dbproc(100,1);
				ds_excel00.clearData(); 
				ds_output_list.clearData();
				
           }
        }
	}
	if( strSvcId == "save_005" )  // 다섯번째 처리..한후에 다시..
	{
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
            //this.div_upExcel.div_progBar.visible=false; 
            }
		else {
		    alert("     저장 완료!!! (" + strErrorMsg+" 건처리)" ); 
		    //5번째 처리 완료...
            ds_output_list05.clearData();
            
            if(gv_DbGridCnt > 4 ){
              // 4st proc
                 totCnt6 = ds_output_list06.rowcount;
   	             if(confirm(" 여섯번째 처리, "+totCnt6+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
				    fn_dbproc(6,totCnt6);
				    
				 }
              
             }      
             else { 
             // 최종 매칭처리
				fn_dbproc(100,1);
				ds_excel00.clearData(); 
				ds_output_list.clearData();
				
           }
        }
	}
	
	if( strSvcId == "save_100" )  // 매치정보 저장...
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else
		    alert("     최종 매칭 완료 !!!" );
		    // ds_match_mst.load(true, false); 		    
           //ds_sheet_all.clear();
	} 
	
	if( strSvcId == "save1" )  // 매치정보 저장...
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else
		    alert("     엑셀파일 옵션 저장 완료!!!" );
		    ds_match_mst.load(true, false); 		    
           //ds_sheet_all.clear();
	}
	if( strSvcId == "save07" )  // 패턴 저장...
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else
		    alert("     수입추출 패턴 저장 완료!!!" );
		    ds_pattern00.load(true, false);  
	}
	if( strSvcId == "save_proc" )  // 프로시져 일괄생성.
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else
		    alert("     프로시져 생성완료!!! (" + strErrorMsg+" 건처리)" ); 
	}
}


var out_var;	
function fn_callback2(strSvcId, nErrorCode, strErrorMsg)
{
	if( strSvcId == "save" )
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else
			alert("     저장 완료!!!" + "out_var=" + strErrorMsg );
            ds_pattern.load(true, false);
	}
}


function fn_callback3(strSvcId, nErrorCode, strErrorMsg)
{
   rdoVal1 = rdoSangBo.value;
   rdoVal2 = rdoSonBo.value;
   var chkdate = Tab00.tabpage1.strDate.value; 
      
	if (rdoVal1 || rdoVal2) {  
		 if(rdoVal1) jeCode = rdoVal1;
		 if(rdoVal2) jeCode = rdoVal2;   	
	}   
     
	if( strSvcId == "save" )
	{
		if( nErrorCode < 0 ) {
			alert("     저장 실패 : " + strErrorMsg);			
           // div_progBar.visible=false; 
            }
		else {
		   alert("     수납정보 이관 저장 완료!!! ["+ strErrorMsg +"]" ); 
		   ds_excel00.clearData();
		   ds_format.clearData();
		   
		    Tab00.tabpage1.Edit01.value='0';
			Tab00.tabpage1.Edit02.value='0';
			
			// 02, 수납처리 통계 가져오기...  
			var chkdate = Tab00.tabpage1.strDate.value; 
			ds_his.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=12&gbn1="+chkdate+"&gbn2="+jeCode+"&gbn3="+lv_userCode+"&cmpNam="+gv_DB;
			ds_his.load(true, false); 
		 	fnc_getVal(jeCode); //최종작업일 가져오기..
        }
	}
	
	if( strSvcId == "save_order" )  // 계약으로 이관..
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else {
			alert("     계약으로 이관 저장 완료!!!" ); 
			ds_conList90.load(true, false); 
        }    
	} 
	
	if( strSvcId == "del_order" )  // 계약  삭제..
	{
		if( nErrorCode < 0 )
			alert("     삭제 실패 : " + strErrorMsg);
		else {
			alert("     사용인코드 삭제 완료!!!" ); 
			ds_suList.load(true, false);
			ds_suList01.clearData();
			 
        }    
	} 
	if( strSvcId == "save_all" )  // 계약으로 일괄 이관..
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else {
			alert("     사용인코드 일괄 저장 완료!!!" ); 
			ds_conList90.load(true, false); 
        }    
	} 
	if( strSvcId == "NumGbn" )  // 수납번호 생성...
	{
		if( nErrorCode < 0 )
			alert("     수납번호 생성 실패 : " + strErrorMsg);
		else {
			Tab00.tabpage1.edt_suNo.value=TestVar;
        }    
	} 
	
	if( strSvcId == "del_deposit" )  // 수납삭제 => 초기화..처리
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else {
			alert("     입금(수납)내역이 성공적으로 삭제되었습니다 !" );
			// 기본 계약리스트 가져오기..  
			ds_suList.load(true, false); 
        }    
	}
	if( strSvcId == "del_deposit2" )  // 수납삭제 => 초기화..처리
	{
		if( nErrorCode < 0 )
			alert("     저장 실패 : " + strErrorMsg);
		else {
			alert("     입금(수납)내역이 성공적으로 삭제되었습니다 !" );
			// 기본 계약리스트 가져오기..  
			ds_suList.load(true, false); 
			ds_suList01.load(true, false); 
        }    
	}
	if( strSvcId == "up_option" )
	{
		if( nErrorCode < 0 )
			alert("     업로드 옵션저장 실패 : " + strErrorMsg);
		else {
			alert("     업로드 옵션 저장 완료!!!" ); 
			ds_option.load(true, false);  
        }    
	}
	
}

/*===============================================================================
* 5.사용자 FUNCTION 영역 
*=============================================================================*/
function fn_mkRadio(){
	fn_genDate();
	ds_insureCode00.clearData();
 	fn_genDate2();	 	
}


//var TestVar2; //서버에서 넘겨주는 값을 받기 위해 폼변수를 생성한다.
// function fnc_getSuNum()
// {
// 	transaction("NumGbn", "http://www.gasupport.co.kr:8080/Jsp/BasicCode/select_return_value.jsp?gbn=60&NumGbn=계약&cmpNam="+gv_DB, "", "", "", "fn_callback");
// }

function fnc_uploadExcel(rdoVal)  // 제휴사별 엑셀자료 업로드...
{ 
	var sFile;	
	sFile = FileDialog00.open("FileOpen", FileDialog00.LOAD, "%MYDOCUMENT%"); 	
	var objImport = new ExtCommon();
       
	var GridCnt;
	var arr;
	var spName;
	var nColCnt,nRowCnt, nGColCnt, nGRowCnt,startRow;
	  
	startRow = 1;  // row 시작위치.. 컬럼제목부터..  
    GridCnt  = 0;
     
	var z = 0;           
          
	skipcol = 1;   
	if (rdoVal == '00012' || rdoVal == '00001' || rdoVal=='00018' || rdoVal=='00024' ){
		skipcol = 0;  // 흥국생명,환화생명일 경우...첫컬럼 공백이라도 row 가져오게...
	}
                       
	objImport.excelImportByIndex(sFile.fullpath,
	0,               // sheet index Num
	"ds_excel00",      // 데이타셋 명..					
	1,               // 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
	1,               // 1:일반숫자형식, 0:지수형식추출
	1,               // 소숫점자리수 지점
	startRow,        // row 불러올 위치...: 1번 제목 라인..
	1,               // numcheck
	skipcol,         // /skipcol : 첫번째 열이 비었어도..전체행(row) 생략하지 않기.. 첫번째 컬럼에 데이타가 있어야함.. 
	1);              //intColStart : Column 시작 위치 지정 
	GridCnt = ds_excel00.getRowCount(); 
	   	            
	Tab00.tabpage1.Edit01.value = GridCnt; 
	   	 	     
	// 미리 자리를 만들어 놓고.... 
	objImport.excelImportByIndex(sFile.fullpath,
	0,               // sheet index Num
	"ds_output_list",      // 데이타셋 명..					
	1,               // 데이터셋의 컬럼정보 사용여부..( 사용1, 무시0 )
	1,               // 1:일반숫자형식, 0:지수형식추출
	1,               // 소숫점자리수 지점
	startRow,        // row 불러올 위치...: 1번 제목 라인..
	1,               // numcheck
	skipcol,         // /skipcol : 첫번째 열이 비었어도..전체행(row) 생략하지 않기.. 첫번째 컬럼에 데이타가 있어야함.. 
	1);              //intColStart : Column 시작 위치 지정 
				
	// 잡아놓은 자리 clear 시킨다...
	for(var j=0; j < ds_excel00.rowcount ;j++){ 		
		for(var k=0;k< ds_output_list.colcount;k++){
			ds_output_list.setColumn(j,k,''); 
		}
	}
	for(var k=0;k< ds_excel00.colcount;k++){
		Tab00.tabpage1.Grid03.setCellProperty("body", k, "background", '#ffffffff');
	}
				
	objImport = null;
	var rowCnt = GridCnt-1; 
}

 // 엑셀다운로드 2 => 셋팅된 폼으로 
function gfn_excel_down_form(jeName,gridNam){
	//ExportItem 삭제 방법1
	var nCnt = ExportObject00.clear();

	ExportObject00.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	//var sheetName = "테스트";
	
	var fileName = jeName+".xlsx";
	
	ExportObject00.activepagename = sheetName;	
	ExportObject00.exportfilename = fileName;
	
	ExportObject00.exportopenmode = "overwrite";
	var ret = ExportObject00.addExportItem(ExportItemTypes.GRID,  gridNam, sheetName+"!A1" );
	ExportObject00.exporteventtype = "itemrecord";
	ExportObject00.exportuitype = "exportprogress";
	ExportObject00.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject00.export();
} 

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
//탭1 옆에 패턴지우는 버튼...
function Tab00_tabpage1_Button05_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_pattern00.deleteRow(ds_pattern00.rowposition);
}

//탭1 엑셀파일
function div_upExcel_Button00_onclick(obj:Button,  e:ClickEventInfo)
{	   
  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  var rdoVal;  
 
   if (rdoVal1 || rdoVal2) {  
      if(rdoVal1) rdoVal = rdoVal1;
      if(rdoVal2) rdoVal = rdoVal2; 
      
      ds_excel00.clearData();
	  ds_format.clearData(); 
	  
	   Tab00.tabpage1.Div00.visible=true;
	   
       fnc_uploadExcel(rdoVal);  // 엑셀불러오기...

       Tab00.tabpage1.Div01.visible=false;
       Tab00.tabpage1.Div00.visible=false;
       
   } 
   else {
    alert("제휴사를 선택하세요 !");
   }
}

//탭1 업로드 옵션셋팅
function Tab00_tabpage1_Button06_onclick(obj:Button,  e:ClickEventInfo)
{
	 Div00.position2 = "absolute l:220 w:538 t:208 h:218";
	 Div00.visible=true;
}

//탭1 불필요 라인제거 (위)
function div_upExcel_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_excel00.deleteRow(ds_excel00.rowposition);
	ds_format.deleteRow(ds_format.rowposition);
	Tab00.tabpage1.Edit02.value = ds_output_list.getRowCount()-1;	
}

//탭1 패턴으로 추출
function fnc_getPattern(obj:Button,  e:ClickEventInfo)
{
     var x;
     var y;
     var strNam;
     var strNam2;
     var strText;
     
      if(ds_excel00.rowcount == 0){
        alert("   엑셀파일을 먼저 불러오세요. ");
        return false;
      }  
     
     if(ds_pattern00.rowcount == 0){
        alert("  등록된 추출 패턴이 없습니다! ");
        return false;
      }  
        
     for(var z=0;z < ds_pattern00.rowcount;z++){
        strNam = ds_pattern00.getColumn(z,'항목명');
        x = parseInt(ds_pattern00.getColumn(z,'엑셀'),10); // int 변환...
        y = parseInt(ds_pattern00.getColumn(z,'추출'),10);
        strNam2 = ds_pattern00.getColumn(z,'엑셀항목명');
	    
	  	    
	     if(confirm("    "+ strNam + " = "+strNam2+" (엑셀:"+x+"행)을 추출 하시겠습니까?", "Question", "question") ) {
	     // 추출해서 아래로 내리기...
	     fnc_moveExcelRow(x,y);		 
	     }
	 }
}

//탭1 사용인코드 업로드
function Tab00_tabpage1_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
   if(ds_output_list.rowcount == 0){
      alert("     계약자료를 추출하세요..");
      return false;
   }
    var rowCnt = Tab00.tabpage1.Edit02.value;
    if(confirm("     "+rowCnt+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) {
		fnc_griddata_divided();		
     }
	
}

//탭1 csv버튼
function Tab00_tabpage1_Button03_onclick(obj:Button,  e:ClickEventInfo)
{   
   gfn_excel_down_csv("계약추출_리스트("+today+")",ds_output_list);
}

// 엑셀다운로드 1 => CSV 형태..
function gfn_excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";
	var fd = new FileDialog();

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
     var virtualFile = fd.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
     var fileName = virtualFile.fullpath;     
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(dsNam.saveCSV());
	vfile.close();
}


//턉1 불필요라인제거(아래)
function Tab00_tabpage1_btn_delRow_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_output_list.deleteRow(ds_output_list.rowposition);
}



//============탭1 버튼끝============//

//탭2 조회내용삭제
function Tab00_tabpage2_btn_clear_onclick(obj:Button,  e:ClickEventInfo)
{
	Tab00.tabpage2.div_search.cbo_YN00.index=0;
	Tab00.tabpage2.div_search.cbo_YN02.index=0;
	Tab00.tabpage2.div_search.edt_dbName.value='';
	Tab00.tabpage2.div_search.Radio01.index = 0;
	Tab00.tabpage2.div_search.cp_periodCal.setData([sday, today]);
}

//탭2 오류건 엑셀받기
 function tab2_btn_click(){
   // 처리한 자료  가져오기.. 
    var sDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[0];
	var eDate	= Tab00.tabpage2.div_search.cp_periodCal.getData()[1];
	
	fnc_getConmst(sDate,eDate,'1');
 }


//탭2 엑셀버튼
function btn_dwnExcel_onclick(obj:Button,  e:ClickEventInfo)
{
   fn_excel_down2("수납자료",Tab00.tabpage2.Grid01);
}

function fn_excel_down2(jeName,gridNam){
	//ExportItem 삭제 방법1
	var nCnt = ExportObject00.clear();

	ExportObject00.exporttype = ExportTypes.EXCEL;
	
	var sheetName = jeName;
	
	var fileName = jeName+".xlsx";
	
	ExportObject00.activepagename = sheetName;	
	ExportObject00.exportfilename = fileName;
	
	ExportObject00.exportopenmode = "overwrite";
	var ret = ExportObject00.addExportItem(ExportItemTypes.GRID,  gridNam, sheetName+"!A1" );
	ExportObject00.exporteventtype = "itemrecord";
	ExportObject00.exportuitype = "exportprogress";
	ExportObject00.exportmessageprocess = "%d 항목을 출력중입니다. %d/%d";

	ExportObject00.export();
}

//============탭2 버튼끝============//


function div_upExcel_btn_Excel_onclick(obj:Button,  e:ClickEventInfo)
{ 
  rdoVal1 = div_upExcel.rdoSangBo.value;
  rdoVal2 = div_upExcel.rdoSonBo.value;
  
  var rdoVal;
      
	var childlist = div_upExcel.components;
	var childcomp = childlist[0];
 
     
 
   if (rdoVal1 || rdoVal2) {  
      if(rdoVal1) rdoVal = rdoVal1;
      if(rdoVal2) rdoVal = rdoVal2;
      
      ds_excel00.clearData();
	  ds_format.clearData();
	  ds_conList01.clearData();
	  Tab00.tabpage1.strTotCnt.text = 0;
	
      fnc_uploadExcel(rdoVal);
   }
   else {
    alert("     업로드 할 엑셀자료 - 제휴사를 선택하세요 !");
   }
    
}

// excel 에서 값가져와서 결과grid 에 뿌려주기...	
function fn_searchData(ColNum,Snam,iRowCnt,ik){
    if(ds_sheet_all.getColumn( 0,ik) == Snam ) {
		for(var j=1; j < 5 ;j++){
		   ds_con.setColumn(iRowCnt+j-1,ColNum,ds_sheet_all.getColumn(j,ik)); 
	      }
	} 
} 
   


function fnc_insuCode(){  // 보험사코드...fnc
  rdoVal1 = comSys.transNullToEmpty(div_upExcel.rdoSangBo.value);
  rdoVal2 = comSys.transNullToEmpty(div_upExcel.rdoSonBo.value); 
  var jeCode = '';    
  if (rdoVal1 || rdoVal2) {  
     if(rdoVal1) jeCode = rdoVal1;
     if(rdoVal2) jeCode = rdoVal2;   
  }   
   return jeCode;
}


function div_upExcel_rdoSangBo_onitemclick(obj:Radio, e:RadioMouseEventInfo)
{
	rdoSonBo.index=-1;
}

var TestVar; //서버에서 넘겨주는 값을 받기 위해 폼변수를 생성한다.

function fnc_getVal(insuCode)
{ 
	transaction("Test", "http://ga.gasupport.co.kr/Jsp/BasicCode/select_return_value.jsp?gbn=11&insuCode="+insuCode+"&sacode="+lv_userCode+"&cmpNam="+gv_DB, "", "", "", "fn_CallBack01");
}

function fn_CallBack01(strSvcID, nErrorCode, strErrorMag)
{
	Tab00.tabpage1.Static12.text = TestVar; 
}

function get_outputData(rdoVal){ 
  var outputDate = Tab00.tabpage1.strDate.value;
 
  //  제휴사 추출정보 가져오기.
  ds_sheet_all.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn1="+outputDate+"&gbn2="+rdoVal+"&cmpNam="+gv_DB;		   
  ds_sheet_all.load(true, false); 	
     
}

function get_rdoData(rdoVal){   
  // 02 : 제휴사 매칭항목정보 가져오기.
  ds_match_dtl.url = "DataURL::Jsp/Contract/select_upExcel.jsp?gbn1="+gv_strGbn+"&gbn2="+rdoVal+"&cmpNam="+gv_DB;		   
  ds_match_dtl.load(true, false); 	
  
}

function fnc_newMstIns()  // 수금_mst 등록처리...
{
  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  
   
   if (rdoVal1 || rdoVal2) {  
      if(rdoVal1) jeCode = rdoVal1;
      if(rdoVal2) jeCode = rdoVal2;
      var jeName;
      if(div_upExcel.rdoSangBo.text) jeName = div_upExcel.rdoSangBo.text;
      if(div_upExcel.rdoSonBo.text)  jeName = div_upExcel.rdoSonBo.text;
      
      ds_match_mst.addRow();
      ds_match_mst.setColumn(ds_match_mst.rowposition,'제휴사코드',jeCode);
      ds_match_mst.setColumn(ds_match_mst.rowposition,'상단제외행갯수' ,0);
      ds_match_mst.setColumn(ds_match_mst.rowposition,'하단제외행갯수' ,0);
      div_upExcel.edt_FileNam.setFocus();
      
      }
   else {
       alert("    제휴사를 먼저 선택하세요 ");
   }  
}

function div_upExcel_rdoSonBo_onitemclick(obj:Radio, e:RadioMouseEventInfo)
{
	rdoSangBo.index=-1;
}

// 라디오박스 클릭시....
function fn_itmChanged(obj:Radio){
    var rdoVal = obj.value;  
	//alert(rdoVal);
	fds_match_dtl.filterstr  = "제휴사코드 =="+rdoVal; 

}
function div_upExcel_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	 fn_itmChanged(obj);
}

function div_upExcel_Radio05_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_itmChanged(obj);
}

function fnc_newInsert()
{
  rdoVal1 = div_upExcel.rdoSangBo.value;
  rdoVal2 = div_upExcel.rdoSonBo.value;
  
   
   if (rdoVal1 || rdoVal2) {  
      if(rdoVal1) jeCode = rdoVal1;
      if(rdoVal2) jeCode = rdoVal2;
      var jeName;
      if(div_upExcel.rdoSangBo.text) jeName = div_upExcel.rdoSangBo.text;
      if(div_upExcel.rdoSonBo.text)  jeName = div_upExcel.rdoSonBo.text;
      
      ds_match_dtl.addRow();
      ds_match_dtl.setColumn(ds_match_dtl.rowposition,'제휴사코드',jeCode);
      ds_match_dtl.setColumn(ds_match_dtl.rowposition,'제휴사명'  ,jeName);
      
      }
   else {
       alert("    제휴사를 먼저 선택하세요 ");
   }  
	
}
  
function btn_delete_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_match_dtl.deleteRow(ds_match_dtl.rowposition);
}
 

function div_upExcel_rdoSonBo_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value;  
	
	var rtnVal = rdoSonBo.index;
	
	ds_excel00.clearData();
	ds_format.clearData();
	
	Tab00.tabpage1.Edit01.value='0';
	Tab00.tabpage1.Edit02.value='0'; 
	
	Tab00.tabpage2.div_search.cbo_YN00.value=rdoVal;
	
	var chkdate = Tab00.tabpage1.strDate.value; 
	
	// 옵션체크..에 보험사코드..
	Div00.insuCode.value = rdoVal;
	Div00.insuName.text = "[ "+rdoSonBo.text+" ]";
	
	fnc_getData(chkdate,rdoVal);
	 
}
 
function div_upExcel_btn_newMst_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_newMstIns();
}

function div_upExcel_btn_saveMst_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_save_match_mst();
}

function fn_getCombo(){  // Grid의 Combo list 가져오기..

 ds_match_info.url = "DataURL::Jsp/BasicCode/Select_ComCode_Detail.jsp?Gbn1=05005&cmpNam="+gv_DB;   
 ds_match_info.load(true, false); 
 
} 

function fn_insureCode(nw){

           ds_insureCode00.url = "DataURL::Jsp/Organization/select_sawonRelData.jsp?Gbn1=01&Gbn2="+nw+"&cmpNam="+gv_DB; 
		   ds_insureCode00.filter("결과3 =='"+nw+"'");
	       ds_insureCode00.load(true, false); 
	       //cb_insure.index=0;
	       
}

function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	var rdoVal = obj.value;

	 // 03:보험사코드 (생보)
    fn_insureCode(rdoVal);
}
 
function fnc_getConmst2(){
    
    var strSdate = Tab00.tabpage3.div_search.cp_periodCal.getData()[0];
    var strEdate = Tab00.tabpage3.div_search.cp_periodCal.getData()[1];
   
    ds_state.url = "DataURL::Jsp/Contract/select_suList.jsp?"+
					 "gbn=05&gbn1="+strSdate+  
					 "&gbn2=" +strEdate+
					 "&cmpNam="    +gv_DB;
    ds_state.load(true, false);
    
}

function Tab00_tabpage2_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	 var conNum   = ds_conList00.getColumn(ds_conList00.rowposition,'증권번호'); 
     var insuCode = ds_conList00.getColumn(ds_conList00.rowposition,'제휴사');
      
     // 수납정보 가져오기...  
	 ds_sunap_his.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=01&gbn1="+insuCode+"&gbn2="+conNum+"&cmpNam="+gv_DB;
	 ds_sunap_his.load(true, false);
}

function Tab00_tabpage3_btn_save3_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_getConmst2();
}


function div_upExcel_Grid00_ondrag(obj:Grid, e:GridDragEventInfo)
{  
   
   if(e.cell==-1){
  //    trace("값없음");
    return;
   }
    
   // trace("drag:"+obj.name);
	var nId = ds_excel00.getColumn(e.col, e.row);
	//alert(nId);
	
	Tab00.tabpage1.Edit00.value = e.col;
	Tab00.tabpage1.Edit03.value = ds_excel00.getColumn(0,e.col);
	
	obj.setCellProperty("body", e.col, "background", 'papayawhip');
	
	var objDragData = new DragDataObject();
		objDragData.setData( DragDataFormats.CSV, nId);
		
	//trace(DragDataFormats.TEXT);
	e.dragimage= Tab00.tabpage1.edt_drag.saveToImageObject();
	e.dragdata = objDragData;
	
	//alert(e.dragdata);
	
	return true;
 
}

// 문자열 str에서 숫자만 남기고 모든 문자를 제거.
function trimAllChar(str)
{
  var i=0;
  var dst="";

  for (i=0;i<str.length;i++)
  {
    if ( str.charAt(i)>='0' && str.charAt(i)<='9')
      dst+=str.charAt(i);
  }

  return dst;
} 

function div_upExcel_Grid01_ondrop(obj:Grid, e:GridDragEventInfo)
{
	
	var nSrcRow = e.dragdata.getData(DragDataFormats.CSV);
    var x = Tab00.tabpage1.Edit00.value;  // 엑셀에서 drag 한  col
    var colNum = e.cell;     
	var nStartRow = e.row;
	var insuCode = fnc_insuCode();	 
       
	     
 	if(e.fromobject.name == "Grid01"){
		  for(var j=1; j < ds_excel00.rowcount ;j++){ 								  
			 								
				 //##  ' 제거하는 부분..
				  var strText = ds_excel00.getColumn(j,x);
				  if(strText == null || strText == ""){
										     
				  }
				  else {
				    var v_ret = null;
					var v_regExp = new RegExp("'");
					v_ret = strText.replace(v_regExp, "");
					v_ret = v_ret.replace('[', ""); 
					v_ret = v_ret.replace(']', "");
					v_ret = v_ret.replace(',', ""); 
					if (colNum == 8){ // 8번 사용인코드 => 문자제거하고 숫자만 남게처리
					    if(insuCode=='00001' || insuCode=='00025'){
					      v_ret = trimAllChar(v_ret);
					     }
					}
					if (colNum == 1){  // 입금보험료 => '' 일때, 0 으로 넣어주게 처리.
					    if (v_ret == '') v_ret = 0;
					} 
					if (colNum == 3){  //  최종납입월도...
					   // v_ret = gfn_DateCheck(v_ret);
					   v_ret = trimAllChar(v_ret);
					   if(!IsDateMonth(v_ret)){
					     // alert("   최종납입월도를 정확히 선택하세요 !");
					     // return false;
					     v_ret = "";
					   }
					}
					if (colNum == 4){  //  최종입금일자..
					   // v_ret = gfn_DateCheck(v_ret);
					   v_ret = trimAllChar(v_ret);
					   //trace(IsDate(v_ret));
					   //if(!IsDate(v_ret)){
					   //   alert("   최종입금일자를 정확히 선택하세요 !");
					   //   return false;
					   //}
					}
					if (colNum == 2){ //   2번 납입회차 => 문자제거하고 숫자만 남게처리
					    v_ret = trimAllChar(v_ret);
					    v_ret = toNumber(v_ret);
					}
					if (colNum == 9 ){ // 9번 이체일자/ 2번 납입회차 => 문자제거하고 숫자만 남게처리
					    v_ret = trimAllChar(v_ret);
					}
				    ds_format.setColumn(j-1,colNum,v_ret); 
					
				  }
		 } // end of for
	 
	}					   
	Tab00.tabpage1.Edit02.value = ds_format.getRowCount()-1;	
	
	var xNam = Tab00.tabpage1.Edit03.value;  // 엑셀에서 클릭한 col head 명
	
	fnc_setPattern(x,colNum,xNam); 
		
}

function div_upExcel_Grid00_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	var dsObj = eval(obj.binddataset);
	var v_Colid = obj.getCellProperty("body", e.cell, "text").replace("bind:", "");
	
	for (var i=0; i<dsObj.getRowCount(); i++) {
		obj.setCellProperty("body", 3, "background", 'lightcyan');
	}
}



function Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var k=0;
     for(var i=0; i<ds_conList90.rowcount; i++){
			//ds_conList00.setColumn(i, "chk", 1 );
			if(ds_conList90.getColumn(i,"chk") == 1){
			   k = k+1;
			}
	 } 
	 if (k==0){
	   alert("    선택한 수납자료가 없습니다. 삭제할 계약건을 선택하세요 ! ");
	   return false;
	 }	
	 if(confirm("     선택한 수금자료를 삭제하시겠습니까?", "Question", "question") ) {	    
	    
		this.transaction("del_order"
				  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=05&cnt="+k+"&wrkNam="+lv_userCode+"&cmpNam="+gv_DB
				  ,	"input=ds_conList90:A",  "out_ds=output", "in_var2=2"
				  , "fn_callback"
				  , true, 0, false );
				  
	 }
}



function div_upExcel_Grid00_ondrop(obj:Grid, e:GridDragEventInfo)
{
	
	var arrDragData = e.dragdata.getData(DragDataFormats.CSV);
	fnc_uploadExcel_drag(arrDragData);
	
}

function Tab00_tabpage1_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//var nId = ds_excel.getColumn(e.col, "Column1");	//alert(nId);
	
	Tab00.tabpage1.Edit00.value = e.col;
	Tab00.tabpage1.Edit03.value = ds_excel00.getColumn(0,e.col);
	 
	obj.setCellProperty("body", e.col, "background", 'papayawhip');
}

function Tab00_tabpage1_Grid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var nId = ds_output_list.getColumn(e.col, "사용인코드");	
	
	//alert(nId);
	
	
	Tab00.tabpage1.Edit04.value = e.col;
	
	 var x = Tab00.tabpage1.Edit00.value;  // 엑셀에서 클릭한 col
     var y = e.col;  // 표준포맷에서 클릭한  col
     var xNam = Tab00.tabpage1.Edit03.value;  // 엑셀에서 클릭한 col head 명
     
    fnc_moveExcelRow(x,y);
    fnc_setPattern(x,y,xNam);    
}

// 패턴셋팅...============================================================================
function fnc_setPattern(x,y,xNam){  // y:수납위치..
     
  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  var chkdate = Tab00.tabpage1.strDate.value; 
      
  if (rdoVal1 || rdoVal2) {  
     if(rdoVal1) jeCode = rdoVal1;
     if(rdoVal2) jeCode = rdoVal2;   
  }   
     
    // var colName = ds_format.getColumn(0,y);
    var colName = Tab00.tabpage1.Grid01.getCellProperty("head",y,"text"); 
    
     
     // 먼저 등록된 패턴이 있는지 체크..
     var colNameYN = 'N';
     for(var i=0;i<ds_pattern00.rowcount;i++){ 
        if (colName == ds_pattern00.getColumn(i,'항목명')){
            ds_pattern00.setColumn(i,'엑셀',x);
            ds_pattern00.setColumn(i,'추출',y);
            ds_pattern00.setColumn(i,'엑셀항목명',xNam);
            colNameYN = 'Y';
        }                
     }
     
     if(colNameYN == 'N') {
		 var nRow = ds_pattern00.addRow(); 
		 ds_pattern00.setColumn(nRow,'보험사코드',jeCode);  // 보험사코드
		 ds_pattern00.setColumn(nRow,'항목명',colName); // 추출항목명
		 ds_pattern00.setColumn(nRow,'엑셀',x);       // 엑셀좌표
		 ds_pattern00.setColumn(nRow,'추출',y);       // 추출좌표   
		 ds_pattern00.setColumn(nRow,'엑셀항목명',xNam);    // 엑셀추출항목명.
     }
     
}

//가져온거...★
function gfn_Trim(sValue)
{
    if (sValue == null) return "";
    if (new String(sValue).valueOf() == "undefined") return "";
    if (new String(sValue) == null) return "";

    var retVal = (new String(sValue)).replace(/^\s+|\s+$/g, '');

    return retVal;
}

function fnc_moveExcelRow(x,y){   // 위치선정 수납추출..

          var insuCode = fnc_insuCode();	
          
		  for(var j=1; j < ds_excel00.rowcount ;j++){ 								  
			 								
				 //##  ' 제거하는 부분..
				  var strText = ds_excel00.getColumn(j,x);
				  
				  if(strText == null || strText == ""){
				        v_ret = '';
						//if (y == 11 || y==12 || y == 13 || y==14 || y==15){  // 보험료 , 환산보험료 => '' 일때, 0 으로 넣어주게 처리.
						//	v_ret = '0';					     
						//}	
                        ds_output_list.setColumn(j-1,y,v_ret); 												      
				  }
				  else {
				    strText = gfn_Trim(strText); // 공백제거...
				    var v_ret = null;				    
					var v_regExp = new RegExp("'");
					v_ret = strText.replace(v_regExp, "");
					v_ret = v_ret.replace('[', ""); 
					v_ret = v_ret.replace(']', "");
					v_ret = v_ret.replace(',', ""); 
								   
       			    ds_output_list.setColumn(j-1,y,v_ret); 
					
				  }
		 } // end of for
	     Tab00.tabpage1.Edit02.value = ds_output_list.rowcount -1;
}  

/* 6자리 년월 형식 맞는지 체크.. */
function IsDateMonth(sDate)
{	
	if( IsNull(sDate) )	return false;  
	
   // if( sDate.length != 6 )
   //     return false;
    
    if( sDate.length < 6 )
        return false;
       
    if( IsNum(sDate) != true )
        return false;
    
	var nMonth  = parseInt(sDate.substring(4,6), 10);	
    
    if( nMonth < 1 || nMonth > 12 ) 
        return false;
    
    var nDate  = parseInt(sDate.substring(0,4), 10);
    //trace(nDate);
    if( nDate < 1990 || nDate > 2020 )
        return false;
    
    return true;
}

/*******************************************************************************
 ★ 설명
    날짜 형식이 맞는지 확인
 ★ parameter 
    sDate : yyyyMMdd형태의 날짜 ( 예 : "20121122" )
 ★ return 
    - 날짜형식이 맞는 경우 = true
    - 날짜형식이 맞지 않는 경우 = false
    - sDate가 입력되지 않은 경우 = false
******************************************************************************/  
function IsDate(sDate)
{	
	if( IsNull(sDate) )		return false;
	
    if( sDate.length < 8 )
        return false;
    
    if( IsNum(sDate) != true )
        return false;
    
	var nMonth  = parseInt(sDate.substring(4,6), 10);
	var nDate  = parseInt(sDate.substring(6,8), 10);
    
    if( nMonth < 1 || nMonth > 12 ) 
        return false;
        
    var nDate  = parseInt(sDate.substring(0,4), 10);
    if( nDate < 1990 || nDate > 2020 )
        return false;
    
    return true;
}

function fnc_insuCode(){
  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  var chkdate = Tab00.tabpage1.strDate.value; 
      
  if (rdoVal1 || rdoVal2) {  
     if(rdoVal1) jeCode = rdoVal1;
     if(rdoVal2) jeCode = rdoVal2;   
  }   
  
   return jeCode;
}


// undefined 처리...0 으로 함수.........가져온거 ★
function gfn_nullToZero(vsPram)
{
  if (vsPram == null || vsPram == "undefined") { 
      vsPram = 0;
   }
   return parseInt(vsPram);
}


// 분할저장...
function fnc_griddata_divided()
{   var totCnt  = 0;
    var totCnt1 = 0;
    var totCnt2 = 0;
    var totCnt3 = 0;
    var totCnt4 = 0;
    var totCnt5 = 0;
    var totCnt6 = 0;
    
	totCnt = gfn_nullToZero(ds_output_list.rowcount)-1;
    iRowCnt =  totCnt;  
    ds_output_list01.clear;
    ds_output_list02.clear;
    ds_output_list03.clear;
    ds_output_list04.clear;
   
    gv_DbGridCnt = parseInt(iRowCnt / 50000);
    //fnc_data_parsing(gv_DbGridCnt);
    
    
        switch( gv_DbGridCnt )  // 5만건을 기본처리건으로 진행..
			{
				case 0 : // 50,000 건 이하는 전체 올리기...	                    
						 //ds_output_list.filter("currow>0&&currow<30");
					    ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						fn_dbproc(1,totCnt1);
						break;
						
				case 1 : // 5만이상 ~ 끝까지.  				         
						ds_output_list.filter("currow<50000");
						ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						
						
						ds_output_list.filter("currow>=50000");
   	                    ds_output_list02.copyData(ds_output_list,true);
   	                    //totCnt2 = ds_output_list02.rowcount;
   	                    
   	                     if(confirm("  "+totCnt1+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
						    fn_dbproc(1,totCnt1);
						 } 
						break;				
				case 2 : // 10만이상 ~ 끝 
				        ds_output_list.filter("currow<50000");
						ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						
						ds_output_list.filter("currow>=50000&&currow<100000");
   	                    ds_output_list02.copyData(ds_output_list,true);	
   	                    totCnt2 = ds_output_list02.rowcount;
   	                    
   	                    ds_output_list.filter("currow>=100000");
   	                    ds_output_list03.copyData(ds_output_list,true);	
   	                    totCnt3 = ds_output_list03.rowcount;
   	                    
   	                    if(confirm("  "+totCnt1+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
						    fn_dbproc(1,totCnt1);
						 } 
						break;	 		
				case 3 : 
				        ds_output_list.filter("currow<50000");
						ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						
						
						ds_output_list.filter("currow>=50000&&currow<100000");
   	                    ds_output_list02.copyData(ds_output_list,true);	
   	                    totCnt2 = ds_output_list02.rowcount;
						
						
   	                    ds_output_list.filter("currow>=100000&&currow<150000");
   	                    ds_output_list03.copyData(ds_output_list,true);	
   	                    totCnt3 = ds_output_list03.rowcount;
						
						
   	                    ds_output_list.filter("currow>=150000");
   	                    ds_output_list04.copyData(ds_output_list,true);	
   	                    totCnt4 = ds_output_list04.rowcount;
   	                    
   	                    if(confirm("  "+totCnt1+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
						    fn_dbproc(1,totCnt1);
						 } 
						break;	 
				case 4 : 
				        ds_output_list.filter("currow<50000");
						ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						
						
						ds_output_list.filter("currow>=50000&&currow<100000");
   	                    ds_output_list02.copyData(ds_output_list,true);	
   	                    totCnt2 = ds_output_list02.rowcount;
						
						
   	                    ds_output_list.filter("currow>=100000&&currow<150000");
   	                    ds_output_list03.copyData(ds_output_list,true);	
   	                    totCnt3 = ds_output_list03.rowcount;
						
						
   	                    ds_output_list.filter("currow>=150000&&currow<200000");
   	                    ds_output_list04.copyData(ds_output_list,true);	
   	                    totCnt4 = ds_output_list04.rowcount;
   	                    
   	                    ds_output_list.filter("currow>=200000");
   	                    ds_output_list05.copyData(ds_output_list,true);	
   	                    totCnt5 = ds_output_list05.rowcount;
   	                    
   	                    if(confirm("  "+totCnt1+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
						    fn_dbproc(1,totCnt1);
						 } 
						break;	
				case 5 : 
				        ds_output_list.filter("currow<50000");
						ds_output_list01.copyData(ds_output_list,true);
						totCnt1 = ds_output_list01.rowcount;
						
						
						ds_output_list.filter("currow>=50000&&currow<100000");
   	                    ds_output_list02.copyData(ds_output_list,true);	
   	                    totCnt2 = ds_output_list02.rowcount;
						
						
   	                    ds_output_list.filter("currow>=100000&&currow<150000");
   	                    ds_output_list03.copyData(ds_output_list,true);	
   	                    totCnt3 = ds_output_list03.rowcount;
						
						
   	                    ds_output_list.filter("currow>=150000&&currow<200000");
   	                    ds_output_list04.copyData(ds_output_list,true);	
   	                    totCnt4 = ds_output_list04.rowcount;
   	                    
   	                    ds_output_list.filter("currow>=200000&&currow<250000");
   	                    ds_output_list05.copyData(ds_output_list,true);	
   	                    totCnt5 = ds_output_list05.rowcount;
   	                    
   	                    ds_output_list.filter("currow>=250000");
   	                    ds_output_list06.copyData(ds_output_list,true);	
   	                    totCnt6 = ds_output_list06.rowcount;
   	                    
   	                    if(confirm("  "+totCnt1+" 건을 DB에 저장 하시겠습니까?", "Question", "question") ) { 
						    fn_dbproc(1,totCnt1);
						 } 
						break;	 				 		
			}
			 
}

function fn_dbproc(iOrd,totCnt){ 
 
  var chkdate = Tab00.tabpage1.strDate.value;  
  var jeCode  = fnc_insuCode();
  var ordGbn  = '0';//Tab00.tabpage1.Radio00.value;  
  
  //var prcYN   = Tab00.tabpage1.CheckBox00.value; // Y: 기존오류정보 삭제하고 올리기...             
            
      switch( iOrd )  // 순차적으로...
			{
			  case 1 :
			    var chkgbn = comSys.transNullToEmpty(Tab00.tabpage1.chkbox_delyn.value);  // 기자료 삭제 : N, 누적으로 Y                
				transaction("save_001"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn="+chkgbn+"&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list01:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;
			    		  
	          case 2 : 
				transaction("save_002"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list02:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	
			  case 3 :
				transaction("save_003"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list03:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	  
	          case 4 :
				transaction("save_004"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list04:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	
			   case 5 :
				transaction("save_005"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list05:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	 
			   case 6 :
				transaction("save_006"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=86&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&ordGbn="+ordGbn+"&wrkNam="+gv_EmpName+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list06:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	
			    
			   case 100 :  // 매칭작업....
				transaction("save_100"
					  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=88&chkgbn=N&jeCode="+jeCode+"&chkdate="+chkdate+"&cnt="+totCnt+"&cmpNam="+gv_DB 
					  ,	"input=ds_output_list06:A",  "out_ds=output", "in_var2=2"
					  , "fn_callback"
					  , true, 0, false ); 
			    break;	
			}    
}

// 디비에 저장...
function fn_dbUpload(rowCnt){ 

  rdoVal1 = rdoSangBo.value;
  rdoVal2 = rdoSonBo.value;
  var chkdate = Tab00.tabpage1.strDate.value; 
  var suNum   = Tab00.tabpage1.edt_suNo.value;  // 수납번호.
      
  if (rdoVal1 || rdoVal2) {  
     if(rdoVal1) jeCode = rdoVal1;
     if(rdoVal2) jeCode = rdoVal2;   		 
	 
	this.transaction("save"
				  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=81&cnt="+rowCnt+"&jeCode="+jeCode+"&chkdate="+chkdate+"&suNum="+suNum+"&wrkNam="+lv_userCode+"&cmpNam="+gv_DB
				  ,	"input=ds_output_list:A",  "out_ds=output", "in_var2=2"
				  , "fn_callback3"
				  , true, 0, false );
   }
   else {
   
      alert("   제휴사를 선택하세요 !");
      return false;
   
   } 
}

// 생보사 코드 뜨는거
function rdoSangBo_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{ 
	var rdoVal = obj.value;   
	var rtnVal = rdoSangBo.index;
	
	ds_excel00.clearData();
	ds_format.clearData();
	
	Tab00.tabpage1.Edit01.value='0';
	Tab00.tabpage1.Edit02.value='0'; 
	Tab00.tabpage2.div_search.cbo_YN00.value=rdoVal;
	
 	var chkdate = Tab00.tabpage1.strDate.value;  
	fnc_getData(chkdate,rdoVal);
	
	// 옵션체크..에 보험사코드..
	Div00.insuCode.value = rdoVal;
	Div00.insuName.text = "[ "+rdoSangBo.text+" ]";
}

function fnc_getData(chkdate,rdoVal){
    
    // 02, 사용인 업로드 처리 통계 가져오기...  
	ds_his.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=71&gbn1="+chkdate+"&insuCode="+rdoVal+"&gbn3="+lv_userCode+"&cmpNam="+gv_DB;
	ds_his.load(true, false); 
		
	var ordGbnType = '0'; //Tab00.tabpage1.Radio00.value;
	var ordGbn ='사용인코드';
	//if (ordGbnType=='0') ordGbn ='신계약';
		
	// 03, 사용인 처리 패턴 가져오기...   
	ds_pattern00.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=63&gbn1="+ordGbn+"&gbn2="+rdoVal+"&gbn3="+lv_userCode+"&cmpNam="+gv_DB;
	ds_pattern00.load(true, false); 
 
    var sGbn = '사용인';	
	// 04, 업로드 옵션 가져오기...   
	ds_option.url = "DataURL::Jsp/Contract/select_contract.jsp?Gbn1=08&sGbn="+sGbn+"&insuCode="+rdoVal+"&cmpNam="+gv_DB; 
	ds_option.load(true, false); 
}


function fn_Grid01_onheadclick(obj:Grid, e:GridClickEventInfo)
{
    
	Tab00.tabpage2.Grid01.enableredraw = false;
	if( Tab00.tabpage2.Grid01.getCellText(-1,0) == "" || Tab00.tabpage2.Grid01.getCellText(-1,0) == false){
		Tab00.tabpage2.Grid01.setCellProperty( "Head", 0, "text", 1);				
		for(var i=0; i<ds_conList90.rowcount; i++){
			ds_conList90.setColumn(i, "chk", 1 );
		}
	} else {
		Tab00.tabpage2.Grid01.setCellProperty( "Head", 0, "text", 0);		
		for(var i=0; i<ds_conList90.rowcount; i++){
			ds_conList90.setColumn(i, "chk", 0 );
		}		
	}	
	Tab00.tabpage2.Grid01.enableredraw = true;
}

//탭2 선택건 계약이관
function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var k=0;
     for(var i=0; i<ds_conList90.rowcount; i++){
			//ds_conList00.setColumn(i, "chk", 1 );
			if(ds_conList90.getColumn(i,"chk") == 1){
			   k = k+1;
			}
	 } 
	 if (k==0){
	   alert("    선택한 수납자료가 없습니다. 이관할 계약건을 선택하세요 ! ");
	   return false;
	 }	
	 if(confirm("     선택한 수금자료를 계약으로 저장(신규등록)하시겠습니까?", "Question", "question") ) {	    
	    
		this.transaction("save_order"
				  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=03&cnt="+k+"&wrkNam="+lv_userCode+"&cmpNam="+gv_DB
				  ,	"input=ds_conList90:A",  "out_ds=output", "in_var2=2"
				  , "fn_callback"
				  , true, 0, false );
				  
	 }
}

//탭2 전체 일괄이관
function Tab00_tabpage2_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
     var sdate	= comSys.transNullToEmpty(Tab00.tabpage2.div_search.cp_periodCal.getData()[0]);
	 var edate	= comSys.transNullToEmpty(Tab00.tabpage2.div_search.cp_periodCal.getData()[1]);
     
     var insuCode = comSys.transNullToEmpty(Tab00.tabpage2.div_search.cbo_YN00.value);
     if(insuCode == '') {
        alert("   보험사를 선택하세요 ");
        return false;
     }
     if(comSys.transNullToEmpty(Tab00.tabpage2.div_search.Radio00.value == '02')){
        alert("   수납일자를 기준으로 선택해주세요 !");
        return false;
     }
	 if(confirm("     수금자료를 계약으로 [전체] 저장(신규등록)하시겠습니까?", "Question", "question") ) {	    
	    
		this.transaction("save_all"
				  , "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=06&sdate="+sdate+"&edate="+edate+"&jeCode="+insuCode+"&cnt=1&wrkNam="+lv_userCode+"&cmpNam="+gv_DB
				  ,	"input=ds_conList90:A",  "out_ds=output", "in_var2=2"
				  , "fn_callback"
				  , true, 0, false );
				  
	 }
}

function Tab00_tabpage3_Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
     var suDate   = ds_suList.getColumn(ds_suList.rowposition, 0);
	 var insuCode = ds_suList.getColumn(ds_suList.rowposition, "보험사코드");
	 var prcYN = '';
	 var ordGbn = ds_suList.getColumn(ds_suList.rowposition, "작업구분");
	 var prcGbn = ds_suList.getColumn(ds_suList.rowposition, "작업처리상태");
	 
	 if (prcGbn == '매칭') prcGbn = 'Y'
	 else prcGbn ='N';
	 
	 if (e.col==4){
	    // fn_PayReport();
	     
	   if(confirm("     사용인코드 등록 내역을 삭제 후 초기화 하시겠습니까?", "Question", "question") ) {
	 
	    var urlParam = "DataURL::Jsp/Contract/save_ConExcel.jsp?gbn=87&cnt=0&ordGbn="+ordGbn+"&chkdate="+suDate+"&jeCode="+insuCode+"&prcYN="+prcGbn+"&wrkNam=&cmpNam="+gv_DB;	           	    
		transaction("del_order",
					 urlParam,
					"input=ds_suList:U", "out_ds=output", "in_var2=2", "fn_callback3", true, 0, false );	
       }			
	 }
	 else {
						    
	     //  처리한 리스트 불러오기
		  ds_suList01.url = "DataURL::Jsp/Contract/select_suList.jsp?"+
			  		  	    "gbn=73&gbn1="+suDate+  
				  		    "&gbn2="+ordGbn+
				  		    "&gbn3="+insuCode+
				  		    "&gbn4="+prcGbn+
						    "&cmpNam="+gv_DB; 
		  ds_suList01.load(true, false); 
					
	 }
}

function Tab00_tabpage1_Grid03_ondrop(obj:Grid, e:GridDragEventInfo)
{
	var dragData = e.dragdata.getData( DragDataFormats.UNICODETEXT );
	trace("dragData" + dragData);
}

// 0.신계약, 1.보유계약상태변경 초기화...
function fnc_setting(rdoGbn){

   //ds_pattern00.clearData();
  
   
   if (rdoGbn==0){
         var tblName = 'TBL_계약마스터_업로드';
		 //fn_mk_dataSet(tblName);
		 
		 // 03, 추출..패턴 가져오기...   
		// ds_pattern00.url = "DataURL::Jsp/Contract/select_suList.jsp?gbn=07&gbn2="+tblName+"&insuCode="+insuCode+"&gbn3="+lv_userCode+"&cmpNam="+gv_DB;
		// ds_pattern00.load(true, false); 
		 // 최종 결과 건수.. 
		// ds_rertn.url = "DataURL::Jsp/Contract/select_RtnCnt.jsp?tblname="+tblName+"&chkdate="+chkdate+"&cmpNam="+gv_DB;		   
		// ds_rertn.load(true, false); 
   
   }
   else {
   
   }

}

function fn_mk_dataSet(tblName){  
/* 
  - 수수로 파일별 데이타 셋 생성...(체크박스 체크한것)

*/  
  var chkdate = Tab00.tabpage1.strDate.value;
  //var strTblName = 'Pay_'+tblName+'_기초자료';
   ds_basicCode.filter("테이블명=='"+tblName+"'  && 컬럼명 <> '작업일자' && 컬럼명 <> '보험사코드' ");
      
   for(var j=0;j<ds_output_list.colcount;j++){  // 그리드 헤더 초기화..
     Tab00.tabpage1.Grid01.setCellProperty("head", j, "text", "");
   }
   // 데이터셋 초기화..
   ds_output_list.clearData();   
   var RowCnt = ds_basicCode.rowcount;
    
   for(var i =0;i<RowCnt; i++){  
	   Tab00.tabpage1.Grid01.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
    
   for(var i =0;i<RowCnt;i++){  
	    Grid00.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명")); 
   }
   for(var i =0;i<RowCnt; i++){  
	    Grid01.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
   for(var i =0;i<RowCnt; i++){  
	    Grid02.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
   for(var i =0;i<RowCnt; i++){  
	    Grid03.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
   for(var i =0;i<RowCnt; i++){  
	    Grid04.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
   for(var i =0;i<RowCnt; i++){  
	    Grid05.setCellProperty("head", i, "text", ds_basicCode.getColumn(i,"컬럼명"));
   }
 		   
	// ds_output_list.url = "DataURL::Jsp/Contract/select_susuData2.jsp?gbn1="+tblName+"&chkdate="+chkdate+"&cmpNam="+gv_DB;	   
   //  ds_output_list.load(true, false);  
	 
} 
function Tab00_tabpage1_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fnc_setting(obj.index);
	var chkdate = Tab00.tabpage1.strDate.value;
	var jeCode  = fnc_insuCode();
	 
	fnc_getData(chkdate,jeCode);
}

function ds_basicCode_onload(obj:Dataset, e:DSLoadEventInfo)
{
	fnc_setting(0);
}




function ds_his_onload(obj:Dataset, e:DSLoadEventInfo)
{
	if(ds_his.rowcount > 0){
	    
	   Tab00.tabpage1.Static12.text = ds_his.getColumn(0,"작업일자");
	} else Tab00.tabpage1.Static12.text = '';
}
 

function ds_output_excel_onload(obj:Dataset, e:DSLoadEventInfo)
{
	if(obj.rowcount > 0 ){
	    gfn_excel_down_form("오류건("+ Tab00.tabpage2.div_search.cbo_YN00.text+")",Tab00.tabpage2.Grid00);
	
	}
}

function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
   rdoVal1 = rdoSangBo.value;
   rdoVal2 = rdoSonBo.value;
   var rdoVal;  
    if (rdoVal1 || rdoVal2) {  
      if(rdoVal1) rdoVal = rdoVal1;
      if(rdoVal2) rdoVal = rdoVal2; 
    }
    else {
        alert("     보험사를 선택하세요 !");
        return false;
     }
     
	 if(confirm("     사용인 업로드 옵션을 변경(저장) 하시겠습니까?", "Question", "question") ) {
	 
	    var urlParam = "DataURL::Jsp/Common/save_common.jsp?gbn=08&sGbn=사용인&insuCode="+rdoVal+"&saCode="+lv_userCode+"&cmpNam="+gv_DB;	           	    
		transaction("up_option",
					 urlParam,
					"input=ds_option:U", "out_ds=output", "in_var2=2", "fn_callback3", true, 0, false );	
       }		
}

function Div00_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;
}

function ds_option_onload(obj:Dataset, e:DSLoadEventInfo)
{
	if (obj.rowcount == 0) {
	   obj.addRow();
	   Div00.insuCode_DB.value = Div00.insuCode.value;
	}   
}

function ds_ErrCode_onload(obj:Dataset, e:DSLoadEventInfo)
{
	Tab00.tabpage2.div_search.cbo_YN01.index=0;
}


