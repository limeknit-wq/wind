/*
 모바일 캘린더 조회용 SP
	1 :  가상테이블을 만든다
	2 :  총 개수를 가져온다.
	3 :  총 개수 만큼for 돌린다.
	4 :  하나를 셀렉트해 온다. (하나씩 top1 증가시킨다.. 비트윈으로 해도 되고. )
	5 : 시작일.. 종료일이 같다면 ... 
		 가상테이블에 insert한다
		 시작일, 종료일이 다르다면  종료일 - 시작일 만큼 while
		  가상테이블에 insert한다.  이때. 해당일정 start, end를 넣는다.
	6. 가상테이블을 셀렉트해 온다.

	130221    qwer123*
*/


--		EXEC P_Mobile_캘린더 '130221','2017-11
--      EXEC P_Mobile_캘린더 'admin','2018-04'

-- =============================================
CREATE PROCEDURE [dbo].[P_Mobile_캘린더]
	@사원코드    AS NVARCHAR(10)
   ,@연월    AS NVARCHAR(10)
-- , @search_where AS NVARCHAR(100)
-- , @iTop      int 
-- , @iPage     int
-- , @검색어    as varchar(100)   ==> 여기에 where 절을 넣어서, 
 
AS
BEGIN
	 
	SET NOCOUNT ON;

	CREATE TABLE #임시테이블
	( 
		   종일여부 int
		,	일련번호 bigint 
		,	등록구분 int
		,	색상 nvarchar(10)
		,	시작시간 nvarchar(4)
		,	종료시간 nvarchar(4)
		,   일정제목  nvarchar(80)
		,   시작일자  nvarchar(8)
		,	종료일자  nvarchar(8)
	)

	declare @total_cnt int
		,	@일련번호들 bigint 
		,	@등록구분들 int
		,	@색상들 nvarchar(10)
		,	@시작시간들 nvarchar(4)
		,	@종료시간들 nvarchar(4)
		,	@일정제목들 varchar(100)
		,	@시작일자들 varchar(16)
		,	@종료일자들 varchar(16)

	--,@디버그 int

	set @total_cnt = (
		select	count(*) from  SY_일정관리
		where  ( 사원번호 = @사원코드 or 등록구분 = 1 ) and ( SUBSTRING(시작일자, 1, 4) + '-' + SUBSTRING(시작일자, 5, 2))  <= @연월 
					and  (SUBSTRING(종료일자, 1, 4) + '-' + SUBSTRING(종료일자, 5, 2)) >= @연월
		)
	declare @i int set @i = 0 
	declare @j int set @j = 0
	WHILE(@i < @total_cnt)
		BEGIN
			select top 1 @일련번호들 = 일련번호, @등록구분들 = 등록구분,	@색상들 = 색상, @시작시간들 = 시작시간,	@종료시간들 = 종료시간, @일정제목들 = 일정제목, @시작일자들 = 시작일자, @종료일자들 = 종료일자 from (
				select top ( @i + 1) 일련번호, 등록구분, 색상, 시작시간, 종료시간, 일정제목, 시작일자, 종료일자 from (
					select  일련번호, 등록구분, 색상, 시작시간, 종료시간, 일정제목, 시작일자, 종료일자 from SY_일정관리 
						where ( 사원번호 = @사원코드 or 등록구분 = 1 ) and ( SUBSTRING(시작일자, 1, 4) + '-' + SUBSTRING(시작일자, 5, 2))  <= @연월 and  (SUBSTRING(종료일자, 1, 4) + '-' + SUBSTRING(종료일자, 5, 2)) >= @연월			
				) AAA order by AAA.시작일자 desc
			) BBB order by BBB.시작일자 asc



			 IF @시작일자들 = @종료일자들
				BEGIN
					insert into #임시테이블 ( 일련번호, 등록구분, 색상, 시작시간, 종료시간, 일정제목, 시작일자, 종료일자 ) values (@일련번호들 * 1000 , @등록구분들, @색상들, @시작시간들, @종료시간들, @일정제목들, @시작일자들, @종료일자들)
				END
				
			 ELSE
				BEGIN
					set @j = 0
					
					 WHILE (@j <= datediff(DD, @시작일자들, @종료일자들) )   -- 시작일  종료일 차이만큼 돌린다.
						BEGIN
							insert into #임시테이블 ( 일련번호, 등록구분, 색상, 시작시간, 종료시간, 일정제목, 시작일자, 종료일자 ) values (@일련번호들 * 100 + @j , @등록구분들, @색상들, @시작시간들, @종료시간들,   @일정제목들    , CONVERT (CHAR(8), dateadd(day, @j,  @시작일자들) ,112), CONVERT (CHAR(8), dateadd(day, @j,  @시작일자들) ,112))
							set @j = @j + 1
							--set @디버그 = CONVERT (CHAR(8), dateadd(day, @j,  @시작일자들) ,112)
						END
					 
				END
--		EXEC P_Mobile_캘린더 '130221','2017-11'				
			SET @i = @i + 1
		END

		 select  종일여부 as fullday,  일련번호 as id, '' as status,  --등록구분 as status, 
			case when CHARINDEX('fff',색상) > 0  then '#50B9B7' when len(색상) > 0 then 색상 when 등록구분 = '0' then '#50B9B7' else '#1A2B76' end as css, 
			SUBSTRING(시작일자, 1, 4)+ '-'+ SUBSTRING(시작일자, 5, 2) + '-'+ SUBSTRING(시작일자, 7,2) as start , 
			SUBSTRING(종료일자, 1, 4)+ '-'+ SUBSTRING(종료일자, 5, 2) + '-'+ SUBSTRING(종료일자, 7,2) as 'end' ,
			SUBSTRING(시작시간, 1, 2)+ ':'+ SUBSTRING(시작시간, 3, 2) as edutime_s ,
			SUBSTRING(종료시간, 1, 2)+ ':'+ SUBSTRING(종료시간, 3, 2) as edutime_e ,
			SUBSTRING(시작일자, 1, 2)+ ':'+ SUBSTRING(시작일자, 3, 2) as edudate ,
			일정제목 as event 
		 from #임시테이블 order by 일련번호
		--select @total_cnt as 전체
END