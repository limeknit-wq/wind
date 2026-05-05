/********************************************************************************
 * Name			: RiskContractCheckListMgt.xfdl
 * Title		: 집중관리계약(실적기준) 
 * Desc			: 집중관리계약(실적기준) 
 * 작성자		: S.H.J
 * 작성일		: 2016.10.26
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
	
	 //공통코드 설정
	var param = [
				  {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.cbo_insure}
				  , {code:"IS98", dsName:"ds_IS98", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"특별위촉여부", edit:false}  
				  , {code:"IS139", dsName:"ds_IS139", targetObj:Tab00.tabpage1.exGrid00,bindcolumn:"계약상태", edit:false}  
				 
		];

		
	//공통코드 가져오기
	gfn_comCode(param);	

	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
 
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
	var sDeptCd = fn_ogranLastVal();
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	var sDate_S = div_search.cp_periodCal00.getData()[0]; 
	var sDate_E = div_search.cp_periodCal00.getData()[1];
	var sStart = comSys.transNullToEmpty(div_search.edt_start.value);
	var sEnd = comSys.transNullToEmpty(div_search.edt_end.value);
	var sType = div_search.cbo_state.value;
	var sRISK_GB01 = Tab00.tabpage1.CheckBox00.value;
	var sRISK_GB02 = Tab00.tabpage1.CheckBox01.value;
	var sRISK_GB03 = Tab00.tabpage1.CheckBox02.value;
	var sRISK_GB04 = Tab00.tabpage1.CheckBox03.value;
	var sRISK_GB05 = Tab00.tabpage1.CheckBox04.value;
	var sRISK_GB06 = Tab00.tabpage1.CheckBox05.value;
	var sRISK_GB07 = Tab00.tabpage1.CheckBox06.value;
	var sRISK_GB08 = Tab00.tabpage1.CheckBox07.value;
	var sRISK_GB09 = Tab00.tabpage1.CheckBox08.value;
	var sRISK_GB10 = Tab00.tabpage1.CheckBox09.value;
	var sRISK_GB11 = Tab00.tabpage1.CheckBox10.value;
	var sRISK_GB12 = Tab00.tabpage1.CheckBox11.value;
       
 
	var sOutDs = "";
	var sTab = Tab00.tabindex;
	
	switch(sTab){
		case 0:
			sOutDs= "ds_tab1=ds_output_RCCL_1";
			break;
		case 1:
			 
			sOutDs= "ds_tab2=ds_output_RCCL_1 ds_tab2_1=ds_output_RCCL_2";
			break;
		case 2:
			sOutDs= "ds_tab3=ds_output_RCCL_1";
			break;
	}
	
	if(sTab == 0 && sRISK_GB11 == "T"){
		sTab = 10;
	}

		ds_input_RCCL.setColumn(0,"TABGBN",sTab);
		ds_input_RCCL.setColumn(0,"점포코드",sDeptCd);
		ds_input_RCCL.setColumn(0,"ISRCORPCD",sInsure);
		ds_input_RCCL.setColumn(0,"CONTACTDT_S",sDate_S);
		ds_input_RCCL.setColumn(0,"CONTACTDT_E",sDate_E);
		ds_input_RCCL.setColumn(0,"S_DELAY",sStart);
		ds_input_RCCL.setColumn(0,"E_DELAY",sEnd);
		ds_input_RCCL.setColumn(0,"RECEIVE_STS",sType);
		ds_input_RCCL.setColumn(0,"RISK_GB01",sRISK_GB01);
		ds_input_RCCL.setColumn(0,"RISK_GB02",sRISK_GB02);
		ds_input_RCCL.setColumn(0,"RISK_GB03",sRISK_GB03);
		ds_input_RCCL.setColumn(0,"RISK_GB04",sRISK_GB04);
		ds_input_RCCL.setColumn(0,"RISK_GB05",sRISK_GB05);
		ds_input_RCCL.setColumn(0,"RISK_GB06",sRISK_GB06);
		ds_input_RCCL.setColumn(0,"RISK_GB07",sRISK_GB07);
		ds_input_RCCL.setColumn(0,"RISK_GB08",sRISK_GB08);
		ds_input_RCCL.setColumn(0,"RISK_GB09",sRISK_GB09);
		ds_input_RCCL.setColumn(0,"RISK_GB10",sRISK_GB10);
        ds_input_RCCL.setColumn(0,"RISK_GB11",sRISK_GB11);
        ds_input_RCCL.setColumn(0,"RISK_GB12",sRISK_GB12);
                                              
		fsp_clear();
		fsp_addSearch("risk:RiskContractCheckListMgt_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_RCCL=ds_input_RCCL"	// inDs
			,sOutDs // outDs
			,""// args 
			,"fn_afterSearch"
			,true
			);
		
		
}
 
/**
 * 출력
 */
function fn_print(obj:Button,  e:ClickEventInfo)
{
	this. print(false);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
 
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
 
			var sTab = Tab00.tabindex;
	
		switch(sTab){
			case 0:
				 comSys.exportExcel2(Tab00.tabpage1.exGrid00, "","Sheet1",false);

				break;
			case 1:
			 
				comSys.ExportMultSheet("종신보험_과다비율_점포_및_FP", "Tab00.tabpage2.exGrid00::점포별::TITLE1,Tab00.tabpage2.exGrid01::FP별::TITLE2"); //Sheet1 여러개일 때
				break;
			case 2:
				 comSys.exportExcel2(Tab00.tabpage3.exGrid00, "","Sheet1",false);
				
				break;
		}  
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
	var sTab = Tab00.tabindex;
	
		switch(sTab){
			case 0:
				Tab00.tabpage1.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab1);
				break;
			case 1:
				Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab2);
				Tab00.tabpage2.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_tab2_1);
				break;
			case 2:
				Tab00.tabpage3.sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab3);
				break;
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

function Tab00_tabpage1_CheckBox10_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	if(e.postvalue == 'T'){
		
			Tab00.tabpage1.CheckBox00.value="F";
			Tab00.tabpage1.CheckBox01.value="F";
			Tab00.tabpage1.CheckBox02.value="F";
			Tab00.tabpage1.CheckBox03.value="F";
			Tab00.tabpage1.CheckBox04.value="F";
			Tab00.tabpage1.CheckBox05.value="F";
			Tab00.tabpage1.CheckBox06.value="F";
			Tab00.tabpage1.CheckBox07.value="F";
			Tab00.tabpage1.CheckBox08.value="F";
			Tab00.tabpage1.CheckBox09.value="F";
			Tab00.tabpage1.CheckBox11.value="F";
	}
}
