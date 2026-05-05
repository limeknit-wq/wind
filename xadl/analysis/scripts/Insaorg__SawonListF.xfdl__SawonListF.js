// /********************************************************************************
//  * Name			: SawonListALL.xfdl
//  * Title			: 사원리스트 전체
//  * Desc			: 사원 전체 리스트 - 엑셀출력용
//  * 작성자		: BSPARK
//  * 작성일		: 2016.03.30
//  * 변경사항	:  
//  *******************************************************************************/



/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출
 
var fv_sDate;
var fv_deptLevel = 5;
  
// 로그인 사원정보 가져오기
var fv_NO_EMP  =    comSys.getUserInfo('NO_EMP');

var fv_sCdDept  = "";
var fv_reTire   = "";
var FV_EMP_ORG_LEVEL = application.gds_userInfo.getColumn(0,"조직권한코드");
var fv_OrgAuthCode = comSys.getUserInfo('조직권한코드');


/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
 
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
 
	gfn_loadForm(obj);
	//trace(FV_EMP_ORG_LEVEL)
   
   // div_search.exOrg_dept.exFn_compoClear(); //조직콤포넌트 초기화
    today			= Base.date.getDate();	
	//공통코드 설정
	var param = [
	
	
	         // 권한
	          {code:"SY00", dsName:"_ds_cdAuthority",selecttype:"A",targetObj:div_search.cbo_cdAuthority, edit: false} 
	         // 직책
 	          ,{code:"IS10", dsName:"_ds_cdJobres",selecttype:"A",targetObj:div_search.cbo_cdJobres, edit: false} 
 	         // 
 	         ,{code:"HU202", dsName:"_ds_hu202",selecttype:"A",targetObj:div_search.Combo01, edit: false} 
	         // 직무(총무)
 	        //{code:"HU44", dsName:"_ds_cdJob3",targetObj:exGrid00, bindcolumn:"직무코드", edit: false}
 	       
 	  //      ,{code:"HU202", dsName:"_ds_hu202_1", targetObj:exGrid00, bindcolumn: "재직구분", edit: false} 
 	     //   ,{code:"HU201", dsName:"_ds_hu201", targetObj:exGrid00, bindcolumn: "사원구분", edit: false} 
 	        // 계좌정보 - 은행
 			,{code:"SY24", dsName:"_ds_cdBank1",targetObj:exGrid00, bindcolumn:"은행코드", edit: false}
 		//	,{code:"SY24", dsName:"_ds_cdBank2",targetObj:exGrid01, bindcolumn:"은행명", edit: false}
 			// 직군
			,{code:"IS10", dsName:"_ds_cdJob4",targetObj:exGrid00, bindcolumn:"직책코드", edit: false}
			// 생보, 손보 자격
			,{code:"HU203", dsName:"_ds_HU203",targetObj:exGrid00, bindcolumn:"생보협회자격", edit: false}
			,{code:"HU203", dsName:"_ds_HU203_2",targetObj:exGrid00, bindcolumn:"손보협회자격", edit: false}
			,{code:"HU203", dsName:"_ds_HU203_3",targetObj:exGrid01, bindcolumn:"생보협회자격", edit: false}
			,{code:"HU203", dsName:"_ds_HU203_4",targetObj:exGrid01, bindcolumn:"손보협회자격", edit: false}
			// 예/아니오
			,{code:"IS98", dsName:"_ds_YN",targetObj:cbo_hiden7, edit: false}
			//엑셀용
		//	,{code:"IS01", dsName:"ds_IS01",targetObj:exGrid01, bindcolumn: "생보협회보험사",edit: false}
		//	,{code:"IS01", dsName:"ds_IS01_2",targetObj:exGrid01, bindcolumn: "손보협회보험사",edit: false}
 	   //     ,{code:"HU202", dsName:"_ds_hu202_2", targetObj:exGrid01, bindcolumn: "재직구분", edit: false} 
 	    //    ,{code:"HU201", dsName:"_ds_hu201_2", targetObj:exGrid01, bindcolumn: "사원구분", edit: false} 
 	        //경력여부
 	   //     ,{code:"HU204", dsName:"_ds_HU204",edit: false}
	        // ,{code:"IS26", dsName:"ds_IS26", targetObj:exGrid00, bindcolumn:"YN_CLOSE", edit: "false"} // 마감여부

		];
		
	//공통코드 가져오기
	 gfn_comCode(param);	
	
	div_search.cp_periodCal00.setData(["20000101", today]);
	// 상위권한자만 사원검색 허용
	if(parseInt(FV_EMP_ORG_LEVEL) < 99){
        div_search.btn_fndsawon.enable = true;
        div_search.btn_initSawon.enable = true;
        div_search.edt_sawon_nm.enable = true;
        
	}else{
        div_search.btn_fndsawon.enable = false;
        div_search.btn_initSawon.enable = false;
        div_search.edt_sawon_nm.enable = false;
	}
	
	// 2025.11.06 유정목 : 강현미 팀장 요청, [지점/센터(팀)/팀/FC] CSV 다운로드 제한 요청
	trace("조직권한코드 : " + Number(fv_OrgAuthCode));
	
	if(Number(fv_OrgAuthCode) > 2) {
		Button00.visible = false; // 엑셀2 버튼 숨김 처리
		div_search.btn_01.visible = false; // CSV 버튼 숨김 처리
	} // End of if

	// 상위권한자만 주민번호 열람 허용
	if(parseInt(FV_EMP_ORG_LEVEL) > 01){ // 권한코드가 02 이상일 때만
		exGrid01.deleteContentsCol(37); //주민번호 컬럼 삭제
	}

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
	 //trace(fv_reTire);
	ds_input.clearData();
	
	var nRow = ds_input.addRow();
	var sGB = "ALL";
	var sDeptCd = fn_ogranLastVal();  
	
	var sName   = comSys.transNullToEmpty(div_search.edt_sawon_nm.value);
	var sEmpNo  = comSys.transNullToEmpty(div_search.edt_sawon_cd.value);
    var sJobres = div_search.cbo_cdJobres.value;
	var sDateGbn = div_search.Combo00.value;
	var nSDate	= div_search.cp_periodCal00.getData()[0];
 	var nEDate	= div_search.cp_periodCal00.getData()[1];   
	var sWorkGbn = comSys.transNullToEmpty(div_search.Combo01.value);
	var sRetireYN = div_search.Radio00.value;  // T:유지만 F:폐쇄만 A:전체
	var sGNum = comSys.transNullToEmpty(div_search.edt_gNum.value);
	
	ds_input.setColumn(nRow, "점포코드", sDeptCd);
	ds_input.setColumn(nRow, "사원명", sName);	
	ds_input.setColumn(nRow, "사원코드", sEmpNo);	
	ds_input.setColumn(nRow, "직책코드"	, sJobres);
	ds_input.setColumn(nRow, "조회일자구분", sDateGbn);
	ds_input.setColumn(nRow, "시작일자", nSDate);
	ds_input.setColumn(nRow, "종료일자", nEDate);
	ds_input.setColumn(nRow, "재직구분", sWorkGbn);
	ds_input.setColumn(nRow, "폐쇄조직포함", sRetireYN);
	ds_input.setColumn(nRow, "고유번호", sGNum);
	
	fsp_clear();
	fsp_addSearch("10.metlife/insaorg:SawonList", false);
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

