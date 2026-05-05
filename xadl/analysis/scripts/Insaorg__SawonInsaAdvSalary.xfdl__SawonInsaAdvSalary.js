/********************************************************************************
 * Name			: SawonDeskDutyListF.xfdl
 * Title		: 내근자(인사승급급여)관리
 * Desc			: 내근자(인사승급급여)관리
 * 작성자		: 김진영
 * 작성일		: 2018.10.12
 * 변경사항	: 
 *******************************************************************************/
 /*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_sDate;
var fv_deptLevel	= 4;

// 로그인 사원정보 가져오기
var fv_NO_EMP		= comSys.getUserInfo("NO_EMP");

var fv_sCdDept		= "";
var fv_reTire		= "";

//기본ds명 변수설정
var fv_outDs = '';

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
    today = Base.date.getDate();
    
    //전역 변수 설정
    fv_Grd = Tab00.tpg_all.exGrid00; //excel 다운
    
	// 공통코드 설정
	var param = [
		// 직책
		{code:"IS10", dsName:"_ds_cdJobres", selecttype:"A", targetObj:div_search.cbo_cdJobres, edit:false}
	];
	
	// 공통코드 가져오기
	gfn_comCode(param);
	
	div_search.Combo01.index = 0;
	
	ds_input.setColumn(0, "내근여부", "T");
 	ds_input.setColumn(0, "사대보험가입여부", "F");
 	ds_input.setColumn(0, "장애인여부", "F");
 	ds_input.setColumn(0, "고용촉진대상자여부", "F");
	
	// onrowposchanged 이벤트 등록, 건수표현
 	ds_list.onrowposchanged.addHandler(function(obj){
         Tab00.tpg_all.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
 	});
	
// 	// onrowposchanged 이벤트 등록, 건수표현
 	ds_changeOrg.onrowposchanged.addHandler(function(obj){
         Tab00.tpg_changeOrg.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
 	});

 	// onrowposchanged 이벤트 등록, 건수표현
 	ds_year.onrowposchanged.addHandler(function(obj){
         Tab00.tpg_year.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
 	});

 	// onrowposchanged 이벤트 등록, 건수표현
 	ds_pay.onrowposchanged.addHandler(function(obj){
         Tab00.tpg_pay.sta_gridListCnt.text = comSys.getGridRowCntText(obj);
 	});
	
}  
/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
    
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/


/**
 * 조회
 */
