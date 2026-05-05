/********************************************************************************
 * Name			:	BranchPremiumAccountResult.xfdl
 * Title		:	지점수수료 내역 총괄
 * Desc			:	지점단위로 수수료 자료 및 공제율을 등록하는 화면
 * 작성자		:	OH.J.S
 * 작성일		:	2017.05.26
 * 변경사항	:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
var fv_TabIndex = 0;
var fv_Insert_fspName = "";
var fv_Update_fspName = "";
var fv_Delete_fspName = "";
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
				//{code:"IS01", dsName:"ds_IS01",  selecttype:"A",targetObj:div_search.cbo_insure}
				{code:"IS112", dsName:"ds_IS112", selecttype:"A",targetObj:div_search.cbo_gbn}
				//,{code:"IS01", dsName:"ds_IS01_1", targetObj:Tab00.tabpage1.exGrid00, bindcolumn:"ISRCORPCD"}
				];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	fn_getInsureCD(); //보험사코드
	
	// 업적년월 전월 셋팅
    div_search.cp_monthCal00.setData(gv_LastMonth);
	//컨트롤 사용권한 셋팅
	fn_setColumnProp();
}  
/**
 * 공통코드 후처리
 */
function fn_afterOnload() {
}

/**
 * 권한별 컨트롤
 */
function fn_setColumnProp()
{
	//var strClosedYN = ds_close.getColumn(0, "YN_CLOSE");

	//G99시스템관리자	=00008,G00본사팀장=00030,G01본사팀원=00030
	//A00대표이사		=00001
	//A03감사(비상근)	=00004
	//A05자문위원		=00006
	//B00본부장		=02001본부장A
	//B01본부사무국장	=02003본부관리자A
	//C00지사장		=04001지사장A
	//C01지사총무		=04007지사총무A
	//C02지사관리자	=04004지사관리자A
	if (gv_orgAuthCode == '00' ||
		gv_orgAuthCode == '02' ||
		gv_orgAuthCode == '04' )
	{
 		fn_commonBtnControl("T", "T", "F");
 		div_search.btn_01.visible = true;	//자료생성
 		btn_02.visible = true;	//행삭제
		Tab00.tabpage4.btn_03.visible = true;	//엑셀업로드
		Tab00.tabpage4.btn_04.visible = true;	//엑셀양식
		Edit00.enable = true;
 		btn_05.visible = true;	//일괄적용
		
 		//수수료
 		Tab00.tabpage1.exGrid00.setCellProperty("Body",14,"edittype","normal");		//PAY_RATE
        Tab00.tabpage1.exGrid00.setCellProperty("Body",15,"edittype","normal");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage1.exGrid00.setCellProperty("Body",19,"edittype","normal");		//AF_DEDUCT_AMOUNT
		//프로모션
		Tab00.tabpage2.exGrid00.setCellProperty("Body",13,"edittype","normal");		//PAY_RATE
        Tab00.tabpage2.exGrid00.setCellProperty("Body",14,"edittype","normal");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage2.exGrid00.setCellProperty("Body",18,"edittype","normal");		//AF_DEDUCT_AMOUNT
		//자동차
		Tab00.tabpage3.exGrid00.setCellProperty("Body",11,"edittype","normal");		//PAY_RATE
        Tab00.tabpage3.exGrid00.setCellProperty("Body",12,"edittype","normal");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage3.exGrid00.setCellProperty("Body",16,"edittype","normal");		//AF_DEDUCT_AMOUNT
    }
	//E00지점장		=05001지점장A
	//E01지점총무		=05007지점총무A
    else
    {
		fn_commonBtnControl("T", "F", "F");
		div_search.btn_01.visible = false;	//자료생성
		btn_02.visible = false;	//행삭제
		Tab00.tabpage4.btn_03.visible = false;	//엑셀업로드
		Tab00.tabpage4.btn_04.visible = false;	//엑셀양식
		Edit00.enable = false;
 		btn_05.visible = false;	//일괄적용
		
		//수수료
		Tab00.tabpage1.exGrid00.setCellProperty("Body",14,"edittype","none");		//PAY_RATE
        Tab00.tabpage1.exGrid00.setCellProperty("Body",15,"edittype","none");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage1.exGrid00.setCellProperty("Body",19,"edittype","none");		//AF_DEDUCT_AMOUNT
		//프로모션
		Tab00.tabpage2.exGrid00.setCellProperty("Body",13,"edittype","none");		//PAY_RATE
        Tab00.tabpage2.exGrid00.setCellProperty("Body",14,"edittype","none");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage2.exGrid00.setCellProperty("Body",18,"edittype","none");		//AF_DEDUCT_AMOUNT
		//자동차
		Tab00.tabpage3.exGrid00.setCellProperty("Body",11,"edittype","none");		//PAY_RATE
        Tab00.tabpage3.exGrid00.setCellProperty("Body",12,"edittype","none");		//BF_DEDUCT_AMOUNT
        Tab00.tabpage3.exGrid00.setCellProperty("Body",16,"edittype","none");		//AF_DEDUCT_AMOUNT
    }
}

