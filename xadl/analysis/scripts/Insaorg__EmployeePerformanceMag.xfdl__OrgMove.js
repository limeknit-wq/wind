/********************************************************************************
 * Name			: EmployeePerformanceMag.xfdl
 * Title		: 직원성과관리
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
	        ,{code:"SY05", 	dsName:"ds_SY05",  selecttype:"A",targetObj:div_search.Combo01} // 재직상태
	        ,{code:"SY05", 	dsName:"ds_SY05",  selecttype:"A",targetObj:div_search.Combo04} // 형태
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
	div_search.Div00.cp_yearCal00.setData(typeChange2);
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
	
	//var	nRow		  = ds_input.addRow();
	var resultSection = div_search.CheckBox00.value; //성과구간제외 구분
	var nSDate		  = div_search.cp_periodMonthCal.getData()[0]; //시작일자
	var nEDate		  = div_search.cp_periodMonthCal.getData()[1]; //종료일자
	var nStartSection = div_search.Div00.cp_yearCal00.getData(); //성과시작구간
	var nEndSection   = div_search.Div00.cp_yearCal01.getData(); //성과종료구간
	var sawonCd		  = comSys.transNullToEmpty(div_search.edt_FPcd.value); //사원코드
	var sawonNm		  = comSys.transNullToEmpty(div_search.edt_FPnm.value); //사원명
	var Gbn1		  = comSys.transNullToEmpty(div_search.Combo00.value); //직군
	var Gbn2 		  = comSys.transNullToEmpty(div_search.Combo01.value); //재직상태
	var	Gbn3		  = comSys.transNullToEmpty(div_search.Combo04.value); //형태
	
	ds_input.setColumn(0, "성과구간제외"	, resultSection);
	ds_input.setColumn(0, "시작일자"		, nSDate);
	ds_input.setColumn(0, "종료일자"		, nEDate); 
	ds_input.setColumn(0, "구간시작년도"	, nStartSection);
	ds_input.setColumn(0, "구간종료년도" 	, nEndSection); 
	ds_input.setColumn(0, "직군"			, Gbn1);
	ds_input.setColumn(0, "재직상태"		, Gbn2);
	ds_input.setColumn(0, "사원코드"		, sawonCd);
	ds_input.setColumn(0, "형태"			, Gbn3);

	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:EmployeePerformanceMag_s", false);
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

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg) 
{
	exGrid00.createFormat(); 
	
	exGrid00.setFormatRowProperty(0 , "size",48, "head"); //그리드 행사이지 수정
	exGrid00.setFormatColProperty(5 , "size",80, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(6 , "size",60, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(7 , "size",60, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(8 , "size",60, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(9 , "size",80, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(10, "size",110, "head"); //그리드 열사이즈 수정
	exGrid00.setFormatColProperty(11, "size",40, "head"); //그리드 열사이즈 수정
	
	exGrid00.setCellProperty("body",0, "displaytype", "text");		//본부명
	exGrid00.setCellProperty("body",1, "displaytype", "text");		//지점명
	//exGrid00.setCellProperty("body",2, "displaytype", "text");	//사용인코드
	exGrid00.setCellProperty("body",2, "displaytype", "text");		//사원코드
	exGrid00.setCellProperty("body",3, "displaytype", "text");		//사원명
	exGrid00.setCellProperty("head",4, "text", "직급");				//직급
	exGrid00.setCellProperty("body",5, "displaytype", "date");		//입사일자
	exGrid00.setCellProperty("body",5, "align", "center");			//입사일자
	exGrid00.setCellProperty("body",5,"calendardisplaynulltype", "none");	//입사일자
	exGrid00.setCellProperty("head",6, "text", "재직구분");			//재직구분
	exGrid00.setCellProperty("head",8, "text", "직군");				//직급
	exGrid00.setCellProperty("head",9, "text", "정규직\r\r전환일");	//정규직전환일
	exGrid00.setCellProperty("head",9, "linespace", -6);			//정규직전환일
	exGrid00.setCellProperty("body",9, "displaytype", "date");		//정규직전환일
	exGrid00.setCellProperty("body",9, "calendardisplaynulltype", "none");	//정규직전환일
	exGrid00.setCellProperty("head",10,"size", 100);				//주민번호
	exGrid00.setCellProperty("body",10,"displaytype", "text");		//주민번호
	exGrid00.setCellProperty("body",11,"align", "right");			//연차
	exGrid00.setCellProperty("body",12,"displaytype", "date");		//승진예정월
	exGrid00.setCellProperty("body",12,"mask", "yyyy-MM");			//승진예정월
	exGrid00.setCellProperty("body",12,"align", "center");			//승진예정월
	exGrid00.setCellProperty("body",12,"calendardisplaynulltype", "none");	//승진예정월
	
	
	//공통코드 설정
	var param = [
	        {code:"SY04", 	dsName:"ds_SY04_2",  targetObj:exGrid00,bindcolumn:"직군코드",edit:false} // 직군
	        ,{code:"SY05", 	dsName:"ds_SY05_2",  targetObj:exGrid00,bindcolumn:"형태",edit:false} // 형태
			,{code:"IS10", dsName:"ds_IS10_2", targetObj:exGrid00,bindcolumn:"직책코드",edit:false} // 직급..
		];
	
	//공통코드 가져오기
 	gfn_comCode(param);
	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);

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

// 첨부파일 파일 삭제 처리 콜백
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_list.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_list.setColumn(nRow,	"첨부파일명",	"");
		ds_list.setColumn(nRow,	"첨부파일경로",		"");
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

// function div_search_Combo02_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
// {
// 	if (obj.value == "입사기간") {
// 		div_search.cp_periodMonthCal.visible = true;
// 		div_search.Div00.visible = false;
// 	} else {
// 		div_search.Div00.visible = true;
// 		div_search.Div00.position2 = "absolute l:119 w:187 t:10 h:21";
// 		div_search.cp_periodMonthCal.visible = false;
// 	}
// }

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

