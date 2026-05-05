/********************************************************************************
 * Name			: QuestionMaster.xfdl
 * Title		: 설문조사 관리
 * Desc			: 설문조사 관리
 * 작성자		: S.H.J
 * 작성일		: 2016.10.06
 * 변경사항	:  
 *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bMiddleUpdate = false;
 var bDetailUpdate = false;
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
 	
 	exGrid00.valid = "제목|required^시작일자|required^종료일자|required^순서|min:1";
  	exGrid01.valid = "문항|required^보기타입|required^보기갯수|min:1^순서|min:1";
 	exGrid02.valid = "답변|required^순서|min:1";

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{

		fn_dataSearch("M");	
}


/**
 * 저장 호출
 */
function fn_save()
{	
   
    
    var sInDs 	= ""; 	//input ds 구분
    var sGbn 	= "";
    
    //==== 데이터셋 구분해주기
    if(comSys.isDsUpdateChk(ds_main))
    {	
        sInDs = "ds_input_QM=ds_main:U";
        sGbn = "M"; 
        
    }else if(comSys.isDsUpdateChk(ds_middle))
    {
		sInDs = "ds_input_QM=ds_middle:U";
		sGbn = "MD";    
		
    }else if(comSys.isDsUpdateChk(ds_detail))
    {	
		//sProcGbn = "DT";	
		sInDs = "ds_input_QM=ds_detail:U";
		sGbn = "DT";    
	}
  
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
     
    //밸리데이션 체크
   switch(sGbn){
	case "M":
		if(!comValid.isValid(exGrid00)) return;
		break;
	case "MD":
		if(!comValid.isValid(exGrid01)) return;
		break;
	case "DT":
		if(!comValid.isValid(exGrid02)) return;
		break;
   }
   
   
    //저장하시겠습니까 질의
    if(comSys.showMsg("C0001","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"company:QuestionMaster_i"	// insert
			, "company:QuestionMaster_u"	// update
			, "company:QuestionMaster_d"	// delete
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
			,sInDs 	// inDs
			,""	// outDs
			,"GBN="+sGbn	// args 
			,"fn_afterSave"
			,false
		);	 	
	}
}


/**
 * 행추가
 */
 function btn_add(obj:Button,  e:ClickEventInfo)
 {
 
	var nRow = "";
	var sData = "";
	
	if(obj.name == "btn_01"){ //제목
		
		if(fn_DataUpdateChk("ds_main")) return;

			ds_middle.enableevent = false;
			ds_middle.clearData();
			ds_middle.enableevent = true;
			
			ds_detail.enableevent = false;
			ds_detail.clearData();
			ds_detail.enableevent = true;
				
			nRow = ds_main.addRow();
				
			ds_main.setColumn(nRow,"중분류","0");
			ds_main.setColumn(nRow,"소분류","0");
			ds_main.setColumn(nRow,"모드","제목");
			ds_main.setColumn(nRow,"순서",0);
			ds_main.setColumn(nRow,"사용여부",1);
		
			bMainUpdate = true;
				
			
	}else if(obj.name == "btn_03"){
	
		//데이터셋의 데이터가 없으면 취소
		if(ds_main.rowcount == 0) return;
	
		if(fn_DataUpdateChk("ds_middle")) return;
		
			ds_detail.enableevent = false;
			ds_detail.clearData();
			ds_detail.enableevent = true;
			
			bMiddleUpdate = true;
			
			var sMainCD = ds_main.getColumn(ds_main.rowposition,"대분류");
			
			//sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
		
			nRow = ds_middle.addRow();
			
			ds_middle.setColumn(nRow,"대분류",sMainCD);
			ds_middle.setColumn(nRow,"소분류","0");
			ds_middle.setColumn(nRow,"모드","문항");
			ds_middle.setColumn(nRow,"보기갯수",0);
			ds_middle.setColumn(nRow,"순서",0);
			ds_middle.setColumn(nRow,"사용여부",1);

	}else{
		
		//데이터셋의 데이터가 없으면 취소
		if(ds_middle.rowcount == 0) return;
		if(fn_DataUpdateChk("ds_detail")) return;	
		
		var sCount = ds_middle.getColumn(ds_middle.rowposition,"보기갯수"); 
		
		if(sCount = ds_middle.rowcount) alert("보기갯수를 초과했습니다."); return;
		
		
			bDetailUpdate = true;
			
			var sMainCD = ds_middle.getColumn(ds_middle.rowposition,"대분류");
			var sMiddleCD = ds_middle.getColumn(ds_middle.rowposition,"중분류");
			var sType = ds_middle.getColumn(ds_middle.rowposition,"보기타입"); 
			
			//sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
		
			nRow = ds_detail.addRow();
			
			ds_detail.setColumn(nRow,"대분류",sMainCD);
			ds_detail.setColumn(nRow,"중분류",sMiddleCD);
			ds_detail.setColumn(nRow,"모드","보기");
			ds_detail.setColumn(nRow,"보기타입",sType);
			ds_detail.setColumn(nRow,"보기갯수",sCount);
			ds_detail.setColumn(nRow,"점수",0);
			ds_detail.setColumn(nRow,"순서",0);
			ds_detail.setColumn(nRow,"사용여부",1);
			
			if(sType == "텍스트박스"){
				ds_detail.setColumn(nRow,"직접입력여부",1);
			}else{
				ds_detail.setColumn(nRow,"직접입력여부",0);
			}
			
	}
	
 }
 
 
