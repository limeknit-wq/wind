/********************************************************************************
 * Name			: PayUpload.xfdl
 * Title		: 수입수수료 업로드 
 * Desc			: 보험사별, 수입수수료 추출 업로드.
 * 작성자		: IC,KIM
 * 작성일		: 2016.2.28
 * 변경사항		: 2019.12.19 > 미래에셋은 수수료계산항목이 따로 있어 다른 GA와 상이함으로 
							   확인후 화면 수정필요
						   --> mega 사용 X
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_sCdDept = "";
 var fv_deptLevel = 4;
 var fv_deptCode  = gv_DeptCode; // 회사전체..코드
 
 var fv_NO_EMP  =    gv_userId;
 var fv_ePos = '';   // 엑셀내린 column의 클릭 위치
 var fv_fName = '';  // 엑셀 선택..항목명...
 var fv_bindDataSet ="ds_output_list"; 
  // 조직변수 1~10개 생성...   
  var fv_deptCode01 = '';
  var fv_deptCode02 = '';
  var fv_deptCode03 = '';
  var fv_deptCode04 = '';
  var fv_deptCode05 = '';
  var fv_deptCode06 = '';
  var fv_deptCode07 = '';
  var fv_deptCode08 = '';
  var fv_deptCode09 = '';
  var fv_deptCode10 = '';
  
  var fv_chkExcelNewColumn = true;  // 엑셀항목추가로, 추출자릿수가 맞지 않을경우. 체크값.
  
  var fv_iDatsetCnt_org = 0;
  var fv_iDatsetCnt = 0;
  var fv_iRowDisplayCnt = 0;
  var fv_iProcCnt = 5000;  // DB에 한번에 올리는 처리건수 
  
  var fv_outHeadName,fv_outBodyName;
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//밸리데이션 설정

    
    div_addColumn.Edit00.valid = "required";
	//공통코드 설정
	var param = [
	           {code:"IS01", dsName:"ds_IS01",  selecttype:"",targetObj:null} // 보험사...
		];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	// 기본적으로 전월 셋팅.//////////////////////
    div_search.cp_monthCal00.setData(gv_LastMonth);
    /////////////////////////////////////////////////
	
	//보험사 정렬
	//ds_IS01.updateSortGroup("S:+NO_SORT");
	ds_IS01.filter("STR_RELATION2 == 'L'");
	ds_insCdLife.copyData(ds_IS01,true);
	ds_insCdLife.updateSortGroup("S:+NO_SORT");
	ds_IS01.filter("STR_RELATION2 == 'N'");
	ds_insCdNonLife.copyData(ds_IS01,true);
    ds_insCdNonLife.updateSortGroup("S:+NO_SORT");
    ds_IS01.filter("");
    
	//리스트 화면에서 받아온 아규먼트 정보
	try{ 
	   fv_sCdDept = pv_sCdDept; // 조직변경시..상위조직코드 
	}catch(ex){}	
	
	//엑셀내보내기
	fv_btnYN_excel ='T';
	fn_BasicCode();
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
function fn_search(gbn, ds){
	
	var insCd = fn_insReturn("value");
	if (Base.isEmpty(insCd)){
		alert("보험사를 선택하세요.");
		return;
	}
	
	var dataGbn;
	
	if (gbn == '[object Button]' || gbn == 'BD' ){
		gbn = 'BD';
		ds = 'ds_basicData';
		dataGbn = '_기초자료';
		
		ds_basicData.clearData();
		ds_calcData.clearData();
		ds_SonboData.clearData();
	} else if (gbn == 'IT') {
		dataGbn = '_성적'; //데이터구분 (수수료기초자료/성적)
	}

	var RowCnt = ds_basicCode.rowcount;
	var fRow = ds_IS01.findRow("CD_CODE", insCd);
	var tblName = comSys.transNullToEmpty(ds_IS01.getColumn(fRow, "STR_RELATION5"));

	var sMonth = div_search.cp_monthCal00.getData();
	
	var strTblName = 'Pay_'+tblName+dataGbn;
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "테이블명", strTblName);
	ds_input.setColumn(nRow, "GBN", gbn);
	ds_input.setColumn(nRow, "보험사코드", insCd);
	ds_input.setColumn(nRow, "업적년월", sMonth);
	
	fsp_clear();
	//SP : P_PayBasicData_수수료기초자료_조회
	fsp_addSearch("pay:PayBasicData_raw_s", false);
	//connect server
	fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,ds+"=ds_output"	// outDs
			,""
			,"fn_afterSearch"+gbn
			,true   //isErrorNotCall
	);
	
}

/**
* 기초자료 저장
**/
function fn_basicSave(obj:Button,  e:ClickEventInfo)
{	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_basicData))
    {
        comSys.showMsg("I0010","I");
        return;
    }
    
	var insCd = fn_insReturn("value"); //보험사코드
	var fRow = ds_IS01.findRow("CD_CODE", insCd);
	var tableNM = comSys.transNullToEmpty(ds_IS01.getColumn(fRow, "STR_RELATION5"));

	if(Base.isEmpty(tableNM)){
		alert("테이블명이 없습니다.");
		return;
	}
    
	if(comSys.showMsg("변경된 기초자료 데이터를 저장하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSave(
			  "pay:PayBasicData_Basic_iu"		// insert
			, "pay:PayBasicData_Basic_iu"		// update
			, ""		// delete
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
			, "ds_input=ds_basicData:U"		// inDs
			, ""							// outDs
			, "테이블명=" + tableNM			// args
			, "fn_afterSave"
			, false
		);
	}
}

