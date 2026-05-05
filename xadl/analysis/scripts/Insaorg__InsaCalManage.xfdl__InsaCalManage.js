// /********************************************************************************
//  * Name			: InsaCalManage.xfdl
//  * Title			: 인사일정관리
//  * Desc			: 인사일정관리
//  * 작성자		: 김진영
//  * 작성일		: 2020-03-12
//  * 변경사항	:  
//  *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_deptLevel = 3;
 var pv_sEmpCode;
 
 //로그인정보
 var fv_NO_EMP      			= gv_userId;	 // comSys.getUserInfo('NO_EMP');
 var fv_NM_KORNAME  			= gv_userName;	 // comSys.getUserInfo("NM_KORNAME");
 var fv_OrgAuthCode 			= gv_orgAuthCode;//권한코드
 var today						= Base.date.getDate();	
 var nextMonth 					= Base.date.addMonth(today,1);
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
	var param = [
			
			{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure}
			,{code:"IS01", dsName:"ds_excel_insure",targetObj:Grid01}
			,{code:"HU267", dsName:"ds_HU267", selecttype:"A",targetObj:div_search.Combo00} 
			,{code:"HU269", dsName:"ds_HU269",selecttype:"A",targetObj:div_search.Combo01} 
			
	       ,{code:"IS01", dsName:"ds_IS01_1", targetObj:exGrid01,bindcolumn:"보험사코드", edit: "false"}
	       ,{code:"HU269", dsName:"ds_HU269_2", targetObj:exGrid01,bindcolumn:"차수", edit: "false"}
	       
	       ,{code:"HU267", dsName:"ds_HU267_2", targetObj:exGrid01,bindcolumn:"일정구분", edit: "false"}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
		
	if (fv_btnYN_excel =='T'){
	     div_search.Button00.visible = true;
	 }
	 else {
	     div_search.Button00.visible = false;
	 }
	 
    div_search.cbo_insure.index=0;
    
   	//FP일경우 신청인fp 고정
	if(fv_OrgAuthCode == "99"){
		div_search.edt_SawonCd.value = fv_NO_EMP;
		div_search.edt_SawonNm.value = fv_NM_KORNAME;
		div_search.edt_SawonCd.enable = false;
		div_search.edt_SawonNm.enable = false;
		div_search.edt_FPcd.enable = false;
	}
	
	div_search.cp_periodMonthCal_btn00.setData([today, nextMonth]);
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
 
 //조회
function fn_search()
{
// 	 var sDeptCd = fn_ogranLastVal();
	 var sMonth = comSys.transNullToEmpty(div_search.cp_periodMonthCal_btn00.getData()[0]);
	 var eMonth = comSys.transNullToEmpty(div_search.cp_periodMonthCal_btn00.getData()[1]);
	 var sNumCha = comSys.transNullToEmpty(div_search.Combo01.value);
	 var sGbn = comSys.transNullToEmpty(div_search.Combo00.value);
	 var sTit = comSys.transNullToEmpty(div_search.Edit00.value);
	 var sInsureCd = comSys.transNullToEmpty(div_search.cbo_insure.value);
	 
	 ds_input.clearData();

	 var nRow = ds_input.addRow();
	 ds_input.setColumn(nRow,"시작년월",sMonth); // sMonth 담기
	 ds_input.setColumn(nRow,"종료년월",eMonth); // eMonth 담기
	 ds_input.setColumn(nRow,"차수",sNumCha); // sNumCha 담기
	 ds_input.setColumn(nRow,"인사일정",sGbn); // sGbn 담기
	 ds_input.setColumn(nRow,"접수명",sTit); // sGbn 담기
	 ds_input.setColumn(nRow,"보험사코드",sInsureCd); // sGbn 담기


	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:InsaCalManage_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,""
		,true
	);   	 
}

function fn_save(obj:Button,  e:ClickEventInfo)
{	

	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }//end of if
    
    if(comSys.showMsg("C0001", "Q")) {
   
		fsp_clear();
		fsp_addSave(
			  "10.metlife/insaorg:InsaCalManage_iu"	// insert
			, "10.metlife/insaorg:InsaCalManage_iu"	// update
			, "10.metlife/insaorg:InsaCalManage_d" // delete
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
			,"ds_input=ds_list:A" 	// inDs
			,""	// outDs
			//,"구분=IU"	// args 
			,""
			,"fn_afterSave"
			,false
		);		
	  
  }
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
   }

}

 /**
 * 출력
 */

function fn_print()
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
    // sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}
