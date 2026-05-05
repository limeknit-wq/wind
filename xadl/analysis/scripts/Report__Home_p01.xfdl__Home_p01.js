/********************************************************************************
 * Name			: Home_p01.xfdl
 * Title		: 일일 리포트
 * Desc			: 일일 리포트
 * 작성자		: S.H.J
 * 작성일		: 2016.9.20
 * 변경사항	: 2016.10.11 fp용 일일리포트 추가
				  2016.10.31 fp용 신계약차트 변경
 *******************************************************************************/
 
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

var fv_CD_DEPT_B00	=  comSys.getUserInfo('본부');
var fv_NM_DEPT_B00	=  comSys.getUserInfo('본부명');
var fv_CD_DEPT_C00	=  comSys.getUserInfo('지사');
var fv_NM_DEPT_C00	=  comSys.getUserInfo('지사명');
var fv_CD_DEPT_E00	=  comSys.getUserInfo('지점');
var fv_NM_DEPT_E00	=  comSys.getUserInfo('지점명');
var fv_CD_DEPT_F00	=  comSys.getUserInfo('팀');
var fv_NM_DEPT_F00	=  comSys.getUserInfo('팀명');
var fv_CD_JOBRES	=  comSys.getUserInfo('직책코드');
var fv_OrgAuthCode	= gv_orgAuthCode;
var fv_NO_EMP      	= gv_userId;
var fv_NM_KORNAME  	= gv_userName;

var fv_CD_DEPT = ""; // 조회시
/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
/**
 * 화면 온로드 이벤트
 */
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//this.getOwnerFrame().titebar.minbutton.visible = true; 
	
	if(parseInt(fv_OrgAuthCode) > 05 || Base.isEmpty(fv_OrgAuthCode)){
		fv_OrgAuthCode = "99";
	}
	
	
	var NM_DEPT ="";
	switch(fv_OrgAuthCode){
		case "00": //회사
			NM_DEPT = "KGA에셋";
			fv_CD_DEPT = "0000000001";
			Div00.Div01.visible = true;
			Div00.Div01.Div00.visible = true;
			Div00.Div01.Static24.text = "리쿠르팅추이";
			break;
		case "02": //본부
			NM_DEPT = fv_NM_DEPT_B00;
			fv_CD_DEPT = fv_CD_DEPT_B00;
			Div00.Div01.visible = true;
			Div00.Div01.Static02.background = "URL('theme://images/img_MAIN_JisaJisumProcess.png') lfte middle";
			break;
		case "04": //지사
			NM_DEPT = fv_NM_DEPT_C00;
			fv_CD_DEPT = fv_CD_DEPT_C00;
			Div00.Div01.visible = true;
			Div00.Div01.Static02.background = "URL('theme://images/img_MAIN_JisaJisumProcess.png') lfte middle";
			break;
		case "05": // 지점
			NM_DEPT = fv_NM_DEPT_E00;
			fv_CD_DEPT = fv_CD_DEPT_E00;
			Div00.Div01.visible = true;
			Div00.Div01.Static02.background = "URL('theme://images/img_MAIN_JisaJisumProcess.png') lfte middle";
			break;
		default: //FP
			NM_DEPT = fv_NM_KORNAME+"님";
			fv_CD_DEPT = fv_NO_EMP;
			Div00.Div02.visible = true; // fp용
	}
	
	Div00.Static12.text = NM_DEPT;
 
	//차트불러오기
	fn_chartSearch();
	 
     
}
/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
/**
* 신계약 차트  조회
*/
function fn_chartSearch(){
		
		var sOutDs = "";
 
		if(fv_OrgAuthCode == "00"){
			sOutDs = "ds_report_c=ds_output_c_1 ds_contractList=ds_output_c_2 ds_report_r=ds_output_c_3 ds_empList=ds_output_c_4 ds_sugeum=ds_output_c_5 ds_Car=ds_output_c_6";
  		}else if (fv_OrgAuthCode != "00" && parseInt(fv_OrgAuthCode) < 06){
			sOutDs = "ds_report_c=ds_output_c_1 ds_contractList=ds_output_c_2 ds_report_r=ds_output_c_3 ds_sugeum=ds_output_c_4 ds_Car=ds_output_c_5";
  		}else{
			sOutDs = "ds_report_r=ds_output_c_1 ds_contractList=ds_output_c_2 ds_sugeum=ds_output_c_3 ds_Car=ds_output_c_4";
		}
 
		fsp_clear();
		fsp_addSearch("report:Home_p01_s", false);
		// connect the server 
		fsp_callService(
			""
			,""
			,""	// inDs
			,sOutDs	// outDs
			,"점포코드="+fv_CD_DEPT+" 조직권한="+fv_OrgAuthCode // args 
			,""
			,true
			);	
	
}

