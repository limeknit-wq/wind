/********************************************************************************
 * Name			: CloseMasterPgm_insaClose.xfdl
 * Title		: 마감관리 - 인사마감
 * Desc			: 마감관리 - 인사마감
 * 작성자		: S.H.J
 * 작성일		: 2016.11.07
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

// 날짜 변수 셋팅
	today			= Base.date.getDate();	 
	payDay          = today.substring(0,6)+'27';
	bToday			= Base.date.addMonth(today, -1);								// 1개월 전
	//aToday			= Base.date.addMonth(today, 1);									// 1개월 후
	//firstDate		= Base.date.getFirstDate(today);								// 오늘날짜의 첫째날
	
	//bFirstDate		= Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	 bLastYear	= bToday.substring(0, 6); // + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	 							// 2개월 전 
    
	
	
	gfn_loadForm(obj);
	div_search_p9.cp_yearCal00.setData(bLastYear);							// 업적년월 값 초기 설정
	 
	//공통코드 설정
	/*var param = [
			{code:"SY54", dsName:"ds_SY54",  selecttype:"A" ,targetObj:div_search_p9.cbo_gbn}  
			,{code:"SY54", dsName:"ds_SY54_1",targetObj:exGrid00 ,bindcolumn:"GBN",edit:false}  
			,{code:"IS26", dsName:"ds_IS26" ,targetObj:exGrid00 ,bindcolumn:"YN_CLOSE"}
		];
	*/	
	//공통코드 가져오기
	//gfn_comCode(param);
	
	//div_search_p9.cp_monthCal00.setData(gv_LastMonth); // 전월셋팅..
	
	fn_afterOnload();
	 
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
  fn_dataSearch("S");
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	fn_dataSearch("S");
}

function fn_dataSearch(sMod){

	var	sDate  = div_search_p9.cp_yearCal00.getData(); //업적년 
	//var	sGbn = comSys.transNullToEmpty(div_search_p9.cbo_gbn.value); //구분
	
	switch(sMod){
		case "PM":
			sDate_s = sDate_s-1;
			break;
	}
	 
	ds_input_IC.setColumn(0,"구분","s");
	ds_input_IC.setColumn(0,"조회년도",sDate);
	 
	                      
	fsp_clear();
	fsp_addSearch("company:CloseMasterPgm_all", false);
	// connect the server 
	
	fsp_callService(
		""
		,""
		,"ds_input_CMP=ds_input_IC"	// inDs
		,"ds_closeAll=ds_output_CMP"	// outDs
		,""  // args 
		,""
		,true
		,false
		,false
		,sMod
		);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_closeAll))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}	
    
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "company:CloseMasterPgm_all_iu"	// insert
			, "company:CloseMasterPgm_all_iu"	// update
			, "company:CloseMasterPgm_all_d" // delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 //프로시저는 N:normal
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input_CMP=ds_closeAll:U" 	// inDs
			,""	// outDs
			,"구분=i 조회년월="	// args 
			,"fn_afterSave"
			,false
		);
	}
}
 
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	 
		
	//if(ds_list.rowcount == 0) return;
	
	//if(!comValid.isValid(div_detail)) return;
	
	var nRow = 0; //ds_closeAll.rowposition-1;
	//var noLevel = ds_closeAll.getColumn(ds_closeAll.rowposition,"NO_LEVEL");
	ds_closeAll.insertRow(nRow);
	ds_closeAll.setColumn(nRow,"업적년월",bLastYear);
	ds_closeAll.setColumn(nRow,"조직마감",'N');
	ds_closeAll.setColumn(nRow,"인사마감",'N');
	ds_closeAll.setColumn(nRow,"수수료마감",'N'); 
	
	ds_closeAll.rowposition = nRow;
	
	
 
} 

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_closeAll.enableevent = false;
	ds_closeAll.deleteRow(ds_closeAll.rowposition);
	ds_closeAll.enableevent = true;

}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{	
	if(TrId == "S"){
		//if(ds_insaClose.rowcount == 0){
		//	alert("조회된 데이터가 없습니다.\n\n전월 데이터를 불러옵니다.");
		//	fn_dataSearch("PM");
		//}else{
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_closeAll);
			ds_closeAll.rowposition=-1;
		//}
	}
	else{
		 
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_close_list);
		ds_closeAll.rowposition=-1;
		ds_close_list.rowposition=-1;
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


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 
 
 
function ds_closeAll_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	
	var mgID 	= obj.getColumn(obj.rowposition,"마감아이디");	
	var sYYMM 		= obj.getColumn(obj.rowposition,"업적년월");						// 업적년월
	
	ds_input.setColumn(0, "구분",		    "s"); //s:조회
	ds_input.setColumn(0, "마감아이디",		mgID); 
	ds_input.setColumn(0, "업적년월",		sYYMM); 
    
	fsp_clear();
	fsp_addSearch("10.metlife/company:CloseMaster_dtl", false);
	// connect the server
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_close_list=ds_output" 
		, ""							// args 
		, "fn_afterSearch2"
		, true
	);
}

function fn_afterSearch2(ErrorCode, ErrorMsg) {	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_close_list);
	ds_close_list.rowposition=-1;
	
}

