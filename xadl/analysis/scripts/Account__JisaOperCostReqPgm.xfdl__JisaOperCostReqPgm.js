// /********************************************************************************
//  * Name			: JisaOperCostReqPgm.xfdl
//  * Title			: 지사운영경비 요청
//  * Desc			: 지사운영경비 요청
//  * 작성자		: S.H.J
//  * 작성일		: 2016.03.30
//  * 변경사항	:  
//  *******************************************************************************/

/**
 아직 미완성 - 밸리데이션 설정, 로그인 사원 조직으로 조회하기
**/


/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
  
// 로그인 사원정보 가져오기

var fv_NO_EMP 		= comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME 	= comSys.getUserInfo("NM_KORNAME");
var fv_CD_DEPT		= comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT 		= comSys.getUserInfo("NM_DEPT");
var fv_CD_bonbu		= comSys.getUserInfo('본부');
var fv_NM_bonun 	= comSys.getUserInfo("본부명");
var fv_CD_jisa		= comSys.getUserInfo('지점');
var fv_NM_jisa 		= comSys.getUserInfo("지사명");

var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

var fv_orgAuthCode  = gv_orgAuthCode;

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
	
	if(fv_orgAuthCode!='00'){
	   btn_03.visible = false;
	   btn_05.visible = false;
	   btn_06.visible = false;
	}
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
     
    
	//공통코드 설정
	var param = [
	
	         {code:"IS133", dsName:"ds_IS133", selecttype:"A", targetObj:div_search.cbo_status} // 신청경비
	         
	         ,{code:"IS133", dsName:"ds_IS133_1", targetObj:exGrid00, bindcolumn:"APP_STATUS", edit: "false"} // 신청경비
	         ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
	
	fn_excelData();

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
 
function fn_excelData()
{
	fsp_clear();
	fsp_addSearch("account:JisaOperCostReqPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_matching=ds_output"	// outDs
		,"GBN=EX"	// args 
		,""
		,true
		);
}
 
 
 /**
 * 조회
 */
function fn_search()
{
	var sDeptCd = fn_ogranLastVal();
	var sDate = div_search.cp_periodCal00.getData();
 	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);
	
	
	ds_input.setColumn(0,"GBN","S");
	ds_input.setColumn(0,"CD_DEPT",sDeptCd);
	ds_input.setColumn(0,"시작일자",sDate[0]);
	ds_input.setColumn(0,"종료일자",sDate[1]);
	ds_input.setColumn(0,"APP_STATUS",sStatus);
	 
	fsp_clear();
	fsp_addSearch("account:JisaOperCostReqPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
		
}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	  
		//마감상태체크
	fn_CloseCheck("btn_01");

}


/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{	
	//마감상태체크
	fn_CloseCheck("btn_02");
}



 /**
 * 출력
 */

function fn_print()
{
this. print(false);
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


		// 서버 호출 
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"account:JisaOperCostReqPgm_iu"	// insert
			, "account:JisaOperCostReqPgm_iu"	// update
			, "account:JisaOperCostReqPgm_d"	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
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
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	fn_CloseCheck("btn_05");
}

function fn_afterCheck(ErrorCode, ErrorMsg, sBtn)
{
	if(sBtn == "btn_01"){
					
	  // 마감 체크
		var sColseCK = ds_close.getColumn(0,"YN_CLOSE");
		var sDate = div_search.cp_monthCal00.getData();
		
		if(sColseCK == 'T'){
			 alert("'"+sDate+"'"+"은 신청 마감되어 추가할 수 없습니다.");
			 
			 return;
		} 
 
	 // 오늘날짜 가져오기
		var objDate = new Date();
			fv_sDate = objDate.toFormatString("%Y%m%d");
		 
		//기본값 셋팅
		var nRow; 
			nRow = ds_list.addRow();
			
		
	  	if(fv_orgAuthCode != '00'){	
		
				ds_list.setColumn(nRow,"CD_COMPANY",fv_CD_DEPT);
				ds_list.setColumn(nRow,"본부명",fv_NM_bonun);
				ds_list.setColumn(nRow,"지사명",fv_NM_jisa);
				ds_list.setColumn(nRow,"지점명",fv_NM_DEPT);
		}
				ds_list.setColumn(nRow,"APP_NO_EMP",fv_NO_EMP);
				ds_list.setColumn(nRow,"APP_NM_KORNAME",fv_NM_KORNAME);
				ds_list.setColumn(nRow,"APP_DATE",fv_sDate);
				ds_list.setColumn(nRow,"PAYCHASU",0);
				ds_list.setColumn(nRow,"APP_STATUS","A");
				ds_list.setColumn(nRow,"YN_CLOSE","F");
				
				fn_accMatching(fv_CD_DEPT);
					
	}

	else if(sBtn == "btn_02"){
		// 마감 체크
		var sColseCK = ds_close.getColumn(0,"YN_CLOSE");
		var sDate = ds_list.getColumn(ds_list.rowposition,"APP_DATE");
		
		if(sColseCK == 'T'){
			 alert("'"+sDate+"'"+"은 마감되어 삭제할 수 없습니다.");
			 return;
		}
		
		ds_list.enableevent = false;
		ds_list.deleteRow(ds_list.rowposition);
		ds_list.enableevent = true;	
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
        
        div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
        
        alert("정상 처리후 재조회 합니다.");
               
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

  

/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);	

			if(!Base.isEmpty(rtn))
			{		
				var nRow = ds_list.rowposition;
				
				ds_list.setColumn(nRow,"APP_NO_EMP",rtn[0]);
				ds_list.setColumn(nRow,"APP_NM_KORNAME",rtn[1]);
				ds_list.setColumn(nRow,"CD_COMPANY",rtn[2]);
				ds_list.setColumn(nRow,"본부명",rtn[6]);
				ds_list.setColumn(nRow,"지사명",rtn[8]);
				ds_list.setColumn(nRow,"지점명",rtn[3]);
			} 
	
}

 /**
 * 마감 체크
 */
