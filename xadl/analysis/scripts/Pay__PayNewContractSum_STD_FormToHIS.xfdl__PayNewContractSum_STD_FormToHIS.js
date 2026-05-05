/********************************************************************************
 * Name			: PayNewContractSum_STD_FormToHIS.xfdl
 * Title		: 
 * Desc			: 
 * 작성자		: 임준용
 * 작성일		: 2021.12.17
 * 변경사항	    : 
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

	/*
	//공통코드 설정
	var param = [ 	        
		{code:"IS01", dsName:"ds_insure", selecttype:"A", targetObj:div_search.cbo_insure} // 보험사(검색영역)
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	*/
	
	// 기본값
    div_search.cpcal_sDate.setData([gv_LastMonth,gv_LastMonth]);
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
    ds_list.clearData();
    ds_input.clearData();
    ds_input.addRow();
	
    var sDate = div_search.cpcal_sDate.getData();
    
    if(Base.isEmpty(sDate)){
        comSys.showMsg("업적년월을 입력해 주세요!","I");
        div_search.cp_monthCal00.setFocus();
        return;
    }

    ds_input.setColumn(0,"구분","");
    ds_input.setColumn(0,"시작년월",sDate[0]);
    ds_input.setColumn(0,"종료년월",sDate[1]);
    
    fsp_clear();
    
    //P_Pay_증권번호별수수료_통계_신계약
    fsp_addSearch("pay:PayNewContractSum_STD_FormToHIS_S", false);	
    fsp_callService(
            ""
            ,""
            ,"ds_input=ds_input"	// inDs
            ,"ds_list=ds_output"	// outDs
            ,"" // args 
            ,"fn_afterSearch"
            ,true
    );
}

/** 
 * 엑셀
*/
function fn_excel(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(grd_list, "","Sheet1",false);   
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
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
} 
 
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/


function div_search_rdo_viewType_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	grd_list.formatid = obj.value;
}
