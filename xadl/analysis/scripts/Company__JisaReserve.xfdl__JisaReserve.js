/********************************************************************************
 * Name			: JisaReserve.xfdl
 * Title		: 적립금 및 위험충당금 등록
 * Desc			: 적립금 및 위험충당금 등록
 * 작성자		: JM,Oh
 * 작성일		: 2016.03.29
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 4;
var fv_deptCode  = "0000000001"; // 회사전체..코드
  
// 조직변수 1~10개 생성...   
var fv_deptCode01 = "";
var fv_deptCode02 = "";
var fv_deptCode03 = "";
var fv_deptCode04 = "";
var fv_deptCode05 = "";
var fv_deptCode06 = "";
var fv_deptCode07 = "";
var fv_deptCode08 = "";
var fv_deptCode09 = "";
var fv_deptCode10 = "";

// 오늘날짜 셋팅 변수
var objDate, fv_sDate;

// Tabpage에 따라 다른 Dataset, 조회결과 Text Obj, Grid, FspName 셋팅 변수
var fv_Ds, fv_DstTxt, fv_cntTxt, fv_Grd, fv_ExGrd, fv_ExFileName, fv_FspName;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	// 오늘날짜 가져오기
	objDate = new Date();
	fv_sDate = objDate.toFormatString("%Y%m%d");

	gfn_loadForm(obj);
	
	// 조직(지점) 불러오기
	fnc_getDept();
	
	// 밸리데이션 설정
	/*Tab00.tabpage1.grd_list.valid = "지사명|required^지점명|required^접수사원코드|required^받는사원코드|required^장소|required";
	Tab00.tabpage2.grd_list.valid = "지사명|required^지점명|required^구매사원코드|required^적요|required^적립금사용액|required";
	Tab00.tabpage3.grd_list.valid = "지사명|required^지점명|required^지점장코드|required^증권번호|required^보험료공제액|required";
	Tab00.tabpage4.grd_list.valid = "항목구분|required^지사명|required^지점명|required^적요|required^공제액|required";*/
	
	// 조회 조건 날짜 셋팅
	var today = Base.date.getDate();
	var thisMonthFirstDate = Base.date.getFirstDate(today);
	
	div_search.cp_periodMonth.setData([today, today]);
	
	fv_Ds = ds_reserve;
	fv_DstTxt = "ds_reserve";
	fv_cntTxt = sta_gridListCnt;
	fv_Grd = grd_list;
	fv_ExFileName = "지사 원수사별 출금내역";
	fv_FspName = "JisaReserve";
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 * 조회 호출
 */
function fn_search() {

	//지점선택필수
	var aData = div_search.exOrg_dept.getData();
	if (!Base.isEmpty(aData[0].code)&&Base.isEmpty(aData[2].code))
       {
            alert("조회할 지점을 선택하세요");
            return;
        }

	 var sDeptCd = fn_ogranLastVal();

	ds_input.setColumn(0, "조회구분",		div_search.rdo_schGubun.value);				// 조회구분 담기
	ds_input.setColumn(0, "조회상세구분",	div_search.rdo_schGubun2.value);			// 조회상세구분 담기
	ds_input.setColumn(0, "점포코드",		sDeptCd);					// CD_DEPT 담기
	ds_input.setColumn(0, "업적시작년월",	div_search.cp_periodMonth.getData()[0]);	// FROM_DATE 담기
	ds_input.setColumn(0, "업적종료년월",	div_search.cp_periodMonth.getData()[1]);	// TO_DATE 담기
	
	fsp_clear();
	fsp_addSearch("company:" + fv_FspName + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, fv_DstTxt + "=ds_output"		// outDs
		, ""						// args
		, "fn_afterSearch"
		, true
	);
}

/**
 * 저장 호출
 */