/**
 * 행삭제
 */
function btn_del(obj:Button,  e:ClickEventInfo)
{
	if(obj.name == "btn_02"){
		if(fn_DataUpdateChk("ds_main")) return;
		bMainUpdate = true;
		ds_main.enableevent = false;
		ds_main.deleteRow(ds_main.rowposition);
		ds_main.enableevent = true;
 
	}else if(obj.name == "btn_04"){
		//데이터셋의 데이터가 없으면 취소
		if(ds_main.rowcount == 0) return;
		if(fn_DataUpdateChk("ds_middle")) return;
		bMiddleUpdate = true;
		ds_middle.enableevent = false;
		ds_middle.deleteRow(ds_middle.rowposition);
		ds_middle.enableevent = true;
 
		
	}else{
		//데이터셋의 데이터가 없으면 취소
		if(ds_middle.rowcount == 0) return;
		if(ds_detail.rowcount == 0) return;
		if(fn_DataUpdateChk("ds_detail")) return;
		bDetailUpdate = true; 
		ds_detail.enableevent = false;
		ds_detail.deleteRow(ds_detail.rowposition);
		ds_detail.enableevent = true;
 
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

function fn_afterSearch(ErrorCode, ErrorMsg, TrId)
{	
	if(TrId == "M"){
 
		sta_gridListCnt.text = comSys.getGridRowCntText(ds_main);
		if(ds_main.rowcount == 0){
				ds_detail.enableevent = false;
				ds_detail.clearData();
				ds_detail.enableevent = true;
				
				sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
 
			}
	}else if(TrId == "MD"){
		sta_gridListCnt00.text = comSys.getGridRowCntText(ds_middle);
			if(ds_middle.rowcount == 0){
				ds_detail.enableevent = false;
				ds_detail.clearData();
				ds_detail.enableevent = true;
			
				sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
			}
	}else if(TrId == "DT"){
		sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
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
		bMainUpdate = false; 
		bMiddleUpdate = false;
		bDetailUpdate = false;
        fn_search("M");
    }
}

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
/** 
 * 상세 조회
 */
function fn_dataSearch(dsGbn){

	var sMainCd = 0;		//대분류
	var sMiddleCd = 0;		//중분류
	var sTitle = "";		//제목
	var sOutDs = "";		//데이터셋 구분
	
	switch(dsGbn){
		case "M":	//제목 조회
			sTitle = comSys.transNullToEmpty(div_search.edt_title.value);
			sOutDs = "ds_main=ds_output_QM"
			break;
		
		case "MD":	//문항 조회
			sMainCd = ds_main.getColumn(ds_main.rowposition,"대분류");
			sOutDs = "ds_middle=ds_output_QM";
			break;
			
		case "DT": //보기 조회
			sMainCd = ds_middle.getColumn(ds_middle.rowposition,"대분류");
			sMiddleCd = ds_middle.getColumn(ds_middle.rowposition,"중분류");
			sOutDs = "ds_detail=ds_output_QM";
		 
			break;
	}
	
	ds_input_QM.setColumn(0,"MOD",dsGbn);
	ds_input_QM.setColumn(0,"대분류",sMainCd);
	ds_input_QM.setColumn(0,"중분류",sMiddleCd);
	ds_input_QM.setColumn(0,"제목",sTitle);
	
	fsp_clear();
	fsp_addSearch("company:QuestionMaster_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input_QM=ds_input_QM"	// inDs
		,sOutDs	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		,false
		,false
		,dsGbn
		);
}

/** 
 * 데이터 업데이트 체크
 */
function fn_DataUpdateChk(sDsGbn){
	
	if(sDsGbn == "ds_main"){		//제목 수정
		if(comSys.isDsUpdateChk(ds_middle)){	
			bMiddleUpdate = true;
			alert("문항이 수정되었습니다. 저장 먼저 하세요.");
			return true; 
		}else if(comSys.isDsUpdateChk(ds_detail)){	
			bDetailUpdate = true;
			alert("보기가 수정되었습니다. 저장먼저하세요.");
			return true;
		}else{	 
			bMiddleUpdate = false;
			bDetailUpdate = false;
			return false;
		}
		
	}else if(sDsGbn == "ds_middle"){		//문항 수정
		if(comSys.isDsUpdateChk(ds_main)){	
			bMainUpdate = true;
			alert("제목이 수정되었습니다. 저장먼저하세요.");
			return true;
		}else if(comSys.isDsUpdateChk(ds_detail)){	
			bDetailUpdate = true;
			alert("보기가 수정되었습니다. 저장먼저하세요.");
			return true;
		}else{
			bMainUpdate = false;
			bDetailUpdate = false;
			return false;
		}
		
	}else{
		if(comSys.isDsUpdateChk(ds_main)){	//보기 수정
			bMainUpdate = true;
			alert("제목이 수정되었습니다. 저장먼저하세요.");
			return true;
		}else if(comSys.isDsUpdateChk(ds_middle)){	
			bMiddleUpdate = true;
			alert("문항이 수정되었습니다. 저장 먼저 하세요.");
			return true; 
		}else{
			bMainUpdate = false;
			bMiddleUpdate = false;
			return false;
		}
	}
	
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/** 
 * 상세 조회
 */
function fn_detailDataSearch(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	var sType = obj.getRowType(obj.rowposition);
	
	if(obj.name == "ds_main"){
		
			if(sType == 2){
				ds_middle.enableevent = false;
				ds_middle.clearData();
				ds_middle.enableevent = true;
				
				ds_detail.enableevent = false;
				ds_detail.clearData();
				ds_detail.enableevent = true;
				
				sta_gridListCnt00.text = comSys.getGridRowCntText(ds_middle);
				sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
				return;
			}
			fn_dataSearch("MD"); //문항 상세조회
 	 
	}else if(obj.name == "ds_middle"){
 
		if(sType == 2){
			ds_detail.enableevent = false;
			ds_detail.clearData();
			ds_detail.enableevent = true;
			
			sta_gridListCnt01.text = comSys.getGridRowCntText(ds_detail);
		}
		fn_dataSearch("DT"); //보기 상세조회
	}
 
}

/** 
 * 수정시 이동제어
 */
function fn_MoveControl(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	switch(obj.name){
		case "ds_main":
			if(fn_DataUpdateChk("ds_main")) return false;
			break;
		case "ds_middle":
			if(fn_DataUpdateChk("ds_middle"))return false; 
			break;
	}
 
}
 
function exGrid00_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var sYN = ds_main.getRowType(ds_main.rowposition);
	
	if(e.col == 6 && sYN != 2){
 
		var sTopNo = ds_main.getColumn(ds_main.rowposition,"대분류");
		var oArgs = { pv_TopNo:sTopNo
					 };  
				 
		var rtn = comSys.openPopup("Company::QuestionInvestigation.xfdl", "QuestionInvestigation", oArgs);	
	}
}
