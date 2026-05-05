/********************************************************************************
 * Name			: SY_MySchedule_Admin.xfdl
 * Title		: 출석현황관리
 * Desc			: 출석현황관리
 * 작성자		: JY.CH
 * 작성일		:  
 * 변경사항	: 2016.10.31 S.H.J 조직,사원트리 추가 
				  2016.11.01 S.H.J 점포별사원조회 FSP 변경
									출석 조회  FSP 변경
									트리 조직 클릭시 몇명이 출석했는지 보이게 바꿈
									해당 조직에 맞는 출석 현황 보이기
 *******************************************************************************/
/*===============================================================================
 * 1.FORM 변수 선언 영역
 *=============================================================================*/
include "lib::comLib.xjs"; //공통함수 호출

/*===============================================================================
 * 2. Form oninit/onload event 처리
 *=============================================================================*/
function fn_onload(obj:Form, e:LoadEventInfo)
{
	gfn_loadForm(obj);
	
	//오늘날짜 날짜
	var dt = Base.date.strToDate();
	dt = Base.date.getMaskFormatString(dt, "yyyyMMdd");
	DrawCalendar();
	 
	//자신의 정보 대입
	ds_input.setColumn(0,'YYYYMMDD',dt);
	//ds_input.setColumn(0,'NO_EMP',gv_userId);
}

/*===============================================================================
 * 3.FORM 공통 FUNCTION 영역 
 *=============================================================================*/
function fn_search()
{
 
 
	var sCd_Dept = fn_ogranLastVal(); // 선택한 최종조직코드
 
	fsp_clear();
	fsp_addSearch("insaorg:sel_sawon_tree", false);
		
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_tree=ds_output"	// outDs
		,"CD_DEPT="+sCd_Dept//+" teamGBN=10"
		,"fn_afterSearch"
		,true
	 
	);
}

/**
 * 저장
 */
