/********************************************************************************
 * Name			: IncomeInsureSum.xfdl
 * Title		: 보험사별합산 메인조회
 * Desc			: 
 * 작성자		: Y.H.Y
 * 작성일		: 2019.07.10
 * 변경사항	: 
 *******************************************************************************/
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

	
	
    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 

	}catch(ex){}	
	
	
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
     //fn_search();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 사용자정보 조회
 */ 
function fn_search()
{ 
    

	var payDate = div_search.cp_monthCal00.getData(); 	//지급년월
	var gbn = "수입";									//구분(고정값)
	var insureCode = "";								//보험사코드(고정값)
	var deptCode = "0000000001";						//점포코드(고정값)

	ds_input.setColumn(0, "지급년월", payDate);
	ds_input.setColumn(0, "구분", gbn);
	ds_input.setColumn(0, "보험사코드", insureCode);
	ds_input.setColumn(0, "점포코드", deptCode);

	ds_list.enableevent=false;
	ds_list.clearData()
	ds_list.enableevent=true;

	//보험사별합산 조회
	fsp_clear();
	fsp_addSearch("10.metlife/pay:IncomeInsureSum_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""// args
		,"fn_afterSearch"
		,true
	);
	
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	 sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   return sDeptCd;
 }
 
function fn_save(obj:Button,  e:ClickEventInfo)
{

}



function fn_excel(obj:Button,  e:ClickEventInfo)
{
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


