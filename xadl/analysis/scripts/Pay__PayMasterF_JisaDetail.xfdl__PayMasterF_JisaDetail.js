/********************************************************************************
 * Name			: PayMasterF_JisaDetail.xfdl
 * Title		: 수수료지급_지사명세
 * Desc			: 수수료지급_지사명세
 * 작성자		: JM,Oh
 * 작성일		: 2017.07.25
 * 변경사항    : 
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; // 공통함수 호출
  
var fv_sCdDept = "";
var fv_deptLevel = 2;
var fv_deptCode  = "0000000001"; // 회사전체..코드

// 날짜 변수 설정
var today, firstDate;
var bToday, b2Today, bFirstDate, bLastDate;
var aToday;

// 폼명
var frmName = "PayMasterF_JisaDetail";

// 재조회시 변경체크 패스
var tNocheck = false;

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo) {
	gfn_loadForm(obj);
	
	//공통코드 설정
	var param = [
		{code:"HU202",	dsName:"ds_worked",		selecttype:"A", targetObj:div_search.cbo_worked}	// 재직구분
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
	
	b2Today = Base.date.addMonth(today, -2);									// 2개월 전

    div_search.exOrg_dept.SetComboCnt = fv_deptLevel; // 콤보갯수변경
	div_search.cp_monthCal00.setData(today);
	
	// 항목조회
	//fn_searchObj(div_search.cp_monthCal00.getData());
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    ////////////////////////////////////////////////
   
    
    //1710 부터 제외
    if ( gv_LastMonth > '20171000')
    {
		exGrid00.setFormatColProperty(7, "size",100);	//당월환수잔액
		//exGrid00.setFormatColProperty(10, "size",0);	//유사수당
		exGrid00.setFormatColProperty(11, "size",0);	//현금시책
		//exGrid00.setFormatColProperty(14, "size",0);	//과표
		exGrid00.setFormatColProperty(17, "size",0);	//기지급액
		
		exGrid01.formatid = '';
    } else {
		exGrid01.formatid = '201709';
    }
    
    Div00.exGrid01.valid = "비고|required";
    //Div00.exGrid00.valid = "비고|required";
    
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
function fn_search(str) {

	var sDate = div_search.cp_monthCal00.getData();
	
	ds_input.setColumn(0,"권한",gv_orgAuthCode);
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list=ds_output"		// outDs
		, "업적년월="	+ sDate		// args 
		  + " 점포코드="	+ sCd_Dept
		, "fn_afterSearch"
		, false
		, false
		, true
		, str
	);
}

function fn_saveDetail(obj:Button,  e:ClickEventInfo)
{
	
	//엑셀업로드 내역이 있으면
	if ( ds_listExcel.rowcount > 0  && Div00.exGrid00.visible == true )
	{	
	
		for ( var row = 0 ; row < ds_list.rowcount ; row++ )
		{
			
			var sEmpcd = ds_list.getColumn(row,"사원코드").toString().trim();
		
			for ( j = 0; j < ds_listExcel.rowcount; j++ )
			{
				
				var sEmpcdExcel = comSys.transZeroToEmpty(ds_listExcel.getColumn(j,"사원코드")).toString().trim();
				

				if (sEmpcd == sEmpcdExcel)
				{
					var dWonJang     = ds_list.getColumn(row,"원장수수료");
					var dUpJeokAuto  = ds_list.getColumn(row, "업적수수료_자동");
					var dUpJeok 	 = comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "지급수수료"));
									    
					//원장수수료 <= 0 : 지급수수료 입력하면 안됨.
					//원장수수료 > 0 : 업적수수료 = 0 이면 지급수수료는 원장수수료의 50% ~ 100% 사이
					//                   업적수수료 <> 0 이면 업적수수료 + 지급수수료는 원장수수료의 100% 를 넘을 수 없다.
					if ( dWonJang <= 0  && dUpJeok <> 0 )	{
						alert("원장수수료가 0 또는 음수인 경우 지급수수료는 추가할 수 없습니다. 세전기타로 입력하세요. 해당사원 : " + sEmpcdExcel + " ");
						return;
					} else {
						if ( dUpJeokAuto == 0 && dUpJeok <> 0 && (dUpJeok < dWonJang / 2 || dUpJeok > dWonJang))	{
							alert("업적수수료가 0 인 경우 지급수수료는 원장수수료의 50~100% 로 설정해야합니다. 해당사원 : " + sEmpcdExcel + " ");
							return;
						}
					}
				}
			}			
		}		
		
		fn_saveDetailBatch1();
	} 
	else
	{

		for ( var i = 0 ; i < ds_listDetail.rowcount ; i++)
		{
			if (ds_listDetail.getRowType(i) == 2 || ds_listDetail.getRowType(i) == 4)
			{
				var tSeqX = ds_listDetail.getColumn(i,"항목코드");
				
				var tRowX = ds_objCD.findRow( "항목코드", tSeqX );
				
				//trace(tRowX);

				
				var tTextX = ds_objCD.getColumn(tRowX,"수당항목명1");
								
				var tResultX = false;
				
				if ( tTextX == '지급수수료' || tTextX == '기타세전수수료' || tTextX == '기타세후수수료' || tTextX == '세후경비(경리)' )
				{
					tResultX = true;
				}
				
				if ( tResultX == false )
				{
					alert("지사항목만 추가/변경 할 수 있습니다.");
					return;
				}
				
			}
			
		}
		
// 		trace("OK");
// 		return;
		
		var row = ds_list.rowposition;
		
		var dWonJang     = ds_list.getColumn(row,"원장수수료");
		var dUpJeokAuto  = ds_list.getColumn(row, "업적수수료_자동");
		var dUpJeok = 0;	//ds_list.getColumn(row, "업적수수료_수동");
		var tValue1 = 0.0;
		var tValue2 = 0.0;
		var tValue3 = "";
		var tValue5 = "";
		
		for ( var i = 0 ; i < ds_listDetail.rowcount ; i++)
		{
			tValue1 = ds_listDetail.getColumn(i,"항목코드");
			
			for ( var j = 0 ; j < ds_objCD.rowcount ; j++)
			{
				tValue2 = ds_objCD.getColumn(j,"항목코드");
				
				if ( tValue1 == tValue2 )
				{
					tValue3 = ds_objCD.getColumn(j,"항목구분");
					tValue5 = ds_objCD.getColumn(j,"수당항목명1");
					break;
				}
			}

			if ( tValue3 == "B" ) {	//세전
				if ( tValue5 == "지급수수료" )
				{
					dUpJeok = dUpJeok + ds_listDetail.getColumn(i,"금액");
				}
				
			} 
			
			tValue3 = "";
		}		
		
		//원장수수료 <= 0 : 지급수수료 입력하면 안됨.
		//원장수수료 > 0 : 업적수수료 = 0 이면 지급수수료는 원장수수료의 50% ~ 100% 사이
		//                   업적수수료 <> 0 이면 업적수수료 + 지급수수료는 원장수수료의 100% 를 넘을 수 없다.
		if ( dWonJang <= 0  && dUpJeok <> 0 )	{
			alert("원장수수료가 0 또는 음수인 경우 지급수수료는 추가할 수 없습니다. 세전기타로 입력하세요.");
			return;
		} else {
			if ( dUpJeokAuto == 0 && dUpJeok <> 0 && (dUpJeok < dWonJang / 2 || dUpJeok > dWonJang))	{
				alert("업적수수료가 0 인 경우 지급수수료는 원장수수료의 50~100% 로 설정해야합니다.");
				return;
			} 
		}
		
		fn_save();
	}
}

/**
 * 저장 호출
 */
