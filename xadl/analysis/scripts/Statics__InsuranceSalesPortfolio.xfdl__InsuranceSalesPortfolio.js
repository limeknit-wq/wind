/********************************************************************************
 * Name			: NewContactGoalList.xfdl
 * Title		: 점포별 목표달성 현황
 * Desc			: 점포별 목표달성 현황
 * 작성자		: S.H.J
 * 작성일		: 2016.10.21
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

 var fv_TabIndex = 0;
 var fv_sAuth = comSys.getUserInfo("CD_AUTHORITY");
 var fv_bonbu = comSys.getUserInfo("본부");
 var fv_jisa  = comSys.getUserInfo("지사");
 var fv_jijum = comSys.getUserInfo("지점");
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
	
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodCal00.setData([thisMonthFirstDate, today]);
 
	//조직 컴포넌트 셋팅..
	//fn_searchCdDept();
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
		var sGbn	= comSys.transNullToEmpty(div_search.cbo_gbn.value);
		//var sNO_EMP = comSys.transNullToEmpty(div_search.edt_FPcd.value);
		var sDate_s = div_search.cp_periodCal00.getData()[0];
		var sDate_e = div_search.cp_periodCal00.getData()[1];
		
		// 20170427 s 전체조회 기능 추가
		//if(div_search.chk_all.value == 'T'){
		//	sDeptCd = '0000000001';
		//}
		
		ds_input.setColumn(0,"TABINDEX",fv_TabIndex);
		ds_input.setColumn(0,"점포코드",sDeptCd);
		ds_input.setColumn(0,"실적기준",sGbn);
		//ds_input.setColumn(0,"사원코드",sNO_EMP);
		ds_input.setColumn(0,"시작일자",sDate_s);
		ds_input.setColumn(0,"종료일자",sDate_e);
		
		var sOutDs = "";
		switch(fv_TabIndex){
			case 0:
				sOutDs = "ds_ISR1=ds_output_isp_1 ds_ISR2=ds_output_isp_2";
				break;
			case 1:
				sOutDs = "ds_selAll=ds_output_isp_1 ds_sel1=ds_output_isp_2 ds_sel2=ds_output_isp_3";
				break;
			case 2:
				sOutDs = "ds_all=ds_output_isp_1";
				break;
		}
		                                
			
		fsp_clear();
		fsp_addSearch("statics:InsuranceSalesPortfolio_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input_isp=ds_input"	// inDs
			,sOutDs	// outDs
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
	
	var TabGbn = Tab00.tabindex; 

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		if (TabGbn==0) {
			comSys.ExportMultSheet("원수사별", "Tab00.tabpage1.exGrid00::생보사::TITLE1,Tab00.tabpage1.exGrid01::손보사::TITLE2"); 
		}
		if (TabGbn==1) {
			comSys.ExportMultSheet("판매순위", "Tab00.tabpage2.exGrid00::판매순위(생손보전체)::TITLE1,Tab00.tabpage2.exGrid01::판매순위(생보사)::TITLE2,Tab00.tabpage2.exGrid02::판매순위(손보사)::TITLE3");
		}
		if (TabGbn==2) {
			comSys.exportExcel2(Tab00.tabpage3.exGrid01, "","전체",false);
	
		}	

	}

}
 

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{
  //  sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
 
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
 * 조회기준 
 */
 
function div_search_Radio00_onitemchanged(sRdo)
{
	var sRdo = div_search.Radio00.value;
	
	if(sRdo=='3'){ //열기	   
	    ds_list.filter("");
	} 
	else if (sRdo=='2') {	   
	   ds_list.filter("레벨 < 4");	
	    
	}
	else {	   
	   ds_list.filter("레벨 < 3");	   
	}
	
    sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}
 
function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabIndex = e.postindex;
}
//시작 ==========================권한에 따른 조직컴포넌트 셋팅 ====================================================
/**
 *	점포리스트 조회
 */
 
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i=0; i<aData.length; i++) {
		if(!Base.isEmpty(aData[i].code)) sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000000"; // 회사전체...
	}
	
	return sDeptCd;
}

