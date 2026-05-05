// /********************************************************************************
//  * Name			: SocietyRegistedBranchList.xfdl
//  * Title			: 교육신청
//  * Desc			: 교육신청
//  * 작성자		: 
//  * 작성일		: 2016.06.10
//  * 변경사항	:  
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/

include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 4;
var fv_deptCd = "";
  
// 로그인 사원정보 가져오기
var fv_CD_DEPT =    comSys.getUserInfo('CD_DEPT');
var fv_NM_DEPT =    comSys.getUserInfo('NM_DEPT');
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');
var fv_NM_KORNAME = comSys.getUserInfo("NM_KORNAME");
var fv_CD_AUTHORITY = comSys.getUserInfo("CD_AUTHORITY");


/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	var fv_msStDate = new Date();
	
	var tYear = fv_msStDate.getYear();
	var tMonth = fv_msStDate.getMonth();
	var sMonth;
	
	fv_msStDate.setMonth(fv_msStDate.getMonth() + 2);		//0 - 11
	
	if (tMonth > 9)
	{
		tYear = tYear + 1;
		if (tMonth == 10) tMonth = 0;
		if (tMonth == 11) tMonth = 1;
	}
	else
	{
		tMonth = fv_msStDate.getMonth();
	}
	
	sMonth = tMonth + 1;
	
	if (tMonth.toString().length == 1)
	{
		sMonth = '0'+sMonth.toString();
	}
	
	//trace(sMonth);
	
	var toDate = tYear.toString() + sMonth + fv_msStDate.getDate().toString();


	gfn_loadForm(obj);
   
	//공통코드 설정
	var param = [
	
	          {code:"IS107" ,dsName:"ds_IS01",targetObj:exGrid00, bindcolumn:"EDU_ISRCD", edit:"false"}
	         , {code:"HU253", dsName:"ds_HU253G", targetObj:exGrid00,bindcolumn:"교육대상", edit:false} // 교육대상
	         , {code:"HU252", dsName:"ds_HU252G", targetObj:exGrid00,bindcolumn:"교육유형", edit:false} // 교육유형
	         , {code:"HU251", dsName:"ds_HU251G", targetObj:exGrid00,bindcolumn:"교육과정명", edit:false} // 교육과정명
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	div_search.cp_periodCal_btn00.cal_to.value = toDate;
	
	//Excel2 다운 권한설정
//     if (fv_btnYN_excel =='T'){
// 	     div_search.Button00.visible = true;
// 	 }
// 	 else {
// 	     div_search.Button00.visible = false;
// 	 }
	
	//밸리데이션 설정
	//exGrid_list.valid = "DELEGATEMPNO|required^DELEGATEMPNM|required";
	exGrid00.valid = "교육과정명|required^교육유형|required^교육대상|required^교육시작일|required^";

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
	var nDeptCD	= fn_ogranLastVal(); // 선택한 최종조직코드
	if (Base.isEmpty(nDeptCD)) nDeptCD = '0000000000'; // 선택이 없으면 기본 회사전체코드 넣어주기	
		
	var sEdust = div_search.cp_periodCal_btn00.cal_from.value;
	var sEdued = div_search.cp_periodCal_btn00.cal_to.value;
	 
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow,"점포코드",nDeptCD);
	ds_input.setColumn(nRow,"조회시작일",sEdust);
	ds_input.setColumn(nRow,"조회종료일",sEdued);
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("10.metlife/risk:EduBoardRequest_master_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearch"
		,true
		);
}

/**
 * 행추가 >> fn_new_detail
 */



/**
 * 행삭제 >> fn_new_detail
 */



 /**
 * 출력
 */

function fn_print()
{
	this. print(false);
}


/**
 * 저장 호출
 */
