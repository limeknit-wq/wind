/********************************************************************************
 * Name			:  frameBottom.xfdl
 * Title		: 하단영역 화면
 * Desc			: 하단영역 화면
 * 작성자		: 양경호
 * 작성일		: 2015.12.29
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
	
	
	//공통코드 설정
	var param = [
			{code:"IS40", dsName:"ds_IS40",targetObj:Combo00} //보험사영업지원바로가기 	        

		];
		
	//공통코드 가져오기
	gfn_comCode(param);	
	
	var nMoniterIndex = system.getMonitorIndex(system.cursorx, system.cursory) 
	var strScreenRes = system.getScreenResolution(nMoniterIndex); 
	var nCenterX = new Number(strScreenRes.split(" ")[0]); 
	var nCenterY = new Number(strScreenRes.split(" ")[1]); 
	
	this.setTimer(22321,1000);
}

/**
 * 공통코드 후처리
 */
function fn_afterOnload()
{
	
	ds_IS40.insertRow(0);
	ds_IS40.setColumn(0,0,"IS40");
	ds_IS40.setColumn(0,1,"");
	ds_IS40.setColumn(0,2,"- 보험관련 사이트 바로가기 -");
	if(gv_org1 <> '0000000003'){
		var fRow = ds_IS40.findRow("STR_RELATION4","T");
		ds_IS40.deleteRow(fRow);
	}
	Combo00.index = 0;
	//Combo00.index = -1;
	
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/


/*===============================================================================
* 4.CALLBACK 콜백 처리부분
*=============================================================================*/



/*===============================================================================
* 5.사용자 FUNCTION 영역
*=============================================================================*/


/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/
function frameBottom_ontimer(obj:Form, e:TimerEventInfo)
{
    if(gv_timer == "0100")
    {
        this.killTimer(e.timerid);
        var rtn = comSys.openPopup("frame::frameSessionClosePop.xfdl", "sessionClose", "","title=false");
        
        if(rtn == "OUT")
        {
            application.exit();
        }
        else
        {
            this.setTimer(22321,1000);
        }
    }
    else
    {
    
    var sMM;
    var sSS;
    
     //if((gv_timer.toString().length) == 2) {
		 sMM = gv_timer.substr(0,2);
		 sSS = gv_timer.substr(2,2);
     //}		 
     //else {     
     //    sMM = gv_timer.substr(0,3);
	//	 sSS = gv_timer.substr(3,2);
     //}
		
		
		var nMM;
		var nSS;
		if(sSS == "00")
		{
			nMM = parseInt(sMM);
			
			--nMM;
			
			sSS = "59";
		}
		else
		{
			nSS = parseInt(sSS);
			
			--nSS;
		}
		
		if(!Base.isEmpty(nMM))
		{
			sMM = (nMM.toString().length == 1) ? "0"+nMM : nMM.toString();
		}
		
		if(!Base.isEmpty(nSS))
		{
			sSS = (nSS.toString().length == 1) ? "0"+nSS : nSS.toString();
		}	

		stc_timer.text = sMM+":"+sSS;
		gv_timer = sMM+sSS;	
		
		//trace(gv_timer);
	}
}

function Combo02_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	application.themeid = obj.value;
}

function Button02_onclick(obj:Button,  e:ClickEventInfo)
{
	//system.execBrowser("https://113366.com/kgaasset");  
	//system.execBrowser("http://as82.kr/kgaasset/");
	gfn_openMenu("MN0105");
	
}

function Button00_onclick(obj:Button,  e:ClickEventInfo)
{
	gfn_openMenu("MN020507");
}

function Button03_onclick(obj:Button,  e:ClickEventInfo)
{
	var rtn = comSys.openPopup("frame::frameHome_p00.xfdl", "frameHome_p00", "");
}

/**
* 원수사지원바로가기
*/ 
function Combo00_onitemchanged(obj:Combo, e:ItemChangeEventInfo)
{
	
	var nRow = ds_IS40.findRow("CD_CODE",e.postvalue);
	var sURL = ds_IS40.getColumn(nRow,"NM_REMARK");
	
	system.execBrowser(sURL);
	
	Combo00.index = 0;

}

 