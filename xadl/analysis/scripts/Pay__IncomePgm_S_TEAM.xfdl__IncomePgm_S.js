/********************************************************************************
 * Name			: IncomePgm_S.xfdl
 * Title			: 수입수수료 정산결과 조회
 * Desc			: 수입수수료 정산결과 조회
 * 작성자		: 
 * 작성일		: 2016.03.07
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sDate;
 var fv_deptLevel = 3;
 var fv_sNoEmp = gds_userInfo.getColumn(0,'NO_EMP');  //사원코드
 
 var fv_jisaCd = gds_userInfo.getColumn(0,'지사');  //사원코드
 var fv_jijumCd = gds_userInfo.getColumn(0,'지점');  //사원코드
 
 var sCdDept    = '';
 var sInsureCd  = '';
 var sInsureNm  = ''; 
 var sSawon     = ''; 
 var fv_OrgAuthCode = gv_orgAuthCode;
 var fv_AuthYN = "F"; 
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
 	        {code:"IS01", dsName:"ds_cdGbn",  selecttype:"S",targetObj:div_search.cbo_Insure} // 보험사
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	ds_cdGbn.filter("STR_RELATION2 == 'L'");
	ds_cdGbn.updateSortGroup("S:+NO_SORT");	
	div_search.cbo_Insure.index=0;
	
	//밸리데이션 설정
	//grd_list.valid = "RCV_DATE|required^DOC_CONTENT|required";
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경
    div_search.exOrg_dept.exFn_compoClear();          //조직콤포넌트 초기화
    sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
    
    //그리드 형식 설정
	if (sInsureCd == 'ISR101') 
	{
	  exGrd_list.formatid = sInsureCd;
	}
	else
	{
	  exGrd_list.formatid = 'default';
	}   
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
	if(fv_OrgAuthCode == "00"){ // 마켓팅 사원여부
		
		fv_AuthYN ="T";
		
	}else{
	
			fv_AuthYN ="F";
			
	}
	
	//Excel2받기 권한설정
	 if (fv_btnYN_excel =='T'){
	     div_search.Button02.visible = true;
	 }
	 else {
	     div_search.Button02.visible = false;
	 }
	 
	 trace(gv_AuthCode);
	 switch(gv_AuthCode){
		case "06001":	// 팀장A
		case "06002":	// 팀장B
		case "06003":	// 팀총무A
		case "06004":	// 팀종무B
			div_search.Radio01.index = 3;
			break;
	 }
	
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
 function fn_search()
{	
	//보험사
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	if (Base.isEmpty(sInsureCd))
    {
       comSys.showMsg("보험사는 필수항목 입니다.","E");
       return;
    }
	   
   //데이터셋 초기화..
   ds_list.clearData(); 
	ds_list.enableevent = false;
	ds_list.clearData(); 
	ds_list.enableevent = true;

   fn_DataSearch(); 
      
   fn_setFilter(div_search.Radio01.index); 
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {


if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrd_list, "","Sheet1",false);   
   }

}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterDataSearch(ErrorCode, ErrorMsg) 
{	
   if(ErrorCode < 0) {
	  comSys.showMsg("실패되었습니다."+ErrorMsg,"E");
   }
   else {	  
      sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
	 // comSys.showMsg("조회 완료되었습니다.","I");
	 
	 fn_IsrHeadSetting();
	 
   }
}

function fn_afterIsrHeadSetting(ErrorCode, ErrorMsg)
{

	if(ErrorCode < 0) {
		comSys.showMsg("실패되었습니다."+ErrorMsg,"E");
	} else {
	
		//trace(ds_head.saveXML());
		
		var tResult1 = '';
		var tResult2 = '';
		var tResult3 = '';
		var tResult4 = '';
		var tResult5 = '';
		
		if ( sInsureCd == 'ISR101' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			tResult3 = ds_head.getColumn(0,"RESULT3");
			//tResult4 = ds_head.getColumn(0,"RESULT4");
			//tResult5 = ds_head.getColumn(0,"RESULT5");
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",20,"text","성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",20,"text","성과");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",21,"text","퀄리티\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",21,"text","퀄리티");
			}
			
			if ( tResult3 <> '-9900'){
				exGrd_list.setCellProperty("head",22,"text","오버라이딩\n(" + tResult3 + "%)");
			} else {
				exGrd_list.setCellProperty("head",22,"text","오버라이딩");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(26,"size",0);
				exGrd_list.deleteContentsCol(26,false);
 			}
 			
		} else if ( sInsureCd == 'ISR102' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			tResult3 = ds_head.getColumn(0,"RESULT3");
			tResult4 = ds_head.getColumn(0,"RESULT4");
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",21,"text","판매촉진\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",21,"text","판매촉진");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",22,"text","성과보너스\n(조기정착)\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",22,"text","성과보너스\n(조기정착)");
			}
			
			if ( tResult3 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","임차지원비\n(" + tResult3 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","임차지원비");
			}
			
			if ( tResult4 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","사무지원비\n(" + tResult4 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","사무지원비");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(25,"size",0);
				exGrd_list.deleteContentsCol(25,false);
 			}
			
		} else if ( sInsureCd == 'ISR103' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",25,"text","성과수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",25,"text","성과수수료");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",27,"text","성과유지\n수수료\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",27,"text","성과유지\n수수료");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(34,"size",0);
				exGrd_list.deleteContentsCol(34,false);
 			}
			
		} else if ( sInsureCd == 'ISR104' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			tResult3 = ds_head.getColumn(0,"RESULT3");
			tResult4 = ds_head.getColumn(0,"RESULT4");
			tResult5 = ds_head.getColumn(0,"RESULT5");
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",30,"text","사무지원\n수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",30,"text","사무지원\n수수료");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",31,"text","성과수수료\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",31,"text","성과수수료");
			}
			
			if ( tResult3 <> '-9900'){
				exGrd_list.setCellProperty("head",32,"text","보장성판매\n수수료\n(" + tResult3 + "%)");
			} else {
				exGrd_list.setCellProperty("head",32,"text","보장성판매\n수수료");
			}
			
			if ( tResult4 <> '-9900'){
				exGrd_list.setCellProperty("head",22,"text","모집성과\n수수료\n(" + tResult4 + "%)");
			} else {
				exGrd_list.setCellProperty("head",22,"text","모집성과\n수수료");
			}
			
			if ( tResult5 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","변액판매\n수수료\n(" + tResult5 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","변액판매\n수수료");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(36,"size",0);
				exGrd_list.deleteContentsCol(36,false);
 			}
			
		} else if ( sInsureCd == 'ISR105' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			tResult3 = ds_head.getColumn(0,"RESULT3");
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",26,"text","성과수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",26,"text","성과수수료");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",29,"text","유지율보너스\n수수료\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",29,"text","유지율보너스\n수수료");
			}
			
			if ( tResult3 <> '-9900'){
				exGrd_list.setCellProperty("head",28,"text","Override\n수수료\n(" + tResult3 + "%)");
			} else {
				exGrd_list.setCellProperty("head",28,"text","Override\n수수료");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(35,"size",0);
				//exGrd_list.setFormatColProperty(36,"size",0);
				exGrd_list.deleteContentsCol(36,false);
				exGrd_list.deleteContentsCol(35,false);
 			}
		
		} else if ( sInsureCd == 'ISR106' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
			tResult3 = ds_head.getColumn(0,"RESULT3");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",20,"text","성과수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",20,"text","성과수수료\n(300%)");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",22,"text","우수GA\n수수료(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",22,"text","우수GA\n수수료(0%)");
			}
			
			if ( tResult3 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","GA관리수수료\n(" + tResult3 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","GA관리수수료\n(15%)");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(27,"size",0);
				exGrd_list.deleteContentsCol(27,false);
 			}
		
		} else if ( sInsureCd == 'ISR107' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","생산성보너스(PDB)\n+MFA우대가산+장기제휴우대\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","생산성보너스(PDB)\n+MFA우대가산+장기제휴우대");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",25,"text","유지보너스\n(PB)\n (" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",25,"text","유지보너스\n(PB)");
			}			
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(30,"size",0);
				exGrd_list.deleteContentsCol(30,false);
 			}
		
		} else if ( sInsureCd == 'ISR111' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",26,"text","성과수수료\n/신계약커미션\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",26,"text","성과수수료\n/신계약커미션");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(33,"size",0);
				exGrd_list.deleteContentsCol(33,false);
 			}
			
		} else if ( sInsureCd == 'ISR112' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","OA\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","OA");
			}
			
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",22,"text","PB\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",22,"text","PB");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(27,"size",0);
				exGrd_list.deleteContentsCol(27,false);
 			}
		
		} else if ( sInsureCd == 'ISR113' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",21,"text","성과수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",21,"text","성과수수료");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","업적장려수수료\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","업적장려수수료");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(24,"size",0);
				exGrd_list.deleteContentsCol(24,false);
 			}
			
		} else if ( sInsureCd == 'ISR116' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");
			tResult2 = ds_head.getColumn(0,"RESULT2");
		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","GA성과\n수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","GA성과\n수수료");
			}
			
			if ( tResult2 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","사무지원\n수수료\n(" + tResult2 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","사무지원\n수수료");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(23,"size",0);
 				exGrd_list.deleteContentsCol(23,false);
			}
			
		} else if ( sInsureCd == 'ISR119' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",21,"text","성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",21,"text","성과");
			}
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(25,"size",0);
				exGrd_list.deleteContentsCol(25,false);
 			}
					
		} else if ( sInsureCd == 'ISR201' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",31,"text","초회성과수수료\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",31,"text","초회성과수수료");
			}	
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(34,"size",0);
				exGrd_list.deleteContentsCol(34,false);
 			}
		
		} else if ( sInsureCd == 'ISR202' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

		
			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",27,"text","일반성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",27,"text","일반성과");
			}		
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(30,"size",0);
				//exGrd_list.setFormatColProperty(31,"size",0);
				exGrd_list.deleteContentsCol(31,false);
 				exGrd_list.deleteContentsCol(30,false);
			}
		
		} else if ( sInsureCd == 'ISR205' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",24,"text","장기신계약\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",24,"text","장기신계약");
			}		
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(30,"size",0);
				exGrd_list.deleteContentsCol(30,false);
 			}
		
		} else if ( sInsureCd == 'ISR207' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","일반성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","일반성과");
			}		
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(21,"size",0);
				//exGrd_list.setFormatColProperty(22,"size",0);
				exGrd_list.deleteContentsCol(22,false);
				exGrd_list.deleteContentsCol(21,false);
 			}
		
		} else if ( sInsureCd == 'ISR208' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",23,"text","장기성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",23,"text","장기성과");
			}		
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(23,"size",0);
				exGrd_list.deleteContentsCol(23,false);
 			}
		
		} else if ( sInsureCd == 'ISR209' ) {
			
			tResult1 = ds_head.getColumn(0,"RESULT1");

			if ( tResult1 <> '-9900'){
				exGrd_list.setCellProperty("head",29,"text","장기/연금\n계속부분성과\n(" + tResult1 + "%)");
			} else {
				exGrd_list.setCellProperty("head",29,"text","장기/연금\n계속부분성과");
			}		
			
			//2017.04.13
			//FP
			if ((fv_sAuth == "06001") ||
				(fv_sAuth == "06002") ||
				(fv_sAuth == "06003") ||
				(fv_sAuth == "06004")  )
			{
				//exGrd_list.setFormatColProperty(23,"size",0);
				exGrd_list.deleteContentsCol(23,false);
 			}
		
		}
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
 
	
//데이터 조회
function fn_DataSearch(){
	
	var sDate = div_search.cp_monthCal00.getData();  // 마감일자..
	sCdDept   = fn_ogranLastVal();		    
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value); //보험사코드
	sSawon    = comSys.transNullToEmpty(div_search.edt_FPcd.value);   //FP코드
	
	ds_input.setColumn(0, "업적년월",	sDate);	     //업적년월	
	ds_input.setColumn(0, "보험사코드", sInsureCd);  //보험사코드	
	ds_input.setColumn(0, "조직코드",	sCdDept);	 //조직(본부,지사,지점,팀)
	ds_input.setColumn(0, "사원코드",	sSawon);	 //사원코드
	ds_input.setColumn(0, "작업자",	    fv_sNoEmp);  //작업자	
	ds_input.setColumn(0, "작업자권한",	gv_orgAuthCode);  //작업자권한코드		
	
	fsp_clear();
	fsp_addSearch("pay:P_IncomePgm_S_s_TEAM", false);
	
	//connect server
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""						// args    "업적년월="+sDate+" 보험사코드="+sInsureCd+" 조직코드="+sCdDept+" 사원코드="+sSawon+" 작업자="+fv_sNoEmp
		,"fn_afterDataSearch" // 데이터셋 후처리..
		,true
	);
				
}

function fn_IsrHeadSetting(){

	var sDate = div_search.cp_monthCal00.getData();  // 업적년월	    
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	fsp_clear();
	fsp_addSearch("pay:P_IncomePgm_S_s0", false);
	
	//connect server
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_head=ds_output"	// outDs
		,"업적년월="+sDate+" 보험사코드="+sInsureCd
		,"fn_afterIsrHeadSetting" // 데이터셋 후처리..
		,true
	);

}


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

//보험사 선택시
function div_search_cbo_Insure_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{ 
	sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	//데이터셋 초기화..
	ds_list.clearData();	
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
	
	if (sInsureCd != '') 
	{
	  exGrd_list.formatid = sInsureCd;
	}
	else
	{
	  exGrd_list.formatid = 'default';
	}
}


function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(obj.value == "L"){
	ds_cdGbn.filter("STR_RELATION2 == 'L'");
	div_search.cbo_Insure.index=0;
	div_search_cbo_Insure_onitemchanged();
	}
	if(obj.value == "N"){
	ds_cdGbn.filter("STR_RELATION2 == 'N'");
	div_search.cbo_Insure.index=0;
	div_search_cbo_Insure_onitemchanged();
	}
}



/**
 * 지급예시표
 */
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	// 임시로 안되게 처리
	return;
	
	var sDate = div_search.cp_monthCal00.getData();  // 마감일자..	    
	var sInsureCd = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	
	fsp_clear();
	fsp_addSearch("pay:IncomePgm_p01", false);
	
	//connect server
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_PayRateEx=ds_output_p"	// outDs
		,"보험사코드="+sInsureCd+" 업적년월="+sDate 
		,"fn_afterPopup" // 데이터셋 후처리..
		,true
	);
}

