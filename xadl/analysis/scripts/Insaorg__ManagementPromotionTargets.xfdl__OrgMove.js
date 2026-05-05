/********************************************************************************
 * Name			: ManagementPromotionTargets.xfdl
 * Title		: 승진대상자관리
 * Desc			: 
 * 작성자		: 김정기
 * 작성일		: 2019-03-05
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 3;
 var fv_deptCode  = '0000000001'; // 회사전체..코드
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bDetailUpdate = false;
    
 var gv_IsGridCheckAll = 0; // 그리드 전체 체크
 
 // 날짜 변수 설정
 var today, firstDate;
 var bToday, bFirstDate, bLastDate;
 var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//특정사용자만 화면 사용 가능함
	if ((gv_userId != '000365' && gv_userId != 'ADMIN')){
		comSys.showMsg("이 화면은 특정사용자만 사용가능합니다.","I");
		parent.close();
		return;
	}
	
	//공통코드 설정
	var param = [
	        {code:"SY04", 	dsName:"ds_SY04",  selecttype:"A",targetObj:div_search.Combo00} // 직군
	        ,{code:"HU202", dsName:"HU202", selecttype:"A", notCd:["001","002","003","004"], targetObj:div_search.Combo01, edit:false} //재직구분
	        ,{code:"SY05", dsName:"SY05", selecttype:"A", targetObj:div_search.Combo04, edit:false} //형태
	        ,{code:"SY04", 	dsName:"ds_SY04_2",  targetObj:exGrid00,bindcolumn:"직군코드",edit:false} // 직군
	        ,{code:"SY05", 	dsName:"ds_SY05_2",  targetObj:exGrid00,bindcolumn:"형태",edit:false} // 형태
	        //,{code:"SY02", dsName:"ds_SY02", selecttype:"A", targetObj:div_search.Combo02}
	        ,{code:"IS10", dsName:"ds_IS10_3", selecttype:"A", inCd:["A12","A14","A15","A17","A18"], targetObj:div_search.Combo02}
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"최초직책코드",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"최초승진구분",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드1",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드2",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드3",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드4",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드5",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"승진구분1",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"승진구분2",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"승진구분3",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"승진구분4",edit:false} // 직급..
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"승진구분5",edit:false} // 직급..
		];
		 
	//공통코드 가져오기
 	gfn_comCode(param);
 	
	// 조회 조건 날짜 셋팅
	var objDate = new Date();
	var NowYear = objDate.getYear(); //올해
	var lastYear = NowYear-1//작년
	var nextYear = NowYear+1//후년	
	var today = Base.date.getDate(); // 오늘
	var typeChange1 = String(lastYear+"0101");
	var typeChange2 = String(lastYear);
	
	div_search.cp_periodMonthCal.setData(["20160601", today]);
	
	div_search.Combo01.index = 1;//재직구분 "재직으로설정"
	
	//권한가져오기
    fnc_getComboData();
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	//fn_search();
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
 *  조회 
 */ 
function fn_search()
{ 
	//ds_input.clearData();
	exGrid00.clear();
	
// 	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
// 		if (sCd_Dept == "" && gv_orgAuthCode=="00") sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	
	//var	nRow	= ds_input.addRow();
	var	dayGbn	= comSys.transNullToEmpty(div_search.Combo03.value); //일자구분
	var nSDate	= div_search.cp_periodMonthCal.getData()[0]; //시작일자
	var nEDate	= div_search.cp_periodMonthCal.getData()[1]; //종료일자
	var sawonCd	= comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	var sawonNm	= comSys.transNullToEmpty(div_search.edt_FPnm.value); //사원명
	var Gbn1	= comSys.transNullToEmpty(div_search.Combo00.value); //직군
	var Gbn2 	= comSys.transNullToEmpty(div_search.Combo01.value); //재직구분
	var	Gbn3	= comSys.transNullToEmpty(div_search.Combo02.value); //승진구분
	var	Gbn4	= comSys.transNullToEmpty(div_search.Combo04.value); //형태
	
/*	ds_input.setColumn(nRow, "점포코드"		, sCd_Dept);*/
	ds_input.setColumn(0, "기간구분"		, dayGbn);
	ds_input.setColumn(0, "시작일자"		, nSDate);
	ds_input.setColumn(0, "종료일자"		, nEDate); 
	ds_input.setColumn(0, "직군"			, Gbn1);
	ds_input.setColumn(0, "재직구분"		, Gbn2);
	ds_input.setColumn(0, "승진구분"		, Gbn3);
	ds_input.setColumn(0, "사원코드"		, sawonCd);
	ds_input.setColumn(0, "형태"			, Gbn4);

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:ManagementPromotionTargets_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,true
	);
}