function fn_commonBtnControl(sSch, sSve, sDte)
{
	/*공통버튼 활성화 처리*/
	var bindlist1 = form.components;
	for(var i=0; i<bindlist1.length;i++){
		if(bindlist1[i] == "[object Div]"){	
			var bindlist2 = bindlist1[i].components;
			for(var j=0; j<bindlist2.length;j++){
				if(bindlist2[j] == "[object Button]"){				
					if (bindlist2[j].text == "조회"){
						if ( sSch == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}						
					} else if (bindlist2[j].text == "저장") {
						//trace(sSve);
						if ( sSve == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}
					} else if (bindlist2[j].text == "삭제") {
						if ( sDte == "T") {
							bindlist2[j].visible = true;
						} else {
							bindlist2[j].visible = false;
						}
					}
				}
			}
		}
	}
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 /**
 * 조회
 */ 
function fn_search() {
	//지점선택필수
 	var aData = div_search.exOrg_dept.getData();
 	//aData[0]:본부, aData[1]:지사, aData[2]:지점
	if (Base.isEmpty(aData[1].code))
    {
         comSys.showMsg("조회할 지사을 선택하세요","I");
         return;
    }
 
	var sOutDs = "";
	switch(fv_TabIndex){
		case 0:
			sOutDs = "ds_tab00=ds_output";
			break;
		case 1:
			sOutDs = "ds_tab01=ds_output";
			break;
		case 2:
			sOutDs = "ds_tab02=ds_output";
			break;
		case 3:
			sOutDs = "ds_tab03=ds_output";
			break;
	}
	
	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sDeptCd = fn_ogranLastVal();
	
	var sTYPE   = comSys.transNullToEmpty(div_search.cbo_gbn.value);
	var sInsure = comSys.transNullToEmpty(div_search.cbo_insure.value);
	
	ds_input_sel.setColumn(0, "업적년월"		, sYYMM);
	ds_input_sel.setColumn(0, "조직코드"		, sDeptCd);

	ds_input_sel.setColumn(0, "보험사코드"		, sInsure);
	ds_input_sel.setColumn(0, "수수료구분"		, sTYPE);

	ds_input_sel.setColumn(0, "TABINDEX"		, fv_TabIndex);

	fsp_clear();
	fsp_addSearch("pay:FSP_BranchPremiumAccountResult_Sel01", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input_sel"	// inDs
		,sOutDs	// outDs
		,""						// args 
		,"fn_afterSearch"
		,true
	);
}

/**
 * 저장 호출
 */
function fn_save() {
	
	var sInds ="";
	 
	 switch(fv_TabIndex){
		case 0:
			sDsGbn = comSys.isDsUpdateChk(ds_tab00);
			sInds = "ds_tab00";

			fv_Insert_fspName = "";
			fv_Update_fspName = "pay:FSP_BranchPremiumAccountResult_Save01_U";
			fv_Delete_fspName = "pay:FSP_BranchPremiumAccountResult_Save01_D";
			
			break;

		case 1:
			sDsGbn = comSys.isDsUpdateChk(ds_tab01);
			sInds = "ds_tab01";

			fv_Insert_fspName = "";
			fv_Update_fspName = "pay:FSP_BranchPremiumAccountResult_Save02_U";
			fv_Delete_fspName = "pay:FSP_BranchPremiumAccountResult_Save02_D";

			break;

		case 2:
			sDsGbn = comSys.isDsUpdateChk(ds_tab02);
			sInds = "ds_tab02";

			fv_Insert_fspName = "";
			fv_Update_fspName = "pay:FSP_BranchPremiumAccountResult_Save03_U";
			fv_Delete_fspName = "pay:FSP_BranchPremiumAccountResult_Save03_D";

			break;

		case 3:
			sDsGbn = comSys.isDsUpdateChk(ds_tab03);
			sInds = "ds_tab03";

			fv_Insert_fspName = "pay:FSP_BranchPremiumAccountResult_Save04_I";
			fv_Update_fspName = "pay:FSP_BranchPremiumAccountResult_Save04_U";
			fv_Delete_fspName = "pay:FSP_BranchPremiumAccountResult_Save04_D";

			break;
		}
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
	if(!sDsGbn) {
		comSys.showMsg("I0010","I"); 
		return;
	}	
    
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q")) {
    	// 서버 호출 
		fsp_clear();
		fsp_addSave(
			 fv_Insert_fspName		// insert
			,fv_Update_fspName		// update
			,fv_Delete_fspName		// delete
			,""						// flag column 명
			,""						// key sql id
			,0						// key 증가 값
			,"" 
			,0 
			,"N"					// 실행타입
		);
		
		fsp_callService(
			 ""
			,""
			,"ds_input="+sInds+":U"		// inDs
			,""							// outDs
			,""							// args 
			,"fn_afterSave"
			,false
		);
	}
}
/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo) {

	switch(fv_TabIndex){
	case 0:
		ds_tab00.enableevent = false;
		ds_tab00.deleteRow(ds_tab00.rowposition);
		ds_tab00.enableevent = true;
		break;

	case 1:
		ds_tab01.enableevent = false;
		ds_tab01.deleteRow(ds_tab01.rowposition);
		ds_tab01.enableevent = true;
		break;

	case 2:
		ds_tab02.enableevent = false;
		ds_tab02.deleteRow(ds_tab02.rowposition);
		ds_tab02.enableevent = true;
		break;

	case 3:
		ds_tab03.enableevent = false;
		ds_tab03.deleteRow(ds_tab03.rowposition);
		ds_tab03.enableevent = true;
		break;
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
	
		switch(fv_TabIndex){
		case 0:
			 comSys.exportExcel2(Tab00.tabpage1.exGrd00, "","Sheet1",false);   
			break;
		case 1:
			 comSys.exportExcel2(Tab00.tabpage2.exGrd00, "","Sheet1",false);   
			break;
		case 2:
			 comSys.exportExcel2(Tab00.tabpage3.exGrd00, "","Sheet1",false);   
			break;
		case 3:
			 comSys.exportExcel2(Tab00.tabpage4.exGrd00, "","Sheet1",false);   
			break;
		}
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
	switch(fv_TabIndex){
		case 0:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab00);
			break;
		case 1:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab01);
			break;
		case 2:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab02);
			break;
		case 3:
			sta_gridListCnt.text = comSys.getGridRowCntText(ds_tab03);
			break;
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
              
        fn_search();
    }
}
 /**
 * 자료생성  콜백
 */