function fn_save(str,nrow) {
	
	// 밸리데이션 체크
    if(!comValid.isValid(Div00.exGrid01)) return;
	
	// 저장 확인 메세지	
	if (str != "PASS" && !comSys.showMsg("C0001","Q")) 
	{ 	
		return;
	} else {
		str = "PASS";
	} 	

	 
	var row = ds_list.rowposition;
	var pay = new Array();
	
	if (row != nrow && comSys.transZeroToEmpty(nrow) > 0) {
		row = nrow;
	}
	
	//var dYusa   = 0;	//ds_list.getColumn(row, "유사수당");
	var dSejeon = 0;	//ds_list.getColumn(row, "세전기타_수동");
	var dSehu   = 0;	//ds_list.getColumn(row, "세후기타_수동");
	var dSehuKL   = 0;	//ds_list.getColumn(row, "세후경비_경리");
	var dUpJeok   = 0;	//ds_list.getColumn(row, "업적수수료_수동");
	var tValue1 = 0.0;
	var tValue2 = 0.0;
	var tValue3 = "";
	var tValue5 = "";
	
	for ( var i = 0 ; i < ds_listDetail.rowcount ; i++)
	{
		tValue1 = ds_listDetail.getColumn(i,"항목코드");
		
		for ( var j = 0 ; j < ds_objCD.rowcount ; j++)
		{
			tValue2 = ds_objCD.getColumn(j,"항목코드");
			
			if ( tValue1 == tValue2 )
			{
				tValue3 = ds_objCD.getColumn(j,"항목구분");
				tValue5 = ds_objCD.getColumn(j,"수당항목명1");
				break;
			}
			//trace("j"+j);
		}
		
// 		if ( tValue3 == "A" ) {		//유사수당
// 			dYusa = dYusa + ds_listDetail.getColumn(i,"금액");
// 		} else
		 
		if ( tValue3 == "B" ) {	//세전
			if ( tValue5 == "지급수수료" )
			{
				dUpJeok = dUpJeok + ds_listDetail.getColumn(i,"금액");
			} else {
				dSejeon = dSejeon + ds_listDetail.getColumn(i,"금액");
			}
			
		} else if ( tValue3 == "C" ) {	//세후
			if ( tValue5 == "기타세후수수료" )		//세후경비(경리)
			{
				dSehu = dSehu + ds_listDetail.getColumn(i,"금액");
			} else {
				dSehuKL = dSehuKL + ds_listDetail.getColumn(i,"금액");
			}			
		}
		
		tValue3 = "";
	}
	
	//trace(dYusa);
	//trace(dSejeon);
	//trace(dSehu);
	
	var sDate = div_search.cp_monthCal00.getData();
	
	if ( sDate < '201710')
	{
	
		pay[0]  = parseInt(ds_list.getColumn(row,"업적수수료_자동"));
		pay[1]  = dUpJeok;		//parseInt(ds_list.getColumn(row,"업적수수료_수동"));
		pay[2]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
		pay[3]  = parseInt(ds_list.getColumn(row,"유사수당_세금공제"));
		pay[4]  = parseInt(ds_list.getColumn(row,"현금시책_세금미공제"));
		pay[5]  = parseInt(ds_list.getColumn(row,"현금시책_세금공제"));
		pay[6]  = parseInt(ds_list.getColumn(row,"세전기타_자동"));
		pay[7]  = dSejeon;		//parseInt(ds_list.getColumn(row,"세전기타_수동"));
		pay[8]  = pay[0] + pay[1] + pay[3] + pay[5] + pay[6] + pay[7]; // 수수료계
		pay[9]  = Math.floor(pay[8] * 0.03 / 10) * 10; // 소득세
		pay[10]  = Math.floor(pay[9] * 0.10 / 10) * 10; // 주민세
		pay[11]  = pay[8] - pay[9] - pay[10]; // 차인지급액
		pay[12] = parseInt(ds_list.getColumn(row,"세후기타_자동"));
		pay[13] = dSehu;		//parseInt(ds_list.getColumn(row,"세후기타_수동"));
		pay[14] = dSehuKL;		//parseInt(ds_list.getColumn(row,"세후경비_경리"));
		
		//적립금액은 업적수수료_자동+지급수수료(업적수수료_수동)에서 계산/시책금액(유사수당+현금시책)은 제외, 세전기타지급/공제금액 도 제외+ pay[6] + pay[7]
		pay[15] = parseInt((pay[0] + pay[1] ) * parseInt(ds_list.getColumn(row,"적립율")) / 100);	

		pay[16] = pay[11] + pay[12] + pay[13] + pay[14] - pay[15]; // 수수료 총액

		pay[17] = pay[5] - (Math.floor(pay[5] * 0.03 / 10) * 10)-((Math.floor(pay[5] * 0.03 / 10) * 10) * 0.1) + pay[4]; // 기지급액
		pay[18] = -1 * (pay[17]  - (Math.floor(pay[3] * 0.03 / 10) * 10) - ((Math.floor(pay[3] * 0.03 / 10) * 10) * 0.1) + pay[2]); // 기지급액 + pay[3] 제외

		pay[19] = pay[16] + pay[18]; // 실지급액
		
	} else {
		
		//시책 제외
		pay[0]  = parseInt(ds_list.getColumn(row,"업적수수료_자동"));
		pay[1]  = dUpJeok;		//parseInt(ds_list.getColumn(row,"업적수수료_수동"));
		//pay[2]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
		//pay[3]  = parseInt(ds_list.getColumn(row,"유사수당_세금공제"));
		//pay[4]  = parseInt(ds_list.getColumn(row,"현금시책_세금미공제"));
		//pay[5]  = parseInt(ds_list.getColumn(row,"현금시책_세금공제"));
		pay[2]  = parseInt(ds_list.getColumn(row,"세전기타_자동"));					//pay[6]
		pay[3]  = dSejeon;		//parseInt(ds_list.getColumn(row,"세전기타_수동"));	//pay[7]
		pay[4]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
		pay[5]  = parseInt(ds_list.getColumn(row,"전월미환수잔액"));
		// 수수료계
		pay[6]  = pay[0] + pay[1] + pay[2] + pay[3] + pay[5];		//pay[0] + pay[1] + pay[3] + pay[5] + pay[6] + pay[7]; 		//pay[8]			
		//과표	= 수수료계 + 유사수당	
		pay[7]  = pay[6] + pay[4];				
		// 소득세
		pay[8]  = Math.floor(pay[7] * 0.03 / 10) * 10; 						//pay[9]
		// 주민세
		pay[9]  = Math.floor(pay[8] * 0.10 / 10) * 10; 						//pay[10]
		
		// 과표가 음수이면 세금 0 처리
		if ( pay[7] < 0 )
		{
			pay[8] = 0;
			pay[9] = 0;
		}
		
		//소득세가 1000 미만은 0 처리
		if ( pay[8] < 1000 )
		{
			pay[8] = 0;
			pay[9] = 0;
		}
		
		// 차인지급액	= 과표가 아닌 유사수당을 뺀 수수료계으로 계산			
		pay[10]  = pay[6] - pay[8] - pay[9]; 						//pay[11]  = pay[8] - pay[9] - pay[10]
		pay[11]  = parseInt(ds_list.getColumn(row,"세후기타_자동"));				//pay[12]
		pay[12] = dSehu;		//parseInt(ds_list.getColumn(row,"세후기타_수동"));		//pay[13]
		pay[13] = dSehuKL;		//parseInt(ds_list.getColumn(row,"세후경비_경리"));	//pay[14]
		
		//적립금액은 업적수수료_자동+지급수수료(업적수수료_수동)에서 계산/시책금액(유사수당+현금시책)은 제외, 세전기타지급/공제금액 도 제외+ pay[6] + pay[7]
		//세전기타_수동 포함 20180625
		pay[14] = parseInt((pay[0] + pay[1] + pay[3]) * parseInt(ds_list.getColumn(row,"적립율")) / 100) + ds_list.getColumn(row,"수기적립금");	//pay[15]
		
		
		//수수료계가 0이거나 음수이면 적립금 0 처리, 수기적립금은 유지
		if ( pay[6] <= 0 )
		{
			pay[14] = ds_list.getColumn(row,"수기적립금");
		}
		// 수수료 총액	= 실지급액
		pay[15] = pay[10] + pay[11] + pay[12] + pay[13] - pay[14]; 		//pay[16] = pay[11] + pay[12] + pay[13] + pay[14] - pay[15]
		
		// 실지급액일 음수이면 0처리
		if ( pay[15] <= 0 )
		{
			pay[15] = 0;
		}
		
		//pay[17] = pay[5] - (Math.floor(pay[5] * 0.03 / 10) * 10)-((Math.floor(pay[5] * 0.03 / 10) * 10) * 0.1) + pay[4]; // 기지급액	//pay[17]
		//pay[18] = -1 * (pay[17]  - (Math.floor(pay[3] * 0.03 / 10) * 10) - ((Math.floor(pay[3] * 0.03 / 10) * 10) * 0.1) + pay[2]); // 기지급액 + pay[3] 제외
		//pay[19] = pay[16] + pay[18]; // 실지급액		//pay[19] = pay[16] + pay[18]
		
		//수수료계가 0이거나 음수인 경우에 세후금액이 음수인 경우
		if ( pay[6] <= 0 && pay[12] < 0)
		{
			alert("수당계가 0 또는 음수인 경우 세후기타지급공제 금액은 음수를 입력할 수 없습니다!");
			return;
		}
		
		//수수료계가 양수인 경우에 세후금액은 소득세 pay[8] ,주민세 pay[9] ,세후(경리) pay[13],적립금 pay[14] 을 제하고 실지급액을 초과하지 않는다.
		if ( pay[6] > 0 && pay[12] > 0)		
		{
			if ( pay[6] - pay[8] - pay[9] + pay[13] - pay[14] < pay[12] )
			{
				alert("수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !");
				return;
			}
		} else if ( pay[6] > 0 && pay[12] < 0 )
		{
			if ( pay[6] - pay[8] - pay[9] + pay[13] - pay[14] + pay[12] < 0 ) 
			{
				alert("수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !");
				return;
			}
		}
	}
	
	
	if ( sDate < '201710')
	{
		//ds_list.setColumn(row,"유사수당",pay[2]);
		ds_list.setColumn(row,"업적수수료_수동",pay[1]);
		ds_list.setColumn(row,"세전기타_수동",pay[7]);
		ds_list.setColumn(row,"세후기타_수동",pay[13]);
		ds_list.setColumn(row,"세후경비_경리",pay[14]);
		ds_list.setColumn(row,"적립금",pay[15]);
		ds_list.setColumn(row,"수수료계",pay[8]);
		ds_list.setColumn(row,"소득세",pay[9]);
		ds_list.setColumn(row,"주민세",pay[10]);
		ds_list.setColumn(row,"차인지급액",pay[11]);
		ds_list.setColumn(row,"수수료총액",pay[16]);
		ds_list.setColumn(row,"기지급액",pay[18]);
		ds_list.setColumn(row,"실지급액",pay[19]);
	} else {
	
		ds_list.setColumn(row,"업적수수료_수동",pay[1]);
		ds_list.setColumn(row,"세전기타_수동",pay[3]);
		ds_list.setColumn(row,"세후기타_수동",pay[12]);
		ds_list.setColumn(row,"세후경비_경리",pay[13]);
		ds_list.setColumn(row,"적립금",pay[14]);
		ds_list.setColumn(row,"수수료계",pay[6]);
		ds_list.setColumn(row,"과표계",pay[7]);
		ds_list.setColumn(row,"소득세",pay[8]);
		ds_list.setColumn(row,"주민세",pay[9]);
		ds_list.setColumn(row,"차인지급액",pay[10]);
		ds_list.setColumn(row,"수수료총액",pay[15]);
		//ds_list.setColumn(row,"기지급액",pay[18]);
		ds_list.setColumn(row,"실지급액",pay[15]);
	}
   	
	// 저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_listDetail)) {
		comSys.showMsg("I0010","I");
		return;
	}
    
	
	if (str == "PASS"){
		fsp_clear();
		fsp_addSave(
			"pay:" + frmName + "_allowObj_i"	// insert
			, "pay:" + frmName + "_allowObj_i"	// update
			, "pay:" + frmName + "_allowObj_d"	// delete
			, ""								// flag column 명
			, ""								// key sql id
			, 0									// key 증가 값
			, "" 
			, 0 
			, "N"								// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_listDetail:U"	// inDs
			, ""							// outDs
			, "등록사원코드=" + gv_userId	// args
			, "fn_afterSave"
			, false
		);
	}
}