// 점포코드="+sDeptCd +
// 		" 사원명="+sName+
// 		" 사원코드="+sEmpNo+
// 		" 직책코드="+sJobres+
// 		" 조회일자구분="+sDateGbn+
// 		" 시작일자="+nSDate+
// 		" 종료일자="+nEDate+
// 		" 재직구분="+sWorkGbn
 

 /**
 * 출력
 */

function fn_print()
{
this. print(false);
}

function fn_savehist()
{
	var sGB = "본사";
	
	fsp_clear();
	fsp_addSingle("insaorg:SawonListALL_hist", "",0,"");
	// connect the server 
	fsp_callService(
		""
		,""
		,""   	// inDs
		,""		// outDs
		,"사원코드="+gv_userId+" 구분="+sGB	// args 
		,"fn_aftersavehist"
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
    ds_list.rowposition=-1;
	sta_gridListCnt.text = comSys.getGridRowCntText(ds_list);
		
	//음력변환
	/*for(var i=0; i<ds_list.rowcount;i++)
	{
		var solD = ds_list.getColumn(i,'음양력구분_HU48');
		var solDate = ds_list.getColumn(i,'생년월일');
		
		if (solD == '음력')
		{		
			var lunDate = fn_lunarToSolar(solDate, false);		//윤달 체크 안함...
			
			//trace(solDate+" "+lunDate);
			
			if (lunDate != null && lunDate.length == 8)
			{
				ds_list.setColumn(i, "양력변환생년월일", lunDate.substring(4,8));		//월 일 만 표시
			}
		}
		else if (solD == '양력')
		{
			if(solDate.length == 8)
			{
				ds_list.setColumn(i, "양력변환생년월일", solDate.substring(4,8));
			}
		}
	}
	*/
	 Display_Message("", false); 
}

function fn_aftersavehist(ErrorCode, ErrorMsg)
{
	trace("출력 이력 저장 완료");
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
      sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
 } 

  

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
 /**
 * 마감 등록, 취소
 */


function btn_CLOSE_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_Close(obj);
}