function fn_save()
{
	
	//trace(ds_list.saveXML());
	
	//저장할(변경또는 추가) 데이터가 없으면 취소
    if(!comSys.isDsUpdateChk(ds_list) && !comSys.isDsUpdateChk(ds_detail))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //################################################
    //###########        Validation        ###########
    
    //필수값 체크
    if(!comValid.isValid(exGrid00)) return;
   // trace(ds_list.saveXML());
	
    if(comSys.showMsg("C0001","Q"))
    {
		if(comSys.isDsUpdateChk(ds_list))
		{
			fsp_clear();
			fsp_addSave(
				"10.metlife/risk:EduBoardRequest_master_iu"	// insert
				, "10.metlife/risk:EduBoardRequest_master_iu"	// update
				, "10.metlife/risk:EduBoardRequest_master_d"	// delete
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
				,""
				,"ds_input=ds_list:U"	// inDs
				,""						// outDs
				," " 				// args 
				,"fn_afterSave"
				,false
			);
		}
		
		if(comSys.isDsUpdateChk(ds_detail))
		{
			fsp_clear();
			fsp_addSave(
				"10.metlife/risk:EduBoardRequest_detail_iu"	// insert
				, "10.metlife/risk:EduBoardRequest_detail_iu"	// update
				, "10.metlife/risk:EduBoardRequest_detail_d"	// delete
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
				,""
				,"ds_input=ds_detail:U"	// inDs
				,""						// outDs
				,"NO_REGIST="+fv_NO_EMP				// args 
				,"fn_afterSaveUser"
				,false
			);
		}
	}
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/
/**
 * 조회 콜백
 */
 
function fn_afterSearch1(ErrorCode, ErrorMsg)
{
	//trace(_ds_dept.saveXML());
}

function fn_afterSearch(ErrorCode, ErrorMsg)
{	 

	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
	
	ds_list.rowposition = 0;
	
	//trace(ds_list.saveXML());	
	 
}

function fn_afterSearchUser(ErrorCode, ErrorMsg)
{
	Div00.sta_gridListCnt.text = comSys.getGridRowCntText(ds_detail);
	
	ds_detail.rowposition = -1;
	//trace(ds_user.saveXML());	
}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
       // trace("SAVE ErrorMsg="+ErrorMsg);
    }
     else
    {
        comSys.showMsg("I0004","I",["저장"]);
        fn_search();
    }
}

