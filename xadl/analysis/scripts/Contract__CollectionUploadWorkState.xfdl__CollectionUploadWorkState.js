/********************************************************************************
 * Name			: CollectionUploadWorkState.xfdl
 * Title		: 수금업로드 작업상태
 * Desc			: 수금업로드 작업상태
 * 작성자		: S.H.J
 * 작성일		: 2016.12.26
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_View = true;
 var fv_orgAuthCode = gv_orgAuthCode;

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
			 {code:"IS01", dsName:"ds_IS01",targetObj:Div00.exGrid00,bindcolumn:"보험사코드", edit:"false"}
			 ,{code:"IS1015", dsName:"ds_IS1015",targetObj:Div00.exGrid00,bindcolumn:"작업일자_10", edit:"false"}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	    // 날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	
	//trace(today.substring(6, 8));
	if(today.substring(6, 8) <= '10'){
		div_search.cp_monthCal00.setData(gv_LastMonth);
	}
	//div_search.cp_monthCal00.setData(bToday);
	
	//div_search.cp_monthCal00.setData(gv_LastMonth); // 전월셋팅..
	 
	fn_search();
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
	cp_webEditor00.setViewMode(true);
	
	if(btn_01.text == "취소"){
		alert("취소 또는 저장 후 조회하세요");
		return;
	}

	var sYYMM 	= div_search.cp_monthCal00.getData();

		fsp_clear();
		fsp_addSearch("contract:CollectionUploadWorkState_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_note=ds_output_1 ds_list=ds_output_2"	// outDs
			,"업적년월="+sYYMM// args 
			,"fn_afterSearch"
			,true
			);

}

//저장처리
function fn_save()
{
	                                  
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
	
	  //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    { 
			fsp_clear();
			fsp_addSave( 
				"contract:CollectionUploadWorkState_i"	// insert
				, "contract:CollectionUploadWorkState_u"	// update
				, "contract:CollectionUploadWorkState_d"	// delete
				, ""	// flag column 명
				, ""	// key sql id
				, 0	// key 증가 값
				, "" 
				, 0 
				, "N"	// 실행타입
			);

			// 서버 호출 
			this.fsp_callService(
				""
				,""
				,"ds_input=ds_list:U"	// inDs
				,""	// outDs
				,""//args 
				,"fn_afterSave"
				,false
			);
		}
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
      comSys.exportExcel2(Div00.exGrid00, "","Sheet1",false);   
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
	btn_01.text = "편집";
	
	if(ds_list.rowcount == 0 && fv_orgAuthCode == '00' ){
		if(comSys.showMsg("조회된 자료가 없습니다. 전월 자료로 생성됩니다.\n\n※데이터 생성 안될 시 전월 데이터 먼저 생성하세요.","Q")){
			fn_batch();
		}
		
	}
	
	if(ds_note.rowcount != 0){
		cp_webEditor00.fn_init();
		setTimer(1,200);	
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
		btn_01.text = "편집";
		fn_search();
    }
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_batch(){
	
	var sYYMM 	= div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0,"MOD","B");
	ds_input.setColumn(0,"업적년월",sYYMM);
	
	fsp_clear();
	fsp_addMulti("contract:CollectionUploadWorkState_note_Batch", "", 0, "", "N");

	// 서버 호출 
	this.fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,false
	);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function fn_detailSearch(){
	
	//cp_webEditor00.setViewMode(true);
	cp_webEditor00.setData(ds_note.getColumn(0,"내용"));
}

function CollectionUploadWorkState_ontimer(obj:Form, e:TimerEventInfo)
{
	if( e.timerid == 1 ){
	
		fn_detailSearch();
		killTimer(1);
	}else if(e.timerid == 2){
		cp_webEditor00.setData(ds_note.getColumn(0,"내용"));
		
		if(btn_01.text == "편집"){
			btn_01.text = "취소";
		}else{
			btn_01.text = "편집";
		}
		killTimer(2);
	}
}

function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.addRow();
	var sData = div_search.cp_monthCal00.getData();
	ds_list.setColumn(nRow,"업적년월",sData);
	
}

function btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false; 
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true; 
}

/**
* 편집
**/
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{
	if(btn_01.text == "편집"){
			cp_webEditor00.setViewMode(false);
	}else{
		cp_webEditor00.setViewMode(true);
		cp_webEditor00.fn_init();
		
		ds_note.enableevent = false;
		ds_note.reset();
		ds_note.enableevent = true;
	}
	setTimer(2,400);
}

// 유의사항 저장
function fn_noteSave(obj:Button,  e:ClickEventInfo)
{
	if(btn_01.text == "편집"){
		alert("편집을 누른 뒤 수정 후 저장하세요.");
		return;
	}
	
	if(comSys.showMsg("C0001","Q"))
	{ 
		var sContent_bf = cp_webEditor00.getData();
		var sContent_af = sContent_bf.replace("<P></P>","");
		
		if(ds_note.rowcount == 0){
			var nRow = ds_note.addRow();
			var sData = div_search.cp_monthCal00.getData();
			ds_note.setColumn(nRow,"업적년월",sData);
			ds_note.setColumn(0,"내용",sContent_af);
		}else{
			ds_note.setColumn(0,"내용",sContent_af);
		}

		fsp_clear();
		fsp_addMulti("contract:CollectionUploadWorkState_note_Batch", "", 0, "", "N");
		
		// 서버 호출 
		this.fsp_callService(
			""
			,""
			,"ds_input=ds_note:U"	// inDs
			,""	// outDs
			,"MOD=N"// args 
			,"fn_afterSave"
			,false
		);
	}
}