function fn_CloseCheck(sBtn)
{
	var sDate;
	
	switch(sBtn){
		case "btn_01" :
			sDate = div_search.cp_monthCal00.getData(); // 마감월 값
			break;
		case "btn_02":
			sDate = ds_list.getColumn(ds_list.rowposition,"APP_DATE"); //해당 신청일자 값
			break;
	}
	
	ds_input.setColumn(0,"GBN","CH");
	ds_input.setColumn(0,"ACCYYMM",sDate);
	
	fsp_clear();
	fsp_addSearch("account:JisaOperCostReqPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_close=ds_output"	// outDs
		,""	// args 
		,"fn_afterCheck"
		,true
		,false
		,false
		,sBtn
		);
		
}

 /**
 * 마감 등록, 취소
 */
function fn_Close(obj:Button,  e:ClickEventInfo)
{
	var sYYMM = div_search.cp_monthCal00.getData();
	var sbtn, sYN;
	
	 
	switch(obj.name){
		case "btn_05":
			sbtn = "마감등록";
			sYN = "T";
			break;
		case "btn_06":
			sbtn = "마감취소"
			sYN = "F";
			break;
	}
	
	//trace(obj.name); 
	
		//ds_close.setColumn(0, "ACCYYMM", sYYMM);
		//ds_close.setColumn(0, "YN_CLOSE", sYN);
 
  
    
   /* 
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_close))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
	*/
    //저장하시겠습니까 질의
    if(comSys.showMsg("'"+sYYMM+"'"+" 해당 년월의 "+sbtn+"을(를) 하시겠습니까?","Q"))
    {
    
        fsp_clear();		
		fsp_addSingle("account:JisaOperCostReqPgm_close", "", 0, "");
		// 서버 호출 
		fsp_callService(
			""
			,""
			,"" //"ds_input=ds_input"	// inDs
			,"" // outDs
			,"ACCYYMM="+sYYMM+" YN_CLOSE="+sYN	// args 
			,"fn_afterSave"
			,false
		);
		
		
		/*
    
		fsp_clear();
		fsp_addSave(
			"account:JisaOperCostReqPgm_close"	// insert
			, "account:JisaOperCostReqPgm_close"	// update
			, ""	// delete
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
			,"ds_input=ds_close"	// inDs
			,"" 	// outDs
			,"ACCYYMM="+sYYMM+" YN_CLOSE="+sYN	// args 
			,"fn_afterSave"
			,false
		);
		*/
	}
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 마감 등록, 취소
 */
function btn_CLOSE_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_Close(obj);
}

function btn_OPEN_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_Close(obj);
}


/**
 * 일괄 지급처리
 */
function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	var sYN_close; 
	for (var i=0; i<ds_list.getRowCount(); i++) {
		
		sYN_close = ds_list.getColumn(i,"YN_CLOSE");
			if(sYN_close == "F"){
				ds_list.setColumn(i, "APP_STATUS", "P");
			 }
		
		}
}

function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "","Sheet1",false);   
   }
}

// 조직조회 팝업
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sType = ds_list.getRowType(e.row);
	if(e.col == 5 && sType == 2){ // 조직찾기
		fnc_searchOrg(ds_list);
	}
}

// 조직조회 팝업
function fnc_searchOrg(inputObj:Dataset, jisaCD, jisaNM, jijumCD, jijumNM) {
	var oArgs = "";
	var nRow = inputObj.rowposition;
	var rtn = comSys.openPopup("Insaorg::OrgList_p02.xfdl", "OrgList_p02", oArgs);

	if(!Base.isEmpty(rtn)) {
			if(Base.isEmpty(rtn[4])){
				alert("지점까지 선택하세요.");
				return;
			}
			
			inputObj.setColumn(nRow, "CD_COMPANY", rtn[4]);
			inputObj.setColumn(nRow, "본부명", rtn[1]);
			inputObj.setColumn(nRow, "지사명", rtn[3]);
			inputObj.setColumn(nRow, "지점명", rtn[5]);
			
			fn_accMatching(rtn[4]);
		}
}

function fn_accMatching(sCD_DEPT){
	
	var nRow = ds_list.rowposition;
	
	ds_matching.filter( "CD_COMPANY == '" + ds_list.getColumn(nRow,"CD_COMPANY") + "'" );
	
	ds_list.setColumn(nRow,"ACCOUNTNUM",ds_matching.getColumn(0,"ACCOUNTNUM"));
	ds_list.setColumn(nRow,"DEPOSITOR",ds_matching.getColumn(0,"DEPOSITOR"));
	ds_list.setColumn(nRow,"BANKNM",ds_matching.getColumn(0,"BANKNM"));
	
	
}



function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDeptCd = fn_ogranLastVal();
	var sDate = div_search.cp_periodCal00.getData();
 	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);

	ds_input.setColumn(0,"CD_DEPT",sDeptCd);
	ds_input.setColumn(0,"시작일자",sDate[0]);
	ds_input.setColumn(0,"종료일자",sDate[1]);
	ds_input.setColumn(0,"APP_STATUS",sStatus);

	fsp_clear();
	fsp_addSearch("account:JisaOperCostReqPgm_send", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_send=ds_input"	// inDs
		,"ds_send=ds_output_send"	// outDs
		,""	// args 
		,"fn_afterSend"
		,false
		);
		
}

function fn_afterSend(){
	comSys.exportExcel2(Grid00, "지사운영경비요청_송금파일","지사운영경비요청_송금파일",false);
}