function fn_search() {
	
	ds_input.clearData();	
	
	//기본프로시저명
	var fv_fspNm = ''; 
	
	switch(fn_getActiveTabPage(Tab00).name){
		case "tpg_all" : // 연차관리
			fv_fspNm = 'SawonInsaAdvSalary_detail_all';
			fv_outDs = 'ds_list';
			break;
		case "tpg_year" : // 연차관리
			fv_fspNm = 'SawonInsaAdvSalary_detail_all';
			fv_outDs = 'ds_year';
			break;
        case "tpg_changeOrg" : // 인사이동
			fv_fspNm = 'SawonInsaAdvSalary_detail_changeOrg';
			fv_outDs = 'ds_changeOrg';
			break;
            
        case "tpg_pay" : // 급여관리
			fv_fspNm = 'SawonInsaAdvSalary_detail_pay';
			fv_outDs = 'ds_pay';
            break;
            
        default :
            return false;
    } // End of switch
	
	var nDeptCd	= fn_ogranLastVal();
	var empName	= comSys.transNullToEmpty(div_search.edt_nmKorname01.value);
	var empCode = comSys.transNullToEmpty(div_search.edt_nmKorname02.value);
	var StatGbn = comSys.transNullToEmpty(div_search.Combo01.value);
	var positionGbn = comSys.transNullToEmpty(div_search.cbo_cdJobres.value);
	var sFileP = comSys.transNullToEmpty(div_search.Radio00.value);
	var sYearP	= div_search.cp_yearCal00.getData();
	
	switch(fn_getActiveTabPage(Tab00).name){
		
        case "tpg_changeOrg" : // 인사이동
			var sInsureYN = comSys.transNullToEmpty(div_search.chk_insureYN.value);
				sInsureYN = (sInsureYN == 'F' ? '' : sInsureYN);
			var sDisabledYN = comSys.transNullToEmpty(div_search.chk_disabledYN.value);
				sDisabledYN = (sDisabledYN == 'F' ? '' : sDisabledYN);
			var sHireYN = comSys.transNullToEmpty(div_search.chk_hireYN.value);
				sHireYN = (sHireYN == 'F' ? '' : sHireYN);
			break;
            
        case "tpg_pay" : // 급여관리
			var sInsureYN = comSys.transNullToEmpty(div_search.chk_insureYN.value);
				sInsureYN = (sInsureYN == 'F' ? '' : sInsureYN);
			var sDisabledYN = comSys.transNullToEmpty(div_search.chk_disabledYN.value);
				sDisabledYN = (sDisabledYN == 'F' ? '' : sDisabledYN);
			var sHireYN = comSys.transNullToEmpty(div_search.chk_hireYN.value);
				sHireYN = (sHireYN == 'F' ? '' : sHireYN);
            break;
            
        default :
			sInsureYN = comSys.transNullToEmpty(div_search.chk_insureYN.value);
			sDisabledYN = comSys.transNullToEmpty(div_search.chk_disabledYN.value);
			sHireYN = comSys.transNullToEmpty(div_search.chk_hireYN.value);

    } // End of switch
	

	var nRow = ds_input.addRow();
	
	ds_input.setColumn(0, "내근여부", "T");
	ds_input.setColumn(nRow, "점포코드",	nDeptCd);
	ds_input.setColumn(nRow, "사원명",	empName);
	ds_input.setColumn(nRow, "사원코드",	empCode);
	ds_input.setColumn(nRow, "위해촉구분", StatGbn);
	ds_input.setColumn(nRow, "직책코드",	positionGbn);
	ds_input.setColumn(nRow, "내역유무", sFileP);
	ds_input.setColumn(nRow, "조회기준년",	sYearP);
	
	ds_input.setColumn(nRow, "사대보험가입여부",	sInsureYN);
	ds_input.setColumn(nRow, "장애인여부",	sDisabledYN);
	ds_input.setColumn(nRow, "고용촉진대상자여부",sHireYN);
	
	fsp_clear();
	fsp_addSearch("insaorg:"+fv_fspNm+"_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, fv_outDs+"=ds_output"	// outDs
		, ""					// args
		, "fn_afterSearch"
		, true
	);
	
}

/**
 * 저장 호출
 */
