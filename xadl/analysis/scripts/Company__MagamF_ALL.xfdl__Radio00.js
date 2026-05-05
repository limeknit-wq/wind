/********************************************************************************
 * Name			: MagamF_ALL.xfdl
 * Title		: 마감관리(통합)
 * Desc			: 마감관리(통합)
 * 작성자		: 박지영
 * 작성일		: 2020.02.06
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var gv_sawon_level	= gv_orgAuthCode; //권한
var gv_EmpCode		= gv_userId; //사원코드
var gv_EmpName		= gv_userName; //사원명


var today = Base.date.getDate();
var lstMonth = Base.date.addMonth(today, -1);

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/ 
function fn_onload(obj:Form, e:LoadEventInfo) {

    gfn_loadForm(obj);

	div_search.cp_monthCal01.setData(lstMonth);
	div_search.cp_monthCal00.setData(lstMonth);
	
	//사업단조회
	fn_orgSearch();
}


/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search(obj:Button,  e:ClickEventInfo)
{
	var tabGbn = Tab00.tabindex;
	
	 switch(tabGbn) {
		case "0" :
				fnc_get_TAB1();
			break;
		case "1" :
				fnc_get_TAB2();
			break;
		case "2" :
				fnc_get_TAB3();
			break;
	}

}

/**
 * 저장 호출
 */
function fn_save() {
	var tabGbn = Tab00.tabindex;
	
    switch(tabGbn) {
		case "0" :
				fnc_TAB1_save();
			
			break;
		case "1" :
				fnc_TAB2_save();
			break;
			
		 case "2" :
			 	fnc_TAB3_save();		
			break;
	}
    
}
 

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/

//탭2 조회 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    { 
        ds_tab2_acc.rowposition = -1;
    }
}
//탭3 조회콜백
function fn_afterSearch3(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    { 
        
        ds_tab3_acc.rowposition = -1;
        
    }
}

/**
 * 탭1 저장 콜백
 */
function fn_afterSave1(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fnc_get_TAB1();
        
    }
}

/**
 * 탭2 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fnc_get_TAB2();
        
    }
}

/**
 * 탭3 저장 콜백
 */
function fn_afterSave3(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        
        fnc_get_TAB3();
        
    }
}

/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
   /**
 * 조직 조회
 */
function fn_orgSearch() {
	
	fsp_clear();
	fsp_addSearch("2.mega/account:AccElctrTaxin_orgCombo", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""	// inDs
		, "ds_Bonbu=ds_out_bonbu"				// outDs
		, "DB명="+gv_DB		// args
		, ""
		, false
	);
}

 //탭1 조회
function fnc_get_TAB1() {
            var nYYMM =  div_search.cp_monthCal01.getData();  
            
			fsp_clear();
			fsp_addSearch("2.mega/common:MagamF_tab1_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, ""	// inDs
				, "grd=ds_output"				// outDs
				, "마감년월=" + nYYMM		// args
				, ""
				, true
			);
}

//탭2 조회
function fnc_get_TAB2(){
	        var nYYMM =  div_search.cp_monthCal00.getData();  
	        var nSijaeGbn = div_search.rdo_caseGbn.value;
	        
			fsp_clear();
			fsp_addSearch("2.mega/common:MagamF_sijae_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, ""	// inDs
				, "ds_tab2_acc=ds_output1"				// outDs
				, "구분=s 시재구분="+nSijaeGbn+" 마감년월=" + nYYMM		// args
				, "fn_afterSearch2"
				, true
			);
}

//탭3 조회
function fnc_get_TAB3(){
	        var nYYMM =  div_search.cp_monthCal01.getData();  
	        
			fsp_clear();
			fsp_addSearch("2.mega/common:MagamF_sijae_s", false);
			// connect the server 
			fsp_callService(
				""
				, ""
				, ""	// inDs
				, "ds_tab3_acc=ds_output1"				// outDs
				, "구분=s 시재구분=순익 마감년월=" + nYYMM		// args
				, "fn_afterSearch3"
				, true
			);
}