function fn_afterSaveUser(ErrorCode, ErrorMsg)
{
    if(ErrorCode <> 0 )
    {
        comSys.showMsg("E0002","E",["저장"]); 
        //trace("SAVE User ErrorMsg="+ErrorMsg);
    }
     else
    {
        comSys.showMsg("I0004","I",["저장"]);
        fn_Searchdetail();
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
      //sDeptCd = '0000000001';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 
 
 function gf_IsEmpty(inVal) 
{ 
	if (new String(inVal).valueOf() == "undefined") return 'normal'; 
	if (inVal == null) return 'normal'; 

	var v_ChkStr = new String(inVal); 

	if (v_ChkStr == null) return 'normal'; 
	if (v_ChkStr.toString().length == 0 ) return 'normal'; 
	return 'date'; 
}

/**
 * 사원찾기 팝업창
 */
function fn_sawonSearch(obj:Dataset){


	var oArgs = "" 

    var rtn = comSys.openPopup("Insaorg::SawonList_p04.xfdl", "SawonList_p04", oArgs);	
	
		if(!Base.isEmpty(rtn))
			{
			 if(obj.name == "ds_detail"){
				
				if(rtn[38] != "dbClick"){	//중복체크해서 생성
					
 					var sCodeList = rtn[0];
 					var sNameList = rtn[1];
 					var sAuthList = rtn[2];
 					var sBonbuCdList = rtn[3];
 					var sJijumCdList = rtn[4];
 					var sHPList = rtn[7];
 					
 					
 					var CodeArr = sCodeList.split(",");
 					var NameArr = sNameList.split(",");
 					var AuthArr = sAuthList.split(",");
 					var BonbuCdArr = sBonbuCdList.split(",");
 					var JijumCdArr = sJijumCdList.split(",");
 					var HPArr = sHPList.split(",");
 					
					ds_detail.deleteRow(ds_detail.rowposition);
					
					for(var i=0; i<CodeArr.length; i++){
						
						for(var j=0; j<ds_detail.getRowCount(); j++)
						{	
							
							if(ds_detail.getColumn(j,"NO_EMP") == CodeArr[i]){
								var sameNm = obj.getColumn(j, "NM_KORNAME");
								comSys.showMsg(sameNm+ "이라는 성명을 가진 동일한 사원이 이미 교육을 신청했습니다. 해당 사원을 제외하고 선택하여주세요.", "E");
								return;
							}
						}
						
						nRow = ds_detail.addRow();
						obj.setColumn(nRow , "NO_EMP", CodeArr[i]);
						obj.setColumn(nRow , "NM_KORNAME",NameArr[i]);
						obj.setColumn(nRow , "NM_JOBRES",AuthArr[i]);
						obj.setColumn(nRow , "CD_REGION",BonbuCdArr[i]);
						obj.setColumn(nRow , "CD_BRANCH",JijumCdArr[i]);
						obj.setColumn(nRow, "NO_HP",HPArr[i]);
						
						obj.setColumn(nRow,"DT_REQUEST",Base.date.getDate());
						obj.setColumn(nRow,"EDU_CURRICULUM",ds_list.getColumn(exGrid00.currentrow,"EDU_CURRICULUM"));
						obj.setColumn(nRow,"EDU_IDX",ds_list.getColumn(exGrid00.currentrow,"EDU_SEQ"));
						obj.setColumn(nRow,"YN_APPLY","");
						obj.setColumn(nRow,"YN_ATTEND","");
					}
					
					
				} else if (rtn[38] == "dbClick") {
					for(var i=0; i<ds_detail.getRowCount(); i++)
					{
						if(ds_detail.getColumn(i,"NO_EMP") == rtn[0]){
							comSys.showMsg("동일한 사원이 존재합니다.", "E");
							return;
						}
					}

					obj.setColumn(obj.rowposition,"NO_EMP",rtn[0]);
					obj.setColumn(obj.rowposition,"NM_KORNAME",rtn[1]);
					
					obj.setColumn(obj.rowposition,"NM_JOBRES",rtn[4]);
					obj.setColumn(obj.rowposition,"CD_REGION",rtn[5]);
					obj.setColumn(obj.rowposition,"CD_DIVISION",rtn[7]);
					obj.setColumn(obj.rowposition,"CD_BRANCH",rtn[9]);				
					obj.setColumn(obj.rowposition,"NO_HP",rtn[17]);
 				}
 				
				
				
				
			} 
		}
	
}

function fn_Searchdetail() {

	ds_detail.clearData();
	
	var theSeq  = ds_list.getColumn(ds_list.rowposition, "일련번호");
	var sDeptCd   = fn_ogranLastVal(); 
	if (Base.isEmpty(sDeptCd)) sDeptCd = '0000000000'; 
	
	ds_input.clearData();
	var nRow = ds_input.addRow();
	ds_input.setColumn(nRow, "점포코드", sDeptCd);
	ds_input.setColumn(nRow, "교육과정일련번호", theSeq);
	
	//trace(ds_input.saveXML());
	
	fsp_clear();
	fsp_addSearch("10.metlife/risk:EduBoardRequest_detail_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"    // inDs
		,"ds_detail=ds_output"	// outDs
		,""	// args 
		,"fn_afterSearchUser"
		,true
		);

}

function fn_schEduSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	
// 	var sEduGbn = ds_detail.getColumn(ds_detail.rowposition,"교육구분");
// 	var sMonth = ds_list.getColumn(ds_list.rowposition,"기준년월");
	var oArgs = '';
	var rtn;
    if(nActType == "G") {
    
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		var nRow = nDataset.rowposition;
		if(!Base.isEmpty(rtn)) {
			trace(rtn);
			nDataset.setColumn(nRow, "본부명", rtn[6]);
			nDataset.setColumn(nRow, "지점명", rtn[10]);
			nDataset.setColumn(nRow, "직책", rtn[4]);
			nDataset.setColumn(nRow, "사원코드", rtn[0]);
			nDataset.setColumn(nRow, "사원명",	rtn[1]);
			nDataset.setColumn(nRow, "위촉일자",	rtn[26]);
			
		}
    } else {
		
    }
}

/**
* 확인서 업로드 관련
**/
// 파일 사이즈 체크
function fn_getFileSize(nSize) {
    nSize = parseInt(nSize);  

    var sVal	= 0;
    var sType	= "";
    
    if(nSize > 0) {
		if(nSize > (1 * 1024 * 1024)) {
			sVal = Math.round((nSize / 1024) / 1024, 2);
			sType = "MB";
		} else {
			sVal = Math.round((nSize / 1024), 2);
			sType = "KB";
		}
    }
   
    return sVal + "|" + sType;
}
// 첨부파일 파일 서버에 업로드 후 체크
function HttpObject01_onload(obj:HttpObject, e:HttpObjLoadEventInfo) {
	if(e.errorcode == 200) { // 업로드 완료
		var nRow = ds_list.rowposition;
		
		ds_detail.setColumn(nRow,	"이수확인파일명"	,	e.errormsg);
		ds_detail.setColumn(nRow,	"이수확인파일경로"	,	"http://182.162.100.32/fsp/MetLife/Risk/Edu/" + e.errormsg);
	} else {
		comSys.showMsg("첨부 파일 등록에 실패했습니다.\n" + e.errormsg, "I");
	}
}
function fn_callback_fileDel2(strSvcId, ErrorCode, ErrorMsg) {
	var nRow = ds_detail.rowposition;

	if(ErrorCode < 0) {
		comSys.showMsg("E0002", "E", [ErrorMsg]);
	} else {
		ds_detail.setColumn(nRow,	"이수확인파일명",	"");
		ds_detail.setColumn(nRow,	"이수확인파일경로","");
		//fn_save();
	}
}
/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = 'Sheet1'; // 시트명
   var sFileName = '점포및임차현황'; // 파일명
  
   if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
   }   
}