/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/

/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/
 
/*==============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
/**
* 출력
*/
function fn_print(obj:Button,  e:ClickEventInfo)
{
	Div00.btn_27.visible = false;
	Div00.print(false);
	Div00.btn_27.visible = true;
}

 
/**
* dataset onload시 리포트 생성
*/
function fn_reportOnload(obj:Dataset, e:DSLoadEventInfo)
{
	var sXml = "";
 
	var URL = "";
	var Headers = "Content-Type: application/x-www-form-urlencoded"; 
  
	var objBuffer = new Buffer;
	
	if(parseInt(fv_OrgAuthCode) < 06){
		if(obj.name == "ds_report_c"){
		
			sXml = gfn_xmlReplace(ds_report_c.saveXML());

			URL = "http://211.115.110.168/ClipReport4/TodayReportChart.jsp";
			
			objBuffer.appendText("xmlData1=<root>"+sXml+"</root>&Crf=TodayReportNewContract.crf"); 
			Div00.Div01.ActiveX00.Navigate2(URL, "", "_self", objBuffer.data, Headers);
		}else if(obj.name == "ds_report_r"){
			
			sXml = ds_report_r.saveXML();
			
			URL = "http://211.115.110.168/ClipReport4/rexpert_chart.jsp";
			
			var sCrf = "Recruiting.crf";
	
			if(fv_OrgAuthCode == '04' || fv_OrgAuthCode == '05'){

				sCrf = "JisaJijumProcess.crf";
			}
 
			objBuffer.appendText("xmlData1=<root>"+sXml+"</root>&Crf="+sCrf); 
			Div00.Div01.ActiveX01.Navigate2(URL, "", "_self", objBuffer.data, Headers); 
		
		}
	}else{
		if(obj.name == "ds_report_r"){
		
			sXml = ds_report_r.saveXML();
			
			URL = "http://211.115.110.168/ClipReport4/rexpert_chart.jsp";
			
			objBuffer.appendText("&xmlData1=<root>"+sXml+"</root>&Crf=Recruiting.crf"); 
			Div00.Div02.ActiveX00.Navigate2(URL, "", "_self", objBuffer.data, Headers);
		
		}
	} 
}
 

/**
* FP일 경우 수금 연체, 자동차 만기리스트 건수표시
*/
function fn_dataSetOnload(obj:Dataset, e:DSLoadEventInfo)
{
	if(fv_OrgAuthCode == "99"){
		if(obj.name == "ds_Car"){
			Div00.Div02.sta_gridListCnt00.text = comSys.getGridRowCntText(ds_Car);     
		}else if(obj.name == "ds_sugeum"){
			Div00.Div02.sta_gridListCnt.text = comSys.getGridRowCntText(ds_sugeum);    
		}
	
	}
	
}

function fn_btnGoOpen(obj:Button,  e:ClickEventInfo)
{
    switch(obj.name){ 
 
		case "btn_OL":	// 미유지(연체,실효)
			gfn_openMenu("MN04020309");
			break;
		case "btn_RT": //갱신대상건
			gfn_openMenu("MN04020310");
			break;
 
    }
    
    this.close();
}