/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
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
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function ds_list_onload(obj:Dataset, e:DSLoadEventInfo)
{
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

//excel2 다운로드
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function div_search_Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	switch(e.postvalue) {
	
		case '' :
			exGrid01.setCellProperty('Head',2,'text',"처리일자");
			exGrid01.setRealColSize(10,80);
			exGrid01.setRealColSize(9,80);
			fn_search(); 
			
		break;
		
		case 'A' : 
			
			exGrid01.setCellProperty('Head',2,'text',"위촉일");
			exGrid01.setRealColSize(10,0);
			exGrid01.setRealColSize(9,0);
			fn_search(); 
		break;
		
		case 'B' : 
			
			exGrid01.setCellProperty('Head',2,'text',"해촉일");
			exGrid01.setRealColSize(10,0);
			exGrid01.setRealColSize(9,0);

			fn_search(); 
		break;
		
		case 'C' : 
			
			exGrid01.setCellProperty('Head',2,'text',"소속이동일");
			exGrid01.setRealColSize(10,0);
			exGrid01.setRealColSize(9,0);

			fn_search(); 
		break;
		
		case 'D' : 
			exGrid01.setCellProperty('Head',2,'text',"협회완료일");
			exGrid01.setRealColSize(10,80);
			exGrid01.setRealColSize(9,80);
			fn_search(); 
			
		break;
	
	}
	
}

function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.deleteRow(ds_list.rowposition)
}


function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo)
{
	fnc_exUpload(ds_excel);
}


/**
* 엑셀양식 다운
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	if(div_search.Combo00.value == 'D' || Base.isEmpty(div_search.Combo00.value)){
		
		var nmGrid = "exGrid01";
	} else {
		
		var nmGrid = "exGrid00";
	}
	comSys.ExportMultSheet("인사일정관리_양식", "Grid01::(참고)보험사명::TITLE1,exGrid02::업로드폼::TITLE2"); //Sheet1 여러개일 때
}
 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	 
	var sPath = comSys.fileDialog("LOAD", "", "");
    
 //   this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 3] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
  		fn_excelMatch();
  	}
    
   // this.setWaitCursor(false, true);
    
}


/**
 * 엑셀 매칭
 */
function fn_excelMatch(){

	var sSawonCode ="";
	var nRow;
 
	for (var i=0; i<ds_excel.getRowCount(); i++) {
			
		var sGbn = comSys.transNullToEmpty(ds_excel.getColumn(i,"일정구분"));
		
		if(!Base.isEmpty(sGbn)){
// 			ds_list.setRowType(i,Dataset.ROWTYPE_INSERT);
// 			
// 			ds_excel.filter( "일정구분 == '" + ds_list.getColumn(i,"일정구분") + "'" );
//             var sRow = ds_HU267.findRow( "NM_CODE", ds_list.getColumn(i,"일정구분") );
//             ds_list.setColumn(i,"일정구분"  ,ds_HU267.getColumn(sRow,"CD_CODE")); 
// 			
//             var nRow = ds_excel_insure.findRow( "NM_CODE", ds_list.getColumn(i,"보험사코드") );
//             ds_list.setColumn(i,"보험사코드"  ,ds_excel_insure.getColumn(nRow,"CD_CODE")); 
//             
//             var nRow = ds_HU269.findRow( "NM_CODE", ds_list.getColumn(i,"차수") );
//             ds_list.setColumn(i,"차수"  ,ds_HU269.getColumn(nRow,"CD_CODE")); 
			//ds_excel.setRowType(i,Dataset.ROWTYPE_INSERT);
			
			//ds_excel.filter( "일정구분 == '" + ds_excel.getColumn(i,"일정구분") + "'" );
            var sRow = ds_HU267.findRow( "NM_CODE", ds_excel.getColumn(i,"일정구분") );
            ds_excel.setColumn(i,"일정구분"  ,ds_HU267.getColumn(sRow,"CD_CODE")); 
			
            var nRow = ds_excel_insure.findRow( "NM_CODE", ds_excel.getColumn(i,"보험사코드") );
            ds_excel.setColumn(i,"보험사코드"  ,ds_excel_insure.getColumn(nRow,"CD_CODE")); 
            
            var nRow = ds_HU269.findRow( "CD_CODE",ds_excel.getColumn(i,"차수") );
            ds_excel.setColumn(i,"차수"  ,ds_HU269.getColumn(nRow,"CD_CODE"));
            var newRow = ds_list.addRow();
            ds_list.copyRow(newRow,ds_excel,i);
		}
	}
	
}