function fn_save()
{	
	//기본 프로시저명 변수설정
	var fv_fspNm = ''; 
	var fv_outDs = '';
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	// 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
		case "tpg_all" : //내근현황
			fv_fspNm = 'SawonInsaAdvSalary_detail_all';
			if(!comSys.isDsUpdateChk(ds_list))
			 {
				 comSys.showMsg("I0010","I");
				 
				 return;
			 }
			 //밸리데이션 체크
			
			 for (var i = 0; i < ds_changeOrg.rowcount; i++) {
				var rowType = ds_list.getRowType(i);
				if(comSys.transNullToEmpty(ds_changeOrg.getColumn(i, "인사발령일자"))  == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 인사발령일자를 입력하세요.");
					return;
				}
				
			}
            break;
            
		case "tpg_year" : // 연차관리
			fv_fspNm = 'SawonInsaAdvSalary_detail_year';
			if(!comSys.isDsUpdateChk(ds_year))
			 {
				 comSys.showMsg("I0010","I");
				 
				 return;
			 }
			 
			 //필수값 체크
			for (var i = 0; i < ds_changeOrg.rowcount; i++) {
				var rowType = ds_year.getRowType(i);
				if(comSys.transNullToEmpty(ds_changeOrg.getColumn(i, "인사발령일자"))  == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 인사발령일자를 입력하세요.");
					return;
				}
				
			}
            break;
            
        case "tpg_changeOrg" : // 인사이동
			fv_fspNm = 'SawonInsaAdvSalary_detail_changeOrg';
			fv_outDs = 'ds_changeOrg';
			if(!comSys.isDsUpdateChk(ds_changeOrg))
			{
				comSys.showMsg("I0010","I");

				return;
			}
			//필수값 체크
			
			for (var i = 0; i < ds_changeOrg.rowcount; i++) {
				var rowType = ds_changeOrg.getRowType(i);
				if(comSys.transNullToEmpty(ds_changeOrg.getColumn(i, "인사발령일자"))  == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 인사발령일자를 입력하세요.");
					return;
				}
				
			}
   
			break;
        
        case "tpg_pay" : // 급여관리
			fv_fspNm = 'SawonInsaAdvSalary_detail_pay';
			fv_outDs = 'ds_pay';
			if(!comSys.isDsUpdateChk(ds_pay))
			 {
				 comSys.showMsg("I0010","I");
				 
				 return;
			 }
			//필수값 체크
			
			for (var i = 0; i < ds_pay.rowcount; i++) {
				var rowType = ds_pay.getRowType(i);
				if(comSys.transNullToEmpty(ds_pay.getColumn(i, "근로계약시작일자")) == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 근로계약기간에 빈 항목이 있습니다.");
					return;
				}
				if(comSys.transNullToEmpty(ds_pay.getColumn(i, "근로계약종료일자")) == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 근로계약기간에 빈 항목이 있습니다.");
					return;
				}
				if(comSys.transNullToEmpty(ds_pay.getColumn(i, "급여")) == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 당해년도 급여를 입력하세요.");
					return;
				}
				if(comSys.transNullToEmpty(ds_pay.getColumn(i, "갱신일자")) == "" && rowType != Dataset.ROWTYPE_NORMAL){
					alert((i+1) +"번째 행의 갱신일자를 입력하세요.");
					return;
				}
			}
            break;
        default :
            return false;
    } // End of switch
    
    
	
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"insaorg:"+fv_fspNm+"_iu"	// insert
			, "insaorg:"+fv_fspNm+"_iu"	// update
			, "insaorg:"+fv_fspNm+"_d"	// delete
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
			,"ds_input="+fv_outDs+":U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
	}
}

/**
 * 해당 탭의 벼야지고 있는 탭패이지 객체 반환
 * @param obj {Tab} 탭패이지를 찾을 Tab객체
 * @return 현재 선택된 탭패이지 객체
*/
function fn_getActiveTabPage(obj:Tab){
    return obj.components[obj.tabindex];
}

/**
 * 엑셀 다운로드 호출
 */
function fn_excel() {
	if(comSys.showMsg("엑셀Export 작업을 진행하시겠습니까?", "Q")) {
		comSys.exportExcel2(fv_Grd, pv_menuTitle, pv_menuTitle, false);   
	}
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) {
	sta_gridListCnt.text = comSys.getGridRowCntText(fv_outDs);
	//Display_Message("", false);
	
	//fv_outDs.updatecontrol = true;
}
/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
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

// 작업진행시 진행상태 Display
// function Display_Message(MSG, GBN) {
// 	Div90000.text = MSG;
// 	Div90000.visible = GBN;
// }

function fn_btn_addTabRow_onclick(obj:Button,  e:ClickEventInfo) {
//     var master = ds_list;
//     var masterRow = master.rowposition;
//     
//     var dti = null; // 상세 데이터셋
//     var dtiRow = null; // 상세 데이터셋 row position
//     
//     if(!fn_isMaster()){
//         alert("사원을 선택해주세요.");
//         return;
//     }
    
    // 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
		case "tpg_all" : // 인사이동
            dti = ds_list;
            break;
        case "tpg_changeOrg" : // 인사이동
            dti = ds_changeOrg;
            break;
        case "tpg_year" : // 연차관리
            dti = ds_year;
            break;
        case "tpg_pay" : // 급여관리
            dti = ds_pay;
            break;
        default :
            return false;
    } // End of switch
    
    dtiRow = dti.insertRow(0);