function fn_saveDetailBatch1(){
	var sDate = div_search.cp_monthCal00.getData();
	
	fsp_clear();
	fsp_addMulti("pay:" + frmName + "_allowObj_Check", "", 0, "", "B");	
	fsp_callService(
		""
		, ""
		, "ds_input=ds_listExcel"	// inDs
		, ""							// outDs
		, "업적년월=" + sDate + " 등록사원코드=" + gv_userId	// args
		, "fn_saveDetailBatch"
		, false
	);
}



/**
 * 해당 데이터셋의 지정한 칼럼에 데이터 존재여부 확인
 * @param ds {Dataset} : 검색할 데이터셋
 * @param col {String} : 검색할 칼럼명
 * @param val {String} : 검색할 값
 * @param empty {boolean} : undefined, null 체크여부
 * return 데이터 존재 시 : true, 없는경우 : false
 
 * ex1) fn_isChkRow(ds_list,"계약코드","",true);
 * ex2) fn_isChkRow(ds_list,"마감일자","",false);
*/
function fn_isChkRow(ds,col,val,empty){
    //  undefined, null 체크
    if(empty){
        if(fn_isChkRow(ds,col,undefined,false)){
            return true;
        }
        
        if(fn_isChkRow(ds,col,null,false)){
            return true;
        }
    }
    
    return (ds.findRow(col, val) != -1) ? true : false;
}
//엑셀 일괄 업로드 저장
function fn_saveDetailBatch()
{


	// 밸리데이션 체크 -- 그리드 edittype이 'none'인 경우 밸리데이션 체크가 불가하여 
	//						동적으로 edittype을 설정하고 체크가 끝난후 다시 원상태로 복귀시킴
	// 지급수수료+세전기타지급공제+세후기타지급공제 = 0 이면 밸리데이션 체크 못하도록 설정 
	for ( j = 0; j < ds_listExcel.rowcount; j++ )
	{
		var check = new Array();	
		check[1]  = parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "지급수수료")));
		check[2]  = parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세전기타지급공제")));
		check[3]  = parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세후기타지급공제")));
		 
		check[4]  = check[1]+check[2]+check[3];
		if (check[4]<>0) {
			if(Base.isEmpty(ds_listExcel.getColumn(j,"비고"))){
				comSys.showMsg("비고는 필수입력항목 입니다.","w");
				ds_listExcel.rowposition = j;
				return;
			}
		}
	}
	// 저장 확인 메세지	
	if (!comSys.showMsg("C0001","Q")) return;
 	
	var sDate = div_search.cp_monthCal00.getData();
	
	for ( var row = 0; row < ds_list.rowcount; row++ )
	{
		var sEmpcd = ds_list.getColumn(row,"사원코드").toString().trim();
		
		for ( var j = 0; j < ds_listExcel.rowcount; j++ )
		{			
			var sEmpcdExcel = comSys.transZeroToEmpty(ds_listExcel.getColumn(j,"사원코드")).toString().trim();

			if (sEmpcd == sEmpcdExcel)
			{
				var pay = new Array();	
				
				if ( sDate < '201710')
				{
					pay[0]  = parseInt(ds_list.getColumn(row,"업적수수료_자동"));
					pay[1]  = parseInt(ds_list.getColumn(row,"업적수수료_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "지급수수료")));		//parseInt(ds_list.getColumn(row,"업적수수료_수동"));
					pay[2]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
					pay[3]  = parseInt(ds_list.getColumn(row,"유사수당_세금공제"));
					pay[4]  = parseInt(ds_list.getColumn(row,"현금시책_세금미공제"));
					pay[5]  = parseInt(ds_list.getColumn(row,"현금시책_세금공제"));
					pay[6]  = parseInt(ds_list.getColumn(row,"세전기타_자동"));
					pay[7]  = parseInt(ds_list.getColumn(row,"세전기타_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세전기타지급공제")));		//parseInt(ds_list.getColumn(row,"세전기타_수동"));
					pay[8]  = pay[0] + pay[1] + pay[3] + pay[5] + pay[6] + pay[7]; // 수수료계
					pay[9]  = Math.floor(pay[8] * 0.03 / 10) * 10; // 소득세
					pay[10] = Math.floor(pay[9] * 0.10 / 10) * 10; // 주민세
					pay[11] = pay[8] - pay[9] - pay[10]; // 차인지급액
					pay[12] = parseInt(ds_list.getColumn(row,"세후기타_자동"));
					pay[13] = parseInt(ds_list.getColumn(row,"세후기타_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세후기타지급공제")));		//parseInt(ds_list.getColumn(row,"세후기타_수동"));
					pay[14] = parseInt(ds_list.getColumn(row,"세후경비_경리"));
					
					//적립금액은 업적수수료_자동+지급수수료(업적수수료_수동)에서 계산/시책금액(유사수당+현금시책)은 제외, 세전기타지급/공제금액 도 제외+ pay[6] + pay[7]
					pay[15] = -parseInt((pay[0] + pay[1] ) * parseInt(ds_list.getColumn(row,"적립율")) / 100);	

					pay[16] = pay[11] + pay[12] + pay[13] + pay[14] + pay[15]; // 수수료 총액

					pay[17] = pay[5] - (Math.floor(pay[5] * 0.03 / 10) * 10)-((Math.floor(pay[5] * 0.03 / 10) * 10) * 0.1) + pay[4]; // 기지급액
					pay[18] = -1 * (pay[17] + pay[3] - (Math.floor(pay[3] * 0.03 / 10) * 10) - ((Math.floor(pay[3] * 0.03 / 10) * 10) * 0.1) + pay[2]); // 기지급액

					pay[19] = pay[16] + pay[18]; // 실지급액
				} else {					
										
					//시책 제외
					pay[0]  = parseInt(ds_list.getColumn(row,"업적수수료_자동"));
					pay[1]  = parseInt(ds_list.getColumn(row,"업적수수료_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "지급수수료")));		//parseInt(ds_list.getColumn(row,"업적수수료_수동"));
					//pay[2]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
					//pay[3]  = parseInt(ds_list.getColumn(row,"유사수당_세금공제"));
					//pay[4]  = parseInt(ds_list.getColumn(row,"현금시책_세금미공제"));
					//pay[5]  = parseInt(ds_list.getColumn(row,"현금시책_세금공제"));
					pay[2]  = parseInt(ds_list.getColumn(row,"세전기타_자동"));					//pay[6]
					pay[3]  = parseInt(ds_list.getColumn(row,"세전기타_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세전기타지급공제")));		//parseInt(ds_list.getColumn(row,"세전기타_수동"));	//pay[7]
					pay[4]  = parseInt(ds_list.getColumn(row,"유사수당_세금미공제"));
					pay[5]  = parseInt(ds_list.getColumn(row,"전월미환수잔액"));
					// 수수료계
					pay[6]  = pay[0] + pay[1] + pay[2] + pay[3] + pay[5];		//pay[0] + pay[1] + pay[3] + pay[5] + pay[6] + pay[7]; 		//pay[8]			
					// 과표	= 수수료계 + 유사수당
					pay[7]  = pay[6] + pay[4];	
					// 소득세
					pay[8]  = Math.floor(pay[7] * 0.03 / 10) * 10; 						//pay[9]
					// 주민세
					pay[9]  = Math.floor(pay[8] * 0.10 / 10) * 10; 						//pay[10]
					
					// 과표가 음수이면 세금 0 처리
					if ( pay[7] < 0 )
					{
						pay[8] = 0;
						pay[9] = 0;
					}
					
					//소득세가 1000 미만은 0 처리
					if ( pay[8] < 1000 )
					{
						pay[8] = 0;
						pay[9] = 0;
					}					
					// 차인지급액
					pay[10]  = pay[6] - pay[8] - pay[9]; 							//pay[11]  = pay[8] - pay[9] - pay[10]
					pay[11]  = parseInt(ds_list.getColumn(row,"세후기타_자동"));				//pay[12]
					pay[12]  = parseInt(ds_list.getColumn(row,"세후기타_수동")) + parseInt(comSys.transZeroToEmpty(ds_listExcel.getColumn(j, "세후기타지급공제")));		//parseInt(ds_list.getColumn(row,"세후기타_수동"));		//pay[13]
					pay[13]  = parseInt(ds_list.getColumn(row,"세후경비_경리"));		//parseInt(ds_list.getColumn(row,"세후경비_경리"));	//pay[14]
					
					//적립금액은 업적수수료_자동+지급수수료(업적수수료_수동)에서 계산/시책금액(유사수당+현금시책)은 제외, 세전기타지급/공제금액 도 제외+ pay[6] + pay[7]
					//세전기타 수동 추가 20180625
					pay[14] = parseInt((pay[0] + pay[1] + pay[3] ) * parseInt(ds_list.getColumn(row,"적립율")) / 100) + ds_list.getColumn(row,"수기적립금");	//pay[15]
					
					//수수료계가 0이거나 음수이면 적립금 0 처리, 수기적립금은 유지
					if ( pay[6] <= 0 )
					{
						pay[14] = ds_list.getColumn(row,"수기적립금");
					}
					// 수수료 총액	= 실지급액
					pay[15] = pay[10] + pay[11] + pay[12] + pay[13] - pay[14]; 		//pay[16] = pay[11] + pay[12] + pay[13] + pay[14] - pay[15]
					
					// 실지급액일 음수이면 0처리
					if ( pay[15] <= 0 )
					{
						pay[15] = 0;
					}

					//pay[17] = pay[5] - (Math.floor(pay[5] * 0.03 / 10) * 10)-((Math.floor(pay[5] * 0.03 / 10) * 10) * 0.1) + pay[4]; // 기지급액	//pay[17]
					//pay[18] = -1 * (pay[17]  - (Math.floor(pay[3] * 0.03 / 10) * 10) - ((Math.floor(pay[3] * 0.03 / 10) * 10) * 0.1) + pay[2]); // 기지급액 + pay[3] 제외
					//pay[19] = pay[16] + pay[18]; // 실지급액		//pay[19] = pay[16] + pay[18]
					
					//수수료계가 0이거나 음수인 경우에 세후금액이 음수인 경우
					if ( pay[6] <= 0 && pay[12] < 0)
					{
						alert("수당계가 0 또는 음수인 경우 세후기타지급공제 금액은 음수를 입력할 수 없습니다!");
						
						ds_listExcel.clearData();
						ds_list.clearData();
						
						Div00.exGrid01.visible = true;
						Div00.exGrid00.visible = false;
						
						fn_search();
						return;
					}
					
					//수수료계가 양수인 경우에 세후금액은 소득세 pay[8] ,주민세 pay[9] ,세후(경리) pay[13],적립금 pay[14] 을 제하고 실지급액을 초과하지 않는다.
					if ( pay[6] > 0 && pay[12] > 0)		
					{
						if ( pay[6] - pay[8] - pay[9] + pay[13] - pay[14] < pay[12] )
						{
							alert("수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !");
							
							ds_listExcel.clearData();
							ds_list.clearData();
							
							Div00.exGrid01.visible = true;
							Div00.exGrid00.visible = false;
							
							fn_search();
							return;
						}
					} else if ( pay[6] > 0 && pay[12] < 0 )
					{
						if ( pay[6] - pay[8] - pay[9] + pay[13] - pay[14] + pay[12] < 0 )
						{
							alert("수당계가 양수인 경우 세후기타지급공제 금액은 수당계-원천세-세후(경리)-적립금 을 초과할 수 없습니다 !");
							
							ds_listExcel.clearData();
							ds_list.clearData();
							
							Div00.exGrid01.visible = true;
							Div00.exGrid00.visible = false;
							
							fn_search();
							return;
						}
					}
				
					if ( sDate < '201710')
					{
						//ds_list.setColumn(row,"유사수당",pay[2]);
						ds_list.setColumn(row,"업적수수료_수동",pay[1]);
						ds_list.setColumn(row,"세전기타_수동",pay[7]);
						ds_list.setColumn(row,"세후기타_수동",pay[13]);
						ds_list.setColumn(row,"세후경비_경리",pay[14]);
						ds_list.setColumn(row,"적립금",pay[15]);
						ds_list.setColumn(row,"수수료계",pay[8]);
						ds_list.setColumn(row,"소득세",pay[9]);
						ds_list.setColumn(row,"주민세",pay[10]);
						ds_list.setColumn(row,"차인지급액",pay[11]);
						ds_list.setColumn(row,"수수료총액",pay[16]);
						ds_list.setColumn(row,"기지급액",pay[18]);
						ds_list.setColumn(row,"실지급액",pay[19]);
					} else {
						ds_list.setColumn(row,"업적수수료_수동",pay[1]);
						ds_list.setColumn(row,"세전기타_수동",pay[3]);
						ds_list.setColumn(row,"세후기타_수동",pay[12]);
						ds_list.setColumn(row,"세후경비_경리",pay[13]);
						ds_list.setColumn(row,"적립금",pay[14]);
						ds_list.setColumn(row,"수수료계",pay[6]);
						ds_list.setColumn(row,"과표계",pay[7]);
						ds_list.setColumn(row,"소득세",pay[8]);
						ds_list.setColumn(row,"주민세",pay[9]);
						ds_list.setColumn(row,"차인지급액",pay[10]);
						ds_list.setColumn(row,"수수료총액",pay[15]);
						//ds_list.setColumn(row,"기지급액",pay[18]);
						ds_list.setColumn(row,"실지급액",pay[15]);
					}
				}
			}			
		}
	}
	
		
   
    	
		fsp_clear();
		fsp_addMulti("pay:" + frmName + "_allowObj_Excel_i", "", 0, "", "B");	
		fsp_callService(
			""
			, ""
			, "ds_input=ds_listExcel"	// inDs
			, ""							// outDs
			, "업적년월=" + sDate + " 등록사원코드=" + gv_userId	// args
			, "fn_afterSave"
			, false
		);

}

