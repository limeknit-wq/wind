/*
  1.  보수교육대상자 추출
   * 보수교육은 , 협회등록일 기준, 2년후, 6개월간이 교육기간임.  이기간안에 보수교육을 이수해야함.
     2018.06.01 생보협회 등록일
     2020.06.01 이때부터, 6개월간   ~ 2020.12.31  보수교육 기간.


 
  Made by IC,Kim  2019.03.05
   
     P_FPBosuEducationFPs_보수교육대상자생성 '201903', 'admin'

*/
CREATE proc [dbo].[P_FPBosuEducationFPs_보수교육대상자생성]
@대상년월      varchar(6) = '201901', 
@등록사원코드  varchar(10) = ''
as

 set nocount on;

 -- 직전6개월 
 declare @MSG varchar(100) 

	
	 -- 매월 대상자 추출 작업...
	 
	 if  exists( select '1' from 사원_보수교육이력 where 보수교육년월 = @대상년월 and isnull(보수교육수료일,'') <> '' ) begin
	        SET @MSG = '대상년월 [' + @등록사원코드 +  ']에 교육수료일을 처리한 내역이 있습니다. < 대상자 이미 생성반영됨 !! >';

		 	RAISERROR(@MSG,16,-1)
		    RETURN
	 
	 end
	 else begin 
		 delete 사원_보수교육이력 where 보수교육년월 = @대상년월  

		 insert into 사원_보수교육이력(사원코드, 보수교육구분, 보수교육시작일,보수교육종료일,보수교육년월,등록사원코드)
		 select 사원코드, 협회구분, 
			  convert(varchar(8),dateadd(m,24,협회등록일자),112) 보수교육시작일,
			  convert(varchar(8),dateadd(d,-1,dateadd(m,30,협회등록일자)),112) 보수교육종료일,
			  convert(varchar(6),dateadd(m,24,협회등록일자),112) 보수교육년월,
			  @등록사원코드
		 from 사원_생손보협회등록말소이력 
		 where convert(varchar(6),dateadd(m,24,협회등록일자),112) = @대상년월
		 union all
		 select 사원코드, 보수교육구분, 
			  convert(varchar(8),dateadd(m,24,보수교육수료일),112) 보수교육시작일, 
			  convert(varchar(8),dateadd(d,-1,dateadd(m,30,보수교육수료일)),112) 보수교육종료일,
			  convert(varchar(6),dateadd(m,24,보수교육수료일),112) 보수교육년월,
			  @등록사원코드  
		 from 사원_보수교육이력 a
		  where  isnull(보수교육수료일,'') <> ''
			and convert(varchar(6),dateadd(m,24,보수교육수료일),112) = @대상년월
	 end