function fn_new_detail(obj:Button,  e:ClickEventInfo)
{
	
	
	if (obj.name == 'btn_01')
	{		
		ds_list.addRow();
	}
	else if (obj.name == 'btn_02')
	{ 
	    if(ds_detail.rowcount > 0){
	      alert("교육 신청건이 있으면, 삭제 할수 없습니다 ! ");
	      return false;
	    } 
		ds_list.deleteRow(exGrid00.currentrow);
	}
	else if (obj.name == 'btn_03')
	{	
				
		if(ds_list.rowcount == 0){
			alert("대상교육이 하나도 없습니다.");
			return;
		}
		
		var today = Base.date.getDate();
// 		var maxCount = ds_list.getColumn(exGrid00.currentrow, "MAX_PERSON");
		var endDate = ds_list.getColumn(exGrid00.currentrow, "교육종료일");
		//trace("MAXCOUNT="+maxCount+" Count="+curCount+" TimeLimitEdt="+endDate+" Today="+today);
		
//  		if ( curCount > maxCount)
//  		{
//  			comSys.showMsg("정원이 꽉 찼습니다.","w");
//  			return;
//  		}
		if ( today > endDate)
		{
			comSys.showMsg("종료된 교육에는 이수자를 추가할 수 없습니다.","w");
			return;
		}
		
		
		ds_detail.addRow();
 		ds_detail.setColumn(ds_detail.rowcount-1,"교육과정일련번호", ds_list.getColumn(ds_list.rowposition, "일련번호"));
// 		ds_detail.setColumn(ds_user.rowcount-1,"EDU_CURRICULUM",ds_list.getColumn(exGrid00.currentrow,"EDU_CURRICULUM"));
// 		ds_detail.setColumn(ds_user.rowcount-1,"EDU_IDX",ds_list.getColumn(exGrid00.currentrow,"EDU_SEQ"));
// 		ds_detail.setColumn(ds_user.rowcount-1,"YN_APPLY","");
// 		ds_detail.setColumn(ds_user.rowcount-1,"YN_ATTEND","");
	}
	else if (obj.name == 'btn_04')
	{
		ds_detail.deleteRow(Div00.exGrid01.currentrow);
	}
}




