/********************************************************************************
 * Name			: SpecialFPContractMgtList.xfdl
 * Title		: 특별위촉자 관리현황
 * Desc			: 특별위촉자 관리현황
 * 작성자		: S.H.J
 * 작성일		: 2016.10.11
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
	
	// 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -2);										// 1개월 전
	
	div_search.cp_monthCal04.setData(bToday);

}  
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{

	var sDeptCd = fn_ogranLastVal();
 	var sDate_fp = div_search.cp_monthCal00.getData();				//FP입보계약일
 	var sDate_ct = div_search.cp_monthCal01.getData();				//장기계약일
 	var sGbn = comSys.transNullToEmpty(div_search.cbo_gbn.value);	//실적기준
 	var sDate_pay = div_search.cp_monthCal02.getData();				//수수료(업적월)
	var sDate_rt = div_search.cp_monthCal03.getData();				//유지율
	var sDate_tax = div_search.cp_monthCal04.getData();				//원천세(업적월)
	var sDate_com = div_search.cp_monthCal05.getData();				//민원(접수월)
	
	
	ds_input.setColumn(0,"점포코드",sDeptCd);
	ds_input.setColumn(0,"FP입보계약일",sDate_fp);
	ds_input.setColumn(0,"장기계약일",sDate_ct);
	ds_input.setColumn(0,"실적기준",sGbn);
	ds_input.setColumn(0,"수수료업적월",sDate_pay);
	ds_input.setColumn(0,"유지율",sDate_rt);
	ds_input.setColumn(0,"원천세업적월",sDate_tax);
	ds_input.setColumn(0,"민원접수",sDate_com);

	fsp_clear();

	fsp_addSearch("risk:SpecialFPContractMgtList_s", false);
	
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_SFPL=ds_input"	// inDs
		,"ds_list=ds_output_SFPL"	// outDs
		,"" // args 
		,"fn_afterSearch"
		,true
		);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid00, "","Sheet1",false);   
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

	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
		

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

