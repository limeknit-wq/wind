/********************************************************************************
 * Name			: LoanMasterPgm.xfdl
 * Title		: 선지급등록 및 상환등록
 * Desc			: 선지급등록 및 상환등록
 * 작성자		: KYJUNG
 * 작성일		: 2017.11.28
 * 변경사항	: 
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sCdDept = "";
var fv_deptLevel = 2;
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
 
//  //==== 행 추가 수정시 제어하기 위한 변수
//  var bMainUpdate = false; 
//  var bDetailUpdate = false;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	// 동적으로 조직콤보 갯수가 변경될때
	div_search.exOrg_dept.SetComboCnt = fv_deptLevel;	// 콤보갯수변경
	div_search.exOrg_dept.SetDeptCode = fv_deptCode;	// 소속상위코드
	div_search.exOrg_dept.exFn_compoClear();			// 조직콤포넌트 초기화
	
	//공통코드 설정
	var param = [
		{code:"IS34", dsName:"ds_IS34", selecttype:"A", targetObj:div_search.cbo_status} // 상태
	    ,{code:"IS34", dsName:"ds_IS34_2", targetObj:exGrid00, bindcolumn:"상태",edit:"false"} // 상태
	    ,{code:"IS34", dsName:"ds_IS34_4", targetObj:exGrid00, bindcolumn:"최종상태",edit:"false"} //최종상태
	    ,{code:"IS34", dsName:"ds_IS34_3", targetObj: exGrid01, bindcolumn:"상태",edit:"false"} // 상태
	];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	exGrid00.setCellProperty("head",10,"text",(div_search.cp_yearCal00.getData())+ " 년");
	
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
	
 	var sDeptCd = fn_ogranLastVal();
 	var sStatus = comSys.transNullToEmpty(div_search.cbo_status.value);
 	var sYear = div_search.cp_yearCal00.getData();
 	var fStatus = div_search.CheckBox00.value;
	
	ds_input.setColumn(0,"구분","S");
	ds_input.setColumn(0,"지사",sDeptCd);
	ds_input.setColumn(0,"상태",sStatus);
	ds_input.setColumn(0,"작업년도",sYear);
	ds_input.setColumn(0,"최종상태",fStatus);

	fsp_clear();
	fsp_addSearch("account:LoanMasterPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_master=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true	
	);

}


/**
 * 저장 호출
 */
function fn_save()
{	

    //데이터셋의 데이터가 없으면 취소 (전체 삭제하면??)
    //if(ds_master.rowcount == 0) return;
    
    var sDate = div_search.cp_yearCal00.getData();
	ds_master.setColumn(ds_master.rowposition,"작업년도",sDate);
    
  
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(ds_master))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"account:LoanMasterPgm_i"	// insert
			, "account:LoanMasterPgm_i"	// update
			, "account:LoanMasterPgm_d"	// delete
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
			,"ds_input=ds_master:U" 	// inDs
			,""	// outDs
			,"등록사원코드="+gv_userId	// args 
			,"fn_afterSave"
			,false
		);
		
	
		 	
	}
	
}

//엑셀다운받기
function fn_excel() 
{

	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
		  comSys.exportExcel2(exGrid01, "","Sheet1",false);   
	}

}
 

 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_master);
	fn_IsrHeadSetting(); 
	ds_master.rowposition = -1;
	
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
	
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 행추가
 */
 function btn_add(obj:Button,  e:ClickEventInfo)
 {
	if(obj.name == "btn_01"){
		ds_master.enableevent=false;
		ds_master.addRow();	
		ds_master.setColumn(ds_master.rowposition,"세전세후","세전");
		ds_master.setColumn(ds_master.rowposition,"선지급1월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급2월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급3월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급4월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급5월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급6월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급7월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급8월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급9월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급10월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급11월",0);
		ds_master.setColumn(ds_master.rowposition,"선지급12월",0);
		ds_master.enableevent=true;
	}
 }
 
 
/**
 * 행삭제
 */
function btn_del(obj:Button,  e:ClickEventInfo)
{

	if(obj.name == "btn_02"){
	
		ds_master.enableevent = false;
		ds_master.deleteRow(ds_master.rowposition);
		ds_master.enableevent = true;
	
	}		
}