//손보기준율저장
function fn_sonboSave(obj:Button,  e:ClickEventInfo)
{
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_SonboData))
    {
        comSys.showMsg("I0010","I");
        return;
    }
	if(comSys.showMsg("변경된 손해보험 기준율 데이터를 저장하시겠습니까?","Q")) {
		fsp_clear();
		fsp_addSave(
			"pay:PayBasicData_Sonbo_iu"			// insert
			, "pay:PayBasicData_Sonbo_iu"		// update
			, ""		// delete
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
			, "ds_input=ds_SonboData:U"		// inDs
			, ""							// outDs
			, ""			// args
			, "fn_afterSave"
			, false
		);
	}
	
}
/**
* 엑셀
**/
function fn_excel(obj:Button,  e:ClickEventInfo)
{
	if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid01, "","Sheet1",false);   
	}
	
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
function fn_afterSearch(ErrorCode, ErrorMsg){}

function fn_afterSearchBD(ErrorCode, ErrorMsg)
{	
	//ds_basicData.copyData(ds_RAW_data);
	//trace(ErrorCode, ErrorMsg);
	exGrid01.formats = '<Formats><Format id="default"></Format></Formats>';
	exGrid01.createFormat();
	
 	var ColCnt = ds_basicData.colcount;
 	var RowCnt = ds_basicData.rowcount;
 	

 	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_RAW_data);
	
 	fn_search('IT', 'ds_calcData');
	
}

function fn_afterSearchIT(ErrorCode, ErrorMsg)
{	
	
	ds_calcData.deleteColumn("등록사원코드");
	ds_calcData.deleteColumn("등록일자");

	exGrid00.formats = '<Formats><Format id="default"></Format></Formats>';
	exGrid00.createFormat();
	
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_basicData);
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_calcData);
	fn_search('SB', "ds_SonboData");
}
function fn_afterSearchSB(ErrorCode, ErrorMsg)
{	
	var ColCnt = ds_SonboData.colcount;
 	var RowCnt = ds_SonboData.rowcount;
 	
	sta_gridListCnt02.text = comSys.getGridRowCntText(ds_SonboData);
 	
	//fn_gridSet(exGrid00,ds_calcData);
	fn_gridSet(exGrid01,ds_basicData);
	
}

//기초자료세팅
function fn_afterSet(ErrorCode, ErrorMsg){
	if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");
        fn_search('BD',"ds_basicData");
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
     
        fn_search('BD');
        
    }
	
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
function fn_RawUpload(obj:Button,  e:ClickEventInfo)
{
	var sMonth = div_search.cp_monthCal00.getData();
	
	 //저장하시겠습니까 질의
    if(comSys.showMsg("보험사 전체 기초자료 세팅을 시작하겠습니까?","Q")) {
		fsp_clear();
		fsp_addSearch("pay:PayBasicData_Basic_setting", false);
		//connect server
		fsp_callService(
				""
				,""
				,""	// inDs
				,""	// outDs
				,"업적년월=" + sMonth
				,"fn_afterSet"
				,true   //isErrorNotCall
		);
	}
}