function fn_searchCdDept(){

    fsp_clear();
	fsp_addSearch("insaorg:BranchGradeManage_OutCompany_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,""   //"ds_input=ds_input"	// inDs
		,"ds_cdDept=ds_output"	// outDs
		,"구분=AL"	// args  //2016.10.19 정리된후 G1으로 바꾸기		 
		,"fn_afterCdDept"
		,true
		);
}

 /**
 *	조직 Dataset 셋팅
 */
function fn_afterCdDept(){
	var oCodeInputDs;
	var oComp;
	var sCodeColumn = "점포코드";
	var sDataColumn = "점포명";
	
	var nComboCnt = div_search.cbo_cdDept.components.length;
	
	for(var i=0; i<nComboCnt; i++)
    {
		oComp = div_search.cbo_cdDept.components["cdDept_"+i]; 
		oCodeInputDs = comSys.isCheckDs(this,"ds_cdDept_"+i);
		oCodeInputDs.addColumn("점포코드","string");
		oCodeInputDs.addColumn("점포명","string");
	 
		if(i == 0){
			ds_cdDept.filter("점포코드 =='' || 점포분류 < 03");
			oCodeInputDs.copyData(ds_cdDept,true);
			
		}else if(i == 1){
			ds_cdDept.filter("점포코드 =='' || 점포분류 == 04");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}else if(i == 2){
			ds_cdDept.filter("점포코드 =='' || 점포분류 == 05");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}else if(i == 3){
			ds_cdDept.filter("점포코드 =='' || 점포분류 >= 06");
			oCodeInputDs.copyData(ds_cdDept,true);
			oCodeInputDs.filter("점포코드 == ''");
		}

		oComp.innerdataset = oCodeInputDs;
        oComp.codecolumn = sCodeColumn;
        oComp.datacolumn = sDataColumn;
		oComp.index = 0;
    }    
    
    //권한셋팅
    fn_AuthSetting();
}

 /**
 *	권한셋팅 (이 부분만 권한 수정 하면 됩니다.)
 */
function fn_AuthSetting(){
	
	//G99시스템관리자=00008,
		if (fv_sAuth == "00008")
		{
			div_search.cbo_cdDept.cdDept_0.enable = true;
			div_search.cbo_cdDept.cdDept_1.enable = true;
			div_search.cbo_cdDept.cdDept_2.enable = true;
			div_search.cbo_cdDept.cdDept_3.enable = true;
			
		}

		//2014.12.29
		//A00대표이사=00001
		//A01대표이사(비상근)=00002
		//A02고문=00003
		//A03감사(비상근)=00004
		//A04사외이사=00005
		//A05자문위원=00006
		//G00본사팀장=00030
		//G01본사팀원=00030
		//G90???
		else if ((fv_sAuth == "00001") ||
				 (fv_sAuth == "00002") ||
				 (fv_sAuth == "00003") ||
				 (fv_sAuth == "00004") ||
				 (fv_sAuth == "00005") ||
				 (fv_sAuth == "00006") ||
				 (fv_sAuth == "00030")  )
		{
		
			div_search.cbo_cdDept.cdDept_0.enable = true;
			div_search.cbo_cdDept.cdDept_1.enable = true;
			div_search.cbo_cdDept.cdDept_2.enable = true;
			div_search.cbo_cdDept.cdDept_3.enable = true;
							
		}
		//B00본부장=02001본부장A
		else if (fv_sAuth == "02001")
		{
		
			div_search.cbo_cdDept.cdDept_0.enable = true;
			div_search.cbo_cdDept.cdDept_1.enable = true;
			div_search.cbo_cdDept.cdDept_2.enable = true;
			div_search.cbo_cdDept.cdDept_3.enable = true;
				
		}
		//B01본부사무국장=02003본부관리자A
		else if (fv_sAuth == "02003")
		{
		
			div_search.cbo_cdDept.cdDept_0.enable = true;
			div_search.cbo_cdDept.cdDept_1.enable = true;
			div_search.cbo_cdDept.cdDept_2.enable = true;
			div_search.cbo_cdDept.cdDept_3.enable = true;
				
		}
		//C00지사장=04001지사장A
		//C01지사총무=04007지사총무A
		//C02지사관리자=04004지사관리자A
		else if ((fv_sAuth == "04001") ||
				 (fv_sAuth == "04007") ||
				 (fv_sAuth == "04004"))  
		{                             
			if ( gv_userId <> '205669'){
			
				div_search.cbo_cdDept.cdDept_0.enable = false;
				div_search.cbo_cdDept.cdDept_0.value  = fv_bonbu;
				fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_0);
			    div_search.cbo_cdDept.cdDept_1.enable = true;
			    div_search.cbo_cdDept.cdDept_2.enable = true;
			    div_search.cbo_cdDept.cdDept_3.enable = true;
			    
			}
				
		}
		//E00지점장=05001지점장A
		//E01지점총무=05007지점총무A
		//E02지점관리자=05004
		else if ((fv_sAuth == "05001") ||
				 (fv_sAuth == "05007") ||
				 (fv_sAuth == "05004"))
		{
		
			div_search.cbo_cdDept.cdDept_0.enable = false;
			div_search.cbo_cdDept.cdDept_1.enable = false;
			div_search.cbo_cdDept.cdDept_2.enable = false;
			div_search.cbo_cdDept.cdDept_0.value = fv_bonbu;
			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_0);
			div_search.cbo_cdDept.cdDept_1.value = fv_jisa;
			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_1);
			div_search.cbo_cdDept.cdDept_2.value = fv_jijum;
			fn_deptComboItemChanged(div_search.cbo_cdDept.cdDept_2);
                                           
			div_search.cbo_cdDept.cdDept_3.enable = true; 
				
		}
		else 
		{
			//	
		}
		
		
		//2016.08.03
        //이정근 회장님 지시사항(박종규 차장)
        //대전지사 김동겸대표
		if ( gv_userId == '205669')
		{
			div_search.cbo_cdDept.cdDept_0.enable = true;
			div_search.cbo_cdDept.cdDept_1.enable = true;
			div_search.cbo_cdDept.cdDept_2.enable = true;
			div_search.cbo_cdDept.cdDept_3.enable = true;
		}   

}