/**
 * 본사마감 후처리 - 명세서 데이터 생성
 */
function fn_closePay() {
	var sDate = div_search.cp_monthCal00.getData();
		
	fsp_clear();
	fsp_addSingle("pay:" + frmName + "_close", "", 0, "N");
	// 서버 호출 
	fsp_callService(
		""
		, ""
		, "ds_input="					// inDs
		, ""							// outDs
		, "업적년월=" 		+ sDate
		  + " 등록사원코드="	+ gv_userId	// args
		, "fn_afterClose"
		, false
	);
}

/**
 * 삭제 호출
 */
function fn_delete() {
	
}

/**
 * 엑셀 호출
 */
function fn_excel() {
	var sGrid;							// 그리드명
	var sSheetName = "Sheet1";			// 시트명
	var sFileName = "수수료지급 지사상세 내역";	// 파일명
  
	if(comSys.showMsg("엑셀 Export 작업을 진행하시겠습니까?", "Q")) { 
		comSys.exportExcel2(exGrid00, sFileName, sSheetName);   
	}   
}

/*===============================================================================
 * 4.CALLBACK 콜백 처리부분
 *=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) {
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);

	//1710 부터 제외
    if ( div_search.cp_monthCal00.cal_Month.value > '20171000')
    {
		exGrid00.setFormatColProperty(7, "size",100);		//당월환수잔액
		//exGrid00.setFormatColProperty(10, "size",0);		//유사수당
		exGrid00.setFormatColProperty(11, "size",0);	//현금시책
		//exGrid00.setFormatColProperty(14, "size",0);	//과표
		exGrid00.setFormatColProperty(17, "size",0);	//기지급액
		
		exGrid01.formatid = '';
		
    } else {
		exGrid00.setFormatColProperty(7, "size",0);		//당월환수잔액
		//exGrid00.setFormatColProperty(10, "size",90);		//유사수당
		exGrid00.setFormatColProperty(11, "size",90);	//현금시책
		//exGrid00.setFormatColProperty(14, "size",100);	//과표
		exGrid00.setFormatColProperty(17, "size",100);	//기지급액
		
		exGrid01.formatid = '201709';
    }
    
    //작업하던 ROW 선택
    ds_list.rowposition = TrId;
	
	var sDate = div_search.cp_monthCal00.getData();
	
	sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
	
	fsp_clear();
	fsp_addSearch("pay:PayMasterF_JisaSum_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"		// inDs
		, "ds_list00=ds_output"		// outDs
		, "업적년월="	+ sDate		// args 
		  + " 점포코드="	+ sCd_Dept
		, "fn_afterSearchJisa"
		, true
	);
	
	//fn_searchObj();
	
	Div00.exGrid01.visible = true;
	Div00.exGrid00.visible = false;
	
	
}

function fn_afterSearchJisa(ErrorCode, ErrorMsg) {


	ds_list00.rowposition = -1;
	
	//trace("HERE55");
	
	fn_searchObj();	
	
}

function fn_afterSearchDetail(ErrorCode, ErrorMsg) {

	//trace("HERE4");
	
	var sRow		= ds_list.rowposition;
	var sDate		= ds_list.getColumn(sRow, "업적년월");
	var sSawonCode	= ds_list.getColumn(sRow, "사원코드");

	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_allowObj_sj", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_listDetail00=ds_output"		// outDs
		, "업적년월="	+ sDate		
		  + " 사원코드="	+ sSawonCode	// args 
		, "fn_afterSearchDetail1"
		, true
	);
	
	
}

function fn_afterSearchDetail1(ErrorCode, ErrorMsg) {

	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_listDetail);
	Div01.sta_gridListCnt.text = comSys.getGridRowCntText(ds_listDetail00);
	
	//trace("HERE2");
}

//항목처리
function fn_afterSearchObj(ErrorCode, ErrorMsg) {

	ds_objCD.enableevent = false;
	ds_objCD.filter("항목구분!='A'");
	ds_objCD.enableevent = true;
	
	ds_objCDJisa.enableevent = false;
	ds_objCDJisa.filter("항목구분!='A'");
	ds_objCDJisa.enableevent = true;
	
	fn_searchObjJisa();
	
	//trace("1");
	//fn_searchDetail();

	
// 	var nRowCnt;
// 	nRowCnt = ds_objCD00.copyData(ds_objCD);
// 	
// 	var tValue;
// 	
// 	for ( var i = nRowCnt - 1; i >= 0 ; i-- )
// 	{
// 		
// 		tValue = ds_objCD00.getColumn(i,"항목구분");
// 		
// 		if ( tValue == "A" )
// 		{
// 			ds_objCD00.deleteRow(i);
// 		}
// 		
// 	}

}

function fn_afterSearchObjJisa(ErrorCode, ErrorMsg) {
	//trace("HERE");

}

/**
  * 저장 콜백
  */