function fn_save()
{
	var sNO_EMP = ds_tree.getColumn(ds_tree.rowposition,'사원코드');
	
	if(update_login.rowcount == 0 || Base.isEmpty(sNO_EMP)){
		comSys.showMsg("I0010","I");
		return;
	}
 
	var sNM_EMP = ds_tree.getColumn(ds_tree.rowposition,'사원명');
	
	//저장하시겠습니까 질의
    if(comSys.showMsg(sNO_EMP+": '"+sNM_EMP+"'의 출석을 수정하시겠습니까?","Q"))
    {
		fsp_clear();
		fsp_addSave(
			"mypage:P_SY_Schedule_group_di"	// insert
			, ""	// update
			, ""	// delete
			, ""	// flag column 명
			, ""	// key sql id
			, 0	// key 증가 값
			, "" 
			, 0 
			, "N"	// 실행타입 (B:쿼리, N:프로시져)
		);
		this.fsp_callService(
			""
			,""
			,"ds_input=update_login:U"// ds_file=ds_file:U"	// inDs
			,""	// outDs
			,"관리자="+gv_userId+" 사원번호="+ds_tree.getColumn(ds_tree.rowposition,'사원코드')	// args 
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
function fn_afterSearch(ErrorCode, ErrorMsg, TrId) 
{ 
	grd_tree.treeinitstatus = "collapse,null"; 
	grd_tree.setTreeStatus(0,true);
	sta_gridListCnt1.text = comSys.getGridRowCntText(ds_tree);
	
	var sCD_DEPT = ds_tree.getColumn(ds_tree.rowposition, "점포코드"); 
	fn_SyBgntWeeklyReport_user(sCD_DEPT);

}

/**
 * 저장 콜백
 */
function fn_afterSave(ErrorCode, ErrorMsg) 
{
	
    if(ErrorCode > -1)
    {
        comSys.showMsg("I0004","I");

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
      sDeptCd = '0000000000';  /// 회사전체...
      //comSys.showMsg("E0002","W",["조직을 선택하세요"]);
   }
   return sDeptCd;
   
 } 

/**
* 해당조직 사원조회
*/
function fn_SyBgntWeeklyReport_user(sCd_Dept)
{
	fsp_clear();
	fsp_addSearch("mypage:SY_MySchedule_Admin_OE", false);  //해당 조직 사원
	//fsp_addSearch("company:SyBgntWeeklyReport_user", false);  //해당 조직 사원
	fsp_callService(
		""
		,""
		,""	// inDs
		,"ds_orgEMP=ds_output_OE"	// outDs
		,"점포코드="+sCd_Dept	// args 
		,"fn_afterSyBgntWeeklyReport_user"
		,true
	);
}

/**
* 해당조직 사원조회 콜백
*/
function fn_afterSyBgntWeeklyReport_user()
{	
	member_login_check();
}
 
/**
* 해당조직 점포별 사원출석 통계 및 해당사원 출석일 조회
*/  
function member_login_check()
{	

	
	fsp_clear();
	
	var sNO_EMP = ds_tree.getColumn(ds_tree.rowposition,'사원코드');
	var sOutDs = "ds_count=ds_output_Ck_1";
	var sYN_EMP = "F";
 
	if(!Base.isEmpty(sNO_EMP)){ //사원선택시
	 
		sYN_EMP ="T";
		sOutDs = "ds_count=ds_output_Ck_1 ds_login=ds_output_Ck_2";
 
	} 
	
	var sCd_Dept = ds_tree.getColumn(ds_tree.rowposition,"점포코드");

	fsp_addSearch("mypage:SY_MySchedule_Admin_check", "", 0, ""); 	// 점포별 사원출석 통계, 사원별 출석일..
	// connect the server 
	fsp_callService(
		""
		,""
		,""	// inDs
		,sOutDs	// outDs
		,"DateToday="+ds_input.getColumn(0,'YYYYMMDD')+" 점포코드="+sCd_Dept+" MOD="+sYN_EMP+" NO_EMP="+sNO_EMP 	// args 
		,"fn_after_member_login_check"
		,true
		,false
		,false
		,sYN_EMP
	);    
	 
}

/**
* 해당조직 점포별 사원출석 통계 및 해당사원 출석일 조회
*/  
function fn_after_member_login_check(ErrorCode, ErrorMsg, TrId)
{
	  
	//날짜처리 임시 값 배치
	update_login.clearData();
	var date = new Date(ds_input.getColumn(0,'YYYYMMDD'));
    
    var sYYMM 		= div_search.cp_monthCal00.getData(); // 출석년월
	var member_count = ds_orgEMP.getRowCount();
	var num=1;
	var numstr='0';
	var row=0;
	var daycount=0;
	var sum = 0;
	  
	for (var i=1;i<=31;i++)
	{
		if (i<=9) numstr='0'+i;
		else  numstr=''+i;
		var 막대기View = eval("그래프."+(Div+numstr));
		막대기View.visible=false;
	}
	
	
	for (var i=0;i<31;i++,num++)
	{
		daycount=0;
		sum=0; 
		if (num<=9) numstr='0'+num;
		else  numstr=''+num;
		var getday = sYYMM+numstr;; //date.getFullYear()+'-'+(date.getMonth()+1)+'-'+numstr;
		
		
		
       // trace("getday="+date.getMonth());
       // trace("aa:"+ds_count.findRow('출석일자', getday.replace('-','')));
		if (ds_count.findRow('출석일자', getday) > -1)
		{
			row=0;
			row = ds_count.findRow('출석일자', getday.replace('-',''));
			daycount = ds_count.getColumn(row,'출석인원');
		}
		
		//trace("daycount:"+daycount);
		
		sum = daycount / member_count * 100;
		sum = Math.round(sum,0);
		
// 		
// 		trace("getday==> "+getday);
// 		trace("daycount==> "+daycount);
// 		trace("member_count==> "+member_count);
//		trace("sum==> "+sum);
// 		
// 	 
		var 막대기 = eval("그래프."+(Div+numstr)+".ProgressBar");
		var 막대기View = eval("그래프."+(Div+numstr));
		막대기.Fill.position2.height = sum+'%';
		막대기.Empty.position2.height = (100-sum)+'%';
		막대기View.Percentage.text = sum+'%';
		막대기View.visible=true;
	}
	
	if(TrId == "T"){
	 

		/////////////////////////////////////////////////////////////////////////////////////////
		var day=1;
		var week=0;
		for(var row=0;row<ds_calendar.rowcount;row++)
		{
			for(var cell=0;cell<7;cell++)
			{
				if (ds_calendar.getColumn(row,'day'+cell) != undefined)
				{
					if (ds_login.getColumn(ds_login.findRow('출석일자',day),'출석일자') == day)
					{
						//출석
						ds_calendar.setColumn(row,'day'+cell,1);
					}
					else
					{
						//미출석
						ds_calendar.setColumn(row,'day'+cell,0);
					}
					day++;
				}
			}
		}
		///////////////////////////////////////////////////////////////////////////////////////
		var year = ds_month.getColumn(0,'year');
		var month = ds_month.getColumn(0,'month')+1;
		if (month < 10) month = '0'+month.toString();
		for(var i=0;i<ds_login.rowcount;i++)
		{
			var row = update_login.addRow();
			var day = ds_login.getColumn(i,'출석일자');
			if (day < 10) day = '0'+day;
			update_login.setColumn(row,'출석일자',year+''+month+''+day);
			update_login.setColumn(row,'상태','U');
		}
	}else{
	
		/////////////////////////////////////////////////////////////////////////////////////////
		 
		var day=1;
		var week=0;
		for(var row=0;row<ds_calendar.rowcount;row++)
		{
			for(var cell=0;cell<7;cell++)
			{
				if (ds_calendar.getColumn(row,'day'+cell) != undefined)
				{	

					if (ds_count.getColumn(ds_count.findRow('일자',day),'일자') == day)
					{
						//출석
						ds_calendar.setColumn(row,'day'+cell,ds_count.getColumn(ds_count.findRow('일자',day),'출석인원')+"명");
					}
					else
					{
						//미출석
						ds_calendar.setColumn(row,'day'+cell,"0명");
					}
					day++;
				}
			}
		}
		///////////////////////////////////////////////////////////////////////////////////////
	
	}
}
 
/**
 * 달력불러오기..
 */
function DrawCalendar()
{
	var i, row;
	if (ds_month.rowcount < 1) // 데이터셋에 저장된 날짜가 없으면 오늘 날짜로 넣어둔다.
	{
		var date = new Date();
		row = ds_month.addRow();
		ds_month.setColumn(row,'year',date.getFullYear()); //올해의 년도
		ds_month.setColumn(row,'month',date.getMonth()); // 이번달
		ds_month.setColumn(row,'day',date.getDate()); // 이번의 일
		ds_month.setColumn(row,'week',date.getDay()); // 요일 0:일요일 ~ 6:토요일
	}
	calendar.setCellProperty("Head",1,"text", ds_month.getColumn(0,'year') + "년 " + (ds_month.getColumn(0,'month')+1) + "월");
	var FirstDate = date_time(ds_month.getColumn(row,'year'), ds_month.getColumn(row,'month')   ,1,0); //이번달 첫째날을 구한다.
	var LastDate  = date_time(ds_month.getColumn(row,'year'),(ds_month.getColumn(row,'month')+1),1,0); //다음달 첫째날
	var StartDay = FirstDate.getDay(); //이번달 첫째날의 요일 / 이곳에 1일 값이 들어간다.
	LastDate.addDate(-1); // 다음달 에서 하루를 뺀다. 그러면 이번달 마지막날을 가져온다.
	row = ds_calendar.addRow();
	for(i=1;i<=LastDate.getDate();i++)
	{
		ds_calendar.setColumn(row,"day"+StartDay,i);
		ds_calendar.setColumn(row,"str"+StartDay,i);
		StartDay = (StartDay+1) % 7;
		if (StartDay % 7 == 0 && i != LastDate.getDate()) {
			row = ds_calendar.addRow();
		}
	}
}

/**
* 일자..
*/
function date_time(year,month,day,week)
{
	var days = new Date(year +"-"+(month+1)+"-"+day+" 00:00:00.0");
	return days;
}
 
/**
* 선택 달 표시..
*/ 
function fn_today(inputYear, inputMonth)
{
	if (inputMonth < 10) inputMonth = '0'+inputMonth;
	if (inputYear && inputMonth)
	{
		var dt = inputYear.toString()+inputMonth.toString()+'01';
	}
	else
	{
		var today = new Date();
		var temp = '';
		var tFulldate;
		temp += today;
		var dt = Base.date.strToDate(today);
	}
		
	//trace( dt);
	tFulldate = Base.date.getMaskFormatString(dt, "yyyy-MM-dd");
	
	var sNO_EMP = comSys.transNullToEmpty(ds_tree.getColumn(ds_tree.rowposition,"사원코드"));
	
	 
	//자신의 정보 대입
	ds_login.clearData();
	ds_input.setColumn(0,'YYYYMMDD',tFulldate);
	ds_input.setColumn(0,'NO_EMP',sNO_EMP);
 
	var sCD_DEPT = ds_tree.getColumn(ds_tree.rowposition, "점포코드"); 
	fn_SyBgntWeeklyReport_user(sCD_DEPT)
 
}

/*===============================================================================
* 6.각 COMPONENT 별 EVENT 영역
*=============================================================================*/

// 왼쪽트리...클릭시, 사원한명 정보보기..
function grd_tree_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	
 
	if(e.clickitem != "treebutton")
    {	
		var sCD_DEPT = ds_tree.getColumn(e.row, "점포코드"); 
		//1.해당조직 사원조회
		
        
        if(obj.isTreeLeafRow(e.row))
        {
			var noEmp = ds_tree.getColumn(e.row, "사원코드");  // GET 사원코드 
			
			if (!Base.isEmpty(noEmp))
			{ 
				 
				fn_SyBgntWeeklyReport_user(sCD_DEPT); 
 	
			}
		}
		else	//조직선택시..
		{	
			 
			fn_SyBgntWeeklyReport_user(sCD_DEPT); 
 
		}
	}
}

/**
* 이전달..다음달
*/
function fn_onheadclick(obj:Grid, e:GridClickEventInfo)
{
	var ID = e.cell;
	if (ID == 0 || ID == 2)
	{
		if (ID == 0) // 0 = 이전달 보기
		{
			ds_month.setColumn(0,'month',ds_month.getColumn(0,'month')-1);
			if(ds_month.getColumn(0,'month') <= -1) {
				ds_month.setColumn(0,'year',ds_month.getColumn(0,'year')-1);
				ds_month.setColumn(0,'month',11);
			}
		}
		else // 0 = 다음달 보기
		{
			ds_month.setColumn(0,'month',ds_month.getColumn(0,'month')+1);
			if(ds_month.getColumn(0,'month') > 11) {
				ds_month.setColumn(0,'year',ds_month.getColumn(0,'year')+1);
				ds_month.setColumn(0,'month',0);
			}
		}
		calendar.setCellProperty("Head",1,"text", ds_month.getColumn(0,'year') + "년 " + (ds_month.getColumn(0,'month')+1) + "월");
		ds_calendar.clearData();
		DrawCalendar();
		fn_today(ds_month.getColumn(0,'year'),(ds_month.getColumn(0,'month')+1));
		 

	}
}

/**
* 출석체크
*/
function calendar_oncellclick(obj:Grid, e:GridClickEventInfo)
{
	var noEmp = ds_tree.getColumn(ds_tree.rowposition, "사원코드");  // GET 사원코드 
			
	if (!Base.isEmpty(noEmp))
	{ 
		if (undefined == ds_calendar.getColumn(e.row,e.cell)) { return false; }
		var year = ds_month.getColumn(0,'year');
		var month = ds_month.getColumn(0,'month')+1;
		if (month < 10) month = '0'+month;
		var day = ds_calendar.getColumn(e.row,e.cell+7);
		if (day < 10) day = '0'+day;
		//trace( year+''+month+''+day );
		if (ds_calendar.getColumn(e.row,e.cell) == 1) {
			ds_calendar.setColumn(e.row,e.cell,0);
			var findRow = ds_login.findRow('출석일자',ds_calendar.getColumn(e.row,e.cell+7));
			var UpdateRow = update_login.findRow('출석일자',year+''+month+''+day);
			if (update_login.getColumn(UpdateRow,'상태') == 'U') update_login.setColumn(UpdateRow,'상태','D');
			else if (update_login.getColumn(UpdateRow,'상태') == 'I') update_login.deleteRow(UpdateRow);
			ds_login.deleteRow(findRow);
			
		}
		else {
			ds_calendar.setColumn(e.row,e.cell,1);
			var row = ds_login.addRow();
			var UpdateRow = update_login.findRow('출석일자',year+''+month+''+day);
			if (UpdateRow == -1) { var row2 = update_login.addRow(); var mode = 'I';}
			else { var row2 = UpdateRow; var mode = 'U'; }
			ds_login.setColumn(row,'출석일자',ds_calendar.getColumn(e.row,e.cell+7));
			update_login.setColumn(row2,'출석일자',year+''+month+''+day);
			update_login.setColumn(row2,'상태',mode);
		}
	}
}
