/********************************************************************************
 * Name			: JisaOperCostReqPgm.xfdl
 * Title		: 지사운영경비 요청
 * Desc			: 지사운영경비 요청
 * 작성자		: S.H.J
 * 작성일		: 2016.03.30
 * 변경사항	: 2016.11.09 S.H.J 팝업으로도 뜨게 끔 변경 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 3;
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");

var fv_PopYn = "F"; 

var fv_YYMM ="";
var fv_DEPT ="";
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

		 
		//공통코드 설정
		var param = [
		
				 {code:"IS133", dsName:"ds_IS133", selecttype:"A", targetObj:div_search.cbo_status} // 신청경비
				 ,{code:"IS133", dsName:"ds_IS133_1", targetObj:exGrid00, bindcolumn:"APP_STATUS", edit: "false"} // 신청경비
				 ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

			];
			
		//공통코드 가져오기
		gfn_comCode(param);	
 
	 try{	
		/*2016.11.09 추가 수수료>지사수수료지급>수수료 입금내역 확인(지사별) 에서 지점별 기타공제 조회 팝업 실행시..*/
		
        fv_YYMM =  pv_YYMM;		// 업적년월
        fv_DEPT =  pv_DEPT		// 점포코드
  
        div_search.btn_03.visible = false; //공제집계버튼
        div_search.btn_04.visible = false; // 집계삭제버튼
        div_search.btn_search.visible = true; // 공제조회버튼
        div_search.btn_testCommonBtn.visible = false;
        
        // 기본적으로 전월 셋팅.//////////////////////
		div_search.cp_monthCal00.setData(fv_YYMM);
		/////////////////////////////////////////////////
		
		fv_PopYn = "T";
		
		fn_search('');
 
    }catch(ex) {
		
		// 기본적으로 전월 셋팅.//////////////////////
		div_search.cp_monthCal00.setData(gv_LastMonth);
		/////////////////////////////////////////////////
		
    }
    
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
 * 조회
 */
function fn_search(sSumGbn)
{
	
	var sDateS  = div_search.cp_monthCal00.getData();
	var sGbn    = div_search.Radio00.value; 
	
	var sDeptCd = "";
	
	if(fv_PopYn == "T"){
		sDeptCd = fv_DEPT;
	}else{
		sDeptCd = fn_ogranLastVal();
	}
	
	
	//var nRow = ds_input.addRow();
	ds_input.setColumn(0,"업적년월",sDateS);  
	ds_input.setColumn(0,"공제구분",sGbn);
	ds_input.setColumn(0,"점포코드",sDeptCd); 
	ds_input.setColumn(0,"사원코드",fv_NO_EMP); 
	ds_input.setColumn(0,"집계여부",sSumGbn); 
 
	fsp_clear();
	fsp_addSearch("pay:JisaDeductPgm_01", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,"업적년월="+sDateS+	// args 
		 " 공제구분="+sGbn+  
		 " 점포코드="+sDeptCd+
		 " 사원코드="+fv_NO_EMP+
		 " 집계여부="+sSumGbn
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
			, ""	// delete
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
    
    exGrid00.binddataset="ds_list"; 
    exGrid00.createFormat(); 
 
     exGrid00.setFormatColProperty(0, "size",0); // 점포코드 은 안나오게.. 
     exGrid00.setFormatColProperty(1, "size",90); // 점포명 사이즈 고정  
     exGrid00.setFormatColProperty(2, "size",0); // 순서3 은 안나오게..   
     exGrid00.setFormatColProperty(3, "size",90); // 점포명 사이즈 고정
     
    //exGrid00.setFormatRowProperty(3,"background", "papayawhip"); 
	
	if(fv_PopYn == "T"){
 
		exGrid00.setFormatColProperty(0, "band","left");
		exGrid00.setCellProperty("Head",0, "background","#dadadaff");
		exGrid00.setCellProperty("Head",0, "background2","#dadadaff");

	} 
	
		exGrid00.autofittype="col";
		exGrid00.autosizingtype="col";
        exGrid00.cellsizingtype="col"; 
  
    
    //ds_list.rowposition=-1;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	//trace(exGrid00.getCurFormatString());
	
	 for(var i=0;i<ds_list.colcount;i++){ 
	    exGrid00.setCellProperty("body", i, "size", "90");
        exGrid00.setCellProperty("body", i, "align", "right");
        exGrid00.setCellProperty("Body",i, "background", "expr:currow==0?'#DAEBFC':''");
     }
    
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
			
			ds_list.setColumn(nRow,"APP_DATE",fv_sDate);
			ds_list.setColumn(nRow,"CD_COMPANY",fv_CD_DEPT);
			ds_list.setColumn(nRow,"APP_NO_EMP",fv_NO_EMP);
			ds_list.setColumn(nRow,"APP_NM_KORNAME",fv_NM_KORNAME);
			ds_list.setColumn(nRow,"PAYCHASU",0);
			ds_list.setColumn(nRow,"APP_STATUS","A");
			ds_list.setColumn(nRow,"YN_CLOSE","F");
				
	}

	if(sBtn == "btn_02"){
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
				ds_list.setColumn(ds_list.rowposition,"발급대상사번",rtn[0]);
				ds_list.setColumn(ds_list.rowposition,"발급대상성명",rtn[1]);
				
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
		case "btn_CLOSE":
			sbtn = "마감등록";
			sYN = "T";
			break;
		case "btn_OPEN":
			sbtn = "마감취소"
			sYN = "F";
			break;
	}
	
		ds_close.setColumn(0, "ACCYYMM", sYYMM);
		ds_close.setColumn(0, "YN_CLOSE", sYN);
	

	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_close))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
	
	
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("'"+sYYMM+"'"+" 해당 년월의 "+sbtn+"을(를) 하시겠습니까?","Q"))
    {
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
			,"ds_input=ds_close:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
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

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '지사공제내역'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}

function div_search_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
     var sDate = div_search.cp_monthCal00.getData(); // 마감월 값
	 if(comSys.showMsg( sDate+" 년월의 지사공제 집계를 실행하시겠습니까?","Q")){
	     fn_search('T'); 
	 }
}

function div_search_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData(); // 마감월 값
	 if(comSys.showMsg( sDate+" 년월의 지사공제 집계를 삭제 하시겠습니까?","Q")){
	     fn_search('F'); 
	 }
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
} 

function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
   fn_getDetail(e.col);
}
function fn_getDetail(colNum){
	 var ColumnName = ds_list.getColID(colNum);   // 컬럼명,항목명 
	 var strDeptCD  = ds_list.getColumn(ds_list.rowposition,'점포코드');
	 var strYYMM    = div_search.cp_monthCal00.getData();  // 업적년월
	  
	fsp_clear();
	fsp_addSearch("pay:JisaDeductPgm_01_detail_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_detail=ds_deduct_output"	// outDs
		,"업적년월="+strYYMM+	// args 
		 " 항목명="+ColumnName+  
		 " 점포코드="+strDeptCD 
		,"fn_afterdetail"
		,true
		); 

}
function fn_afterdetail(){
   ds_detail.rowposition = -1;
} 