function fn_excel(obj:Button,  e:ClickEventInfo)
{
   var sGrid;  // 그리드명
   var sSheetName = "메가사원현황_"+today; // 시트명
   var sFileName ="메가사원현황_"+today; // 파일명
	//trace(sSheetName)
	if (ds_list.rowcount < 5000 ){
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			comSys.exportExcel2(exGrid01, sFileName,sSheetName,false);
			
			fn_savehist();
		}	
	} else {
		if(comSys.showMsg("[CSV]파일로 내문서 폴더에 내보내기를 진행하시겠습니까? \n\n [취소버튼] 선택시 [엑셀파일] 로 내보냅니다.","Q")){ 
			excel_down_csv("메가사원현황_"+today,exGrid01);		  
		} else {
			comSys.exportExcel2(exGrid01, "","메가사원현황_"+today,false);   
			
			fn_savehist();
		}
	}
   
//    if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
//       comSys.exportExcel2(exGrid00, sFileName,sSheetName);   
//    }   
}

// 엑셀다운로드 1 => CSV 형태..
function excel_down_csv(jeName,dsNam){
	//ExportItem 삭제 방법1
	var sheetName = jeName;  
    var fileName = sheetName+".csv";
    
    var csvdata=  "";
	
	//Head추가
	var nCount = dsNam.getCellCount("Head");
	
	for(var i=0;i<nCount;i++){
		//trace(i+' '+dsNam.getCellText(-1,i));
		
		csvdata= csvdata+ "\""+dsNam.getCellText(-1,i)+"\"";
		if(i!=nCount-1){
			csvdata=csvdata+",";
		}
	}
	
	//return;
	
	//body추가
	 csvdata = csvdata + "\n" +  dsNam.getCsvData() 
	
	//Summary추가
     nCount = dsNam.getCellCount("Summary");
     if(nCount>0){
      csvdata = csvdata + "\n";
     }
 	for(var i=0;i<nCount;i++){
 		csvdata= csvdata+ "\""+dsNam.getCellText(-2,i)+"\"";
 		if(i!=nCount-1){
 		csvdata=csvdata+",";
 		}
 	}
		

	//*---------------------------------------------------------------------------------
 	// 저장일 경우 파일 선택창을 오픈한다 (START)
 	//*---------------------------------------------------------------------------------  
    /*
		170517 FileDialog00생성 방법 변경.송하나
		var virtualFile = FileDialog00.open("파일저장", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
	*/
 	var fdlg = new FileDialog;    
    var virtualFile =  fdlg.open("save file", FileDialog.SAVE, "%MYDOCUMENT%", fileName);
    var fileName = virtualFile.fullpath;   
     
	var vfile = new VirtualFile(fileName, VirtualFile.openWrite | VirtualFile.openText);
	vfile.write(csvdata);
	vfile.close();
	

}


/*
 * Function Name : fn_lunarToSolar
 * Description   : 음력을 양력으로 변환
 * Parameter     : 년월일, 윤달
 * Return        : 년월일, 실패시 null
 * Example       : fn_lunarToSolar("20121231", true);
 */