//     dti.setColumn(dtiRow,"본부명",master.getColumn(masterRow,"본부"));
//     dti.setColumn(dtiRow,"지사명",master.getColumn(masterRow,"지사"));
//     dti.setColumn(dtiRow,"지점명",master.getColumn(masterRow,"지점"));
//     dti.setColumn(dtiRow,"사원코드",master.getColumn(masterRow,"사원코드"));
//     dti.setColumn(dtiRow,"사원명",master.getColumn(masterRow,"사원명"));
//     dti.setColumn(dtiRow,"직책명",master.getColumn(masterRow,"직책"));
//     dti.setColumn(dtiRow,"입사일자",master.getColumn(masterRow,"입사일자"));
    
    if(dti.name == "ds_pay"){
       //dti.setColumn(dtiRow,"근속년수",master.getColumn(masterRow,"입사년차"));
    }
}

// 탭 행삭제 클릭 시 - [인사이동,승급및상훈,급여관리]
function fn_btn_deleteTabRow_onclick(obj:Button,  e:ClickEventInfo) {
    var dti = null; // 상세 데이터셋
    var dtiRow = null; // 상세 데이터셋 row position
    
//     if(!fn_isMaster()){
//         alert("사원을 선택해주세요.");
//         return;
//     }
    
    // 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
        case "tpg_changeOrg" : // 인사이동
            dti = ds_changeOrg;
            break;
        case "tpg_upgrade" : // 승급및상훈
            dti = ds_upgrade;
            break;
        case "tpg_pay" : // 급여관리
            dti = ds_pay;
            break;
        default :
            return false;
    } // End of switch
    
    dti.deleteRow(dti.rowposition);
}


function fn_cellClick(obj:Grid, e:GridClickEventInfo)
{	
	
	// 활성화된 탭에 따른 설정
    switch(fn_getActiveTabPage(Tab00).name){
		var nRow = nDb.rowposition;
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
        case "tpg_changeOrg" : // 인사이동
			nDb = ds_changeOrg;
			var rowType = ds_changeOrg.getRowType(ds_changeOrg.rowposition);
            if(e.col == 5 && rowType == Dataset.ROWTYPE_INSERT) {
				fn_schSawon(nRow,ds_changeOrg); //사원찾기 팝업
				
			}
            break;
        case "tpg_upgrade" : // 승급및상훈
			nDb = ds_upgrade;
			var rowType = ds_upgrade.getRowType(ds_upgrade.rowposition);
            if(e.col == 5 && rowType == Dataset.ROWTYPE_INSERT) {
				fn_schSawon(nRow,ds_upgrade);
			}
            break;
        case "tpg_pay" : // 급여관리
			nDb = ds_pay;
			var rowType = ds_pay.getRowType(ds_pay.rowposition);
            if(e.col == 5 && rowType == Dataset.ROWTYPE_INSERT) {
				fn_schSawon(nRow,ds_pay);
			}
            break;
        default :
            return false;
    } // End of switch
	
}

/**
* 사원찾기 팝업
**/
function fn_schSawon(nRow, nDataset:Dataset) {
	var oArgs = "";
	var rtn;
    rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    if(!Base.isEmpty(rtn)) {
		nDataset.setColumn(nRow, "사원코드",rtn[0]);
		nDataset.setColumn(nRow, "사원명",	rtn[1]);
		
		nDataset.setColumn(nRow, "본부명",	rtn[6]);
		nDataset.setColumn(nRow, "지사명",	rtn[8]);
		nDataset.setColumn(nRow, "지점명",	rtn[10]);
		nDataset.setColumn(nRow, "직책명",	rtn[4]);
		nDataset.setColumn(nRow, "입사일자", rtn[23]);
		
	}
}



function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	// 엑셀변수부여
    switch(fn_getActiveTabPage(Tab00).name){
		case "tpg_all" : // 인사이동
			fv_Grd = Tab00.tpg_all.exGrid00;
            break;
        case "tpg_changeOrg" : // 인사이동
            fv_Grd = Tab00.tpg_changeOrg.exGrid00;
            break;
        case "tpg_year" : // 연차관리
            fv_Grd = Tab00.tpg_year.exGrid00;
            break;
        case "tpg_pay" : // 급여관리
            fv_Grd = Tab00.tpg_pay.exGrid00;
            break;
        default :
            return false;
    } // End of switch
}