function fn_afterBatch(ErrorCode, ErrorMsg)
{
	if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["생성"]);   
     
    }
    else
    {
		comSys.showMsg("I0004","I",["생성"]);
		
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
/**
 * 보험사코드
 */
function fn_getInsureCD(){

    fsp_clear();
	fsp_addSearch("pay:FSP_BranchPremiumAccountResult_Code01", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,""							// inDs
		,"ds_isrcorpcd=ds_output"	// outDs
		,"구분=A"					// args 
		,""
		,true
	);   	 
}
 
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_batch(obj:Button,  e:ClickEventInfo)
{
	var aData = div_search.exOrg_dept.getData();
	
	if(fv_TabIndex == 3) {
	//공제탭
		if(Base.isEmpty(aData[2].code)){
			alert("지점을 선택하세요.");
			return;
		}
		
		var sInsureCD = div_search.cbo_insure.value;
		if(Base.isEmpty(sInsureCD)){
			alert("보험사를 선택하세요.");
			return;
		}
		
		var sCdGbn = div_search.cbo_gbn.value;
		if(Base.isEmpty(sCdGbn)){
			alert("수수료구분을 선택하세요.");
			return;
		}		
	
		ds_input_batch.setColumn(0,"MOD",sCdGbn);
		ds_input_batch.setColumn(0,"ISRCORPCD",sInsureCD);
		ds_input_batch.setColumn(0,"PREMIUM_GB",sCdGbn);
	}
	else {
		if(Base.isEmpty(aData[1].code)){
			alert("지사는 필수입니다.");
			return;
		}
	}
	
	var sYYMM 	= div_search.cp_monthCal00.getData();	
	var sDeptCd = fn_ogranLastVal(); 
		
	ds_input_batch.setColumn(0,"업적년월"	, sYYMM);
	ds_input_batch.setColumn(0,"조직코드"	, sDeptCd);
	ds_input_batch.setColumn(0,"TABINDEX"	, fv_TabIndex);
 
	if(comSys.showMsg("'"+sYYMM+"'년월 자료를 생성 하시겠습니까?","Q"))
	{	
		fsp_clear();
		//fsp_addMulti("pay:FSP_BranchPremiumAccountResult_Batch01", "", 0, "", "N");
		fsp_addSingle("pay:FSP_BranchPremiumAccountResult_Batch01", "", 0, "");
		// 서버 호출 
		fsp_callService(
			 ""
			,""
			,"ds_input=ds_input_batch:U"	// inDs
			,""								// outDs
			,""								// args 
			,"fn_afterBatch"
			,false
		)
	}
}

function Tab00_onchanged(obj:Tab, e:TabIndexChangeEventInfo)
{
	fv_TabIndex = e.postindex;
	
	if(fv_TabIndex == 3){
		div_search.sta_gbn.visible = true;
		div_search.cbo_gbn.visible = true;
	
	}else{
		div_search.sta_gbn.visible = false;
		div_search.cbo_gbn.visible = false;
	}
 
}

//소계(보기, 숨김)
function Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	switch(fv_TabIndex){
		case 0:
			switch(e.postvalue){
				case "숨김":
					ds_tab00.keystring = "";
					break;
				case "보기":
					ds_tab00.keystring = "G:CD_DIVISION+CD_BRANCH,G:ISR_GB";
					break;
			}
			break;
		case 1:
			switch(e.postvalue){
				case "숨김":
					ds_tab01.keystring = "";
					break;
				case "보기":
					ds_tab01.keystring = "G:CD_DIVISION+CD_BRANCH,G:ISR_GB";
					break;
			}
			break;
		case 2:
			switch(e.postvalue){
				case "숨김":
					ds_tab02.keystring = "";
					break;
				case "보기":
					ds_tab02.keystring = "G:CD_DIVISION+CD_BRANCH,G:ISR_GB";
					break;
			}
			break;
		case 3:
			switch(e.postvalue){
				case "숨김":
					ds_tab03.keystring = "";
					break;
				case "보기":
					ds_tab04.keystring = "G:CD_DIVISION+CD_BRANCH,G:ISR_GB";
					break;
			}
			break;
	}
}

