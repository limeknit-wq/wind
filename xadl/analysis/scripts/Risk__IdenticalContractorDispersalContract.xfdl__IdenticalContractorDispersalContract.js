// /********************************************************************************
//  * Name			: IdenticalContractorDispersalContract.xfdl
//  * Title			: 동일계약자분산계약
//  * Desc			: 동일계약자분산계약
//  * 작성자		: 박지영
//  * 작성일		: 2020.03.09
//  * 변경사항		:  
//	
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 3;
var fv_deptCode  = gv_DeptCode; // 회사전체..코드
var fv_oac = gv_orgAuthCode;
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
			{code:"RM200", dsName:"ds_RM200", 	selecttype:"A", targetObj:div_search.cbo_YN03}	// 진행상태
			,{code:"RM200", dsName:"ds_RM200_1",targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"진행상태"}
			,{code:"IS01", 	dsName:"ds_IS01",	targetObj:exGrid02, bindcolumn:"보험사", edit: false}
			,{code:"IS01", 	dsName:"ds_IS02",	targetObj:exGrid01, bindcolumn:"보험사", edit: false}
		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	ds_RM200.insertRow(0);
	ds_RM200.setColumn(0,"NM_CODE",'- 본사승인제외 -');
	ds_RM200.setColumn(0,"CD_CODE",'99');
	div_search.cbo_YN03.index = 0;
	
	 //공통코드 설정
	var param_STR_RELATION = [
		{code:"IS01",dsName:"ds_insure",selecttype:"A",targetObj:div_search.cbo_insure, STR_RELATION:"STR_RELATION3"}	// 원수사..생손보포함해서..
	];
	// 공통코드 가져오기.
    gfn_comCode_STR_RELATION(param_STR_RELATION);
	
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel; //콤보갯수변경

	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	var bToday = Base.date.addMonth(today, -1);
	
	div_search.cp_monthCal00.setData(bToday);
	
	if (gv_orgAuthCode == "04" ||gv_orgAuthCode == "02"){ //지점,본부
		ds_RM200_1.filter("CD_CODE == '01' || CD_CODE == '02'"); //지점처리, 사업단처리
 	} else if (gv_orgAuthCode == "01"){ //사업단
		ds_RM200_1.filter("CD_CODE <> '04'"); //본사 승인빼고 모두
 	}
	
	fn_genDate();
	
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
	var TabGbn = Tab00.tabindex;
	
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
		if (sCd_Dept == "") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	var sDateS	= div_search.cp_monthCal00.getData();
	var sawonCD	= comSys.transNullToEmpty(div_search.edt_SawonCd.value); //사원코드
	var state	= comSys.transNullToEmpty(div_search.cbo_YN03.value); //진행상태
	var sExplanatory = comSys.transNullToEmpty(div_search.cbo_YN02.value); //사유등록
	var sInsaResOK	 = comSys.transNullToEmpty(div_search.cbo_YN00.value); //인사유의자
	var sContract 	 = comSys.transNullToEmpty(div_search.cbo_YN01.value); //관심계약
	var sContractor	 = comSys.transNullToEmpty(div_search.edt_gbn.value); //계약자
	
	ds_input.setColumn(0, "점포코드", sCd_Dept);
	ds_input.setColumn(0, "시작일자", sDateS);
	ds_input.setColumn(0, "사원코드", sawonCD);
	ds_input.setColumn(0, "진행상태", state);
	ds_input.setColumn(0, "사유등록", sExplanatory);
	ds_input.setColumn(0, "인사유의자", sInsaResOK);
	ds_input.setColumn(0, "관심계약", sContract);
	ds_input.setColumn(0, "계약자", sContractor);
	
	fsp_clear();
	fsp_addSearch("risk:DispersalContract_s1", false);
			
	// connect the server  Tab1
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list_00=ds_output"	// outDs
		,"구분=A" //사원기준	// args 
		,"fn_afterSearch"
		,true
	);
	
	// connect the server  Tab2
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list_01=ds_output"	// outDs
		,"구분=B"//계약자기준	// args 
		,"fn_afterSearch"
		,true
	);	
}

