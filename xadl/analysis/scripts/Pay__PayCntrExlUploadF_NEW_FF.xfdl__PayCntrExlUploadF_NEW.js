/********************************************************************************
 * Name			: PayCntrExlUploadF_NEW.xfdl
 * Title		: 수수료계약업로드(리치)
 * Desc			: 수수료계약업로드(리치)
 * 작성자		: 손혜진
 * 작성일		: 2020.03.18
 * 변경사항		:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_uploadYn = "N"; //엑셀 업로드 체크
 var fv_userBbCd = gds_userInfo.getColumn(0,"사업단");
 var fv_userBbNm = gds_userInfo.getColumn(0,"사업단명");
 
 var fv_yymm = "";
 
 var fv_uploadInfo = null; // 엑셀 분할 업로드용 객체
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
			 {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:Tab00.tpg_search.div_search.cbo_insCd}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	Tab00.tpg_upload.div_search.cp_monthCal00.setData(gv_LastMonth);
	Tab00.tpg_search.div_search.cp_monthCal00.setData(gv_LastMonth);
	
	Tab00.tpg_search.div_search.edt_deptNm.value = fv_userBbNm;
	
}  

 
 /**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	fv_uploadYn = "N";
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
/**
 * 조회
 */
function fn_search()
{
	fv_uploadYn = "N";

	
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	var yymm = "";
	var workGbn = "";
	var gbn = "";
	var outDs = "";
	var tpgId = Tab00.components[Tab00.tabindex];
	switch(tpgId.name){
		case "tpg_upload":
			workGbn = "업로드";
			gbn = "C";
			outDs = "ds_CntrData";
			yymm = Tab00.tpg_upload.div_search.cp_monthCal00.getData();
			break;
		case "tpg_search":
			workGbn = "조회";
			gbn = "S";
			outDs = "ds_CntrData01";
			yymm = Tab00.tpg_search.div_search.cp_monthCal00.getData();
			var empNo = comSys.transNullToEmpty(Tab00.tpg_search.div_search.edt_empNo.value);
			var cntrNo = comSys.transNullToEmpty(Tab00.tpg_search.div_search.edt_cntrNo.value);
			var insGbn = comSys.transNullToEmpty(Tab00.tpg_search.div_search.rdo_insGbn.value);
			var insCd = comSys.transNullToEmpty(Tab00.tpg_search.div_search.cbo_insCd.value);
			
			ds_input.setColumn(0,"본부코드",fv_userBbCd);
			ds_input.setColumn(0,"사원코드",empNo);
			ds_input.setColumn(0,"증권번호",cntrNo);
			ds_input.setColumn(0,"보험사구분",insGbn);
			ds_input.setColumn(0,"보험사코드",insCd);
			break;
	}       
	
	ds_input.setColumn(0,"작업구분",workGbn);
	ds_input.setColumn(0,"구분",gbn);
	ds_input.setColumn(0,"적용월",yymm);

	fsp_clear();
	fsp_addSearch("pay:PayCntrExlUploadF_NEW_s_MEGAF", false);
	// connect the server 
	fsp_callService(
		 ""
		,""
		,"ds_input=ds_input"	// inDs
		,outDs+"=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		,false
		,false
		,tpgId.name
	);
}

/**
 * 저장 호출
 */