function ds_tab00_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "PAY_RATE" || e.columnid == "BF_DEDUCT_AMOUNT" || e.columnid == "AF_PREMIUM_AMOUNT")
	{
		ds_tab00.setColumn(e.row,"TAXBASE_AMOUNT",	Math.floor	(	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"BF_PREMIUM_TOTAL"))
																*	(comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"PAY_RATE")) / 100))
													+ comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"BF_DEDUCT_AMOUNT")));
																												
		if(Math.floor(comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAXBASE_AMOUNT")) * comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAX_RATE"))) < 0)
		{
			ds_tab00.setColumn(e.row,"TAX_AMOUNT", 0);
			ds_tab00.setColumn(e.row,"AF_PREMIUM_AMOUNT", comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAXBASE_AMOUNT")));
		}
		else
		{
			ds_tab00.setColumn(e.row,"TAX_AMOUNT",	Math.floor	(	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAXBASE_AMOUNT"))
																*	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAX_RATE"))));
			ds_tab00.setColumn(e.row,"AF_PREMIUM_AMOUNT",	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAXBASE_AMOUNT"))
														-	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"TAX_AMOUNT")));
		}
		
		ds_tab00.setColumn(e.row,"SEND_AMOUNT",	comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"AF_PREMIUM_AMOUNT"))
												+ comSys.transZeroToEmpty(ds_tab00.getColumn(e.row,"AF_DEDUCT_AMOUNT")));
	}
}