function fn_save() {

	var schGbn = div_search.rdo_schGubun.value;

	// 일부 조회 시에는 저장 이용불가 처리
	if(schGbn == "누적조회") {
		comSys.showMsg("누적조회된 데이터는 저장할 수 없습니다.", "I");
		return;
	} else {
		if(schGbn == "조회") {
			// 저장할(변경또는 추가) 데이터가 없으면 취소
			if(!comSys.isDsUpdateChk(fv_Ds)) {
				comSys.showMsg("I0010","I");
				return;
			}
		}
	}
    
    // 밸리데이션 체크
    if(!comValid.isValid(fv_Grd)) return;
    
    
	if(schGbn == "자동계산"){
		fsp_clear();
		fsp_addMulti("company:" + fv_FspName + "_u", "", 0, "", "N");
		// 서버 호출 
		fsp_callService(
			""
			,""
			, "ds_input=" + fv_DstTxt			// inDs
			, ""								// outDs
			, "등록사원코드=" + gv_userId		// args
			, "fn_afterSave"
			, false
		);
	}else{
	
		if(!comSys.isDsUpdateChk(fv_Ds)) {
		comSys.showMsg("I0010", "I");
		return;
		}
		
		// 저장 확인 메세지
		if(comSys.showMsg("C0001","Q")) {
			fsp_clear();
			fsp_addSave(
				"company:" + fv_FspName + "_u"		// insert
				, "company:" + fv_FspName + "_u"	// update
				, "company:" + fv_FspName + "_d"	// delete
				, ""							// flag column 명
				, ""							// key sql id
				, 0								// key 증가 값
				, "" 
				, 0 
				, "N"							// 실행타입
			);
			// 서버 호출
			
			fsp_callService(
				""
				, ""
				, "ds_input=" + fv_DstTxt + ":U"	// inDs
				, ""								// outDs
				, "등록사원코드=" + gv_userId		// args
				, "fn_afterSave"
				, false
			);
		}
	}
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	
	comSys.exportExcel2(grd_list, "","Sheet1",false);   
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	var schGbn = div_search.rdo_schGubun.value;

	fv_cntTxt.text = comSys.getGridRowCntText(fv_Ds);
	
	switch(schGbn) {
		case "조회" :
			btn_01.enable = true;
			btn_02.enable = true;
			//pdp_commonBtn.btn_save.visible = true;
			break;
			
		case "누적조회" :
			btn_01.enable = false;
			btn_02.enable = false;
			//pdp_commonBtn.btn_save.visible = false;
			break;
			
		case "자동계산" :
			btn_01.enable = false;
			btn_02.enable = false;
			//pdp_commonBtn.btn_save.visible = false;
			comSys.showMsg(fv_Ds.rowcount + "건 자동계산이 완료되었습니다. 확인 후 저장버튼을 누르세요.", "I");
			break;
	}
}