/**
* 디테일 그리드 클릭
**/
function Div00_exGrid01_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	//그리드내 사원찾기
	var choiceRow = ds_detail.getRowType(ds_detail.rowposition);
	if (e.col == 5 && choiceRow == 2){
		fn_schEduSawon("G", ds_detail, "사원코드", "사원명");
	}
	
	//파일첨부
	
	if(e.col == 9) {
		var objFileList	= PdfFileDialog.open("File Upload", FileDialog.MULTILOAD, "%MYDOCUMENT%");
		var filePath	= "";
		var fileName	= "";
		
		// 파일 첨부를 취소한 경우
		if(Base.isEmpty(objFileList)) {
			return;
		}
		for(var i = 0; i < objFileList.length; i++) {
			filePath	= objFileList[i].fullpath;
			fileName	= objFileList[i].filename;
			
			// 파일 용량 체크를 위해 읽기
			var vObj	= new VirtualFile(filePath, VirtualFile.openRead | VirtualFile.openBinary);
			var objArr	= fn_getFileSize(vObj.getFileSize()).split("|");
			
			//trace(objArr[0] + " " + objArr[1]);
			
			if(objArr[1] == "MB" && parseFloat(objArr[0]) > 1) {
				comSys.showMsg("첨부파일은 1MB를 넘을 수 없습니다.", "I");
				return;
			} else {
				if(!Base.isEmpty(fileName)) {
					var vFile_up = new VirtualFile(filePath, VirtualFile.openBinary);
					
					try {
						if(vFile_up) {
							var rtn = HttpObject01.upload("http://182.162.100.32/fsp/MetLife/fileUpload.jsp?PATH=/MetLife/Risk/Edu&FILE=" + fileName, FileDialog.LOAD, vFile_up, true);
							comSys.showMsg("첨부파일을 올린 후 '저장'을 꼭 하시기 바랍니다.", "I");
						}
					} catch(ex) {
						trace("첨부파일 업로드 오류");
					}
				}
			}
			break;
		} // for문끝
	}
	
	// 첨부 파일 삭제
	if((e.col == 10/* && gv_orgAuthCode == "00"*/)) {
		var nRow = ds_detail.rowposition;
		var nFileNM = ds_detail.getColumn(nRow, "이수확인파일명");
		
		if(!Base.isEmpty(nFileNM)) {
			if(comSys.showMsg("이수확인 파일을 삭제하시겠습니까?\n삭제 후에는 복구가 불가능합니다.", "Q")) {
				transaction("fileDel"
					, "http://182.162.100.32/fsp/MetLife/fileDelete.jsp?PATH=/MetLife/Risk/Edu&FILE=" + nFileNM
					, "" 
					, "out_ds=output"
					, "in_var2=2"
					, "fn_callback_fileDel2"
					, true
					, 0
					, false);
			}
			comSys.showMsg("첨부파일을 삭제하신 후 '저장'을 꼭 하시기 바랍니다.", "I");
		} else {
			comSys.showMsg("삭제할 파일이 없습니다.", "I");
		}
	}
}

/**
* 엑셀
**/
function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sGrid;  // 그리드명
	var sSheetName = 'Sheet1'; // 시트명
	var sFileName = '이수자정보'; // 파일명
  
   if(comSys.showMsg(" 이수자정보의 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
      comSys.exportExcel2(Div00.exGrid01, sFileName,sSheetName);   
   }   
}
/**
* 마스터 그리드 찍어서 디테일 조회
**/
function ds_list_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	fn_Searchdetail();
}

/**
* ds_list 변경전 체크할것
**/
function ds_list_cancolumnchange(obj:Dataset, e:DSColChangeEventInfo)
{
	if (e.columnid == "교육시작일" && e.newvalue > obj.getColumn(obj.rowposition, "교육종료일")){
		comSys.showMsg(" 교육시작일은 교육종료일 이전이어야 합니다.","E");
		return false;
	} else if (e.columnid == "교육종료일" && e.newvalue < obj.getColumn(obj.rowposition, "교육시작일")){
		comSys.showMsg("교육종료일은 교육시작일 이후여야 합니다.","E");
		return false;
	}
	
	if (e.columnid == "시작시간" || e.columnid == "종료시간"){
		var sNV = e.newvalue;
		var sNVL = sNV.length;
		var sHour = sNV.substring(0,2);
		var sMinute = sNV.substring(2,4);
		
		if(sNV < 0 || sHour > 24 || sMinute > 59){
			comSys.showMsg(e.columnid + "이 비정상적으로 입력되었습니다.","E");
			return false;
		}
		if(sNVL != 4){
			comSys.showMsg(e.columnid + "은 4자리 숫자로 이루어져야 합니다. 다시 입력해주세요.","E");
			return false;
		}
	}
}

function Div00_exGrid01_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var nRow = ds_detail.rowposition;
	
	if(e.col == 8) {
		
		var nFileNM = comSys.transNullToEmpty(ds_detail.getColumn(nRow, "이수확인파일명"));
		
		if (nFileNM == "") {
			comSys.showMsg("파일이 없습니다.", "E");
			return;
		} else {
			system.execBrowser("http://182.162.100.32/MetLife/Risk/Edu/" + nFileNM);
		}
	}
}