/**
 * 저장 호출
 */
function fn_save()
{	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list_00)){
        comSys.showMsg("I0010","I");
        return;
    }
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			  ""	// insert
			, "risk:DispersalContract_u"	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입
		);
		// 서버 호출 
		
		
		fsp_callService(
			""
			,""
			,"ds_input=ds_list_00:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

function fn_save_approval(gbn) {

	// 저장 확인 메세지
	fsp_clear();
	fsp_addSave(
		"risk:DispersalContract_a"	 // insert
		, "risk:DispersalContract_a" // update
		, "" // delete 
		, ""	// flag column 명
		, ""	// key sql id
		, 0	// key 증가 값
		, "" 
		, 0 
		, "N"	// 실행타입
	);
	// 서버 호출
	
	fsp_callService(
		""
		,""
		,"ds_input=ds_list_copy:A"	// inDs
		,""	// outDs
		,"승인구분="+gbn	// args 
		,"fn_afterSave2"
		,false
	);
}


/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.ExportMultSheet("동일계약자분산계약", "exGrid00::사원기준집계::사원기준집계,Tab00.tabpage2.exGrid00::계약자기준집계::계약자기준집계"); //Sheet1 여러개일 때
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
	Tab00.tabpage1.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_list_00); //사원
	Tab00.tabpage2.sta_gridListCnt.text = comSys.getGridRowCntText(ds_list_01); //계약
}

function fn_afterGenDate(ErrorCode,ErrorMsg)
{
	var lastMonth = ds_genDate.getColumn(0,"최종추출년월");
	div_search.cp_monthCal00.setData(lastMonth);
}


function fn_afterSearch_det(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt01.text = comSys.getGridRowCntText(ds_list_02); //상세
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

function fn_afterSave2(ErrorCode, ErrorMsg) 
{
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        ds_list_copy.clearData();
        fn_search();
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal(){
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
   }
   
   if(sDeptCd ==''){
      sDeptCd = gv_DeptCode;  /// 회사전체...
   }
   return sDeptCd;
}

/**
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		if(!Base.isEmpty(rtn)) {
			div_search.edt_SawonCd.value = rtn[0];
			div_search.edt_SawonNm.value = rtn[1];
		} else {
			div_search.edt_SawonCd.value = "";
			div_search.edt_SawonNm.value = "";
		}   
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "사업단"	, rtn[46]);
			nDataset.setColumn(nRow, "지점"		, rtn[10]);
			nDataset.setColumn(nRow, "입사일"	, rtn[19]);
			nDataset.setColumn(nRow, "퇴사일"	, rtn[20]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

//(클릭시)상세 조회
function fn_searchDetail() {
	var TabGbn = Tab00.tabindex;		
	var nDate = div_search.cp_monthCal00.getData();
	
	switch(TabGbn) {
		case "0" : 
			var nRow = ds_list_00.rowposition;
			var jijum = ds_list_00.getColumn(nRow, "지점"); //지점코드
			var code = ds_list_00.getColumn(nRow, "사원코드");
			fsp_clear();
			fsp_addSearch("risk:DispersalContract_s_det", false);
			
			// connect the server  
			fsp_callService(
				""
				,""
				,""	// inDs
				,"ds_list_02=ds_output"	// outDs
				," 구분=A"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum
				  +" 사원="+code // args 
				,"fn_afterSearch_det"
				,true
			);
	 	break;
		case "1" : 
			var nRow = ds_list_01.rowposition;
			var jijum = ds_list_01.getColumn(nRow, "지점"); //지점코드
			var name = ds_list_01.getColumn(nRow, "계약자");
			fsp_clear();
			fsp_addSearch("risk:DispersalContract_s_det", false);
			
			// connect the server  
			fsp_callService(
				""
				,""
				,""	// inDs
				,"ds_list_02=ds_output"	// outDs
				," 구분=B"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum
				  +" 사원="+name // args 
				,"fn_afterSearch_det"
				,true
			);
		break;	
	}
	
}

//최종추출년월 가져오기
function fn_genDate(){
	fsp_clear();
	fsp_addSearch("risk:DispersalContract_list_s", false); 
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_genDate=ds_output"	// outDs
		, ""
		, "fn_afterGenDate"
		, true
	);
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
// 사원 찾기
function div_search_btn_FPsc_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_reset_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


/**
 * 그리드내 사번찾기 버튼클릭시 
 */
function exGrid02_oncellclick(obj:Grid, e:GridClickEventInfo){

	var tooltip	= obj.getCellProperty("body",e.col,"tooltiptext");
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원찾기") {
		fn_schSawon("G", ds_list_02, "", "");
	}

}