function fn_lunarToSolar(sDate, bLeap) 
{
	var sMd         = "31,0,31,30,31,30,31,31,30,31,30,31";
	var arrMd       = new Array();	
	var arrBaseInfo = new Array();
	var nTd         = 0;
	var nSy, nSm, nSd;			    // 계산된 양력 년, 월, 일을 저장할 변수
	var nY1, nM1, nY2, nY3, nTemp;	// 임시변수	
	var nLeap;    
        
	var nLy = parseInt(sDate.substr(0,4), 10);
	var nLm = parseInt(sDate.substr(4,2), 10);
	var nLd = parseInt(sDate.substr(6,2), 10);	

	if (nLy < 1841 || nLy > 2043)	
	{
		//alert("범위를 벗어났습니다");
        return null;
    }	

	arrBaseInfo = fn_solarBase();
	arrMd       = sMd.split(",");
    arrMd[1]    = 28;
    
    //윤년여부 확인
    if ((nLy % 4) == 0) 
    {
        if ((nLy % 100) != 0 || (nLy % 400) == 0)
        { 
            arrMd[1] = 29;
        }
    } 
		
	nY1   = nLy - 1841;
	nM1   = nLm - 1;
	nLeap = 0;
	
	if (parseInt(arrBaseInfo[nY1 * 12 + nM1]) > 2)
	{
		//윤년여부 확인
        if ((nLy % 4) == 0) 
        {
            if ((nLy % 100) != 0 || (nLy % 400) == 0)
            { 
                nLeap = 1;
            }
        } 
	}
	
	if (nLeap == 1)
	{
		switch (parseInt(arrBaseInfo[nY1 * 12 + nM1]))
		{
			case 3 : nTemp = 29;
					 break;
			case 4 : nTemp = 30;
					 break;			
			case 5 : nTemp = 29;
					 break;			
			case 6 : nTemp = 30;
					 break;
		}
	}
	else
	{
		switch (parseInt(arrBaseInfo[nY1 * 12 + nM1]))
		{
			case 1 : nTemp = 29;
					 break;			
			case 2 : nTemp = 30;
					 break;			
			case 3 : nTemp = 29;
					 break;			
			case 4 : nTemp = 29;
					 break;			
			case 5 : nTemp = 30;
					 break;			
			case 6 : nTemp = 30;
					 break;			
		}
	}
	
	for (var i = 0; i <= nY1 - 1; i++)
	{
		for (var j = 0; j <= 11; j++)
		{
			switch (parseInt(arrBaseInfo[i * 12 + j]))
			{
				case 1 : nTd = nTd + 29;
						 break;
				case 2 : nTd = nTd + 30;
						 break;				
				case 3 : nTd = nTd + 58;
						 break;				
				case 4 : nTd = nTd + 59;
						 break;				
				case 5 : nTd = nTd + 59;
						 break;				
				case 6 : nTd = nTd + 60;
						 break;				
			}
		}
	}

	for (var j = 0; j <= nM1 - 1; j++)
	{
		switch (parseInt(arrBaseInfo[nY1 * 12 + j]))
		{
			case 1 : nTd = nTd + 29;
					 break;			
			case 2 : nTd = nTd + 30;
					 break;						
			case 3 : nTd = nTd + 58;
					 break;						
			case 4 : nTd = nTd + 59;
					 break;						
			case 5 : nTd = nTd + 59;
					 break;						
			case 6 : nTd = nTd + 60;
					 break;						
		}
	}

	if (nLeap == 1)
	{
		switch (parseInt(arrBaseInfo[nY1 * 12 + nM1]))
		{
			case 3 : nTemp = 29;
					 break;						
			case 4 : nTemp = 29;
					 break;						
			case 5 : nTemp = 30;
					 break;						
			case 6 : nTemp = 30;
					 break;						
		}
	}
	
	nTd = nTd + nLd + 22;
	
	if (bLeap)
	{
		switch (parseInt(arrBaseInfo[nY1 * 12 + nM1]))
		{
			case 3 : nTd = nTd + 29;
					 break;						
			case 4 : nTd = nTd + 30;
					 break;						
			case 5 : nTd = nTd + 29;
					 break;						
			case 6 : nTd = nTd + 30;
					 break;						
		}
	}
	
	nY1 = 1840;
	do
	{
		nY1 = nY1 + 1;
        
        nLeap = 0;
        
		//윤년여부 확인
        if ((nY1 % 4) == 0) 
        {
            if ((nY1 % 100) != 0 || (nY1 % 400) == 0)
            { 
                nLeap = 1;
            }
        } 

		if (nLeap == 1)
		{
			nY2 = 366;
		}
		else
		{
			nY2 = 365;
		}

		if( nTd <= nY2 )
		{
			break;
		}
			
		nTd = nTd - nY2;
	}
	while(1);

	nSy      = nY1;
	arrMd[1] = nY2 - 337;
	nM1      = 0;
	
	do
	{
		nM1 = nM1 + 1;
		if (nTd <= parseInt(arrMd[nM1-1]))
		{
			break;
		}
		nTd = nTd - parseInt(arrMd[nM1-1]);
	}
	while(1);
	
	nSm = nM1;
	nSd = nTd;
	nY3 = nSy;
	nTd = nY3 * 365 + parseInt(nY3/4) - parseInt(nY3/100) + parseInt(nY3/400);
	
	for (var i = 0; i <= nSm - 1; i++)
	{
		nTd = nTd + parseInt(arrMd[i]);
	}

	nTd = nTd + nSd;

    var sRtn = nY3; 
    sRtn = sRtn + nSm.toString().padLeft(2, "0"); 
    sRtn = sRtn + nSd.toString().padLeft(2, "0");    

	return sRtn;	
}

/*
 * Function Name : fn_solarBase
 * Description   : 각 월별 음력 기준 정보를 처리하는 함수(처리가능 기간  1841 - 2043년)
 * Parameter     : 
 * Return        : 음력 기준정보
 * Example       : fn_solarBase();
 */
