/********************************************************************************
 * Name			: PayEmpReserveF.xfdl
 * Title		: 사원적립율등록_시점
 * Desc			: 사원적립율등록_시점
 * 작성자		: 박지영
 * 작성일		: 2021.03.02
 * 변경사항		: 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출

var fv_OrgAuthCode 	= gv_orgAuthCode; //조직권한코드
var orgCode = comSys.getUserInfo("직상점포");

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	
	gfn_loadForm(obj);
	
	// 공통코드 설정
	var param = [
			{code:"HU202", dsName:"ds_HU202", selecttype:"B", targetObj:exGrid00,bindcolumn:"재직구분",edit:false}	
		];

	//공통코드 가져오기
	gfn_comCode(param);


	//날짜 변수 셋팅
	today = Base.date.getDate();												// 오늘날짜
	bToday = Base.date.addMonth(today, -1);										// 1개월 전
	aToday = Base.date.addMonth(today, 1);										// 1개월 후
	firstDate = Base.date.getFirstDate(today);									// 오늘날짜의 첫째날
	bFirstDate = Base.date.getFirstDate(bToday);								// 1개월 전 첫째날
	bLastDate = bToday.substring(0, 6) + Base.date.getLastDayOfMonth(bToday);	// 1개월 전의 마지막날
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전
	
	fn_treeSearch("init");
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
function fn_treeSearch(gbn){
	var sCd_Dept='0000000000';	
	
	// 00:회사, 02:본부, 03:지사 , 04:지점, 05:팀, 99:FP
	switch(gv_orgAuthCode){
		case "00":
			// sCd_Dept = '0000000000'; // 선택이 없으면 기본 회사전체코드 넣어주기.
			sCd_Dept = '0000004683'; // 메가에프 전용처리
			break;
		case "02":
			sCd_Dept = comSys.getUserInfo("사업단");
			break;
		case "03":
			sCd_Dept = comSys.getUserInfo("본부");
			break;
		case "04":
			sCd_Dept = comSys.getUserInfo("지점");
			break;
		case "05":
			sCd_Dept = comSys.getUserInfo("센터");
		break;
		default:
			sCd_Dept = orgCode; // 직상점포
	}
	
	ds_in_tree.clearData();
	ds_in_tree.addRow();
	ds_in_tree.setColumn(0, "CD_DEPT", sCd_Dept);
	ds_in_tree.setColumn(0, "sGbn", chk_closeYn.value);
  
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);

	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_in_tree"	// inDs
		,"ds_tree=ds_output"	// outDs
		,""
		,"fn_afterSearch"
		,false
		,false
		,false
		,"tree"
	);
}

//조회
function fn_search(){
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터"));
	var noEmp = comSys.transNullToEmpty(div_search.edt_empNo.value);	//사원코드
	
	// trace("dept0 ==> "+dept0+", dept1 ==> "+dept1+", dept2 ==> "+dept2+", dept3 ==> "+dept3+", noEmp ==> "+noEmp);
	
	ds_input.setColumn(0, "사업단코드", dept0);
	ds_input.setColumn(0, "본부코드", dept1);
	ds_input.setColumn(0, "지점코드", dept2);
	ds_input.setColumn(0, "센터코드", dept3);
	ds_input.setColumn(0, "사원코드", noEmp);	
	ds_input.setColumn(0, "구분", "LIST");
	ds_input.setColumn(0, "업적년월", cp_monthCal00.getData());
	
	fn_dataSearch();
}

function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{	
	if(e.clickitem != "treebutton")
    {
		var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사업단"));
		var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"본부"));
		var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"지점")); 
		var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"센터")); 
		var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(e.row,"사원코드")); //사원코드
		
		// trace("dept0 ==> "+dept0+", dept1 ==> "+dept1+", dept2 ==> "+dept2+", dept3 ==> "+dept3+", noEmp ==> "+noEmp);
		
		ds_input.setColumn(0, "사업단코드", dept0);
		ds_input.setColumn(0, "본부코드", dept1);
		ds_input.setColumn(0, "지점코드", dept2);
		ds_input.setColumn(0, "센터코드", dept3);
		ds_input.setColumn(0, "사원코드", noEmp);
		ds_input.setColumn(0, "사원명", "");
		ds_input.setColumn(0, "구분", "LIST");
		ds_input.setColumn(0, "업적년월", cp_monthCal00.getData());
		
		fn_dataSearch();
	}
}

  
//데이터 조회 (ds_input의 '구분' 칼럼에 따라 다르다)
function fn_dataSearch(strSvcID)
{

	fsp_clear();
	fsp_addSearch("pay:PayEmpReserveF_s_MEGAF", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_list=ds_output"	// outDs
		, ""	// args
		, "fn_afterSearch"
		,false
		,false
		,false
		,strSvcID
	);
 }
 
// 저장 OK!
function fn_save(obj:Button,  e:ClickEventInfo) {
	
	var yyyyMM = cp_monthCal00.getData();
    
    // trace("yyyyMM ===> "+yyyyMM); // "202108"
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        return;
    }
        
	// 밸리데이션 체크
    if(!comValid.isValid(exGrid00)) return;
   
	// 저장 확인 메세지
    if(comSys.showMsg("C0001","Q")) {
        // 첫 입력 시 업적년월 설정
        ds_list.enableevent = false;
        for(var i = 0; i < ds_list.rowcount; i++){
            if(ds_list.getRowType(i) == Dataset.ROWTYPE_UPDATE && comSys.transNullToEmpty(ds_list.getColumn(i,"업적년월")) == ""){
                ds_list.setColumn(i,"업적년월",yyyyMM);
            }
        } // End of for
        ds_list.enableevent = true;
        
		fsp_clear();
		fsp_addSave(
			"pay:PayEmpReserveF_i_MEGAF"		// insert
			, "pay:PayEmpReserveF_i_MEGAF"	// update
			, "pay:PayEmpReserveF_d_MEGAF"	// delete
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
			, ""
			, "ds_input=ds_list:U"	// inDs
			, ""			        // outDs
			, "업적년월="+yyyyMM	// args
			, "fn_afterSave"
			, false
		);
	}
}
 
function fn_excel(){
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) {
		comSys.exportExcel2(exGrid01, "사원적립율등록_시점별","Sheet1",false); 
	}

}
/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	
	if(TrId == "tree"){
		Div00.grd_tree.treeinitstatus = "collapse,null"; 
		Div00.grd_tree.setTreeStatus(0,true);
		sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
		
	} else if(TrId == "searchPayRule_pre") {
		var ds = ds_list;
        var rowcnt = 0;
          
        // 살제 테이블[지급_사원적립율]에 저장된 데이터는 저장되도록 처리
        rowcnt = ds.rowcount;
        ds.enableevent = false;
        ds.updatecontrol = false;
        for(var i = 0; i < rowcnt; i++){
            if(ds.getColumn(i,"구분") != "Y"){
                ds.setRowType(i,Dataset.ROWTYPE_INSERT);
            } // End of if
        } // End of for
        ds.enableevent = true;
        ds.updatecontrol = true;
	}
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) {
	if(ErrorCode < 0) {
		comSys.showMsg("규정저장에 실패했습니다.", "W", ["저장"]);
	} else {
		comSys.showMsg("규정저장에 성공했습니다.", "I");
		ds_input.setColumn(0,"구분","LIST");
		fn_dataSearch();
	}
}

/**
 * 규정복사 콜백
 */
