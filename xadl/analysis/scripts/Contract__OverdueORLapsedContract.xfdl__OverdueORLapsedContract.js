/********************************************************************************
 * Name			: OverdueORLapsedContract.xfdl
 * Title		: 미유지(연체,실효)
 * Desc			: 미유지(연체,실효)
 * 작성자		: S.H.J
 * 작성일		: 2016.10.17
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_NO_EMP      = gv_userId;				 
var fv_NM_KORNAME  = gv_userName;
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');
 
// 날짜 변수 설정

var today, bToday;
 
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	 // 공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",		dsName:"ds_IS01_S",		selecttype:"A",			targetObj:div_search.cbo_insure,	STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
    
    
	//FP일경우 fp 고정
	if(fv_OrgAuthCode == '99'){
		div_search.edt_FPcd.value = fv_NO_EMP;
		div_search.edt_FPnm.value = fv_NM_KORNAME;
		div_search.btn_FPsc.visible = false;
		
		div_search.sta_date01.visible=false;
		div_search.Edit00.visible=false;
 
	}    

	 
  today		=  Base.date.getDate();				// 오늘날짜
  bToday	= Base.date.addMonth(today, -3);	// 1개월 전
  
  div_search.cp_periodLastMonth.setData([bToday, today]); //계약년월 값 초기 설정
  
  div_search.cp_periodLastMonth01.setData([bToday, today]); //최종납입월 값 초기 설정
  
  // 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		div_search.Button01.visible = false; // 엑셀2 버튼 숨김 처리
		div_search.Button03.visible = false; // CSV   버튼 숨김 처리
	} // End of if
  
  //상품종류
  fn_goodsKindSearch();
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
 * 사용자정보 조회
 */ 
 function fn_goodsKindSearch()
{	
	fsp_clear();
	fsp_addSearch("common:SELECT_GOODSKINDS_S", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_goodsKind=ds_out_gkind"	// outDs
		,"" // args 
		,"fn_afterGoodsKind"
		,true
		);
}

/**
 * 조회 콜백
 */
function fn_afterGoodsKind(ErrorCode, ErrorMsg) 
{
   ds_goodsKind.insertRow(0);
   ds_goodsKind.setColumn(0,"코드","");
   ds_goodsKind.setColumn(0,"코드명","- 전체 -");
   div_search.cbo_bojong.index = 0;
}
 
 /**
 * 사용자정보 조회
 */ 
 function fn_search()
{	
	var sDeptCd = fn_ogranLastVal(); 
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sState = comSys.transNullToEmpty(div_search.cbo_state.value);
	var sNO_EMP = comSys.transNullToEmpty(div_search.edt_FPcd.value);	
	var sNM_Contract = comSys.transNullToEmpty(div_search.edt_NM_contractor.value); //계약자명
	var sNM_insured  = comSys.transNullToEmpty(div_search.edt_NM_insured.value);     //피보험자명	
   // var fv_Date = div_search.cp_monthCal00.getData(); // 기준년월 
	var bojongCd = comSys.transNullToEmpty(div_search.cbo_bojong.value);
	var startCnt = comSys.transNullToEmpty(div_search.edt_startCnt.value);
	var endCnt = comSys.transNullToEmpty(div_search.edt_endCnt.value);
        
		ds_input_OLC.setColumn(0,"점포코드",sDeptCd);
		ds_input_OLC.setColumn(0,"보험사코드",sInsure);
		ds_input_OLC.setColumn(0,"수납상태",sState);
		ds_input_OLC.setColumn(0,"사원코드",sNO_EMP);
		ds_input_OLC.setColumn(0,"계약년월시작",div_search.cp_periodLastMonth.getData()[0]);
		ds_input_OLC.setColumn(0,"계약년월종료",div_search.cp_periodLastMonth.getData()[1]);
		
		ds_input_OLC.setColumn(0,"최종납입월도시작",div_search.cp_periodLastMonth01.getData()[0]);
		ds_input_OLC.setColumn(0,"최종납입월도종료",div_search.cp_periodLastMonth01.getData()[1]);
		
		ds_input_OLC.setColumn(0,"계약자명",sNM_Contract);
		ds_input_OLC.setColumn(0,"피보험자명",sNM_insured);
		//ds_input_OLC.setColumn(0,"기준년월",fv_Date);
		
		ds_input_OLC.setColumn(0,"상품종류",bojongCd);
		ds_input_OLC.setColumn(0,"시작회차",startCnt);
		ds_input_OLC.setColumn(0,"종료회차",endCnt);
		
		fsp_clear();
		fsp_addSearch("contract:OverdueORLapsedContract_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_OLC=ds_input_OLC"	// inDs
			,"ds_list=ds_output_OLC"	// outDs
			,"" // args 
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
      comSys.exportExcel2(Grid00, "","Sheet1",false);   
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
   ds_list.rowposition=-1;
   
  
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
      sDeptCd = '0000000000';  /// 회사전체...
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
			div_search.edt_FPcd.value = rtn[0];
			div_search.edt_FPnm.value = rtn[1];
		 
		}
						
		
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 
 /**
 * 사번찾기 팝업띄우기 
 */
function fnc_grd_btn_click(){
	
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
	fn_sawonSearch();
	
}

/**
* 계약상세
*/
function Grid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sInsure = ds_list.getColumn(e.row,"보험사코드");
	var sCon_No = ds_list.getColumn(e.row,"증권번호");
	
	var oArgs = {pv_insuCode:sInsure, pv_conNo:sCon_No};
	
	var rtn = comSys.openPopup("Contract::ContractReg_p01.xfdl", "ContractReg_p01", oArgs);
 
}

function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = Grid00;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var oArgs = {  
				 pv_dataset:ds_list,
				 pv_crf:"OverdueORLapsedContract.crf" 
	            };  
	             
    var rtn = comSys.openPopup("Report::Report_common_01.xfdl", "Report_common_01", oArgs,"resizable=true,modeless=true");	

}


/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_IS01_S.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_IS01_S.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_IS01_S.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
	
}

//csv 다운
function div_search_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	var fileNm = form.titletext;
	
	if (fv_OrgAuthCode != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_list_csv.copyData(ds_list);
			ds_list_csv.updatecontrol = false;
			ds_list_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list_csv);
			ds_list_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list);
		}
	}
}
  