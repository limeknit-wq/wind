
-- =============================================
-- Author:김종진
-- Create date: 2016.01.21
-- Description:	설계사별지급수수료현황

-- exec P_지급_수수료현황_사원 '20160229','0000767','','','','',''
--  exec P_지급_수수료현황_사원 '20151130','0000767','0000819','','','','본부장' 

 --select * from 지급_사업단계약업로드 where 증권번호 = '61629082580000'
 --select * from 수수료상세_사원 where 증권번호 = '61629082580000'

-- select 비밀번호,* from 사원마스터V where 사원명 like '%김정철%'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_수수료현황_사원]
(
	@업적년월		varchar(10) = ''
	,@사업단코드	varchar(15) = ''
	,@본부코드		varchar(15) = ''
	,@지점코드		varchar(15) = ''
	,@센터코드		varchar(15) = ''
	,@팀코드		varchar(15) = ''
	,@사원코드		varchar(15) = ''
	,@조회등급		varchar(20) = '' -- 직책명
)
AS
BEGIN
	SET NOCOUNT ON;

	-- 조회대상
	select	증권번호,계약일자,보험사코드,사원코드
			,상품종류 ,보종 ,납입방법 ,상품명,보험료 
			,차량번호 ,계약자,피보험자
			,환산보험료 ,납입회차 ,납입구분 ,영수일자 ,납입구분 as 상태
			,FC지급율 ,팀장지급율 ,지점장지급율 ,본부장지급율			
			,0 as 초회수수료 ,0 as 유지수수료 ,0 as 환수수수료 ,0 as 팀장수수료 ,0 as 지점장수수료 ,0 as 본부장수수료
			,초회수수료 + 유지수수료 + 환수수수료 as 수입수수료
			,시책금액 ,SEQNO
	into	#tmp결과
	from	지급_사업단계약업로드 as a (nolock)
	where	본부코드 = @사업단코드
	and		업적년월 = @업적년월
	--and		계약일자 >= '20150301'
	and		(초회수수료 <> 0 or 유지수수료 <> 0 or 환수수수료 <> 0)

	-- 조회조건 처리
	select	증권번호,계약일자,보험사코드,a.사원코드, b.사원명,상품종류,보종,납입방법,상품명,보험료,차량번호,계약자,피보험자
			,환산보험료 ,납입회차 ,납입구분 ,영수일자 ,상태,FC지급율 ,팀장지급율 ,지점장지급율 ,본부장지급율
			,초회수수료 ,유지수수료 ,환수수수료 ,팀장수수료 ,지점장수수료 ,본부장수수료,시책금액 ,수입수수료
			,b.본부명 ,b.지점명 ,b.센터명 ,b.팀명 ,a.SEQNO
	into	#tmp조회결과
	from	#tmp결과 as a
	inner join
			(select 사원코드,사원명,본부명,지점명,센터명,팀명
			 from	사원마스터V (nolock)
			 where	사업단		like @사업단코드 + '%'
			 and	본부		like @본부코드 + '%'			
			 and	지점		like @지점코드 + '%'
			 and	센터		like @센터코드 + '%'
			 and	팀		    like @팀코드 + '%'
			 and	사원코드	like @사원코드 + '%') as b
	on		 a.사원코드 = b.사원코드


	create table #tmp지급수수료(
		계약일자	varchar(10)
		,사원코드 	varchar(15)
		,제휴사 	varchar(50)
		,증권번호 	varchar(50)
		,수수료명 	varchar(50)
		,지급액 	numeric(18, 0)
		,SEQNO 		numeric(18, 0)
	)

	if @본부코드 ='0000000003'
	begin
		insert into #tmp지급수수료(
				계약일자, 사원코드, 제휴사, 증권번호, 수수료명, 지급액, SEQNO
		)
		select	계약일자 ,사원코드 ,제휴사, 증권번호, 수수료명, 지급액, 정산월초 as SEQNO
		from	수수료상세_사원_메가리치 (nolock)
		where	본부코드 = @사업단코드
		and		업적년월 = @업적년월
	end
	else
	begin
		insert into #tmp지급수수료(
				계약일자, 사원코드, 제휴사, 증권번호, 수수료명, 지급액, SEQNO
		)
		select	계약일자 ,사원코드 ,제휴사, 증권번호, 수수료명, 지급액, 정산월초 as SEQNO
		from	수수료상세_사원 (nolock)
		where	본부코드 = @사업단코드
		and		업적년월 = @업적년월
	end

	-- 지급수수료
	update	a
	set		a.초회수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '초회수수료'

	update	a
	set		a.유지수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '유지수수료'

	update	a
	set		a.환수수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '환수수수료'

	update	a
	set		a.팀장수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '팀장수수료'

	update	a
	set		a.지점장수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '지점장수수료'

	update	a
	set		a.본부장수수료 = b.지급액
	from	#tmp조회결과 as a
			inner join #tmp지급수수료 as b on a.보험사코드 = b.제휴사 and a.증권번호 = b.증권번호 and a.SEQNO = b.SEQNO
	where	b.수수료명 = '본부장수수료'

	update	a
	set		팀장지급율 = case when @조회등급 = 'FC' then 0 else 팀장지급율 end
			,지점장지급율 = case when @조회등급 in('FC','팀장') then 0 else 지점장지급율 end
			,본부장지급율 = case when @조회등급 in('FC','팀장','지점장') then 0 else 본부장지급율 end

			,팀장수수료 = case when @조회등급 = 'FC' then 0 else 팀장수수료 end
			,지점장수수료 = case when @조회등급 in('FC','팀장') then 0 else 지점장수수료 end
			,본부장수수료 = case when @조회등급 in('FC','팀장','지점장') then 0 else 본부장수수료 end
	from	#tmp조회결과 as a


	-- 결과
	if @조회등급 = '본부장'
	begin

		select	 a.사원코드 ,a.사원명 ,a.계약일자 ,c.NM_CODE AS 보험사명 ,a.증권번호 ,a.상품종류 ,a.보종 ,a.납입방법 ,a.상품명 ,a.차량번호,계약자,피보험자 ,a.보험료 
				,a.환산보험료 ,a.납입회차 ,a.납입구분 ,a.영수일자 ,a.수입수수료 ,a.초회수수료+a.유지수수료+a.환수수수료  as 지급수수료, a.시책금액
				,a.팀장수수료 ,a.지점장수수료 ,a.본부장수수료
				,a.본부명 ,a.지점명 ,a.센터명 ,a.팀명
		from	#tmp조회결과 as a
		inner join 
				SY_HRCODE as c (nolock) 
		on		a.보험사코드 = c.CD_CODE
		AND		C.CL_CODE = 'IS01'
		order by 센터명

	end
	else begin

		select	 a.사원코드 ,a.사원명 ,a.계약일자 ,c.NM_CODE AS 보험사명 ,a.증권번호 ,a.상품종류 ,a.보종 ,a.납입방법 ,a.상품명 ,a.차량번호,계약자,피보험자 ,a.보험료 
				,a.환산보험료 ,a.납입회차 ,a.납입구분 ,a.영수일자 ,a.초회수수료+a.유지수수료+a.환수수수료  as 지급수수료, a.시책금액
				,a.팀장수수료 ,a.지점장수수료 ,a.본부장수수료
				,a.본부명 ,a.지점명 ,a.센터명 ,a.팀명
		from	#tmp조회결과 as a
		inner join 
				SY_HRCODE as c (nolock) 
		on		a.보험사코드 = c.CD_CODE
		AND		C.CL_CODE = 'IS01'
		order by 센터명

	end -- end of if~else


END