function fn_solarBase()
{
	var sBase;
	
	//1841
	sBase = "1,2,4,1,1,2,1,2,1,2,2,1,";
	sBase += "2,2,1,2,1,1,2,1,2,1,2,1,";
	sBase += "2,2,2,1,2,1,4,1,2,1,2,1,";
	sBase += "2,2,1,2,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,2,1,2,1,2,1,2,1,";
	sBase += "2,1,2,1,5,2,1,2,2,1,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,2,3,2,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,1,2,1,1,2,2,1,2,";
	//1851
	sBase += "2,2,1,2,1,1,2,1,2,1,5,2,";
	sBase += "2,1,2,2,1,1,2,1,2,1,1,2,";
	sBase += "2,1,2,2,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,1,2,5,2,1,2,1,2,";
	sBase += "1,1,2,1,2,2,1,2,2,1,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,5,2,1,2,1,2,2,2,";
	sBase += "1,2,1,1,2,1,1,2,2,1,2,2,";
	sBase += "2,1,2,1,1,2,1,1,2,1,2,2,";
	sBase += "2,1,6,1,1,2,1,1,2,1,2,2,";
	//1861
	sBase += "1,2,2,1,2,1,2,1,2,1,1,2,";
	sBase += "2,1,2,1,2,2,1,2,2,3,1,2,";
	sBase += "1,2,2,1,2,1,2,2,1,2,1,2,";
	sBase += "1,1,2,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,1,2,4,1,2,2,1,2,2,1,";
	sBase += "2,1,1,2,1,1,2,2,1,2,2,2,";
	sBase += "1,2,1,1,2,1,1,2,1,2,2,2,";
	sBase += "1,2,2,3,2,1,1,2,1,2,2,1,";
	sBase += "2,2,2,1,1,2,1,1,2,1,2,1,";
	sBase += "2,2,2,1,2,1,2,1,1,5,2,1,";
	//1871
	sBase += "2,2,1,2,2,1,2,1,2,1,1,2,";
	sBase += "1,2,1,2,2,1,2,1,2,2,1,2,";
	sBase += "1,1,2,1,2,4,2,1,2,2,1,2,";
	sBase += "1,1,2,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,1,2,1,1,2,1,2,2,2,1,";
	sBase += "2,2,1,1,5,1,2,1,2,2,1,2,";
	sBase += "2,2,1,1,2,1,1,2,1,2,1,2,";
	sBase += "2,2,1,2,1,2,1,1,2,1,2,1,";
	sBase += "2,2,4,2,1,2,1,1,2,1,2,1,";
	sBase += "2,1,2,2,1,2,2,1,2,1,1,2,";
	//1881
	sBase += "1,2,1,2,1,2,5,2,2,1,2,1,";
	sBase += "1,2,1,2,1,2,1,2,2,1,2,2,";
	sBase += "1,1,2,1,1,2,1,2,2,2,1,2,";
	sBase += "2,1,1,2,3,2,1,2,2,1,2,2,";
	sBase += "2,1,1,2,1,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,2,1,1,2,1,2,1,2,";
	sBase += "2,2,1,5,2,1,1,2,1,2,1,2,";
	sBase += "2,1,2,2,1,2,1,1,2,1,2,1,";
	sBase += "2,1,2,2,1,2,1,2,1,2,1,2,";
	sBase += "1,5,2,1,2,2,1,2,1,2,1,2,";
	//1891
	sBase += "1,2,1,2,1,2,1,2,2,1,2,2,";
	sBase += "1,1,2,1,1,5,2,2,1,2,2,2,";
	sBase += "1,1,2,1,1,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,1,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,5,1,2,1,2,1,2,1,";
	sBase += "2,2,2,1,2,1,1,2,1,2,1,2,";
	sBase += "1,2,2,1,2,1,2,1,2,1,2,1,";
	sBase += "2,1,5,2,2,1,2,1,2,1,2,1,";
	sBase += "2,1,2,1,2,1,2,2,1,2,1,2,";
	sBase += "1,2,1,1,2,1,2,5,2,2,1,2,";
	//1901
	sBase += "1,2,1,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,2,1,1,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,3,2,1,1,2,2,1,2,";
	sBase += "2,2,1,2,1,1,2,1,1,2,2,1,";
	sBase += "2,2,1,2,2,1,1,2,1,2,1,2,";
	sBase += "1,2,2,4,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,1,2,2,1,2,1,2,1,";
	sBase += "2,1,1,2,2,1,2,1,2,2,1,2,";
	sBase += "1,5,1,2,1,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,2,1,2,2,2,1,";
	//1911
	sBase += "2,1,2,1,1,5,1,2,2,1,2,2,";
	sBase += "2,1,2,1,1,2,1,1,2,2,1,2,";
	sBase += "2,2,1,2,1,1,2,1,1,2,1,2,";
	sBase += "2,2,1,2,5,1,2,1,2,1,1,2,";
	sBase += "2,1,2,2,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,1,2,2,1,2,1,2,1,";
	sBase += "2,3,2,1,2,2,1,2,2,1,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,5,2,2,1,2,2,";
	sBase += "1,2,1,1,2,1,1,2,2,1,2,2,";
	//1921
	sBase += "2,1,2,1,1,2,1,1,2,1,2,2,";
	sBase += "2,1,2,2,3,2,1,1,2,1,2,2,";
	sBase += "1,2,2,1,2,1,2,1,2,1,1,2,";
	sBase += "2,1,2,1,2,2,1,2,1,2,1,1,";
	sBase += "2,1,2,5,2,1,2,2,1,2,1,2,";
	sBase += "1,1,2,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,1,2,2,";
	sBase += "1,5,1,2,1,1,2,2,1,2,2,2,";
	sBase += "1,2,1,1,2,1,1,2,1,2,2,2,";
	sBase += "1,2,2,1,1,5,1,2,1,2,2,1,";
	//1931
	sBase += "2,2,2,1,1,2,1,1,2,1,2,1,";
	sBase += "2,2,2,1,2,1,2,1,1,2,1,2,";
	sBase += "1,2,2,1,6,1,2,1,2,1,1,2,";
	sBase += "1,2,1,2,2,1,2,2,1,2,1,2,";
	sBase += "1,1,2,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,4,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,1,2,1,1,2,1,2,2,2,1,";
	sBase += "2,2,1,1,2,1,4,1,2,2,1,2,";
	sBase += "2,2,1,1,2,1,1,2,1,2,1,2,";
	sBase += "2,2,1,2,1,2,1,1,2,1,2,1,";
	//1941
	sBase += "2,2,1,2,2,4,1,1,2,1,2,1,";
	sBase += "2,1,2,2,1,2,2,1,2,1,1,2,";
	sBase += "1,2,1,2,1,2,2,1,2,2,1,2,";
	sBase += "1,1,2,4,1,2,1,2,2,1,2,2,";
	sBase += "1,1,2,1,1,2,1,2,2,2,1,2,";
	sBase += "2,1,1,2,1,1,2,1,2,2,1,2,";
	sBase += "2,5,1,2,1,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,2,1,1,2,1,2,1,2,";
	sBase += "2,2,1,2,1,2,3,2,1,2,1,2,";
	sBase += "2,1,2,2,1,2,1,1,2,1,2,1,";
	//1951
	sBase += "2,1,2,2,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,4,2,1,2,1,2,1,2,";
	sBase += "1,2,1,1,2,2,1,2,2,1,2,2,";
	sBase += "1,1,2,1,1,2,1,2,2,1,2,2,";
	sBase += "2,1,4,1,1,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,1,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,2,1,1,5,2,1,2,2,";
	sBase += "1,2,2,1,2,1,1,2,1,2,1,2,";
	sBase += "1,2,2,1,2,1,2,1,2,1,2,1,";
	sBase += "2,1,2,1,2,5,2,1,2,1,2,1,";
	//1961
	sBase += "2,1,2,1,2,1,2,2,1,2,1,2,";
	sBase += "1,2,1,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,2,3,2,1,2,1,2,2,2,1,";
	sBase += "2,1,2,1,1,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,1,1,2,1,1,2,2,1,";
	sBase += "2,2,5,2,1,1,2,1,1,2,2,1,";
	sBase += "2,2,1,2,2,1,1,2,1,2,1,2,";
	sBase += "1,2,2,1,2,1,5,2,1,2,1,2,";
	sBase += "1,2,1,2,1,2,2,1,2,1,2,1,";
	sBase += "2,1,1,2,2,1,2,1,2,2,1,2,";
	//1971
	sBase += "1,2,1,1,5,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,2,1,1,2,1,1,2,2,2,1,";
	sBase += "2,2,1,5,1,2,1,1,2,2,1,2,";
	sBase += "2,2,1,2,1,1,2,1,1,2,1,2,";
	sBase += "2,2,1,2,1,2,1,5,2,1,1,2,";
	sBase += "2,1,2,2,1,2,1,2,1,2,1,1,";
	sBase += "2,2,1,2,1,2,2,1,2,1,2,1,";
	sBase += "2,1,1,2,1,6,1,2,2,1,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,1,2,2,";
	//1981
	sBase += "1,2,1,1,2,1,1,2,2,1,2,2,";
	sBase += "2,1,2,3,2,1,1,2,2,1,2,2,";
	sBase += "2,1,2,1,1,2,1,1,2,1,2,2,";
	sBase += "2,1,2,2,1,1,2,1,1,5,2,2,";
	sBase += "1,2,2,1,2,1,2,1,1,2,1,2,";
	sBase += "1,2,2,1,2,2,1,2,1,2,1,1,";
	sBase += "2,1,2,2,1,5,2,2,1,2,1,2,";
	sBase += "1,1,2,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,1,2,1,2,1,2,2,1,2,2,";
	sBase += "1,2,1,1,5,1,2,1,2,2,2,2,";
	//1991
	sBase += "1,2,1,1,2,1,1,2,1,2,2,2,";
	sBase += "1,2,2,1,1,2,1,1,2,1,2,2,";
	sBase += "1,2,5,2,1,2,1,1,2,1,2,1,";
	sBase += "2,2,2,1,2,1,2,1,1,2,1,2,";
	sBase += "1,2,2,1,2,2,1,5,2,1,1,2,";
	sBase += "1,2,1,2,2,1,2,1,2,2,1,2,";
	sBase += "1,1,2,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,1,2,3,2,2,1,2,2,2,1,";
	sBase += "2,1,1,2,1,1,2,1,2,2,2,1,";
	sBase += "2,2,1,1,2,1,1,2,1,2,2,1,";
	//2001
	sBase += "2,2,2,3,2,1,1,2,1,2,1,2,";
	sBase += "2,2,1,2,1,2,1,1,2,1,2,1,";
	sBase += "2,2,1,2,2,1,2,1,1,2,1,2,";
	sBase += "1,5,2,2,1,2,1,2,2,1,1,2,";
	sBase += "1,2,1,2,1,2,2,1,2,2,1,2,";
	sBase += "1,1,2,1,2,1,5,2,2,1,2,2,";
	sBase += "1,1,2,1,1,2,1,2,2,2,1,2,";
	sBase += "2,1,1,2,1,1,2,1,2,2,1,2,";
	sBase += "2,2,1,1,5,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,2,1,1,2,1,2,1,2,";
	//2011
	sBase += "2,1,2,2,1,2,1,1,2,1,2,1,";
	sBase += "2,1,6,2,1,2,1,1,2,1,2,1,";
	sBase += "2,1,2,2,1,2,1,2,1,2,1,2,";
	sBase += "1,2,1,2,1,2,1,2,5,2,1,2,";
	sBase += "1,2,1,1,2,1,2,2,2,1,2,2,";
	sBase += "1,1,2,1,1,2,1,2,2,1,2,2,";
	sBase += "2,1,1,2,3,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,1,1,2,1,2,1,2,2,";
	sBase += "2,1,2,1,2,1,1,2,1,2,1,2,";
	sBase += "2,1,2,5,2,1,1,2,1,2,1,2,";
	//2021
	sBase += "1,2,2,1,2,1,2,1,2,1,2,1,";
	sBase += "2,1,2,1,2,2,1,2,1,2,1,2,";
	sBase += "1,5,2,1,2,1,2,2,1,2,1,2,";
	sBase += "1,2,1,1,2,1,2,2,1,2,2,1,";
	sBase += "2,1,2,1,1,5,2,1,2,2,2,1,";
	sBase += "2,1,2,1,1,2,1,2,1,2,2,2,";
	sBase += "1,2,1,2,1,1,2,1,1,2,2,2,";
	sBase += "1,2,2,1,5,1,2,1,1,2,2,1,";
	sBase += "2,2,1,2,2,1,1,2,1,1,2,2,";
	sBase += "1,2,1,2,2,1,2,1,2,1,2,1,";
	//2031
	sBase += "2,1,5,2,1,2,2,1,2,1,2,1,";
	sBase += "2,1,1,2,1,2,2,1,2,2,1,2,";
	sBase += "1,2,1,1,2,1,5,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,2,1,2,2,2,1,";
	sBase += "2,1,2,1,1,2,1,1,2,2,1,2,";
	sBase += "2,2,1,2,1,4,1,1,2,1,2,2,";
	sBase += "2,2,1,2,1,1,2,1,1,2,1,2,";
	sBase += "2,2,1,2,1,2,1,2,1,1,2,1,";
	sBase += "2,2,1,2,5,2,1,2,1,2,1,1,";
	sBase += "2,1,2,2,1,2,2,1,2,1,2,1,";
	//2041
	sBase += "2,1,1,2,1,2,2,1,2,2,1,2,";
	sBase += "1,5,1,2,1,2,1,2,2,2,1,2,";
	sBase += "1,2,1,1,2,1,1,2,2,1,2,2";
	
	var arrBase = new Array();
	arrBase = sBase.split(",");
	
	return arrBase;
}