/**
 *  저장
 */
function fn_save() {
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list)) {
		comSys.showMsg("I0010", "I");
        return;
    }
    
    // 밸리데이션 체크
	if(!comValid.isValid(exGrid00)) return;
   
    // 저장하시겠습니까 질의
    if(comSys.showMsg("C0001", "Q")) {
		fsp_clear();
		fsp_addSave(
			"10.metlife/insaorg:ActivitySuspensionManagement_i"		// insert
			, "10.metlife/insaorg:ActivitySuspensionManagement_u"	// update
			, "10.metlife/insaorg:ActivitySuspensionManagement_d"	// delete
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
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, ""	// args
			, "fn_afterSave"
			, false
		);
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
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
}

/**
 * 저장 콜백  
 */
function fn_afterSave(ErrorCode, ErrorMsg, trId)
{
	if(ErrorCode <> 0) {
		comSys.showMsg("E0002","E",["저장"]); 
	} else {
		comSys.showMsg("I0004", "I");
		fn_search();
	}
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
// 콤보에서 선택된 조직 맨 마지막값가져오기.
function fn_ogranLastVal()
{
   var aData = div_search.exOrg_dept.getData();
   var sDeptCd = "";

   for(var i=0; i<aData.length; i++)
   {
        if(!Base.isEmpty(aData[i].code))  sDeptCd = aData[i].code;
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
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01_vacation.xfdl", "SawonList_p01_vacation", oArgs);
		
		var nRow = nDataset.rowposition;
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "본부명",		rtn[6]);
			nDataset.setColumn(nRow, "지점명",		rtn[10]);
			nDataset.setColumn(nRow, "직책",		rtn[4]);
			nDataset.setColumn(nRow, "사원코드",	rtn[0]);
			nDataset.setColumn(nRow, "사원명",		rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[19]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

// 권한, 조직권한 가져오기.
function fnc_getComboData(){

    fsp_clear();
	fsp_addSearch("insaorg:AuthChange_01_s", false); 
	fsp_addSearch("insaorg:AuthChange_02_s", false);  
	// connect the server 
	
	fsp_callService("",""
					,""	// inDs
					,"ds_syAuth=ds_output"	// 권한 콤보
					 +" ds_orgAuth=ds_output2" // 조직권한 콤보  
					,"구분=s1 구분2=s2"	// args  
					,"" //---- 콜백
					,true);
						
     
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

// 엑셀 다운로드 호출
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(exGrid00, "", "Sheet1", false);
	}
}

//조회조건 입사일자 변경시
function div_search_Combo03_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	ds_list.clearData();
	
	var Gbn = div_search.Combo03.value;
	var today = Base.date.getDate(); // 오늘
	
	if (Gbn == "입사기간") {
		div_search.cp_periodMonthCal.setData(["20160601", today]);
		//div_search.cp_periodMonthCal.setReadOnlyChoice("left");
		//div_search.Div00.cp_yearCal00.setData(typeChange2);
	} else {
		div_search.cp_periodMonthCal.setData([today, today]);
	}
}

//복사하기
function fn_copyPaste_onkeydown(obj:exGrid, e:KeyEventInfo)
{
	if( e.ctrlKey && e.keycode == 67 ){
		gfn_CopyToClipboard(obj,"100");
	}
	else if( e.ctrlKey && e.keycode == 86 ){	
		gfn_CopyToClipboard(obj,"200");
	}
}