/**
 *	조직콤보 값 바뀔시 해당 조직 셋팅
 */
function fn_deptComboItemChanged(obj:Combo, e:ItemChangeEventInfo)
{
	if(obj.name == "cdDept_0"){				//본부
		ds_cdDept_1.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		ds_cdDept_2.filter("점포코드 == ''");
		ds_cdDept_3.filter("점포코드 == ''");
		div_search.cbo_cdDept.cdDept_1.index = 0;
		div_search.cbo_cdDept.cdDept_2.index = 0;
		div_search.cbo_cdDept.cdDept_3.index = 0;
	}else if(obj.name == "cdDept_1"){		//지사
		ds_cdDept_2.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		ds_cdDept_3.filter("점포코드 == ''");
		div_search.cbo_cdDept.cdDept_2.index = 0;
		div_search.cbo_cdDept.cdDept_3.index = 0;
	
	}else if(obj.name == "cdDept_2"){		//지점
		ds_cdDept_3.filter("점포코드 == '' || 직상점포코드 == '"+obj.value+"'");
		div_search.cbo_cdDept.cdDept_3.index = 0;
	}
}

/**
 *	조직콤보 값 가져오기
 */
function getData()
{
    var aVal = [];
    var oVal = {};
    var oComp;
    
    for(var i=0; i<div_search.cbo_cdDept.components.length; i++)
    {
        oVal = {};
        
        oComp = div_search.cbo_cdDept.components["cdDept_"+i]; 
        oVal.code = oComp.value;
        oVal.data = oComp.text;
        //oVal.id   = oComp.name;
        
        aVal[i] = oVal;
    }
    
    return aVal;
}

/**
 *	최종선택 조직값 가져오기
 */
function fn_ogranLastVal2(){

	var aData = getData();
	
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


// 끝 ==========================권한에 따른 조직컴포넌트 셋팅 ====================================================

function div_searchf1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage1.exGrid00, "","생보사",false);   
	}
}

function div_searchf1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage1.exGrid01, "","손보사",false);   
	}
}

function div_searchf1_Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage2.exGrid00, "","판매순위(생손보전체)",false);   
	}
}

function div_searchf1_Button04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage2.exGrid01, "","판매순위(생보사)",false);   
	}
}

function div_searchf1_Button05_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage2.exGrid02, "","판매순위(손보사)",false);   
	}
}

function div_searchf1_Button06_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel3(Tab00.tabpage3.exGrid01, "","전체",false);   
	}
}