/**
* 최종생성년월
**/ 
function ds_genDate_onvaluechanged(obj:Dataset,  e:DSColChangeEventInfo)
{	
	var YYMM = ds_genDate.getColumn(0,"최종추출년월");
	var YY = YYMM.substring(0,4);
	var MM = YYMM.substring(4,6);
	
	div_search.sta_FP03.text = "최종추출년월 : "+YY+"년 "+MM+"월";
}

//사원기준 상세
function Tab00_tabpage1_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//fn_searchDetail();
}
function ds_list_01_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	fn_searchDetail();
}

//계약기준 상세
function Tab00_tabpage2_exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	fn_searchDetail();
}

function ds_list_00_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	//fn_searchDetail();
}


//조회조건 사원명 엔터시 사원검색
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
		if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip    = obj.tooltiptext;
  
	if (ckeycode == 13) {
		gfn_getListPopEmp({
		jumpoCode:sCd_Dept // 점포코드
		,empName:e.fromreferenceobject.text // 사원명(선택입력)
		,empCode:"" // 사원코드(선택입력)
		,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
		,formObj:this // 팝업이 생성될 Form
		// ,width: 300 // 팝업크기 - 가로(선택입력)
		// ,height: 200 // 팝업크기 - 세로(선택입력)
		,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
			if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
				div_search.edt_SawonCd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
				div_search.edt_SawonNm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
			}
			return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
		}
		});
	}
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	if (ds_list_00.rowcount == 0){
        comSys.showMsg("조회된 데이터가 없습니다.","E",["오류"]);
        return false;
    }
    
    var choice_count = 0;
    for(var i = 0; i < ds_list_00.getRowCount(); i++){
		if(ds_list_00.getColumn(i,"CHK") == "1"){	
			choice_count++;
		}
    }
    if(choice_count == 0){
		comSys.showMsg("처리상태를 반영할 데이터를 선택하십시오.","E",["오류"]);
		return false;
    }
      
	if(obj.name == 'btn_02')	//사업단 승인
	{
		for(var i=0; i<ds_list_00.getRowCount(); i++) {
			if(ds_list_00.getColumn(i,"CHK") == "1"){
				if(ds_list_00.getColumn(i, "진행상태") != '02'){ //02 = 사업단처리
					comSys.showMsg("진행상태가 사업단 처리가 아닙니다.","E",["오류"]);
					return false;
				}
				
				if(comSys.transNullToEmpty(ds_list_00.getColumn(i, "사유등록")) == "" && gv_orgAuthCode =="01"){ //02 = 사업단처리
					comSys.showMsg("관리자 의견을 입력하십시오.","I");
					return false;
				}
			}
		}
		var ApprGbn = '01' // 승인구분 : 사업단
		
	} else {	//본사승인
	
		for(var i=0; i<ds_list_00.getRowCount(); i++) {
			if(ds_list_00.getColumn(i,"CHK") == "1"){
				if(ds_list_00.getColumn(i, "진행상태") != '03'){ //03 = 본사검토
					comSys.showMsg("진행상태가 본사검토가 아닙니다.","E",["오류"]);
					return false;
				}
			}
		}
		
		var ApprGbn = '02' // 승인구분 : 본사
	}
	

    for(var i=0; i<ds_list_00.getRowCount(); i++) {
		if(ds_list_00.getColumn(i,"CHK") == "1"){
			var cRow = ds_list_copy.addRow();
			ds_list_copy.copyRow(cRow, ds_list_00,i);
		}
	}
    
	
	if(comSys.showMsg(choice_count+"건을 승인하시겠습니까?","Q")){
		fn_save_approval(ApprGbn);
	}
}