function ds_tab01_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "PAY_RATE" || e.columnid == "BF_DEDUCT_AMOUNT" || e.columnid == "AF_PREMIUM_AMOUNT")
	{
		ds_tab01.setColumn(e.row,"TAXBASE_AMOUNT",	Math.floor	(	ds_tab01.getColumn(e.row,"BF_PREMIUM_TOTAL")
																*	(ds_tab01.getColumn(e.row,"PAY_RATE") / 100))
													+   ds_tab01.getColumn(e.row,"BF_DEDUCT_AMOUNT"));
																												
		if(Math.floor(ds_tab01.getColumn(e.row,"TAXBASE_AMOUNT") * ds_tab01.getColumn(e.row,"TAX_RATE")) < 0)
		{
			ds_tab01.setColumn(e.row,"TAX_AMOUNT", 0);
			ds_tab01.setColumn(e.row,"AF_PREMIUM_AMOUNT", ds_tab01.getColumn(e.row,"TAXBASE_AMOUNT"));
		}
		else
		{
			ds_tab01.setColumn(e.row,"TAX_AMOUNT", Math.floor(ds_tab01.getColumn(e.row,"TAXBASE_AMOUNT") * ds_tab01.getColumn(e.row,"TAX_RATE")));
			ds_tab01.setColumn(e.row,"AF_PREMIUM_AMOUNT", ds_tab01.getColumn(e.row,"TAXBASE_AMOUNT") - ds_tab01.getColumn(e.row,"TAX_AMOUNT"));
		}
		
		ds_tab01.setColumn(e.row,"SEND_AMOUNT", ds_tab01.getColumn(e.row,"AF_PREMIUM_AMOUNT") + ds_tab01.getColumn(e.row,"AF_DEDUCT_AMOUNT"));
	}
}

function ds_tab02_oncolumnchanged(obj:Dataset, e:DSColChangeEventInfo)
{
	if(e.columnid == "PAY_RATE" || e.columnid == "BF_DEDUCT_AMOUNT" || e.columnid == "AF_PREMIUM_AMOUNT")
	{
		ds_tab02.setColumn(e.row,"TAXBASE_AMOUNT",	Math.floor	(	ds_tab02.getColumn(e.row,"BF_PREMIUM_TOTAL")
																*	(ds_tab02.getColumn(e.row,"PAY_RATE") / 100))
													+   ds_tab02.getColumn(e.row,"BF_DEDUCT_AMOUNT"));
																												
		if(Math.floor(ds_tab02.getColumn(e.row,"TAXBASE_AMOUNT") * ds_tab02.getColumn(e.row,"TAX_RATE")) < 0)
		{
			ds_tab02.setColumn(e.row,"TAX_AMOUNT", 0);
			ds_tab02.setColumn(e.row,"AF_PREMIUM_AMOUNT", ds_tab02.getColumn(e.row,"TAXBASE_AMOUNT"));
		}
		else
		{
			ds_tab02.setColumn(e.row,"TAX_AMOUNT", Math.floor(ds_tab02.getColumn(e.row,"TAXBASE_AMOUNT") * ds_tab02.getColumn(e.row,"TAX_RATE")));
			ds_tab02.setColumn(e.row,"AF_PREMIUM_AMOUNT", ds_tab02.getColumn(e.row,"TAXBASE_AMOUNT") - ds_tab02.getColumn(e.row,"TAX_AMOUNT"));
		}
		
		ds_tab02.setColumn(e.row,"SEND_AMOUNT", ds_tab02.getColumn(e.row,"AF_PREMIUM_AMOUNT") + ds_tab02.getColumn(e.row,"AF_DEDUCT_AMOUNT"));
	}
}

function Tab00_tabpage4_btn_03_onclick(obj:Button,  e:ClickEventInfo)
{
	//
 	var aData = div_search.exOrg_dept.getData();
	if(Base.isEmpty(aData[2].code)){
		alert("지점을 선택하세요.");
		return;
	}

	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sDeptCd = fn_ogranLastVal();

	ds_input_sel.setColumn(0, "업적년월"		, sYYMM);
	ds_input_sel.setColumn(0, "조직코드"		, sDeptCd);

	fnc_exUpload(ds_sheet03);
}

