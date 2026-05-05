/********************************************************************************
 * Name			: PayContractUploadF.xfdl
 * Title		: 수수료계약업로드(A)
 * Desc			: 수수료계약업로드(A)
 * 작성자		: 손혜진
 * 작성일		: 2020.02.10
 * 변경사항		:  
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 var fv_uploadYn = "N"; //엑셀 업로드 체크
 var fv_userBbCd = gds_userInfo.getColumn(0,"사업단");
 var fv_userBbNm = gds_userInfo.getColumn(0,"사업단명");
 
 var fv_upGbn = ""; //저장구분
 var fv_delGbn = ""; //삭제구분
 var fv_yymm = ""; //업적년월
 var fv_insCd = ""; //보험사코드
 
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
	
	//밸리데이션 설정

    //공통코드 설정
	var param = [
			 {code:"IS01", dsName:"ds_IS01",selecttype:"A",targetObj:div_search.cbo_WSS}
	];
		
	//공통코드 가져오기
	gfn_comCode(param);
	
	div_search.cp_monthCal00.setData(gv_LastMonth);
	
	div_search.edt_deptNm.value = fv_userBbNm;
	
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
	//exGrid00.formatid = "list";
	fv_uploadYn = "N";
	
	var gbnWonsusa = comSys.transNullToEmpty(div_search.cbo_WSS.value);
	var yymm = div_search.cp_monthCal00.getData();
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(0,"마감월",yymm);
	ds_input.setColumn(0,"검색구분","전체");
	ds_input.setColumn(0,"본부코드",fv_userBbCd);
	ds_input.setColumn(0,"지사코드","");
	ds_input.setColumn(0,"지점코드","");
	ds_input.setColumn(0,"팀코드","");
	ds_input.setColumn(0,"보험사코드",gbnWonsusa);

	fsp_clear();
	fsp_addSearch("pay:PayContractUploadF_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_payContract=ds_output"	// outDs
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
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(fv_uploadYn == "N")
    {
        comSys.showMsg("저장할 데이터가 없습니다.","I");
        return;
    }
    
    fv_insCd = comSys.transNullToEmpty(div_search.cbo_WSS.value);
    
    fv_upGbn = "I";
    fv_delGbn = "D";
    if(Base.isEmpty(fv_insCd)){
		upGbn = "AI";
		delGbn = "AD";
    }else{
		var fRow = ds_payContract.findRowExpr("보험사코드 <> '"+fv_insCd+"'");
		
		if(fRow > -1){
			alert("선택한 보험사만 저장이 가능합니다.");
			return;
		}
    }
    
    if(ds_payContract.findRowExpr("comSys.transNullToEmpty(보험사코드) == ''") > -1){
		alert("보험사코드는 필수값 입니다.");
		return;
    }
    
	
	fv_yymm = div_search.cp_monthCal00.getData();
	
    //저장하시겠습니까 질의
    if(!comSys.showMsg(  "업적년월: "+fv_yymm+" 보험사: "+div_search.cbo_WSS.text
						+" 데이터를 업로드 하시겠습니까?\n\n※해당 업적년월에 데이터가 존재할 경우 삭제 후 저장됩니다. ","Q")) return;
						
	
	fn_dataSave(0);
}

/**
* 삭제
**/
function fn_delete(obj:Button,  e:ClickEventInfo)
{
	var yymm = div_search.cp_monthCal00.getData();
	
    //저장하시겠습니까 질의
    if(!comSys.showMsg(  "업적년월: "+yymm+" 사업단:"+fv_userBbNm+" 데이터를 삭제 하시겠습니까?","Q")) return;
	
	ds_in_del.clearData();
	var nRow = ds_in_del.addRow();
	ds_in_del.setColumn(nRow,"구분d","AD");
	ds_in_del.setColumn(nRow,"삭제월",yymm);
	ds_in_del.setColumn(nRow,"본부코드d",fv_userBbCd);
	
	fsp_clear();
	fsp_addMulti("pay:PayContractUploadF_d", "", 0, "", "N");
	
	fsp_callService(
		""
		,""
		,"ds_in_del=ds_in_del" 	// inDs
		,""	// outDs
		,""// args 
		,"fn_afterSave"
		,false
		,false
		,false
		,"delete"
	);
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
	
	comSys.exportExcel2(exGrid00, "","Sheet1",false); 
}
/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */

function fn_afterSearch(ErrorCode, ErrorMsg)
{
     sta_gridListCnt.text = comSys.getGridRowCntText(ds_payContract);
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
			ds_ex.clearData();
			ds_payContract.clearData();
			comSys.showMsg("업로드가 완료되었습니다.","I","");
			fn_search();
		}else{
			fn_saveData(sucCnt);
		} // End of if-else
	}
}