//보험사코드 리턴
function fn_insReturn(gbn){
	
	var life = "";
	var nonLife = "";
	
	if(gbn == "value"){
		life = div_search.rdo_life.value;
		nonLife = div_search.rdo_nonLife.value;
	}else{
		life = div_search.rdo_life.text;
		nonLife = div_search.rdo_nonLife.text;
	}
	
	var ins = (Base.isEmpty(life) ? nonLife : life)
	
	return ins;
	
}

function fn_gridSet(grdId, ds){
	grdId.setRealColSize(-1, 80,false);
	var insFP = grdId.getBindCellIndex("Body","등록자");
	grdId.deleteContentsCol(insFP);
	var insFPCd = grdId.getBindCellIndex("Body","등록사원코드");
	grdId.deleteContentsCol(insFPCd);
	var insDate = grdId.getBindCellIndex("Body","등록일자");
	grdId.deleteContentsCol(insDate);
	var modFP = grdId.getBindCellIndex("Body","수정자");
	grdId.deleteContentsCol(modFP);
	var modFPCd = grdId.getBindCellIndex("Body","수정사원코드");
	grdId.deleteContentsCol(modFPCd);
	var modDate = grdId.getBindCellIndex("Body","수정일자");
	grdId.deleteContentsCol(modDate);
	var sysDate = grdId.getBindCellIndex("Body","시스템일자");
	grdId.deleteContentsCol(sysDate);
	
//	var ColCnt = ds.colcount;
	var ColCnt = grdId.getCellCount('Head');
 	for(var i=0; i<ColCnt; i++) {
  		var nm = ds.getColID(i);
  		var data = ds.getColumn(0,nm);
  		
  		if (nm.length > 5) {grdId.setRealColSize(i, 100,false);}
  		if (nm.length > 7) {grdId.setRealColSize(i, 120,false);}
  		if (nm.length > 8) {grdId.setRealColSize(i, 130,false);}
  		
  		//grdId.appendContentsCol();
  		grdId.setCellProperty("head", i, "text",  nm);
  		grdId.setCellProperty("body", i, "text",  'bind:'+nm);
  		grdId.setCellProperty("body", i, "align",  "center");
  		grdId.setCellProperty("body", i, "editautoselect", "true");
  		if (nm == '업적년월'){
  			grdId.setCellProperty("Body", i, "displaytype", 'date');
  			grdId.setCellProperty("Body", i, "edittype", 'none');
  			grdId.setCellProperty("Body", i, "mask", 'yyyy-MM');
  		} else if (nm == '비고' || nm == '구분'|| nm == '제휴사'|| nm == '보험사'|| nm == '수수료명' || nm == '구분코드' || nm == '영업차월' || nm == '입주구분'){
  			grdId.setCellProperty("Body", i, "displaytype", 'text');
  			grdId.setCellProperty("Body", i, "edittype", 'none');
  			if (nm == '비고') {
  				grdId.setRealColSize(i, 240);
  				grdId.setCellProperty("Body", i, "edittype", 'normal');
  			}
  			if (nm == '구분' || nm == '영업차월' || nm == '입주구분' ) {
				grdId.setCellProperty("Body", i, "edittype", 'normal');
  			}
  		} else if (grdId == exGrid00 && i < ColCnt){
  			grdId.setCellProperty("Body", i, "displaytype", 'checkbox');
  			grdId.setCellProperty("Body", i, "edittype", 'checkbox');
  		} else if (i >= ColCnt){
 			grdId.setCellProperty("Body", i, "displaytype", 'none');
 			grdId.setCellProperty("Head", i, "displaytype", 'none');
  		} else  {
  			grdId.setCellProperty("Body", i, "displaytype", 'number');
  			grdId.setCellProperty("Body", i, "edittype", 'normal');
  			grdId.setCellProperty("Body", i, "align", 'right');
  			grdId.setCellProperty("Body", i, "mask", '#,##0.00');
  			
  		} 
	
	}
	
	//grdId.autofittype = 'col';

}
/**
* 기초 테이블명
*/
function fn_BasicCode(){

	fsp_clear();
	fsp_addSearch("pay:PayBasicCode_s", false);
	//connect server
	fsp_callService(
			""
			,""
			,"ds_input=ds_input"	// inDs
			,"ds_basicCode=ds_output"	// outDs
			,""
			,"fn_afterSearch"
			,true   //isErrorNotCall
	);

}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