/**
 * Excel Upload 함수
 */
function fnc_exUpload(upObj:Dataset) {
	
	upObj.clearData();
	upObj.deleteAll();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 2] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
    sta_gridListCnt.text = comSys.getGridRowCntText(upObj);
    
    if(upObj.rowcount > 0) {
		ds_tab03.updatecontrol = false;
		fn_excelMatching();
	}
    
    this.setWaitCursor(false, true);
}

/**
 * 엑셀 매칭
 */
function fn_excelMatching(){

	for (var i=0; i<ds_sheet03.getRowCount(); i++) {
		ds_tab03.addRow();
		ds_tab03.setRowType(i, Dataset.ROWTYPE_INSERT);
		
		ds_tab03.setColumn(i,"ACCYYMM"		, ds_sheet03.getColumn(i,"업적년월"));
		ds_tab03.setColumn(i,"CD_BRANCH"	, ds_sheet03.getColumn(i,"점포코드"));
		ds_tab03.setColumn(i,"NM_BRANCH"	, ds_sheet03.getColumn(i,"점포명"));
		
		for (var j=0; j<ds_isrcorpcd.getRowCount(); j++) {
			if (ds_sheet03.getColumn(i,"보험사명") == ds_isrcorpcd.getColumn(j,"NM_CODE"))
				ds_tab03.setColumn(i,"ISRCORPCD", ds_isrcorpcd.getColumn(j,"CD_CODE"));
		}
		
		for (var j=0; j<ds_IS112.getRowCount(); j++) {
			if (ds_sheet03.getColumn(i,"공제구분") == ds_IS112.getColumn(j,"NM_CODE"))
				ds_tab03.setColumn(i,"PREMIUM_GB", ds_IS112.getColumn(j,"CD_CODE"));
		}

		ds_tab03.setColumn(i,"DEDUCT_NAME"		, ds_sheet03.getColumn(i,"공제명"));	
		ds_tab03.setColumn(i,"DEDUCT_AMOUNT"	, ds_sheet03.getColumn(i,"공제금액"));
		ds_tab03.setColumn(i,"TAX_YN"			, ds_sheet03.getColumn(i,"과세여부"));	
		ds_tab03.setColumn(i,"ETC_BIGO"			, ds_sheet03.getColumn(i,"비고"));
	}
	ds_tab03.updatecontrol = true;
}

function Tab00_tabpage4_btn_04_onclick(obj:Button,  e:ClickEventInfo)
{
	//
 	var aData = div_search.exOrg_dept.getData();
	if(Base.isEmpty(aData[2].code)){
		alert("지점을 선택하세요.");
		return;
	}

	var sYYMM 	= div_search.cp_monthCal00.getData();
	var sDeptCd = fn_ogranLastVal();

	ds_input_sel.setColumn(0, "업적년월"		, sYYMM);
	ds_input_sel.setColumn(0, "조직코드"		, sDeptCd);
	
	fsp_clear();
	fsp_addSearch("pay:FSP_BranchPremiumAccountResult_Sel90", false);
	// 서버 호출 
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input_sel"	// inDs
		,"ds_tab03_excel=ds_output"	// outDs
		,""							// args 
		,"fn_afterExcel"
		,true
	)
}

function fn_afterExcel()
{
	comSys.exportExcel2(Tab00.tabpage4.Grid_Excel, "지점공제양식", "지점공제양식", false);
}
//일괄적용
function btn_05_onclick(obj:Button,  e:ClickEventInfo)
{
	switch(fv_TabIndex){
		case 0:
			for(var i = 0; i < ds_tab00.rowcount; i++){
				ds_tab00.setColumn(i,"PAY_RATE", Edit00.value);
			}
			break;

		case 1:
			for(var i = 0; i < ds_tab01.rowcount; i++){
				ds_tab01.setColumn(i,"PAY_RATE", Edit00.value);
			}
			break;

		case 2:
			for(var i = 0; i < ds_tab02.rowcount; i++){
				ds_tab02.setColumn(i,"PAY_RATE", Edit00.value);
			}
			break;
	}
}