function fn_save()
{	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(fv_uploadYn == "N")
    {
        comSys.showMsg("저장할 데이터가 없습니다.","I");
        return;
    }
    
//     if(ds_payContract.findRowExpr("comSys.transNullToEmpty(보험사코드) == ''") > -1){
// 		alert("보험사코드는 필수값 입니다.");
// 		return;
//     }
//     
    fv_yymm = Tab00.tpg_upload.div_search.cp_monthCal00.getData();
    
//     var fRow = ds_payContract.findRowExpr("마감월 <> '"+fv_yymm+"'");
// 		
// 		if(fRow > -1){
// 			alert("선택한 업적년월만 저장이 가능합니다.");
// 			return;
// 		}
//     
// 	
	
    //저장하시겠습니까 질의
    if(!comSys.showMsg(  "업적년월: "+fv_yymm+" 데이터를 업로드 하시겠습니까?","Q")) return;


	fn_dataSave(0);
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

	if(!comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")) return;
	
	var tpgId = Tab00.components[Tab00.tabindex];
	comSys.exportExcel2(tpgId.grd_CntrExlData, "","Sheet1",false); 
    
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{
	switch(TrId){
		case "tpg_upload":
			
			break;
		case "tpg_search":
			Tab00.tpg_search.sta_gridListCnt.text = comSys.getGridRowCntText(ds_CntrData01);	
			break;
	}       
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg, TrId) 
{
    if(ErrorCode < 0) {
		comSys.showMsg("E0002","E",["저장"]);
		return;
	} // End of if
    
    if(TrId == "delete"){
		fn_search();
    }else{
    
		var sucCnt = fn_splitData("get_send_cnt",null,{splitInfo:fv_uploadInfo});
		
		fn_setUpStateView("C",fv_uploadInfo[sucCnt-1].sendRowCnt); // 업러드상태 설정
		
		if(sucCnt == fv_uploadInfo.length){
			fn_setUpStateView("E",0); // 업러드상태 설정
			btn_new_onclick();
			comSys.showMsg("업로드가 완료되었습니다.","I","");
			fn_search();
		}else{
			fn_dataSave(sucCnt);
		} // End of if-else
	}
}
/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/**
* 사원찾기
**/
function fn_schSwBtn(obj:Button,  e:ClickEventInfo)
{
	var oArgs = "";
	var rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
	if(!Base.isEmpty(rtn)) {
		
		Tab00.tpg_search.div_search.edt_empNo.value = rtn[0];
		Tab00.tpg_search.div_search.edt_empNm.value = rtn[1];
		
	}
}

/**
* 초기화
**/
function fn_initSwBtn(obj:Button,  e:ClickEventInfo)
{
	Tab00.tpg_search.div_search.edt_empNo.value = "";
	Tab00.tpg_search.div_search.edt_empNm.value = "";
}

/**
* 분할 저장
**/
function fn_dataSave(index)
{	
	if(index == 0){ // 첫번째 데이터
        fv_uploadInfo = fn_splitData("create",{targetDsName:"ds_CntrData"},null); // 분할정보 생성
		fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
		
        fn_setUpStateView("S",0); // 업러드상태 설정
    }else{ // 나머지 데이터
        fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
    } // End of if-else

	var inDs = "ds_input="+fv_uploadInfo[index].sendDsName;
	fsp_clear();
	
	if(index == 0 && Tab00.tpg_upload.div_search.rdo_chooice.value == "01"){ //신규 선택의 경우 로그인사원이 올린 적용월 기존 데이터 삭제
		ds_in_del.clearData();
		var nRow = ds_in_del.addRow();
		ds_in_del.setColumn(nRow,"적용월",fv_yymm);
		
		fsp_addMulti("pay:PayCntrExlUploadF_NEW_d_MEGAF", "", 0, "", "N");
		inDs = "ds_in_del=ds_in_del ds_input="+fv_uploadInfo[index].sendDsName;
	}
	
	fsp_addMulti("pay:PayCntrExlUploadF_NEW_i_MEGAF", "", 0, "", "N");
	
	fsp_callService(
		""
		,""
		,inDs 	// inDs
		,""	// outDs
		,"적용월i="+fv_yymm // args 
		,"fn_afterSave"
		,false
	);

}

/**
 * 분할 트렌젝션을 위한 데이터셋 분할처리
 * @param {String} gbn 구분 [create:분할정보생성, set_send:분할데이터(전송데이터)생성, get_send_cnt:분할전송완료건수]
 * @param {Object} p 분할정보생성기초값
 *   p.sendDsName 서버전송용데이터셋명 분할전송용으로 생성할 데이터셋명[기본값:ds_tmp_split]
 *   p.targetDsName 분할대상데이터셋명
 *   p.splitCnt 분할건수 [기본값:5000]
 * @param {Object} p2 분할전송데이터생성용정보
 *   p2.splitInfo create로 생성된 분할정보
 *   p2.splitIndex 분할정보를 가져올 splitInfo배열의 index
 * @return 가변리턴 create=분할정보배열,set_send=null, get_send_cnt=분할데이터사용건수
*/
function fn_splitData(gbn,p,p2){
    // 분할정보 생성
    if(gbn == "create"){
        var sendDsName = (comSys.transNullToEmpty(p.sendDsName) == "" ? "ds_tmp_split" : p.sendDsName); // 기본값 ds_tmp_split
        var splitCnt = (isNumeric(p.splitCnt) ? p.splitCnt : 5000); // 기본값 5000건
    
        var ds = this[p.targetDsName]; // 분할대상 데이터셋
        var upCnt = ds.getRowCount(); 
        var splitInfo = new Array(); // 분할정보를 기지고 있는 객체배열
        var startCurrow = 0;

        // 분할정보 생성
        for(var i = 0, j = 0; i < upCnt; i++, j++){ // upCnt 분할대상 데이터셋 행 개수
            var obj = new Object(); // 분할정보
            
            obj.sendDsName = sendDsName; // 서버로 전송될 분할된 데이터셋
            obj.sendRowCnt = 0; // 전송한 데이터 건수
            obj.targetDsName = ds.name; // 분할할 대상 데이터셋
            obj.splitIndex = splitInfo.length; // 분할번호
            obj.isApply = false; // 분할데이터 사용여부, true:사용후,false:사용전
            
            if(i == (upCnt-1) && j < splitCnt){ // i가 분할대상 데이터셋의 마지막 행일때, j가 splitCnt(5000) 보다 작을 때
                obj.option = "currow >= "+startCurrow+" && currow <= "+i; // 분할조건
                splitInfo.push(obj); // 분할정보추가
                
                j = 0;
            } // End of if
        
            if(j == splitCnt){
                obj.option = "currow >= "+startCurrow+" && currow <= "+i; // 분할조건
                splitInfo.push(obj); // 분할정보추가
                
                j = 0;
                startCurrow = i+1;
            } // End of if
            
            obj = null;
        } // End of for
        
        // 서버전송용 데이터셋 객체생성, 기존 데이터셋이 있으면 객체 삭제 후 다시 생성
        this.removeChild(sendDsName); // 기존객체삭제
        ds = null;
        ds = new Dataset();
        ds.name = sendDsName;
        this.addChild(ds.name,ds);

        return splitInfo;
    } // End of if

    // 분할데이터 생성(전송데이터)
    if(gbn == "set_send"){
        var sinfo = p2.splitInfo[p2.splitIndex]; // 분할정보
        var ds = this[sinfo.sendDsName]; // 전송될 데이터
        var fds = new FilteredDataset(); // 필터조건에 따라 분할된 데이터
        
        // 분할 데이터 생성
        fds.name = "fds_tmp_"+sinfo.targetDsName;
        fds.binddataset = this[sinfo.targetDsName];
        this.addChild(fds.name,fds);
        fds.filter(sinfo.option); // 분할조건 설정
        
        // trace(sinfo.option);
        
        ds.clearData(); // 데이터 초기화
        ds.copyData(fds); // 분할데이터 설정
        sinfo.sendRowCnt = ds.rowcount; // 전송데이터 건수
        
        ds.enableevent = false;
        ds.updatecontrol = false;
        for(var i = 0; i < sinfo.sendRowCnt; i++){
            ds.setRowType(i,Dataset.ROWTYPE_INSERT);
        } // End of for
        ds.enableevent = true;
        ds.updatecontrol = true;
        
        this.removeChild(fds.name); // fds 객체삭제
        fds = null;
        
        sinfo.isApply = true; // 분할데이터 사용유무설정, 사용
        
        return null;
    } // End of if
    
    // set_send를 이용해 분할데이터를 전송데이터셋에 정상생성한 분할정보의 건수
    if(gbn == "get_send_cnt"){
        var cnt = 0;
        
        for(var i = 0; i < p2.splitInfo.length; i++){
            if(p2.splitInfo[i].isApply){
                cnt = cnt + 1;
            } // End of if
        } // End of for
        
        return cnt;
    } // End of if
}

/**
 * 업로드현황 그리드 설정
*/
function fn_setUpStateView(gbn,cnt){
    var ds = ds_upstate;
    var row = -1;
    
    // 업러드상태 생성
    switch(gbn){
        case "S" : // 시작
            ds.clearData();
            
            Tab00.tpg_upload.grd_update.visible = true;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds.setColumn(row,"메세지","업로드 시작");
            break;
        case "E" : // 종료
            Tab00.tpg_upload.grd_update.visible = false;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds_upstate.setColumn(row,"메세지","업로드 종료");
            break;
        default : // 진행중
            Tab00.tpg_upload.grd_update.visible = true;
            row = ds.addRow();
            ds_upstate.setColumn(row,"건수",cnt);
            ds_upstate.setColumn(row,"메세지","총 "+ds.getSum("toNumber(건수)")+"건 업로드 완료");
            break;
    } // End of switch
}

function fn_uploadExcel(objGrid:Grid, objDS:Dataset, objDS2:Dataset)
{ 
		var nFile;	
		nFile = ExlFileDlg.open("FileOpen", ExlFileDlg.LOAD, "%MYDOCUMENT%"); 	
		
		var objImport = new ExtCommon();

		var GridCnt, arr, startRow;

		// Excel - import ---------------------------------------------------------		
		arr = objImport.excelGetSheetList(nFile.fullpath); // sheet 갯수 array 로	  
		startRow = 1;  // row 시작위치.. 컬럼제목부터..  
		GridCnt  = 0;  
		
		objDS.enableevent = false;
        objDS2.enableevent = false;
        objGrid.enableevent = false;
        objGrid.enableredraw = false;
        
		objImport.excelImportByIndex(nFile.fullpath,0,objDS.name,1,1,1,startRow,1,0,1);			
		GridCnt = objDS.getRowCount();
	
		//Excell File Open check	
		if (GridCnt>0){  FOpenChk = true; }
	
		objImport=null;	
		Tab00.tpg_upload.edt_RowCnt.value = GridCnt-1;
		Tab00.tpg_upload.stat_FNm.text = nFile.fullpath;		
		
		//Target DS -Row 생성 및 Clear ----------------------------------------------
		for(var i=0; i < objDS.rowcount-1 ;i++){
			objDS2.addRow();
			objDS2.setColumn(i,"CHK","X");
		}
		
		objDS.enableevent = true;
        objDS2.enableevent = true;
        objGrid.enableevent = true;
        objGrid.enableredraw = true;
        this.setWaitCursor(false);
				
		//Data Show -------------------------------------------------------------
		fn_GridToExcelAppend(objGrid, objDS);
}

function fn_GridToExcelAppend(objGrid:Grid, objDS:Dataset)
{
		var nRowVal;
		var nSize;

		// HEAD - Title 셋팅 & Garbage - Data 삭제
		for(var i=0 ; i < objDS.colcount ; i++){
			nRowVal = comSys.transNullToEmpty(objDS.getColumn(0,i));

			if (nRowVal == "") {
				objGrid.setCellProperty("head",i,"text","");					
			}
			else {
				objGrid.setCellProperty("head",i,"text",nRowVal);				
			}		
		
			nSize = objGrid.getFormatColSize(i);			
			objGrid.setRealColSize(i, nSize+35);
		} //end of for : Col

		objDS.deleteRow(0);
		
		fv_uploadYn = "Y";
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function grid_Excel_oncellclick(obj:Grid, e:GridClickEventInfo)
{
		Tab00.tpg_upload.Edit00.value = e.col;
		Tab00.tpg_upload.Edit03.value = obj.getCellProperty("head", e.col, "text");
	 
		obj.setCellProperty("body", e.col, "background", 'papayawhip');
}

//grid - drag
function grid_Excel_ondrag(obj:Grid, e:GridDragEventInfo)
{
		if(e.cell==-1){	return; }
    
		var nId = ds_ExcelData.getColumn(e.col, e.row);
		
		Tab00.tpg_upload.Edit00.value = e.col;
		Tab00.tpg_upload.Edit03.value = obj.getCellProperty("head", e.col, "text");

		obj.setCellProperty("body", e.col, "background", 'papayawhip');
			
		var objDragData = new DragDataObject();
		objDragData.setData( DragDataFormats.CSV, nId);
		
		e.dragimage= Tab00.tpg_upload.edt_drag.saveToImageObject();
		e.dragdata = objDragData;
		
		return true;
}

//grid - drop
function grd_CntrExlData_ondrop(obj:Grid, e:GridDragEventInfo)
{
		var nSrcRow = e.dragdata.getData(DragDataFormats.CSV);
		var nDrgCol = Tab00.tpg_upload.Edit00.value;
	    var nRowData, nInData;
	     
	     if (e.cell == 0){
			alert(nMsg+"[확인] 항목에는 데이터를 Drag&Drop을 할 수 없습니다.!");
			return;
	     }	     
	    
	    this.setWaitCursor(true);
		obj.enableevent = false;
		ds_ExcelData.enableevent = false;
		ds_CntrData.enableevent = false;
	     
		for(var i=0 ; i < ds_ExcelData.rowcount ; i++){
			nRowData = ds_ExcelData.getColumn(i, nDrgCol);
				
			//컬럼별 데이터 정합성 체크
			nRowData = comSys.transNullToEmpty(nRowData);
								
			//drop data
			ds_CntrData.setColumn(i, e.cell-1, nRowData); 
	    } //end of for
	    
	    obj.enableevent = true;
		ds_ExcelData.enableevent = true;
		ds_CntrData.enableevent = true;
		this.setWaitCursor(false);
}

//Clear 
function btn_new_onclick()
{
		fv_uploadYn = "N";
		ds_ExcelData.clearData();
		ds_CntrData.clearData();
		
		for(var i=0 ; i < ds_ExcelData.colcount ; i++){
			Tab00.tpg_upload.grid_Excel.setCellProperty("head",i,"text","");
		}
		Tab00.tpg_upload.grid_Excel.autoSizeCol("col",-1);
		
		Tab00.tpg_upload.stat_FNm.text = "";
		Tab00.tpg_upload.edt_RowCnt.value = 0;
}

/**
 * 엑셀 업로드
 */
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(!comSys.showMsg(" 엑셀업로드 작업을 진행하시겠습니까?","Q")) return;
	
	btn_new_onclick(); //clear
	fn_uploadExcel(Tab00.tpg_upload.grid_Excel, ds_ExcelData, ds_CntrData); 
	
	//fnc_exUpload(ds_payContract); //dataset check

}

/**
* 엑셀양식 다운로드
**/
function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{

	comSys.exportExcel2(Tab00.tpg_upload.grd_ExlStyle, "","Sheet1",false);
	//comSys.ExportMultSheet("수수료조직등록(리치)", "Tab00.tpg_upload.grd_ExlStyle::수수료조직등록(리치)::TITLE1"); //Sheet1 여러개일 때

}

/**
* 보험사구분 제어
**/
function div_search_Radio00_onitemchanged(obj:Radio, e:ItemChangeEventInfo)
{
	if(Base.isEmpty(e.postvalue)){
		ds_IS01.filter("");
	}else{
		ds_IS01.filter(" CD_CODE == '' || STR_RELATION2 == '"+e.postvalue+"'");
		
	}
	//Tab00.tpg_search.div_search.rdo_insGbn.value = "";
}