function fn_afterCopy(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정복사에 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정복사에 성공했습니다.", "I");
		div_ruleCopy.visible = false;
		ds_input.setColumn(0,"구분","LIST");
		fn_dataSearch();
	}
}

/**
 * 규정전체삭제 콜백
 */
function fn_afterAllDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["삭제"]);
	} else {
		comSys.showMsg("일괄 삭제되었습니다.", "I");
		ds_input.setColumn(0,"구분","LIST");
		fn_dataSearch();
	}
}

/**
 * 규정삭제 콜백
 */
function fn_afterDelete(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("규정삭제를 실패했습니다.", "W", ["삭제"]);
	} else {
		comSys.showMsg("규정삭제를 성공했습니다.", "I");
		ds_input.setColumn(0,"구분","LIST");
		fn_dataSearch();
	}
}


/*===============================================================================
 * 5.사용자 FUNCTION 영역
 *=============================================================================*/
/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nSawonCD, rtn[0]);
			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nSawonCD, "");
		nDataset.setColumn(0, nSawonNM, "");
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
 // 리스트 데이터셋 변경 시
function ds_list_onrowsetchanged(obj:Dataset, e:DSRowsetChangeEventInfo) {
	sta_gridListCnt.text = comSys.getGridRowCntText(obj);
}



