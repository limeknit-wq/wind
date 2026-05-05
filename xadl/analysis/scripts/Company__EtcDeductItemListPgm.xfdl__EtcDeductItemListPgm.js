// /********************************************************************************
//  * Name			: EtcDeductItemListPgm.xfdl
//  * Title			: 기타공제항목관리
//  * Desc			: 기타공제항목관리
//  * 작성자		: S.H.J
//  * 작성일		: 2016.06.17
//  * 변경사항	:  
//  *******************************************************************************/

/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
 include "lib::comLib.xjs"; //공통함수 호출
 
 //==== 행 추가 수정시 제어하기 위한 변수
 var bMainUpdate = false; 
 var bMidleUpdate = false;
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
	
	exGrid00.valid = "공제_대분류코드|required^공제구분|required^공제항목명|required^순서|required";
	exGrid01.valid = "공제_항목코드|required^공제항목명|required^순서|required";
	exGrid02.valid = "공제_상세코드|required^공제항목명|required^순서|required";

}  

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
 
 /**
 * 조회
 */
function fn_search()
{		
		ds_main.enableevent = false;
		ds_main.clearData();
		ds_main.enableevent = true;
		
		ds_middle.enableevent = false;
		ds_middle.clearData();
		ds_middle.enableevent = true;
		
		ds_detail.enableevent = false;
		ds_detail.clearData();
		ds_detail.enableevent = true;
 
		fsp_clear();
		fsp_addSearch("company:EtcDeductItemListPgm_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,"ds_main=ds_output"	// outDs
			,"MOD=M"// args 
			,"fn_afterSearch"
			,true
			);
			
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
        sInDs = "ds_input=ds_main:U";
        sGbn = "M"; 
        
    }else if(comSys.isDsUpdateChk(ds_middle))
    {
		sInDs = "ds_input=ds_middle:U";
		sGbn = "L";    
		
    }else if(comSys.isDsUpdateChk(ds_detail))
    {	
		//sProcGbn = "DT";	
		sInDs = "ds_input=ds_detail:U";
		sGbn = "DT";    
	}
  
    
    //저장할(변경또는 추가) 데이터가 없으면 취소
    if(Base.isEmpty(sGbn))
    {
        comSys.showMsg("I0010","I");
        
        return;
    }
     
    //밸리데이션 체크
   //if(!comValid.isValid(sGridGbn)) return;
   
   switch(sGbn){
	case "M":
		if(!comValid.isValid(exGrid00)) return;
		break;
	case "L":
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
			"company:EtcDeductItemListPgm_iu"	// insert
			, "company:EtcDeductItemListPgm_iu"	// update
			, "company:EtcDeductItemListPgm_d"	// delete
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
	
	if(obj.name == "btn_01"){
		
		if((comSys.isDsUpdateChk(ds_middle)&&ds_middle.rowcount != 0)||(comSys.isDsUpdateChk(ds_detail) &&ds_detail.rowcount != 0))
		{	
			alert("공제항목 또는 상세항목이 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
		
		ds_middle.enableevent = false;
		ds_middle.clearData();
		ds_middle.enableevent = true;
		
		ds_detail.enableevent = false;
		ds_detail.clearData();
		ds_detail.enableevent = true;
			
		var nRow = ds_main.addRow();
			
			ds_main.setColumn(nRow,"공제_항목코드","*");
			ds_main.setColumn(nRow,"공제_상세코드","*");
			ds_main.setColumn(nRow,"사용여부","0");
			
			
	} else if(obj.name == "btn_03"){
	
		//데이터셋의 데이터가 없으면 취소
		if(ds_main.rowcount == 0) return;
	
		if((comSys.isDsUpdateChk(ds_main) &&ds_main.rowcount != 0)||(comSys.isDsUpdateChk(ds_detail) &&ds_detail.rowcount != 0))
		{	
			alert("대분류 또는 상세항목이가 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
		
		ds_detail.enableevent = false;
		ds_detail.clearData();
		ds_detail.enableevent = true;
		
		
		bMidleUpdate = true;
		var sMainCD = ds_main.getColumn(ds_main.rowposition,"공제_대분류코드");
		var sMainGbn = ds_main.getColumn(ds_main.rowposition,"공제구분");
		
		//sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	
		nRow = ds_middle.addRow();
		
		ds_middle.setColumn(nRow, "공제_대분류코드",sMainCD);
		ds_middle.setColumn(nRow, "공제_상세코드",'*');
		ds_middle.setColumn(nRow, "공제구분",sMainGbn);
		ds_middle.setColumn(nRow,"사용여부","0");
		ds_middle.setColumn(nRow,"업체직접신청","0");
		                  
		             
		
	}else{
		
		//데이터셋의 데이터가 없으면 취소
		if(ds_middle.rowcount == 0) return;
			
		if((comSys.isDsUpdateChk(ds_main) &&ds_main.rowcount != 0)||(comSys.isDsUpdateChk(ds_middle)&&ds_middle.rowcount != 0))
		{	
			alert("대분류 또는 공제항목이 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
		bMidleUpdate = false;
		var sMainCD = ds_middle.getColumn(ds_middle.rowposition,"공제_대분류코드");
		var sMainGbn = ds_middle.getColumn(ds_middle.rowposition,"공제구분");
		var sItemCD = ds_middle.getColumn(ds_middle.rowposition,"공제_항목코드");
		
		//sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	
		nRow = ds_detail.addRow();
		
		ds_detail.setColumn(nRow, "공제_대분류코드",sMainCD);
		ds_detail.setColumn(nRow, "공제_항목코드",sItemCD);
		ds_detail.setColumn(nRow, "공제구분",sMainGbn);
		
		ds_detail.setColumn(nRow,"사용여부","0");
		ds_detail.setColumn(nRow,"업체직접신청","0");
		                  
		ds_detail.setColumn(nRow,"단가",0);
		ds_detail.setColumn(nRow,"배송비",0);
		ds_detail.setColumn(nRow,"최소수량",0);
		ds_detail.setColumn(nRow,"최소금액",0);
	
	}
	
 }
 
 
/**
 * 행삭제
 */
function btn_del(obj:Button,  e:ClickEventInfo)
{

	if(obj.name == "btn_02"){
		
		if(comSys.isDsUpdateChk(ds_middle)||comSys.isDsUpdateChk(ds_detail))
		{	
			alert("공제항목 또는 상세항목이 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
	
		ds_main.enableevent = false;
		ds_main.deleteRow(ds_main.rowposition);
		fn_dataSearch("ds_main");
		ds_main.enableevent = true;
	
	}else if(obj.name == "btn_04"){
	
		//데이터셋의 데이터가 없으면 취소
		if(ds_middle.rowcount == 0) return;
	
		if(comSys.isDsUpdateChk(ds_main)||comSys.isDsUpdateChk(ds_detail))
		{	
			alert("대분류 또는 상세항목이가 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
	
		ds_middle.enableevent = false;
		ds_middle.deleteRow(ds_middle.rowposition);
		fn_dataSearch("ds_middle");
		ds_middle.enableevent = true;
		
		
	
	}else{
		
		//데이터셋의 데이터가 없으면 취소
		if(ds_middle.rowcount == 0) return;
	
		if(comSys.isDsUpdateChk(ds_main)||comSys.isDsUpdateChk(ds_middle))
		{	
			alert("대분류 또는 공제항목이 수정되었습니다. 저장 먼저 하세요.");
			return;
		}
	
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

function fn_afterSearch(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_main);
}

function fn_afterSearch2(ErrorCode, ErrorMsg)
{	
	sta_gridListCnt00.text = comSys.getGridRowCntText(ds_detail);
	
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
 * 공제항목 조회
 */
function fn_dataSearch(dsGbn){
	
	if(dsGbn == 'ds_main'){
		if(ds_main.rowcount == 0) return;
	}
	else if(dsGbn == 'ds_middle'){
		if(ds_middle.rowcount == 0) return;
	}
	
	
	var sMainCD = '';
	var sItemCD = '';
	var sMod = '';
	var sDsGbn = '';
	
	switch(dsGbn){
		case "ds_main":
			sMainCD =  ds_main.getColumn(ds_main.rowposition,"공제_대분류코드");
			sDsGbn = 'ds_middle';
			sMod = 'L';
			ds_input2.setColumn(0,"MOD",sMod);
			ds_input2.setColumn(0,"대분류코드",sMainCD);
			
			break;
		case "ds_middle":
		
			sMainCD =  ds_middle.getColumn(ds_middle.rowposition,"공제_대분류코드");
			sItemCD = ds_middle.getColumn(ds_middle.rowposition,"공제_항목코드"):
			
			sDsGbn = 'ds_detail';
			sMod = 'DT';
			ds_input2.setColumn(0,"MOD",sMod);
			ds_input2.setColumn(0,"대분류코드",sMainCD);
			ds_input2.setColumn(0,"항목코드",sItemCD);
			break;
	}
	
	
	fsp_clear();
	fsp_addSearch("company:EtcDeductItemListPgm_s", false);
	// connect the server 
	fsp_callService(
		""
		,""
		,"ds_input=ds_input2"	// inDs
		, sDsGbn+"=ds_output"	// outDs
		,""// args 
		,"fn_afterSearch"
		,true
		);

}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/** 
 * 상세 조회
 */
function ds_main_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	
	

		if(comSys.isDsUpdateChk(ds_middle))
		{	
			bMidleUpdate = true;
			alert("공제항목이 수정되었습니다. 저장 먼저 하세요.");
			return;

		}

		if(comSys.isDsUpdateChk(ds_detail))
		{	
			alert("상세항목이 수정되었습니다. 저장먼저하세요.");
			
			return;
		}
		
		var sType = ds_main.getRowType(ds_main.rowposition);
	
		if(sType == 2){
			ds_detail.enableevent = false;
			ds_detail.clearData();
			ds_detail.enableevent = true;
		}
		
		fn_dataSearch(obj.name);
	
}

function ds_middle_onrowposchanged(obj:Dataset, e:DSRowPosChangeEventInfo)
{
	
	if(comSys.isDsUpdateChk(ds_detail))
		{	
			alert("상세항목이 수정되었습니다. 저장먼저하세요.");
			
			return;
		}
	
	
	
		fn_dataSearch(obj.name);

}