//탭1저장
function fnc_TAB1_save() {

	if(comSys.showMsg("마감정보를 저장하시겠습니까?","Q")) {
		
		fsp_clear();
		fsp_addSave(
			  "company:Magam_Pay_i"	// insert
			, "company:Magam_Pay_i"	// update
			, "company:Magam_Pay_d" // delete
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
			,"ds_input=grd:U" 	// inDs
			,""	// outDs
			,"작업자="+gv_EmpCode	// args 
			,"fn_afterSave1"
			,false
		);
	}
}

//탭2저장
function fnc_TAB2_save()
{	
	var sYN=false;
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "2.mega/common:MagamF_sijae_i"	// insert
			, "2.mega/common:MagamF_sijae_i"	// update
			, "" // delete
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
			,"ds_input=ds_tab2_acc:U" 	// inDs
			,""	// outDs
			,"작업사원="+gv_EmpCode	// args 
			,"fn_afterSave"
			,false
		);
	}
}

//탭3저장
function fnc_TAB3_save()
{	
	var sYN=false;
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!comSys.isDsUpdateChk(ds_tab3_acc))
	{
		comSys.showMsg("I0010","I"); 
		return;
		}
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {	
		
		fsp_clear();
		fsp_addSave(
			  "2.mega/common:MagamF_sijae_i"	// insert
			, "2.mega/common:MagamF_sijae_i"	// update
			, "" // delete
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
			,"ds_input=ds_tab3_acc:U" 	// inDs
			,""	// outDs
			,"작업사원="+gv_EmpCode	// args 
			,"fn_afterSave3"
			,false
		);
	}
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
//탭1 행추가
function Tab00_tabpage1_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sMagamYM = div_search.cp_monthCal01.getData();
	  
	if(grd.rowcount == 0) {
	   var nRow = grd.addRow();
	   grd.setColumn(nRow,'마감년월', sMagamYM);
	}
	else { 
		var nRow = grd.rowposition; 
		grd.insertRow(nRow); 
		grd.setColumn(nRow,'마감년월', sMagamYM);
	}
	grd.rowposition = nRow;
}
//탭1 행삭제
function Tab00_tabpage1_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	grd.deleteRow(grd.rowposition);
}


//탭2 행추가
function Tab00_tabpage2_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
    var nRow;
    var sMagamYM = div_search.cp_monthCal00.getData();
    
	if(ds_tab2_acc.rowcount == 0){ 
	    nRow = ds_tab2_acc.addRow(); 
	    ds_tab2_acc.setColumn(nRow,'마감년월', sMagamYM);
	    ds_tab2_acc.setColumn(nRow,'통장시재마감', 'T');
	}
	else{	 
		nRow = ds_tab2_acc.rowposition; 
		ds_tab2_acc.insertRow(nRow); 
		ds_tab2_acc.setColumn(nRow,'마감년월', sMagamYM);
		ds_tab2_acc.setColumn(nRow,'통장시재마감', 'T');
		
		ds_tab2_acc.rowposition = nRow;
	}
}

//탭2 행삭제
function Tab00_tabpage2_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_tab2_accdeleteRow(ds_tab2_acc.rowposition);
}

//탭3 행추가
function Tab00_tabpage3_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	 // 확정년월 
    //var sMagamYM = div_search.cp_monthCal00.getData();

	if(ds_tab3_acc.rowcount == 0) {
	   var nRow = ds_tab3_acc.addRow();
	   ds_tab3_acc.setColumn(nRow,'시재구분', '순익');  
	   ds_tab3_acc.setColumn(nRow,'점포코드','0000000');
	   ds_tab3_acc.setColumn(nRow,'당기순익집계마감','T'); 
	}
	else { 
		var nRow = ds_tab3_acc.rowposition;  
		if (nRow == -1) nRow = 0;
		ds_tab3_acc.insertRow(nRow); 
		ds_tab3_acc.setColumn(nRow,'시재구분', '순익');
		ds_tab3_acc.setColumn(nRow,'점포코드','0000000'); 
		ds_tab3_acc.setColumn(nRow,'당기순익집계마감','T'); 
	}
	ds_tab3_acc.rowposition = nRow;
}

//탭3 행삭제
function Tab00_tabpage3_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_tab3_acc.deleteRow(ds_tab3_acc.rowposition);
}