/**
 * 지급예시표 팝업오픈
 */
function fn_afterPopup(){

	var oArgs = { pv_dataset:ds_PayRateEx
	            };  
	             
    var rtn = comSys.openPopup("Pay::IncomePgm_p01.xfdl", "IncomePgm_p01", oArgs,"resizable=true,modeless=true");	
	
}

function div_search_Radio01_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	fn_setFilter(obj.index);
}


// 조회기준 Filter Set
function fn_setFilter(idx) {

	switch(idx) {
		case 0 : // 본부별
			ds_list.filter("NO_SORT2 <= 1");
			
			//fv_Grd.setFormatColProperty(0, "size", 84);
			//fv_Grd.setFormatColProperty(1, "size", 0);
			
			break;
		
		case 1 :  // 지사별
			ds_list.filter("NO_SORT2 <= 2");
			
			break;
			
		case 2 : // 지점별 
			ds_list.filter("NO_SORT2 <= 3");			
		
			break;
			
		case 3 :  // 팀별 
			ds_list.filter("NO_SORT2 <= 4");
					
			break;
			
		default :
			ds_list.filter("");					
			break;
	}
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_list);
}
function fn_SawonSearch(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);

	if(!Base.isEmpty(rtn)) {	
		div_search.edt_FPcd.value = rtn[0];
		div_search.edt_FPnm.value = rtn[1];
		 
	}	
}