//전월복사 
function btn_ruleCopy00_onclick(obj:Button,  e:ClickEventInfo)
{
	var dept0 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사업단"));
	var dept1 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"본부"));
	var dept2 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"지점")); 
	var dept3 = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"센터")); 
	var noEmp = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사원코드")); //사원코드
	
	ds_input.clearData();
	ds_input.addRow();
	ds_input.setColumn(0, "사업단코드", dept0);
	ds_input.setColumn(0, "본부코드", dept1);
	ds_input.setColumn(0, "지점코드", dept2);
	ds_input.setColumn(0, "센터코드", dept3);
	ds_input.setColumn(0, "사원코드", noEmp);
	ds_input.setColumn(0, "구분", "PRE");
	ds_input.setColumn(0, "업적년월", cp_monthCal00.getData());
	
	// trace(ds_input.saveXML()); // OK!
	
	fn_dataSearch("searchPayRule_pre");
}

/**
* 사원찾기
**/
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 규정복사 - 창 열기
function btn_ruleCopy_onclick(obj:Button,  e:ClickEventInfo) {
	
	var oArgs = {
		paYyyyMM: cp_monthCal00.getData()
	};
	
	var rtn = comSys.openPopup("Pay::PayEmpReserveF_p01_FF.xfdl", "PayEmpReserveF_p01_FF", oArgs);
	
	if(rtn=="저장") {
		fn_dataSearch();
	}
}

// 규정전체삭제
function btn_allDel_onclick(obj:Button,  e:ClickEventInfo) {
	var ds = ds_list;
    var rowcnt = 0;
    
    if(!comSys.showMsg("조회결과를 모두 삭제하시겠습니까?","Q")){
        return;
    }
    
    // 실제 테이블[지급_사원적립율_메가에프]에 저장된 데이터만 삭제
    rowcnt = ds.rowcount; // ds_rowcount
    ds.enableevent = false; // ds_list
    ds.updatecontrol = false;
    for(var i = 0; i < rowcnt; i++){
        if(ds.getColumn(i,"구분") != "Y"){
            ds.setRowType(i,Dataset.ROWTYPE_DELETE);
        } // End of if
    } // End of for
    ds.enableevent = true;
    ds.updatecontrol = true;
    
    fn_save();
}

// 규정등록 - 일괄처리 항목변경 시
function cmb_appAll_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	var mea = mea_appAll; // 일괄적용 입력필드 (MaskEdit)
    
    mea.value = "";
    
    switch(obj.value){
        case "적립금한도액" :
            mea.mask = "#,###";
            break;
        default :
            mea.mask = "#,##0.00";
            break;
    } // End of switch
}

//일괄처리
function btn_appAll_onclick(obj:Button,  e:ClickEventInfo)
{
	var cmb = null; // 적용칼럼
	var mea = null; // 적용값
	var ds = ds_list;
	var rowcnt = ds.rowcount;
	
	if(ds.rowcount <= 0){
        comSys.showMsg("적용할 데이터가 없습니다.","I");
        return;
	}
	
	cmb = cmb_appAll.value; // 적용칼럼 (적립율 콤보)
	mea = mea_appAll.value; // 적용값 (MaskEdit)
	
	for(var i = 0; i < rowcnt; i++){
        ds.setColumn(i,cmb,mea);
	}
}

// 기초설정 - 창 열기
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {
	var nRow = ds_tree.rowposition;
	var oArgs = {
		 popSeq	   : "" // 어차피 FSP 에서 -1로 지정함
		,paBonbuCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "사업단"))
		,paJisaCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "본부"))
		,paJijumCode : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "지점"))
		,paTeamCode  : comSys.transNullToEmpty(ds_tree.getColumn(nRow, "센터"))
		,searchBtn  : ""
		,paYyyyMM : cp_monthCal00.getData()
	};
	             
	var rtn = comSys.openPopup("Pay::PayEmpReserveF_p02_FF.xfdl", "PayEmpReserveF_p02_FF", oArgs);
    
	if(rtn=="저장") {
		fn_dataSearch();
	}
}


function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var txt = obj.getCellProperty("body",e.col,"text");
    
    if(txt == "규정삭제"){
        var row = ds_list.rowposition;
        var strStartDate = ds_list.getColumn(row, "시작일자");
        var strEndDate = ds_list.getColumn(row, "종료일자");
        var strEmpCode = ds_list.getColumn(row, "사원코드");

        if(!comSys.showMsg("선택하신 규정[사원코드:"+strEmpCode+", 계약기간:"+strStartDate+"]을 삭제하시겠습니까?","Q")){
            return;
        }
        
        ds_list.deleteRow(row);
        fn_save();
    }
}
// 폐쇄 해촉자 포함 -> P_조직사원트리  '0000000855','T' T=퇴직자여부
function Div00_CheckBox00_onchanged(obj:CheckBox, e:CheckBoxChangeEventInfo)
{
	fn_treeSearch("init");
}