/**
* 행추가 행삭제
**/ 
// 기초자료 행설정
function btn_07_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var sInsureNm = fn_insReturn("text");
	var YYMM = div_search.cp_monthCal00.getData();
	var YY = YYMM.substring(0,4);
	var MM = YYMM.substring(4,6);
	if(Base.isEmpty(sInsureNm)){
		comSys.showMsg("보험사를 선택하세요.","E");
		return;
	}
	if(Base.isEmpty(YYMM)){
		comSys.showMsg("업적년월을 선택하세요.","E");
		return;
	}
	
	if(comSys.showMsg(YY + "년 " + MM + "월을 기준으로 "+ sInsureNm + "의 새로운 기초자료를" + 
	" 생성하시겠습니까? 생성 후 저장이 필요합니다." +
	"\n\n※주의 : 해당 업적년월에 기존 데이터가 있다면 삭제 후 재생성됩니다."
	,"Q")) {
		
		
		ds_basicData.clearData();
		var nRow = ds_basicData.addRow();
		ds_basicData.setColumn(nRow, "업적년월",YYMM);
		ds_basicData.setColumn(nRow, "구분","");
	}
	//ds_basicData.addRow();
}

function Div00_btn_del01_onclick(obj:Button,  e:ClickEventInfo)
{
	
	if(ds_basicData.getRowType(ds_basicData.rowposition) != Dataset.ROWTYPE_INSERT) {
		comSys.showMsg("신규추가한 행만 삭제가능합니다.","I");
		return;
	} 
	
	ds_basicData.enableevent = false;
	ds_basicData.deleteRow(ds_basicData.rowposition);
	ds_basicData.enableevent = true;
}

//수수료계산항목  --> mega 사용 X
function btn_add_onclick(obj:Button,  e:ClickEventInfo)
{
	
	var YYMM = div_search.cp_monthCal00.getData();
	var nRow = ds_calcData.addRow();
	//ds_calcData.setRowType(nRow,Dataset.ROWTYPE_INSERT);
	ds_calcData.setColumn(nRow, "업적년월",YYMM);
}


function btn_del_onclick(obj:Button,  e:ClickEventInfo)
{
	if(ds_calcData.getRowType(ds_calcData.rowposition) != Dataset.ROWTYPE_INSERT) {
		comSys.showMsg("신규추가한 행만 삭제가능합니다.","I");
		return;
	} 
	
	ds_calcData.enableevent = false;
	ds_calcData.deleteRow(ds_calcData.rowposition);
	ds_calcData.enableevent = true;
}
//손해보험 기준율
function btn_add00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sInsureCd = fn_insReturn("text");
	var YYMM = div_search.cp_monthCal00.getData();
	var nRow = ds_SonboData.addRow();
	ds_SonboData.setColumn(nRow, "업적년월",YYMM);
	ds_SonboData.setColumn(nRow, "제휴사",sInsureCd);
}


function btn_del00_onclick(obj:Button,  e:ClickEventInfo)
{
 	if(ds_SonboData.getRowType(ds_SonboData.rowposition) != Dataset.ROWTYPE_INSERT) {
 		comSys.showMsg("신규추가한 행만 삭제가능합니다.","I");
 		return;
 	} 
 	
	ds_SonboData.enableevent = false;
	ds_SonboData.deleteRow(ds_SonboData.rowposition);
	ds_SonboData.enableevent = true;
}

//보험사 선택
function fn_alterInsCd(obj:Radio, e:ItemChangeEventInfo)
{

	if(obj.name == "rdo_life"){
		div_search.rdo_nonLife.value = "";
	}else{
		div_search.rdo_life.value = "";
	}
	
	var fRow = ds_IS01.findRow("CD_CODE", obj.value);
	var tableNM = comSys.transNullToEmpty(ds_IS01.getColumn(fRow, "STR_RELATION5"));
	
	var strTbl = "Pay_"+tableNM+"_기초자료";

	if (Base.isEmpty(tableNM)){
		strTbl = '';
	}
	/*trace(strTbl)*/
	ds_basicCode.filter("테이블명=='"+strTbl+"'");
	fn_search("BD", "ds_basicData");
}