function fn_afterSave(ErrorCode, ErrorMsg) {

	if(ErrorCode <> 0) {
	
		comSys.showMsg("E0002", "W", ["저장"]);
		
		tNocheck = true;		//변경시 알림없음. 오류건 재조회
		
		fn_search(ds_list.rowposition);
		
	} else {
	
		tNocheck = false;		//변경시 알림
		
		var sDate = div_search.cp_monthCal00.getData();
	
		fsp_clear();
		fsp_addSave(
			""							// insert
			, "pay:" + frmName + "_i"	// update
			, ""						// delete
			, ""						// flag column 명
			, ""						// key sql id
			, 0							// key 증가 값
			, "" 
			, 0 
			, "N"						// 실행타입
		);
		// 서버 호출
		
		fsp_callService(
			""
			, ""
			, "ds_input=ds_list:U"			// inDs
			, ""							// outDs
			, "지급일자=" + sDate + " 등록사원코드=" + gv_userId	// args
			, "fn_afterSave1"
			, false
		);
	}
	

}

/**
 * 저장 콜백
 */
function fn_afterSave1(ErrorCode, ErrorMsg) {

	if(ErrorCode <> 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("I0004", "I");
		
		fn_afterSearch();
		
		//trace("2");
		fn_searchDetail();

	}
}


