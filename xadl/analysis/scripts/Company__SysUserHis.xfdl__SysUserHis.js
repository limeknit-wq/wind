/*****************************************************************************************
** Name			: SysUserHis.xfdl
** Title		: 데이터변경이력
** Desc			: 데이터변경이력
** 작성자		: KYJUNG
** 작성일		: 2017.02.08
** 변경사항	: 2017.02.13 신계약이관탭삭제
******************************************************************************************/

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
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate(); 					//오늘 날짜
	var thisFirstDate = Base.date.getFirstDate(today); 	//이달의 첫날짜
	
	div_search.cp_periodCal00.setData([thisFirstDate, today]); 

}
 

/*
 * 공통코드 후처리
 */
function fn_afterOnload()
{

}


/*===============================================================================
 * 3.조회관련 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{
    var TabGbn 		= Tab_SysUserHis.tabindex;
    var sNoEmp 		= comSys.transNullToEmpty(div_search.edt_FPcd.value); 
	var sJumin 		= comSys.transNullToEmpty(div_search.edt_jumin.value);
	var sInsureNum 	= comSys.transNullToEmpty(div_search.edt_insureNum.value);
	var sACCYYMM_S 	= div_search.cp_periodCal00.getData()[0];
	var sACCYYMM_E 	= div_search.cp_periodCal00.getData()[1];
    var sOutds;
    var sFsp;
    
    switch(TabGbn){
		case "0":
			sOutds	= "ds_empinfo=ds_output";
			sFsp 	= "company:SysUserHis_s";
			break;
 		case "1":
 			sOutds 	= "ds_continfo=ds_output";
 			sFsp 	= "company:SysUserHis_s";
 			break;
//  		case "2": 신계약이관탭삭제 20170213
// 			sOutds 	= "ds_newconttrans=ds_output";
//  			sFsp 	= "company:SysUserHis_s";
// 			break;
 		case "2":
			sOutds 	= "ds_contstatus=ds_output";
			sFsp 	= "company:SysUserHis_s";
 			break;	
		default:;
	} 
    
		ds_input.setColumn(0,"구분"		, TabGbn);
		ds_input.setColumn(0,"사원코드", sNoEmp); 
		ds_input.setColumn(0,"주민번호", sJumin);
		ds_input.setColumn(0,"증권번호", sInsureNum);
		ds_input.setColumn(0,"시작일"	, sACCYYMM_S);
		ds_input.setColumn(0,"종료일"	, sACCYYMM_E);
		
 		 
		fsp_clear();
		fsp_addSearch(sFsp, false);
		fsp_callService(	// connect the server 
			""
			,""
			,"ds_input=ds_input"	// inDs
			,sOutds					// outDs
			,""						// args 
			,"fn_afterSearch"
			,true
			);
			
}

 

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/*
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
	var TabGbn = Tab_SysUserHis.tabindex;

		switch(TabGbn) {
			case "0":
				Tab_SysUserHis.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_empinfo);
				break;
			case "1":
				Tab_SysUserHis.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_continfo);
				break;
// 			case "2":
// 				Tab_SysUserHis.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_newconttrans);
// 				break;
			case "2":
				Tab_SysUserHis.tabpage4.sta_gridListCnt.text = comSys.getGridRowCntText(ds_contstatus);
				break;
			default:;
		}
}

/*===============================================================================
* 5. 사용자 FUNCTION 영역
*================================================================================*/


/*===============================================================================
* 6. 각 COMPONENT 별 EVENT 영역
*================================================================================*/

/*ENTER KEY 사용한 조회 이벤트 영역*/
function div_search_edt_FPcd_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_search_edt_jumin_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_search_edt_insureNum_onkeydown(obj:Edit, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}

function div_search_cp_periodCal00_onkeydown(obj:cp_periodCal, e:KeyEventInfo)
{
	if(e.keycode == 13) {
		fn_search();
	}
}
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName	= "Sheet1";			// 시트명
	var sFileName	= "정보변경이력";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(Tab_SysUserHis.tabpage1.grd_list, sFileName, sSheetName);   
	}
}