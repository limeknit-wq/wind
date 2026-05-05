/********************************************************************************
 * Name			: HeadOfficeSynthesizeAnalysis1.xfdl
 * Title		: 본사종합분석
 * Desc			: 본사종합분석
 * 작성자		: BSPARK
 * 작성일		: 2017.04.03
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
	
}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var fv_DsTxt = "";
	var fv_Fsp = "";
	var fv_args = "";
	var tabGbn = Tab00.tabindex;
	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sYYMMs  = div_search.cp_periodMonthCal00.cal_from.value;
	var sYYMMe  = div_search.cp_periodMonthCal00.cal_to.value;
			
	var sYYMMss = new String(sYYMMs);
	sYYMMss = sYYMMss.substring(0,6);
	var sYYMMee = new String(sYYMMe);
	sYYMMee = sYYMMee.substring(0,6);
		
	if ( tabGbn == '0') {
		fv_DsTxt = "ds_list";
		fv_args = "업적년월="+sYYMM+" 점포코드="+sDeptCd;
		fv_Fsp = "HeadOfficeSynthesizeAnalysis1_s";
	} else {
		fv_DsTxt = "ds_list1";
		fv_args = "시작월="+sYYMMss+" 종료월="+sYYMMee+" 점포코드="+sDeptCd;
		fv_Fsp = "HeadOfficeSynthesizeAnalysis1_s1";
	}
				 
		fsp_clear();
		fsp_addSearch("company:" + fv_Fsp, false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			, fv_DsTxt + "=ds_output"	// outDs
			, fv_args	// args 
			,"fn_afterSearch"
			,true
			);

}

 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, "설계사가동률현황","설계사가동률현황",false);   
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
   var tabGbn = Tab00.tabindex;
	
	if ( tabGbn == '0') {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	} else {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list1);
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

/**
 * 저장 콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("배치작업이 완료되었습니다.","I");
     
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

 
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData();
	
	var sDeptCd = fn_ogranLastVal();
	
	if(comSys.showMsg("'"+sDate+"'년월 기존데이터 삭제 후 자료생성됩니다. 자료생성 하시겠습니까?","Q")){
		
	 
		fsp_clear();
		fsp_addSingle("company:HeadOfficeSynthesizeAnalysis1_batch", "", 0, "", "B");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""//"ds_input=ds_input"//ds_input=ds_input:U"	// inDs
			,""	// outDs
			,"점포코드="+sDeptCd+" 업적년월="+sDate+" 등록사원코드="+gv_userId // args 
			,"fn_afterBatch"
			,false
		);
	}
}

function div_search_btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if (ds_list.rowcount == 0)
    {
        comSys.showMsg("조회된 자료가 없습니다.");
        return;
    }
    
    var sDate = div_search.cp_monthCal00.getData();
	
	var aData = div_search.exOrg_dept.getData();
	
	if (Base.isEmpty(aData[2].code)){
		comSys.showMsg("마감할 지점을 선택하세요");
		return;
    }        
	
	if(comSys.showMsg("마감처리를 하시겠습니까?","Q")){

		fsp_clear();
		fsp_addSingle("company:HeadOfficeSynthesizeAnalysis1_close", "", 0, "", "N");
		
		// 서버 호출 
		fsp_callService(
			""
			,""
			,""//"ds_input=ds_input"//ds_input=ds_input:U"	// inDs
			,""	// outDs
			,"업적년월="+sDate+" 점포코드="+aData[2].code+" 등록사원코드="+gv_userId // args 
			,"fn_afterSave"
			,false
		);
	}
}

function div_search_Radio01_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_setFilter(obj.index);
}


// 조회기준 Filter Set
function fn_setFilter(idx) {

	var tabGbn = Tab00.tabindex;
	
	if ( tabGbn == '0') {
		
		switch(idx) {
			case 0 : // 본부별
				ds_list.filter("ROW_LEVEL <= 2");
				
				//fv_Grd.setFormatColProperty(0, "size", 84);
				//fv_Grd.setFormatColProperty(1, "size", 0);
				
				break;
			
			case 1 :  // 지사별
				ds_list.filter("ROW_LEVEL <= 3");
				
				break;
				
			case 2 : // 지점별 
				ds_list.filter("ROW_LEVEL <= 4");			
			
				break;
				
			default :
				ds_list.filter("");					
				break;
		}
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	} else if ( tabGbn == '1' ) {
		switch(idx) {
			case 0 : // 본부별
				ds_list1.filter("ROW_LEVEL <= 2");
				
				//fv_Grd.setFormatColProperty(0, "size", 84);
				//fv_Grd.setFormatColProperty(1, "size", 0);
				
				break;
			
			case 1 :  // 지사별
				ds_list1.filter("ROW_LEVEL <= 3");
				
				break;
				
			case 2 : // 지점별 
				ds_list1.filter("ROW_LEVEL <= 4");			
			
				break;
				
			default :
				ds_list1.filter("");					
				break;
		}
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list1);
	}
}


function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	var tabGbn = Tab00.tabindex;
	
	if ( tabGbn == '0') {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	} else if ( tabGbn == '1' ) {
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_list1);
	}
}