/**
 * 기초자료 생성 콜백
 */
function fn_afterCreate(ErrorCode, ErrorMsg) {
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		comSys.showMsg("생성이 완료되었습니다.", "I");
		fn_search();
	}
}

/**
 * 마감 조회 콜백
 */
function fn_afterSearchMagam(){
	div_mgBonbu.sta_gridListCnt.text = comSys.getGridRowCntText(ds_mgList);
}

/**
 * 마감 처리 콜백
 */
function fn_afterMagam(ErrorCode, ErrorMsg, TrId) {
	trace(ErrorCode);
	
	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["저장"]);
	} else {
		if(TrId == "mgBonbu") {
			fn_closePay();
		} else {
			comSys.showMsg("정상 처리되었습니다.", "I");
		}
		
		fn_schMagam();
	}
}

/**
 * 본사마감 후처리 콜백
 */
function fn_afterClose(ErrorCode, ErrorMsg){
	if(ErrorCode > 0) {
		comSys.showMsg("본사 마감 처리 오류", "W", ["본사마감"]);
	} else {
		comSys.showMsg("본사 마감 처리가 완료되었습니다.", "I");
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


/**
 * 상세조회
 */
function fn_searchDetail() {
	var sRow		= ds_list.rowposition;
	var sDate		= ds_list.getColumn(sRow, "업적년월");
	var sSawonCode	= ds_list.getColumn(sRow, "사원코드");

	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_allowObj_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_listDetail=ds_output"		// outDs
		, "업적년월="	+ sDate		
		  + " 사원코드="	+ sSawonCode	// args 
		, "fn_afterSearchDetail"
		, true
	);
}

/**
 * 항목조회
 */ 
function fn_searchObj() {

	ds_objCD.clearData();
	
	var sRow	= ds_list.rowposition;
	var sDate	= ds_list.getColumn(sRow, "업적년월");

	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_obj_s_jisa", false);
	//fsp_addSearch("account:PayEtcDeductMaster_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""			// inDs
		, "ds_objCD=ds_output"	// outDs
		, "업적년월=" + sDate	// args
		, "fn_afterSearchObj"
		, true
	);
}

//본사
function fn_searchObjJisa() {

	ds_objCDJisa.clearData();
	
	var sRow	= ds_list.rowposition;
	var sDate	= ds_list.getColumn(sRow, "업적년월");

	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_obj_s", false);
	//fsp_addSearch("account:PayEtcDeductMaster_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""			// inDs
		, "ds_objCDJisa=ds_output"	// outDs
		, "업적년월=" + sDate	// args
		, "fn_afterSearchObjJisa"
		, true
	);
}


/**
 * 사원찾기 / 초기화
 */
function fn_schSawon(nActType, nDataset:Dataset, nCode, nName) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(0, nCode, rtn[0]);
			nDataset.setColumn(0, nName, rtn[1]);
		}
    } else {
		nDataset.setColumn(0, nCode, "");
		nDataset.setColumn(0, nName, "");
    }
}


/**
 * 마감 조회
 */
function fn_schMagam() {
	var sDate = div_search.cp_monthCal00.getData();

	fsp_clear();
	fsp_addSearch("pay:" + frmName + "_magam_s", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, "ds_input=ds_input"	// inDs
		, "ds_mgList=ds_output"	// outDs
		, "업적년월=" + sDate	// args
		, "fn_afterSearchMagam"
		, true
	);
}

/**
 * 마감 관리
 */