function gf_IsEmpty(inVal)
{ 	

	var theDate = new String(inVal).valueOf();
	
	if(theDate.length == 6)
	{
		return '##-##-##';
	}
	else if(theDate.length == 8)
	{
		return '####-##-##';
	}
	else
	{
		return '';
	}
// 	
// 	else
// 	{
// 		if (new String(inVal).valueOf() == "undefined") return 'normal'; 
// 		if (inVal == null) return 'normal'; 
// 
// 		var v_ChkStr = new String(inVal); 
// 
// 		if (v_ChkStr == null) return 'normal'; 
// 		if (v_ChkStr.toString().length == 0 ) return 'normal'; 
// 		return 'date';
// 	}
	 
} 

//작업진행시 진행상태 Display
function Display_Message(MSG, GBN)
{
   Div90000.text = MSG;
   Div90000.visible = GBN;
}

function div_search_Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	var sGrid;  // 그리드명
	var sSheetName = "메가사원현황_"+today; // 시트명
	var sFileName = '사원리스트전체'; // 파일명
	
	if (ds_list.rowcount < 5000 ){
		if(comSys.showMsg(" 엑셀Export 작업을 진행하시겠습니까?","Q")){ 
			comSys.exportExcel3(exGrid00, sFileName,sSheetName,false);
			
			fn_savehist();
		}	
	} else {
		if(comSys.showMsg("[CSV]파일로 내문서 폴더에 내보내기를 진행하시겠습니까? \n\n [취소버튼] 선택시 [엑셀파일] 로 내보냅니다.","Q")){ 
			excel_down_csv("사원리스트_전체",exGrid00);		  
		} else {
			comSys.exportExcel3(exGrid00, "","사원리스트_전체",false);   
			
			fn_savehist();
		}
	}
}