//추출버튼
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sDate = div_search.cp_monthCal00.getData(); //기준년월
	var YY = sDate.substring(0,4);
	var MM = sDate.substring(4,6);
	
	if(comSys.showMsg("기준년월 : "+YY+"년 "+MM+"월로 동일계약자자료를 추출하시겠습니까?"
						 +"\n\n※주의 : 확인 선택 시 "+YY+"년 "+MM+"월을 기준으로 데이터 삭제 후 재생성됩니다.", "Q")){
		
		ds_input.clearData();
		
		var nRow = ds_input.addRow();
		ds_input.setColumn(nRow, "기준년월", sDate);
	  
		fsp_clear();
		fsp_addSearch("risk:DispersalContract_M", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,"ds_input=ds_input"    // inDs
			,"ds_list=ds_output"	// outDs
			,""	// args 
			,"fn_afterSearch2"
			,true
		); 		 
	}
}

//계약자자료  추출 콜백
function fn_afterSearch2(ErrorCode, ErrorMsg) 
{
   if(ErrorCode <> 0 ){
        comSys.showMsg("E0002","E",["생성"]); 
   } else {
		comSys.showMsg("동일계약자 자료가 생성되었습니다.", "A");
		fn_genDate();
        fn_search();  
   } 
}

/**
* 조회조건 보험사구분 설정
*/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if (obj.value == "L") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'L'");	//생보만 필터
		div_search.cbo_insure.value = "ISR100";		//생보라디오 선택시 "생보전체"
		
	} else if (obj.value == "N") {
		
		div_search.cbo_insure.enable = true;		//보험사명 콤보 활성화
		ds_insure.filter("STR_RELATION2 == 'N'");	//생보만 필터
		div_search.cbo_insure.value = "ISR200";		//생보라디오 선택시 "생보전체"
		
	} else {
		div_search.cbo_insure.enable = false;	//보험사명 콤보 비활성화
		ds_insure.filter("");					//필터제거
		div_search.cbo_insure.value = "";		//공백설정 "전체"
 	}
}

function btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg("계약상세 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		comSys.exportExcel2(exGrid02, "","계약상세",false);   
	}
}

function Tab00_tabpage1_exGrid00_ontextchange(obj:Grid, e:GridEditTextChangeEventInfo)
{
	var index01 = obj.getBindCellIndex("body","사유등록");

	if(index01 == e.col){ //사유등록 시 진행상태: 사업단처리(02)
		ds_list_00.setColumn(ds_list_00.rowposition,"진행상태","02"); 
	}

}

function btn_10_onclick(obj:Button,  e:ClickEventInfo)
{


	        var nDate = div_search.cp_monthCal00.getData(); //기준년월 
	        var nRow = ds_list_00.rowposition;
			var jijum = ds_list_00.getColumn(nRow, "지점"); //지점코드 
			
			fsp_clear();
			fsp_addSearch("risk:DispersalContract_s_all", false);
	
	if(comSys.showMsg("지점 전체 계약상세 엑셀Export 작업을 진행하시겠습니까?","Q")){ 		
			// connect the server  
			fsp_callService(
				""
				,""
				,""	// inDs
				,"ds_list_03=ds_output"	// outDs
				," 구분=A"
				  +" 기준년월="+nDate
				  +" 수금지점="+jijum 
				,"fnc_getExcel"
				,true
			);
	 }
	
	
}
function fnc_getExcel(){

 		comSys.exportExcel2(exGrid01, "","지점계약상세",false);   
	 
	
}

function ds_list_00_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_searchDetail();
}