function div_search_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	div_search.edt_FPcd.value = "";
	div_search.edt_FPnm.value = "";
}

function fn_detailPopup(obj:Grid, e:GridClickEventInfo)
{
	fn_detail_Pop(ds_list);
}

/**
 * 팝업띄우기 함수
 */
function fn_detail_Pop(obj:Dataset){
	
	
	if (ds_list.getColumn(ds_list.rowposition, "Column3") == '0000000001') return;
	if (ds_list.getColumn(ds_list.rowposition, "Column3") == 'JISA') return;
	
	var dp1 = ds_list.getColumn(ds_list.rowposition, "Column1");
	var dp2 = ds_list.getColumn(ds_list.rowposition, "Column3");
	var dp3 = ds_list.getColumn(ds_list.rowposition, "Column5");
	
	//지사장, 지사총무 레벨 (04) - 본사 내역 조회 제외
	if ( gv_orgAuthCode == '04' && dp1 == dp2 && dp2 == dp3 && dp3 == dp1 )	return;
	
	
	var sPop = "";
	var oArgs = "";
	var sOption = "";
	var sInSureGbn = "";		
	
	var sDeptCd = fn_ogranLastVal(); 
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sISRCORPNM = "";
	var sISRCORPCD = "";
	var sFPNm = ds_list.getColumn(ds_list.rowposition, "Column91");
	var sFPCd = ds_list.getColumn(ds_list.rowposition, "Column90");
	
	if (ds_list.getColumn(ds_list.rowposition, "Column7") != '')
	{
		sDeptCd = ds_list.getColumn(ds_list.rowposition, "Column7");
	} else if (ds_list.getColumn(ds_list.rowposition, "Column5") != '') {
		sDeptCd = ds_list.getColumn(ds_list.rowposition, "Column5");
	} else if (ds_list.getColumn(ds_list.rowposition, "Column3") != '') {
		sDeptCd = ds_list.getColumn(ds_list.rowposition, "Column3");
	} else if (ds_list.getColumn(ds_list.rowposition, "Column1") != '') {
		sDeptCd = ds_list.getColumn(ds_list.rowposition, "Column1");
	}

	
	sInSureGbn = div_search.Radio00.value;		//L 생보 N 손보
	sISRCORPNM = div_search.cbo_Insure.text;
	sISRCORPCD = div_search.cbo_Insure.value;
		
	
	sPop = "Pay::InsureIncomeS_p01.xfdl";
	oArgs = {pv_sYYMM:sYYMM,
			 pv_sInSureGbn:sInSureGbn,
			 pv_sDeptCd:sDeptCd,
			 pv_sISRCd:sISRCORPCD,
			 pv_sISRNm:sISRCORPNM,
			 pv_sFPNm:sFPNm,
			 pv_sFPCd:sFPCd};
	sOption = "resizable=true";
		            
    comSys.openPopup(sPop, "InsureIncomeS_p01", oArgs, sOption);
   
}