function fn_saveMg(divGbn, mgGbn1, mgGbn2) {
    var sDate = div_search.cp_monthCal00.getData();	// 업적년월
    var sOrgCD = fn_ogranLastVal();					// 점포코드
    
    var sSingleMulti	= ""; // "S" : 단일 건 처리, "M" : 여러 건을 처리
    var svcId			= ""; // Case 구분값
    var msg				= ""; // 확인 메세지
    var sGbn			= ""; // 프로시저 처리 상에서 이용되는 구분값
    var sDataset		= ""; // Dataset
    var sArg			= ""; // 점포코드 값 별도 전달용
    
    // 확인 메세지 및 Case 구분값 설정
	if(divGbn == "본사팝업") { 
		// 본사 팝업 활성화 메뉴 -> 본사 및 지사 조직 단위로 마감 및 마감취소 처리를 실행한다.
        
        if(mgGbn1 == "본사") {
			// Radio "본사" 선택 시
        
            if(mgGbn2 == "마감") {
				// "마감" 처리 시
                svcId = "mgBonbu";
                msg = "해당 지급월(" + sDate + ")의 본사마감을 진행하시겠습니까?";
            } else {
				// "마감취소" 처리 시
                svcId = "rmgBonbu";
                msg = "해당 지급월(" + sDate + ")의 본사마감취소를 진행하시겠습니까?";
            } // End of if
            
        } else {
			// Radio "지사" 선택 시
        
            if(mgGbn2 == "마감") {
				// "마감" 처리 시
                svcId = "mgJisa";
                msg = "해당 지급월(" + sDate + ")의 지사마감을 진행하시겠습니까?";
            } else {
				// "지사" 처리 시
				svcId = "rmgJisa";
				msg = "해당 지급월(" + sDate + ")의 지사마감취소를 진행하시겠습니까?";
            } // End of if-else
            
        } // End of if
        
    } else {
		// 지사 팝업 활성화 메뉴 -> 하나의 지사만 마감 및 마감취소 처리를 실행한다.
    
		if(mgGbn2 == "마감") {
			// "마감" 처리 시
			svcId = "mgJisaOne";
			msg = "해당 지급월(" + sDate + ")의 지사마감을 진행하시겠습니까?";
		} else {
			// "마감취소" 처리 시 (현재는 미사용 중)
			svcId = "rmgJisaOne";
			msg = "해당 지급월(" + sDate + ")의 지사마감취소를 진행하시겠습니까?";
		} // End of if-else
		
	} // End of if-else
	
	// 구분값 설정
	switch(svcId) {
		// 지사마감 - 1건
        case "mgJisaOne" :
			sSingleMulti = "S";
			sGbn = "지사마감";
			sArg = " 점포코드=" + sOrgCD;
            break;
            
		// 지사마감취소 - 1건 (현재 미사용 중)
        case "rmgJisaOne" :
			sSingleMulti = "S";
			sGbn = "지사마감취소";
			sArg = " 점포코드=" + sOrgCD;
            break;
            
		// 지사마감 - 여러건
        case "mgJisa" :
			sSingleMulti = "M";
			sGbn = "지사마감";
			sDataset = "ds_mgList:U";
            break;
		
		// 지사마감취소 - 여러건
        case "rmgJisa" :
			sSingleMulti = "M";
			sGbn = "지사마감취소";
			sDataset = "ds_mgList:U";
            break;
            
		// 본사마감
        case "mgBonbu" :
			sSingleMulti = "M";
			sGbn = "본사마감";
			sDataset = "ds_mgList:U";
            break;
            
		// 본사마감취소
        case "rmgBonbu" :
			sSingleMulti = "M";
			sGbn = "본사마감취소";
			sDataset = "ds_mgList:U";
            break;
            
        default :
			return;
    } // End of switch
    
    if(comSys.showMsg(msg, "Q")) {
		fsp_clear();
		
		if(sSingleMulti == "S") {
			fsp_addSingle("pay:" + frmName + "_magam_i", "", 0, "N");
		} else {
			fsp_addSave(
				"pay:" + frmName + "_magam_i"	// insert
				, "pay:" + frmName + "_magam_i"	// update
				, ""							// delete
				, ""							// flag column 명
				, ""							// key sql id
				, 0								// key 증가 값
				, "" 
				, 0 
				, "N"							// 실행타입
			);
		}
		
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, "ds_input="		+ sDataset	// inDs
			, ""							// outDs
			, "구분="			+ sGbn
			  + " 업적년월="		+ sDate
			  + sArg
			  + " 등록사원코드="	+ gv_userId	// args
			, "fn_afterMagam"
			, false
			, false
			, true
			, svcId
		);
    }
}


/**
 * 본사마감 및 지사마감 DIV창 - 보이기 / 숨기기
 */
function fn_divVisible(obj:Div, visible, left, top){
    if(visible) {
        obj.position2.left = left;
        obj.position2.top = top;
        obj.visible = false;
        obj.visible = true;
        obj.setFocus();
    } else {
        obj.visible = false;
    }
}

/*===============================================================================
 * 6.각 COMPONENT 별 EVENT 영역
 *=============================================================================*/
// 수금사원 찾기
function div_search_btn_schCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}

// 수금사원 초기화
function div_search_btn_initCollectSw_onclick(obj:Button,  e:ClickEventInfo) {
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}


// 기초자료 생성
function btn_basicSet_onclick(obj:Button,  e:ClickEventInfo) {
	var ds = null;
	var cnt = 0;
	
	fn_schMagam();
	
	var sDept = fn_ogranLastVal(); 
	
	ds = ds_mgList;
	
	for(var i = 0; i < ds.rowcount; i++){
        var byn = ds.getColumn(i, "본사마감");
        var jyn = ds.getColumn(i, "지사마감");
        var tDept = ds.getColumn(i, "점포코드");
        
        if(byn == "Y" || jyn == "Y"){
			if ( sDept == tDept ){
				 cnt = cnt + 1;
			}
        } // End of if
	} // End of for
	
	if(cnt > 0) {
		comSys.showMsg("이 조직은 마감처리 되었습니다.", "I");
        return;
	}

	if(comSys.showMsg("기존에 등록된 데이터가 모두 초기화됩니다.\r\n기초데이터를 생성하시겠습니까?", "Q")) {
		var sDate = div_search.cp_monthCal00.getData();
		
		fsp_clear();
		fsp_addSingle("pay:" + frmName + "_sum", "", 0, "N");
		// 서버 호출 
		fsp_callService(
			""
			, ""
			, ""					// inDs
			, ""							// outDs
			, "업적년월=" 		+ sDate
			  + " 등록사원코드="	+ gv_userId	// args
			, "fn_afterCreate"
			, false
		);
    }
}

// 본사마감
function btn_endBonsa_onclick(obj:Button,  e:ClickEventInfo) {
	ds_mgList.clearData();
	fn_schMagam();
	ds_mgList.filter("");
    
	div_mgBonbu.rdo_mgGbn.value = "본사";
	fn_divVisible(div_mgBonbu, true, "33.07%", "23.57%");
	
	
}

// 지사마감
function btn_endJisa_onclick(obj:Button,  e:ClickEventInfo) {
	ds_mgList.clearData();
	fn_schMagam();
	ds_mgList.filter("점포코드 == '" + fn_ogranLastVal() + "'");
	
	fn_divVisible(div_mgJisa, true, "33.07%", "23.57%");
}


// 본사마감 팝업창 - 닫기
function div_mgBonbu_div_search_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	fn_divVisible(obj.parent.parent, false);
}

