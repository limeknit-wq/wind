/********************************************************************************
 * Name			: PasswordManage.xfdl
 * Title		: 사업단 비밀번호 관리
 * Desc			: 사업단 비밀번호 관리
 * 작성자		: 박지영
 * 작성일		: 2020.03.03
 * 변경사항	: 
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	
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
	ds_input.clearData();
	var nRow = ds_input.addRow();
	
	ds_input.setColumn(nRow, "사원코드", gv_userId);
    
	
	fsp_clear();
	fsp_addSearch("company:PasswordManage_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input"	// inDs
		,"ds_list=ds_output"	// outDs
		,""	// args 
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
    if(!comSys.isDsUpdateChk(ds_list))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
    
    //밸리데이션 체크
   
   //if(!comValid.isValid(exGrid00)) return;
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"company:PasswordManage_i"	// insert
			, "company:PasswordManage_u"	// update
			, "company:PasswordManage_d"	// delete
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
			,"ds_input=ds_list:U"	// inDs
			,""	// outDs
			,""	// args 
			,"fn_afterSave"
			,false
		);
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
     sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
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
* 사원찾기 / 초기화
*/
function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "G") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
		
		var nRow = nDataset.rowposition;
		
		if(!Base.isEmpty(rtn)) {
			nDataset.setColumn(nRow, "사원코드"	, rtn[0]);
			nDataset.setColumn(nRow, "관리사원명"	, rtn[1]);
			nDataset.setColumn(nRow, "소속사업단"	, rtn[45]);
			nDataset.setColumn(nRow, "사업단명"	, rtn[46]);
		}
    }
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var tooltip		= obj.getCellProperty("body",e.col,"tooltiptext");
	var nRow = ds_list.rowposition;
	
	if (Base.isEmpty(tooltip)){
		return;
	}
	
	if (tooltip == "사원" && ds_list.getRowType(nRow)==2) { //2 == Dataset.ROWTYPE_INSERT
		fn_schSawon("G", ds_list, "", "");
	}
	
	if (tooltip == "관리" && ds_list.getRowType(nRow)!=2) { //1 == Dataset.ROWTYPE_NORMAL
		Div00.visible=true;
		Div00.Static02.text = ds_list.getColumn(nRow, "비밀번호");
		Div00.edt_useNm.value = "";
		Div00.edt_useNm00.value = "";
	}

}

/**
 * 행추가
 */
function btn_01_onclick(obj:Button,  e:ClickEventInfo)
{	
	ds_list.addRow();
}

/**
 * 행삭제
 */
function btn_02_onclick(obj:Button,  e:ClickEventInfo)
{
	ds_list.enableevent = false;
	ds_list.deleteRow(ds_list.rowposition);
	ds_list.enableevent = true;
}

function Div00_Button01_onclick(obj:Button,  e:ClickEventInfo)
{
	Div00.visible=false;
}

function Div00_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var nRow = ds_list.rowposition;
	var newPW = comSys.transNullToEmpty(Div00.edt_useNm.value);
	var newPW2 = comSys.transNullToEmpty(Div00.edt_useNm00.value);
	
	if(!(Base.isEmpty(newPW)) || !(Base.isEmpty(newPW2))){
		if(newPW != newPW2){
			comSys.showMsg("비밀번호가 일치하지 않습니다.","I");
			return false;
		}
		else{
			ds_list.setColumn(nRow, "비밀번호", newPW);
			//comSys.showMsg("저장을 꼭 해주세요","I");
			fn_save();
		}
	}
	
	Div00.visible=false;
}
