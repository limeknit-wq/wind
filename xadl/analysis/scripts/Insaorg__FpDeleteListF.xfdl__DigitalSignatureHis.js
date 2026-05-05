/********************************************************************************
 * Name			: FpDeleteListF.xfdl
 * Title		: 후보자 삭제리스트
 * Desc			: 후보자 삭제리스트
 * 작성자		: 최종혁
 * 작성일		: 2023.12.28
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 기준년월 설정
	var searchDate = Base.date.addMonth(Base.date.getDate(), 1);
	div_search.cp_monthCal00.setData(searchDate);
};

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/ 
//조회
function fn_search()
{
	var sDate = div_search.cp_monthCal00.getData();
	
	ds_input.clearData();
	ds_input.addRow();
	
	ds_input.setColumn(0,"기준년월",sDate);

	fsp_clear();
	fsp_addSearch("insaorg:FpDeleteListF_s",false);
	
	fsp_callService(
		 ""
		 ,""
		 ,"ds_input=ds_input"
		 ,"ds_list=ds_output"
		 ,""
		 ,"fn_afterSearch"
		 ,true
	);

};
//저장
function fn_save()
{
	fsp_clear();
	fsp_addSave(
		 "insaorg:FpDeleteListF_s:I"
		 ,"insaorg:FpDeleteListF_s:U"
		 ,"insaorg:FpDeleteListF_s:D"
		 ,""
		 ,""
		 ,0
		 ,""
		 ,0
		 ,"N"
	);
	
	fsp_callService(
		 ""
		 ,""
		 ,"ds_input=ds_list:U"
		 ,""
		 ,""
		 ,"fn_afterSave"
		 ,true
		 );

};

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
 
 //조회 콜백
 function fn_afterSearch(ErrorCode, ErrorMsg)
{
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	if(ErrorCode < 0){
    comSys.showMsg("E0002","W",["조회"]);
    return;
};

//저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg)
{
	if (ErrorCode < 0 ){
		comSys.showMsg("E0002", "W", ["저장"]); 
    } else{  
        comSys.showMsg("I0004","I"); 
    }
};
/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/

 
/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 }

// 엑셀 내려받기
function fn_excel(obj:Button,  e:ClickEventInfo)
{
	var sGrid;								// 그리드명
	var sSheetName	= "Sheet1";				// 시트명
  	var sFileName	= "삭제대상리스트";	// 파일명
	
	if(comSys.showMsg("엑셀을 내려 받으시겠습니까?","Q")){
		comSys.exportExcel2(Grid00,sSheetName,sFileName);
	}
}