function fnc_popUPSawonInfo(sEmpCode){
	var oArgs = {pv_sEmpCode:sEmpCode};    
    var rtn = comSys.openPopup("Insaorg::SawonRegMain_S.xfdl", "sawonView_login", oArgs);	
}
function exGrid00_oncelldblclick(obj:Grid, e:GridClickEventInfo)
{
	var sEmpCode = ds_list.getColumn(ds_list.rowposition,"사원코드");
	fnc_popUPSawonInfo(sEmpCode); // 팝업...
}
function fn_btn_open_popup_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("I", ds_input, "사원코드", "사원명");
}


function div_search_btn_initSawon_onclick(obj:Button,  e:ClickEventInfo)
{
	fn_schSawon("D", ds_input, "사원코드", "사원명");
}

function fn_schSawon(nActType, nDataset:Dataset, nSawonCD, nSawonNM) {
	var oArgs = "";
	var rtn;
    
    if(nActType == "I") {
		rtn = comSys.openPopup("Insaorg::SawonList_p01.xfdl", "SawonList_p01", oArgs);
    
		if(!Base.isEmpty(rtn)) {
			div_search.edt_sawon_nm.value = rtn[1];
			div_search.edt_sawon_cd.value = rtn[0];
			trace(rtn[0])
// 			nDataset.setColumn(0, nSawonCD, rtn[0]);
// 			nDataset.setColumn(0, nSawonNM, rtn[1]);
		}
     
    } else {
// 		nDataset.setColumn(0, nSawonCD, "");
// 		nDataset.setColumn(0, nSawonNM, "");

		div_search.edt_sawon_nm.value = "";
		div_search.edt_sawon_cd.value = "";
    }
}
function fn_sawonName_onkeydown(obj:Edit, e:KeyEventInfo)
{
	var ckeycode = e.keycode;
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드 
	if (Base.isEmpty(sCd_Dept)) sCd_Dept = fv_deptCode; // 선택이 없으면 기본 회사전체코드 넣어주기.
	var tooltip		= obj.tooltiptext;
	
	if (ckeycode == 13) {
// 		trace("sCd_Dept =="+sCd_Dept);
// 		trace("e.fromreferenceobject.text == "+e.fromreferenceobject.text);
// 		trace("obj == "+obj.name);
// 		trace("this == "+this.name);
// 		trace("Tab00.tabindex == "+Tab00.tabindex);
// 		trace("tooltip == "+tooltip);
		gfn_getListPopEmp({
			jumpoCode:sCd_Dept // 점포코드
			,empName:e.fromreferenceobject.text // 사원명(선택입력)
			,empCode:"" // 사원코드(선택입력)
			,posObj:obj // 팝업이 출력될 기준 위치를 설정할 컴퍼넌트
			,formObj:this // 팝업이 생성될 Form
			// ,width: 300 // 팝업크기 - 가로(선택입력)
			// ,height: 200 // 팝업크기 - 세로(선택입력)
			,callbackFn:function(ds){ // 콜백함수, 파라미터로 사원정보 데이터셋 리턴
				if(comSys.transNullToEmpty(ds.getColumn(0,"사원코드")) != ""){
					div_search.edt_sawon_cd.value = comSys.transNullToEmpty(ds.getColumn(0,"사원코드"));
					div_search.edt_sawon_nm.value = comSys.transNullToEmpty(ds.getColumn(0,"사원명"));
					fn_search();
				}
				return true; // true 반환 시 팝업닫기, false 반환 시 팝업 닫지 않기
			}
		});
	}
}

//csv 다운
function div_search_btn_CSV_onclick(obj:Button,  e:ClickEventInfo)
{
	var fileNm = form.titletext;
	
	if (FV_EMP_ORG_LEVEL != "00") {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			ds_list_csv.copyData(ds_list);
			ds_list_csv.updatecontrol = false;
			ds_list_csv.updatecontrol = true;
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list_csv);
			ds_list_csv.clearData();
		}
	} else {
		if(comSys.showMsg(" 엑셀CSV Export 작업을 진행하시겠습니까?","Q")){ 
			
			gfn_excel_down_csv(fileNm+"("+today+")",ds_list);
		}
	}
}