function Grid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	 var tooltip = obj.getCellProperty("body",e.col,"tooltiptext");
	 
	 if(tooltip == "마감처리"){ 
        
        var mgbn = ds_close_list.getColumn(ds_close_list.rowposition,"마감여부버튼");
        if (mgbn == "text") return;
        
        
        if(comSys.showMsg(" 해당 항목의 마감처리 작업을 진행하시겠습니까?","Q")){ 
         
         
            var sID 	= ds_close_list.getColumn(ds_close_list.rowposition, "항목아이디");
            var mgID 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감아이디");
            var YYMM 	= ds_close_list.getColumn(ds_close_list.rowposition, "업적년월");
            var mgCode 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감항목");
	         
	
			ds_input2.setColumn(0, "구분",		    "i"); // 마감처리...
			ds_input2.setColumn(0, "항목아이디",		sID); 
			ds_input2.setColumn(0, "마감아이디",		mgID); 
			ds_input2.setColumn(0, "업적년월",		YYMM); 
			ds_input2.setColumn(0, "마감항목",		mgCode); 
			 
				fsp_clear();
				fsp_addSave(
					  "10.metlife/company:CloseMaster_dtl_iu"	// insert
					, "10.metlife/company:CloseMaster_dtl_iu"	// update
					, "10.metlife/company:CloseMaster_dtl_iu" // delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입 //프로시저는 N:normal
				);
				// 서버 호출 
				
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_input2:U" 	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			 
        } // end of showMsg
	} // End of if 마감처리	
	
	
	
	if(tooltip == "마감해제"){ 
	
	
	var mgbn = ds_close_list.getColumn(ds_close_list.rowposition,"마감해제버튼");
        if (mgbn == "text") return;
    
    var mgbn2 = ds_close_list.getColumn(ds_close_list.rowposition,"마감해제");
	var hgbn = ''
	
	//alert(mgbn);
      
        if(comSys.showMsg(" 해당 항목의 마감해제 관련 작업을 진행하시겠습니까?","Q")){ 
         
         
            var sID 	= ds_close_list.getColumn(ds_close_list.rowposition, "항목아이디");
            var mgID 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감아이디");
            var YYMM 	= ds_close_list.getColumn(ds_close_list.rowposition, "업적년월");
            var mgCode 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감항목");
	         
	        if (mgbn2 == "해제") // 해제이면, 마감을 풀겠다는 의미,  마감이면 => 원래 마감으로 돌리겠다는 의미.
	            hgbn = 'Z';
	        else 
	            hgbn = 'N';  // 다시 마감집계할수 있게...
	           
	           
			ds_input2.setColumn(0, "구분",		    "m"); // 마감처리...
			ds_input2.setColumn(0, "항목아이디",		sID); 
			ds_input2.setColumn(0, "마감아이디",		mgID); 
			ds_input2.setColumn(0, "업적년월",		YYMM); 
			ds_input2.setColumn(0, "마감항목",		mgCode); 
			ds_input2.setColumn(0, "해지구분",		hgbn); 
			 
				fsp_clear();
				fsp_addSave(
					  "10.metlife/company:CloseMaster_dtl_iu"	// insert
					, "10.metlife/company:CloseMaster_dtl_iu"	// update
					, "10.metlife/company:CloseMaster_dtl_iu" // delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입 //프로시저는 N:normal
				);
				// 서버 호출 
				
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_input2:U" 	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			 
        } // end of showMsg
        
	} // End of if 마감해제	
	
	
	if(tooltip == "인터페이스"){ 
	
	
	//var mgbn = ds_close_list.getColumn(ds_close_list.rowposition,"마감해제버튼");
     //   if (mgbn == "text") return;
    
    //var mgbn2 = ds_close_list.getColumn(ds_close_list.rowposition,"마감해제");
	//var hgbn = ''
	
	//alert(mgbn);
      
        if(comSys.showMsg(" 인터페이스 이관 작업을 진행하시겠습니까?","Q")){ 
         
         
            var sID 	= ds_close_list.getColumn(ds_close_list.rowposition, "항목아이디");
            var mgID 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감아이디");
            var YYMM 	= ds_close_list.getColumn(ds_close_list.rowposition, "업적년월");
            var mgCode 	= ds_close_list.getColumn(ds_close_list.rowposition, "마감항목");  
	           
			ds_input2.setColumn(0, "구분",		    "k"); // 인터페이스 이관처리...
			ds_input2.setColumn(0, "항목아이디",		sID); 
			ds_input2.setColumn(0, "마감아이디",		mgID); 
			ds_input2.setColumn(0, "업적년월",		YYMM); 
			ds_input2.setColumn(0, "마감항목",		mgCode);  
			 
				fsp_clear();
				fsp_addSave(
					  "10.metlife/company:CloseMaster_dtl_iu"	// insert
					, "10.metlife/company:CloseMaster_dtl_iu"	// update
					, "10.metlife/company:CloseMaster_dtl_iu" // delete
					, ""	// flag column 명
					, ""	// key sql id
					, 0	// key 증가 값
					, "" 
					, 0 
					, "N"	// 실행타입 //프로시저는 N:normal
				);
				// 서버 호출 
				
				
				fsp_callService(
					""
					,""
					,"ds_input=ds_input2:U" 	// inDs
					,""	// outDs
					,""	// args 
					,"fn_afterSave"
					,false
				);
			 
        } // end of showMsg
        
	} // End of if 마감해제	
	
}
/*
 if(ErrorCode < -1 )
    {
        comSys.showMsg("E0002","E",["저장"]);   
        reloadAfterSave = false;
        reloadPerson();
        trace("MST ErrorMsg="+ErrorMsg+" reloadAfterSave="+reloadAfterSave);
        return false;
    }
    else
    {
        comSys.showMsg("I0004","I");
        //fn_search();
    }'
  */  
// 저장 콜백
function fn_afterSave(ErrorCode, ErrorMsg) {

   // alert(ErrorCode);
    if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["마감처리"]);
	} else {
		comSys.showMsg("I0004","I",["마감처리"]);
		fn_search();
    }
}