// 본사마감 팝업창 - Kill Focus
function div_mgBonbu_onkillfocus(obj:Div, e:KillFocusEventInfo) {
	obj.div_search.btn_close.click();
}


// 지사마감 팝업창 - 닫기
function div_mgJisa_div_search_btn_close_onclick(obj:Button,  e:ClickEventInfo) {
	fn_divVisible(obj.parent.parent, false);
}

// 지사마감 팝업창 - Kill Focus
function div_mgJisa_onkillfocus(obj:Div, e:KillFocusEventInfo) {
	obj.div_search.btn_close.click();
}

//지사장 디테일 팝업창 - 닫기
function div_JIsajangDT_div_search_btn_close_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_divVisible(obj.parent.parent, false);

}

// 지사장 디테일 팝업창 - Kill Focus
function div_JIsajangDT_onkillfocus(obj:Div, e:KillFocusEventInfo) {
	obj.div_search.btn_close.click();

}





// 본사마감 및 지사마감 팝업창 - 마감 및 마감취소 처리
function fn_btn_mg_onclick(obj:Button,  e:ClickEventInfo) {
	var mgGbn = div_mgBonbu.rdo_mgGbn.value; // 본사팝업 - 마감방식
    
	switch(obj.name) {
		// 지사팝업 - 마감
		case "btn_mgJisa" :
			fn_saveMg("지사팝업", "지사", "마감");
			break;
			
		// 지사팝업 - 마감취소, 현재 사용하지 않음
		case "btn_rmgJisa" :
			// fn_saveMg("지사팝업","지사","마감취소");
			break;
			
		// 본사팝업 - 마감
		case "btn_mgBonbu" :
			fn_saveMg("본사팝업", mgGbn, "마감");
			break;
			
		// 본사팝업 - 마감취소
		case "btn_rmgBonbu" :
			fn_saveMg("본사팝업", mgGbn, "마감취소");
			break;
			
		default :
			break;
    } // End of switch
}


// 상세 조회
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo) {
	
	//fn_searchObj();
	//trace("HERE3");
	//fn_searchObjJisa();
	fn_searchDetail();
}

// 리스트 포지션 체인지
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo) {
	
	//trace(comSys.isDsUpdateChk(ds_listDetail));
	
	if( comSys.isDsUpdateChk(ds_listDetail) ){ 	  
      
      if ( tNocheck == false )
      {
		if(confirm( "수정된 데이터가 있습니다. \n\n저장하시겠습니까?", "Question", "Question"))
		{			
			fn_save("PASS",e.oldrow);
		}
      }	  
    } 
	
	//fn_searchObj();
	//fn_searchObjJisa();
	
	//trace("3");
	fn_searchDetail();
}


// 행추가
function Div00_btn_add_onclick(obj:Button,  e:ClickEventInfo) {
	
	var tRow = ds_objCD.rowcount;
	
	if (tRow == 0)
	 {
		comSys.showMsg("이번달 수당항목이 없습니다. 본사에 문의하세요.", "I");
		return;
	}
	
	var nRow = ds_listDetail.addRow();
	var aRow = ds_list.rowposition;
	
	ds_listDetail.setColumn(nRow, "업적년월", ds_list.getColumn(aRow, "업적년월"));
	ds_listDetail.setColumn(nRow, "사원코드", ds_list.getColumn(aRow, "사원코드"));
	ds_listDetail.setColumn(nRow, "사원명", ds_list.getColumn(aRow, "사원명"));
	ds_listDetail.setColumn(nRow, "등록구분", "수기");
}

// 행삭제
function Div00_btn_del_onclick(obj:Button,  e:ClickEventInfo) {

	var tSeqX = ds_listDetail.getColumn(ds_listDetail.rowposition,"항목코드");
				
	var tRowX = ds_objCD.findRow( "항목코드", tSeqX );
				
	//trace(tRowX);

				
	var tTextX = ds_objCD.getColumn(tRowX,"수당항목명1");
				
	//trace(tTextX);
				
	var tResultX = false;
				
	if ( tTextX == '지급수수료' || tTextX == '기타세전수수료' || tTextX == '기타세후수수료' || tTextX == '세후경비(경리)' )
	{
		tResultX = true;
	}
				
	if ( tResultX == true ) {
		ds_listDetail.deleteRow(ds_listDetail.rowposition);
	} else {
		comSys.showMsg("본사입력 항목은 삭제할 수 없습니다.", "I");
		return;
	}
	
}


function exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//ds_list00.rowposition = -1;
	
	var empCD = ds_list00.getColumn(ds_list00.rowposition,"사원코드");

	if (empCD == "") { 
		return;
	}
	
	if (empCD <>"") {
			
		ds_bfTax.clearData(); 
		ds_afTax.clearData();
		ds_smPay.clearData();

		fn_JisajangDT();
	}
}

// 엑셀양식 다운로드
function btn_downExcel_onclick(obj:Button,  e:ClickEventInfo)
{
	comSys.exportExcel2(grd_list00, "수당항목 업로드 양식", "Sheet1", false);
}

// 엑셀자료 업로드
function btn_uploadExcel_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.exGrid01.visible = false;
	Div00.exGrid00.visible = true;
	
	Div00.exGrid00.position2 ="absolute l:1 r:1 b:5 h:136"; 
	
	ds_listExcel.clearData();
	fn_uploadExcel();
}


/**
 * 엑셀자료 업로드
 */
function fn_uploadExcel() {
	
	var sPath = comSys.fileDialog("LOAD", "", "");
	
	// 로딩 커서 실행
	this.setWaitCursor(true, true);
    
	Div00.exGrid00.redraw(false);
	ds_listExcel.enableevent = false;
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, ds_listExcel.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    if(bSucc == -1) {
		this.setWaitCursor(false, true);
		return false;
	}
	
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_listExcel);
	
	Div00.exGrid00.redraw(true);	 
	ds_listExcel.enableevent = true;
	
	// 로딩 커서 종료
	this.setWaitCursor(false, true);
	
	Div00.exGrid01.visible = false;
	Div00.exGrid00.visible = true;
}

//지사장 상세팝업조회
function fn_JisajangDT() {
	
	var date = div_search.cp_monthCal00.getData();
	var empCode = ds_list00.getColumn(ds_list00.rowposition, "사원코드");

	
	fsp_clear();
	fsp_addSearch("pay:PayMasterF_JisaDetail_Jisajang", false);
	// connect the server 
	fsp_callService(
		""
		, ""
		, ""					// inDs
		, "ds_bfTax=ds_output"							// outDs
		, "업적년월=" 		+ date
		  + " 사원코드="	+ empCode	// args
		, "fn_afterJisajangDT"
		, false
	);
}


function fn_afterJisajangDT(ErrorCode, ErrorMsg) {

	if(ErrorCode > 0) {
		comSys.showMsg("E0002", "W", ["조회"]);
	} else {
	
		ds_afTax.copyData(ds_bfTax,false);  
		ds_smPay.copyData(ds_bfTax,false);  

		ds_bfTax.filter("항목구분=='B'"); //세전 B
		ds_afTax.filter("항목구분=='C'");	//세후 C
		ds_smPay.filter("항목구분=='A'");	//유사수당 A
	
		fn_divVisible(div_JIsajangDT, true, "33.07%", "25.57%");
		div_JIsajangDT.Tab00.tabindex = 0;
	}
	

}