/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 // Excel Upload 함수
function fnc_exUpload(upObj:Dataset, grdObj:Dataset) 
{
	upObj.clearData();
	upObj.deleteAll();
	
	grdObj.clearData();
	grdObj.deleteAll();
	
	var sPath = comSys.fileDialog("LOAD", "", "");
    
    this.setWaitCursor(true, true);
    
    var bSucc = comSys.oExtComp.excelMultiImportByIndex(
        sPath
        ,[0, upObj.name, 1, 1, 0, 0] // 시트번호, 데이터셋명, 데이터셋컬럼정보 사용여부, 일반숫자표현여부, 소수점사용여부, 시작Row
    );
    
	
    
    if(upObj.rowcount > 0) {
		 
		// 칼럼명 설정
        for(var col = 0; col < upObj.colcount; col++){
            var colName = upObj.getColumn(0,col);
            upObj.updateColID(col,colName);
        } // End of for
        
//         // 칼럼명 빼고 시작
//         var cntrCd = "";
//         for(var row = 1; row < upObj.rowcount; row++){
// 			
// 			cntrCd = upObj.getColumn(row,"증권번호");
// 		
// 			if(!Base.isEmpty(cntrCd)){
// 				var index = grdObj.addRow();
// 				
// 				grdObj.copyRow(index,upObj,row);
// 			}
// 		
//         } // End of for

		ds_ex.filter("보험사코드 <> '보험사코드'");
		ds_payContract.copyData(ds_ex,true);
		ds_ex.filter("");
		
		sta_gridListCnt.text = comSys.getGridRowCntText(grdObj);
		
		fv_uploadYn = "Y";

	}
    
    this.setWaitCursor(false, true);
}

/**
* 데이터 저장
**/
function fn_dataSave(index)
{		
	if(index == 0){ // 첫번째 데이터
        fv_uploadInfo = fn_splitData("create",{targetDsName:"ds_payContract"},null); // 분할정보 생성
		fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
		
        fn_setUpStateView("S",0); // 업러드상태 설정
    }else{ // 나머지 데이터
        fn_splitData("set_send",null,{splitIndex:index,splitInfo:fv_uploadInfo});
    } // End of if-else
	
	var inDs = "ds_input="+fv_uploadInfo[index].sendDsName;
	fsp_clear();	
	if(index == 0){
		ds_in_del.clearData();
		var nRow = ds_in_del.addRow();
		ds_in_del.setColumn(nRow,"구분d",fv_delGbn);
		ds_in_del.setColumn(nRow,"삭제월",fv_yymm);
		ds_in_del.setColumn(nRow,"본부코드d",fv_userBbCd);
		ds_in_del.setColumn(nRow,"보험사코드d",fv_insCd);
	
		fsp_addMulti("pay:PayContractUploadF_d", "", 0, "", "N");
		inDs = "ds_in_del=ds_in_del ds_input="+fv_uploadInfo[index].sendDsName;
	}
	
	fsp_addMulti("pay:PayContractUploadF_i", "", 0, "", "N");
	
	fsp_callService(
		""
		,""
		,inDs 	// inDs
		,""	// outDs
		,"구분i="+fv_upGbn+" 본부코드="+fv_userBbCd // args 
		,"fn_afterSave"
		,false
		,false
		,false
		,"save"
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
        for(var i = 0, j = 0; i < upCnt; i++, j++){
            var obj = new Object(); // 분할정보
            
            obj.sendDsName = sendDsName; // 서버로 전송될 분할된 데이터셋
            obj.sendRowCnt = 0; // 전송한 데이터 건수
            obj.targetDsName = ds.name; // 분할할 대상 데이터셋
            obj.splitIndex = splitInfo.length; // 분할번호
            obj.isApply = false; // 분할데이터 사용여부, true:사용후,false:사용전
            
            if(i == (upCnt-1) && j < splitCnt){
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
            
            grd_update.visible = true;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds.setColumn(row,"메세지","업로드 시작");
            break;
        case "E" : // 종료
            grd_update.visible = false;
            row = ds.addRow();
            ds.setColumn(row,"건수",0);
            ds_upstate.setColumn(row,"메세지","업로드 종료");
            break;
        default : // 진행중
            grd_update.visible = true;
            row = ds.addRow();
            ds_upstate.setColumn(row,"건수",cnt);
            ds_upstate.setColumn(row,"메세지","총 "+ds.getSum("toNumber(건수)")+"건 업로드 완료");
            break;
    } // End of switch
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
 * 엑셀 업로드
 */
function btn_ExcelUP_onclick(obj:Button,  e:ClickEventInfo) {
	
	if(!comSys.showMsg(" 엑셀업로드 작업을 진행하시겠습니까?","Q")) return;
	
	fnc_exUpload(ds_ex,ds_payContract); //dataset check

}

function btn_ExcelFormDown_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_IS01.filter("CD_CODE <> ''");
	comSys.ExportMultSheet("수수료계약업로드", "grid_exSample::수수료계약업로드::TITLE1,Grid01::보험사코드::TITLE2"); //Sheet1 여러개일 때
	ds_IS01.filter("");
}