//사원찾기팝업
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	if(e.col == 4) {
		var oArgs = "";
		var rtn;
    
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			ds_master.setColumn(e.row, "본부", rtn[7]);
			ds_master.setColumn(e.row, "본부명", rtn[6]);
			ds_master.setColumn(e.row, "지사", rtn[2]);
			ds_master.setColumn(e.row, "지사명", rtn[3]);
			ds_master.setColumn(e.row, "사원코드", rtn[0]);
			ds_master.setColumn(e.row, "사원명", rtn[1]);

		}
		

	}
}

//상환기준년으로 헤드셋팅
function fn_IsrHeadSetting(){

	var sDate = div_search.cp_yearCal00.getData();  // 업적년월
	exGrid00.setCellProperty("head",10,"text",sDate+ " 년");
	exGrid01.setCellProperty("head",10,"text",sDate+ " 년");
}

//남은 금액 계산 
function ds_master_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
//	trace(e.col);
	if(e.col > 11 && e.col < 24)
	{
		fn_calculate(e.oldvalue, e.newvalue);
	} else {
		fn_calculate();
	}
}

function fn_calculate(oldAmt, newAmt) 
{		
	var sRowType = ds_master.getRowType(ds_master.rowposition);   
	var prepaidAmtSum = 0;
	var prepaidAmtSumOld = 0;
	var tmpV = 0;
	var leftAmt = toNumber(ds_master.getColumn(ds_master.rowposition,"남은금액"),0);
	var prepaidAmt = toNumber(ds_master.getColumn(ds_master.rowposition,"선지급금"),0);
	var fWrokAmt = 0;
	
	//선지급금이 없는 경우
	if ( prepaidAmt==0) return;
	 
	// 추가된 경우 선지급금, 남은금액, 계산용남은금액 추가
	// 계산용남은금액이 0 인 경우만 한번만 세팅
	if (sRowType == Dataset.ROWTYPE_INSERT  )		//&& leftAmt == 0
	{	
		ds_master.setColumn(ds_master.rowposition,"남은금액",prepaidAmt);
		ds_master.setColumn(ds_master.rowposition,"작업용남은금액",prepaidAmt);
	}
	
	leftAmt = toNumber(ds_master.getColumn(ds_master.rowposition,"남은금액"),0);		
	fWrokAmt = toNumber(ds_master.getColumn(ds_master.rowposition,"작업용남은금액"),0);		
	
	// 작업용남은금액이 0 이거나 남은금액과 틀린경우
	if ( fWrokAmt == 0 || leftAmt != fWrokAmt )
	{
		fWrokAmt = ds_master.getColumn(ds_master.rowposition,"남은금액");
	}
	
	//현재금액 합계
	for (var i = 1; i < 13; i++)
	{
		tmpV = toNumber(ds_master.getColumn(ds_master.rowposition,"선지급" + i + "월"),0);
		 
		prepaidAmtSum = prepaidAmtSum + tmpV;
		 
	}
	
	//이전금액 합계
	prepaidAmtSumOld = prepaidAmtSum + toNumber(oldAmt,0) - toNumber(newAmt,0);
	
	// 남은금액 = 작업용 남은금액 + 이전금액 - 현재금액
	if ( prepaidAmtSumOld == prepaidAmtSum )
	{	
		ds_master.setColumn(ds_master.rowposition,"남은금액",fWrokAmt - prepaidAmtSum);
	} else {
		ds_master.setColumn(ds_master.rowposition,"남은금액",fWrokAmt + prepaidAmtSumOld - prepaidAmtSum);
	}
	
	if (sRowType <> Dataset.ROWTYPE_INSERT && (fWrokAmt + prepaidAmtSumOld - prepaidAmtSum) == 0 ) {
		ds_master.setColumn(ds_master.rowposition,"상태",1);
		ds_master.setColumn(ds_master.rowposition,"최종상태",1);
	}else{
		ds_master.setColumn(ds_master.rowposition,"상태",0);
		ds_master.setColumn(ds_master.rowposition,"최종상태",0);
	}
	
// 	
// 	var forCal = 0;
// 	var leftA = toNumber(ds_master.getColumn(ds_master.rowposition,"남은금액"),0);
// 	
// 	if (sRowType == Dataset.ROWTYPE_INSERT && leftA == 0 ) {
// 		forCal = toNumber(ds_master.getColumn(ds_master.rowposition,"선지급금"),0);
// 	}else{
// 		forCal = leftA;
// 	}
// 	
// 	var sum = forCal+money;
// 	
// 	ds_master.setColumn(ds_master.rowposition,"남은금액",sum);
	


}