function fn_btnPrint(obj:Button,  e:ClickEventInfo)
{
	//임시로 막아놓음 2018.01.10
	return;
	
	if(ds_list.rowcount == 0){
		alert("출력할 명세서가 없습니다.");
		return;
	}

	var sinsure	  = comSys.transNullToEmpty(div_search.cbo_Insure.value);
	var sCD_DEPT  = ds_list.getColumn(ds_list.rowposition,"Column5");	//점포코드
	var sCD_JISA  = ds_list.getColumn(ds_list.rowposition,"Column3");	//지사
	var sCD_JIJUM = ds_list.getColumn(ds_list.rowposition,"Column5");	//지점
	
	trace("sCD_JISA:"+sCD_JISA);
	trace("sCD_JIJUM:"+sCD_JIJUM);
	
	var sFSP = "";
	
	if(Base.isEmpty(sinsure)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	if(obj.name == 'btn_01'){
	
		var sSort = ds_list.getColumn(ds_list.rowposition,"NO_SORT2");
		if(sSort != 2){
			alert("리스트에서 소속 지사를 선택하세요.");
			return;
		}

		if(sCD_DEPT != sCD_JISA){
			
			// 지점레벨일때 처리
			//if 
			alert("해당 소속 지사 내역만 출력가능합니다.");
			return;
		}

		sFSP = "IncomePgm_S_TEAM_report";
		
	}else if(obj.name == 'btn_02'){
		var sSort = ds_list.getColumn(ds_list.rowposition,"NO_SORT2");
 
		if(sSort > 3){
			alert("리스트에서 점포를 선택하세요.");
			return;
		}
		 
		
		var sRow = ds_list.rowposition;
 
		if(Number(gv_orgAuthCode) != '00' && sRow < 2 ){
		   if(gv_orgAuthCode !='05'){
			alert("해당 소속 내역만 출력가능합니다.");
			return;
			}
		
		}

		if(Number(gv_orgAuthCode) > 2 &&  Number(gv_orgAuthCode) < 5){
			if(sCD_JISA != fv_jisaCd){
				
				alert("해당 소속 내역만 출력가능합니다.");
				return;
			
			}
		}else if(Number(gv_orgAuthCode) == 5 ){
			if(sCD_DEPT != fv_jijumCd){
			
				alert("해당 소속 지점 내역만 출력가능합니다.");
				return;
			}
		}

		if(sCD_DEPT == '0000000001' || sCD_DEPT == 'JISA'){
			sFSP = "IncomePgm_S_TEAM_report_kga";
		}else{
			sFSP = "IncomePgm_S_TEAM_report_row";
		}
	}
	
	var oArgs = {  
			  pv_Arg1:div_search.cp_monthCal00.getData(),
			  pv_Arg2:sinsure,
			  pv_Arg3:sCD_DEPT,
			  pv_Arg4:fv_AuthYN,
			  pv_Arg5:sFSP
			 };  
			 
	var rtn = comSys.openPopup("Report::Report_PayStatementPrint_p01.xfdl", "Report_PayStatementPrint_p01", oArgs,"resizable=true,modeless=true");
	
}	

function div_search_Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = exGrd_list; 
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }
}
 