function fn_afterSearchOrg(ErrorCode, ErrorMsg) {
	var nRow = ds_org.addRow();
	ds_org.setColumn(nRow,"점포코드","");
	ds_org.setColumn(nRow,"점포명","- 전체 -");
	ds_org.keystring = "S:점포명";
	//div_search.cbo_org.index = 0;
	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		div_search.rdo_schGubun.value = "조회";
		comSys.showMsg("I0004", "I");
		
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

// 그리드,점포리스트 콤보 셋팅가져오기
function fnc_getDept(){
	
	
	var today = Base.date.getDate();
	
	ds_inputOrg.setColumn(0, "점포코드", '0000000001');
	ds_inputOrg.setColumn(0, "직할여부", '');
	ds_inputOrg.setColumn(0, "지역", '');
	ds_inputOrg.setColumn(0, "주소", '');
	ds_inputOrg.setColumn(0, "기준년월",  today.substring(0,6));
   
	fsp_clear();
	fsp_addSearch("insaorg:OrgCmpPgm_Status", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_inputOrg"    // inDs
		,"ds_org=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchOrg"
		,true
		);
	
 
}


/**
 * 선택된 조직 최종값
 */
function fn_ogranLastVal() {
	var aData = div_search.exOrg_dept.getData();
	var sDeptCd = "";

	for(var i = 0; i < aData.length; i++) {
		if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
	}
   
	if(sDeptCd == "") {
		sDeptCd = "0000000001";  /// 회사전체...
	}
	
	return sDeptCd;
}

/**
 * 검색 UI 변경
 */
function fn_chgUI() {
	var schGbn, schGbn2;
	
	schGbn = div_search.rdo_schGubun.value;
	schGbn2 = div_search.rdo_schGubun2.value;

	switch(schGbn) {
		case "조회" :
			fv_Ds = ds_reserve;
			fv_DstTxt = "ds_reserve";
			fv_Grd = grd_list;
		
			grd_list2.position2 = "absolute l:33 w:90.39% t:21.48% b:24.58%";
			grd_list3.position2 = "absolute l:72 w:90.39% t:25.42% b:21.72%";
		
			grd_list.visible = true;
			grd_list2.visible = false;
			grd_list3.visible = false;
			
			div_search.sta_schGubun2.visible = false;
			div_search.rdo_schGubun2.visible = false;
			break;
			
		case "누적조회" :
			if(schGbn2 == "세로누적") {
				fv_Ds = ds_reserve;
				fv_DstTxt = "ds_reserve";
				fv_Grd = grd_list;
				
				grd_list2.visible = true;
				grd_list3.visible = false;
				
				grd_list2.position2 = "absolute l:0 w:100% t:110 b:0.72%";
			} else {
				fv_Ds = ds_reserveAccu;
				fv_DstTxt = "ds_reserveAccu";
				fv_Grd = grd_list3;
			
				grd_list2.visible = false;
				grd_list3.visible = true;
				
				grd_list3.position2 = "absolute l:0 w:100% t:110 b:0.72%";
			}
			
			grd_list.visible = false;
			
			div_search.sta_schGubun2.visible = true;
			div_search.rdo_schGubun2.visible = true;
			break;
			
		case "자동계산" :
			fv_Ds = ds_reserve;
			fv_DstTxt = "ds_reserve";
			fv_Grd = grd_list;
			
			grd_list2.position2 = "absolute l:33 w:90.39% t:21.48% b:24.58%";
			grd_list3.position2 = "absolute l:72 w:90.39% t:25.42% b:21.72%";
		
			grd_list.visible = true;
			grd_list2.visible = false;
			grd_list3.visible = false;
			
			div_search.sta_schGubun2.visible = false;
			div_search.rdo_schGubun2.visible = false;
			break;
	}
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo) {
	// 기본값 셋팅
	var nRow = fv_Ds.addRow();
	
	fv_Ds.setColumn(nRow, "업적년월",		fv_sDate);
	fv_Ds.setColumn(nRow, "지급차수",		1);
	fv_Ds.setColumn(nRow, "출금일자",		fv_sDate);
	fv_Ds.setColumn(nRow, "총수수료",		0);
	fv_Ds.setColumn(nRow, "위험충당율",	0.0);
	fv_Ds.setColumn(nRow, "위험충당율2",	0.0);
	fv_Ds.setColumn(nRow, "적립금합계",	0);
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {
	if(fv_Ds.rowcount == 0) return;
	fv_Ds.enableevent = false;
	fv_Ds.deleteRow(fv_Ds.rowposition);
	fv_Ds.enableevent = true;
}

/**
 * 검색 구분이 변경됐을 때
 */
function div_search_rdo_schGubun_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_chgUI();
	fv_Ds.deleteAll();
	fv_Ds.clearData();
}

/**
 * 검색 상세 구분이 변경됐을 때
 */
function div_search_rdo_schGubun2_onitemchanged(obj:Radio, e:ItemChangeEventInfo) {
	fn_chgUI();
	fv_Ds.deleteAll();
	fv_Ds.clearData();
}

//Excel2
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var GridNam = grd_list;
	
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel3(GridNam, "","Sheet1",false);   
    }

}
