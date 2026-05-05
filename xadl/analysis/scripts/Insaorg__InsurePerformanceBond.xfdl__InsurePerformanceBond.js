/********************************************************************************
 * Name			: InsurePerformanceBond.xfdl
 * Title		: 보험사 이행보증
 * Desc			: 보험사 이행보증
 * 작성자		: 손혜진
 * 작성일		: 2016.06.13
 * 변경사항	: 2016.11.11 계약종료 1개월 전 만기 표시  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 

 var fv_sDate, fv_sDateY;


 
  // 로그인 사원정보 가져오기
	var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
	var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
	var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
	var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");   
 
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
	
// 	Tab00.tabpage1.exGrid00.valid = "DOC_TYPE|required^DOC_NUMBER|required^RLT_ORGAN|required^DOC_TITLE|required";
 	Tab00.tabpage2.exGrid00.valid = "이행보증_상태|required";
// 	Tab00.tabpage3.exGrid00.valid = "DOC_NUMBER|required^DOC_TITLE|required^APP_NO_EMP|required";
//     
    //공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.cbo_insure}
			 ,{code:"IS87", dsName:"ds_IS87_3",targetObj:div_search.cbo_state}
 			
 			 ,{code:"IS01", dsName:"ds_IS01_3",targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"보험사코드",edit:"false"}
 			
 			 ,{code:"IS01", dsName:"ds_IS01_1",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"보험사코드",edit:"false"}
 			 ,{code:"IS87", dsName:"ds_IS87_1",targetObj:Tab00.tabpage2.exGrid00,bindcolumn:"이행보증_상태",edit:"false"}
 			 
 			 ,{code:"IS01", dsName:"ds_IS01_2",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"보험사코드",edit:"false"}
 			 ,{code:"SY24", dsName:"ds_SY24",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"은행코드",edit:"false"}
 			 ,{code:"IS87", dsName:"ds_IS87_2",targetObj:Tab00.tabpage3.exGrid00,bindcolumn:"상태",edit:"false"}
 			 
 			 ,{code:"IS01", dsName:"ds_IS01_4",targetObj:Tab00.tabpage4.exGrid00,bindcolumn:"보험사코드",edit:"false"}
 			 
 			 ,{code:"IS01", dsName:"ds_IS01_5",targetObj:Tab00.tabpage5.exGrid00,bindcolumn:"질권자_보험사코드",edit:"false"}
		 
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	ds_IS01.updateSortGroup("S:+NO_SORT");	
	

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

	var sOutds;
 	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
 	var sState = comSys.transNullToEmpty(div_search.cbo_state.value);

	 ds_input.setColumn(0,"보험사코드",sInsure); 
	 ds_input.setColumn(0,"년도",div_search.cp_yearCal00.getData()); 
	 ds_input.setColumn(0,"상태",sState); 
	 
	 

	 
	 var TabGbn = Tab00.tabindex;
	 
	 switch(TabGbn){
		case "0":
			sOutds = "ds_tab00=ds_output";
			break;
		case "1":
			sOutds = "ds_tab01=ds_output";
			break;
		case "2":
			sOutds = "ds_tab02=ds_output";
			break;
		case "3":
			sOutds = "ds_tab03=ds_output";
			break;
		case "4":
			sOutds = "ds_tab04=ds_output";
			break;
		default:;
		}
		
		fsp_clear();
		fsp_addSearch("insaorg:InsurePerformanceBond_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds	// outDs
			,"TABINDEX="+TabGbn//+" NO_EMP="+empNo+" DOC_TYPE="+gbnType	// args 
			,"fn_afterSearch"
			,true
			);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	var sDsGbn,sInfsp,sUpfsp,sDefsp,sInds; //업데이트체크 ds구분, fsp주소, ds_input  
	var TabGbn = Tab00.tabindex;
	 
	 switch(TabGbn){
		case "1":
			sDsGbn = comSys.isDsUpdateChk(ds_tab01);
			sInds = "ds_input=ds_tab01:U";
			break;
		case "2":
			sDsGbn = comSys.isDsUpdateChk(ds_tab02);
			sInds = "ds_input=ds_tab02:U";
			break;
		case "3":
			sDsGbn = comSys.isDsUpdateChk(ds_tab03);
			sInds = "ds_input=ds_tab03:U";
			break;
		case "4":
			sDsGbn = comSys.isDsUpdateChk(ds_tab04);
			sInds = "ds_input=ds_tab04:U";
			break;
		default:;
		}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!sDsGbn)
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
     
	switch(TabGbn){
	case "1":
		if(!comValid.isValid(Tab00.tabpage2.exGrid00)) return;
		break;
	case "2":
		if(!comValid.isValid(Tab00.tabpage3.exGrid00)) return;
		break;
	case "3":
		if(!comValid.isValid(Tab00.tabpage4.exGrid00)) return;
		break;
	case "4":
		if(!comValid.isValid(Tab00.tabpage5.exGrid00)) return;
		break;
   }
   

    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "insaorg:InsurePerformanceBond_iu"	// insert
			, "insaorg:InsurePerformanceBond_iu"	// update
			, "insaorg:InsurePerformanceBond_d" // delete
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
			,sInds 	// inDs
			,""	// outDs
			,"TABINDEX="+TabGbn	// args 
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
 // 오늘날짜 가져오기
	var objDate = new Date();
	
	fv_sDate = objDate.toFormatString("%Y%m%d");
	fv_sDateY = objDate.toFormatString("%Y");

	//기본값 셋팅
	var nRow, getRow; 
	
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case "1":
		
			nRow = ds_tab01.addRow();
			
			ds_tab01.setColumn(ds_tab01.rowposition,"영업보증_가입금액",'5000000');
			ds_tab01.setColumn(ds_tab01.rowposition,"영업보증_보험료",'19850');

			break;
		case "2":
	
			ds_tab02.addRow();
			break;
		case "3":
	
			ds_tab03.addRow();
			break;
		case "4":
	
			ds_tab04.addRow();
			break;
		
		default:;
		}	
}



/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case "1":
			ds_tab01.enableevent = false;
			ds_tab01.deleteRow(ds_tab01.rowposition);
			ds_tab01.enableevent = true;
			break;
		case "2":
		
			ds_tab02.enableevent = false;
			ds_tab02.deleteRow(ds_tab02.rowposition);
			ds_tab02.enableevent = true;
			break;
		case "3":
		
			ds_tab03.enableevent = false;
			ds_tab03.deleteRow(ds_tab03.rowposition);
			ds_tab03.enableevent = true;
			break;
		case "4":
		
			ds_tab04.enableevent = false;
			ds_tab04.deleteRow(ds_tab04.rowposition);
			ds_tab04.enableevent = true;
			break;
		default:;

	}

}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

var TabGbn = Tab00.tabindex;
var	sGrd ="";

	switch(TabGbn){
		case "0":
			sGrd = Tab00.tabpage1.exGrid00;
			break;
		case "1":
			sGrd = Tab00.tabpage2.exGrid00;
			break;
		case "2":
			sGrd = Tab00.tabpage3.exGrid00;
			break;
		case "3":
			sGrd = Tab00.tabpage4.exGrid00;
			break;
		case "4":
			sGrd = Tab00.tabpage5.exGrid00;
			break;
		}


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(sGrd, "","Sheet1",false);   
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
{	var TabGbn = Tab00.tabindex;
	switch(TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case "3":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			break;
		case "4":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab04);
			break;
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
        
        fn_search();
        
    }
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/






/**
 * 내부결재문서로 탭이동시 문서형태 숨기기
 */
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{	
	var TabGbn = Tab00.tabindex;
	
	switch(TabGbn){
		case "0":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			div_search.sta_state.visible = false;
			div_search.cbo_state.visible = false;
			btn_01.visible = false;
			btn_02.visible = false;
			break;
		case "1":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			div_search.sta_state.visible = false;
			div_search.cbo_state.visible = false;
			btn_01.visible = true;
			btn_02.visible = true;
			break;
		case "2":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			div_search.sta_state.visible = true;
			div_search.cbo_state.visible = true;
			btn_01.visible = true;
			btn_02.visible = true;
			break;
		case "3":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			div_search.sta_state.visible = false;
			div_search.cbo_state.visible = false;
			btn_01.visible = true;
			btn_02.visible = true;
			break;
		case "4":
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab04);
			div_search.sta_state.visible = false;
			div_search.cbo_state.visible = false;
			btn_01.visible = true;
			btn_02.visible = true;
			break;
	}
 
}





/**
 * 추가 or 수정시 이동 제어
 */
function Tab00_canchange(obj:Tab, e:TabIndexChangeEventInfo)
{
	var TabGbn = Tab00.tabindex;
	var dsGbn;
	
	switch(TabGbn){
		case "1":
			dsGbn = comSys.isDsUpdateChk(ds_tab01);		
			break;
		case "2":
			dsGbn = comSys.isDsUpdateChk(ds_tab02);
			break;
		case "3":
			dsGbn = comSys.isDsUpdateChk(ds_tab03);
			break;
		case "4":
			dsGbn = comSys.isDsUpdateChk(ds_tab04);
			break;
		
		default:;

	}

	if(dsGbn==true){ 
		alert("        수정중 탭 이동 불가 ");
		return false;
	}
	
}
