-- =============================================
-- Author:		오종민, edit : IC,kim
-- Create date: 2017.03.11
-- Description:	관심점포별실적현황  

-- exec P_InterestBranchContractResultReport_점포별유실적현황_조회 '0000000011','', '201701'
-- =============================================
CREATE PROCEDURE [dbo].[P_InterestBranchContractResultReport_점포별유실적현황_조회](
	  @점포코드     varchar(10) = ''
    , @접수상태		varchar(10)	= ''
	, @업적년월		varchar(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n본부코드		varchar(10) = ''
		, @n지사코드	varchar(10) = ''
		, @n지점코드	varchar(10) = ''
		, @n팀코드		varchar(10) = '' 
	    , @계약시작일자	varchar(8)	= ''
	    , @계약종료일자	varchar(8)	= ''
        , @전월_업적년월 varchar(6)

	SET @전월_업적년월 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	 
	select	@접수상태		= isnull(@접수상태, '')
	set @계약시작일자 = @업적년월+'01'
	set @계약종료일자 = @업적년월+'31'
	set @점포코드 = isnull(@점포코드,'0000000001')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터v(nolock)
	where	점포코드 = @점포코드


	-- 계약업로드 기본 자료 집계용 TABLE 생성
	-- drop table #계약_신계약업로드
	/*create table #계약_신계약업로드(
		계약구분			  varchar(10)
		, 사원코드			  varchar(10)
		, 건수                numeric(18, 0) default 0
		, 자동차_유실적용건수 numeric(18, 0) default 0
		, 보험료			  numeric(18, 0) default 0
		, 월납P				  numeric(18, 0) default 0
	)

	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드 on #계약_신계약업로드(사원코드);
	*/

	-- 점포 부분 집계
	select	점포코드, 점포영업유무, 순서3
	into	#점포
	from	F_ORG_TopDown(@점포코드)  --F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월)
	
	CREATE NONCLUSTERED INDEX idx_계약_점포 on #점포(점포코드);

	-- 사원마스터v 집계
	select	a.본부, a.지사, a.지점, a.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, a.퇴직여부, b.순서3
	into	#사원마스터 -- drop table #사원마스터
	from	사원마스터V as a (nolock)
			inner join #점포 as b
			on a.직상점포 = b.점포코드

	CREATE NONCLUSTERED INDEX idx_#사원마스터 on #사원마스터(사원코드);
	 

	select	a.본부, a.지사, a.지점, a.팀, a.본부명, a.지사명, a.지점명, a.팀명, a.사원코드, a.사원명, a.직책, j.재적수, j.특별위촉여부, a.순서3
	into	#사원마스터v -- drop table #사원마스터v	
	from	F_재적기준_사용인코드_전체기준(@계약종료일자) as j
			inner join #사원마스터 as a (nolock)
			on j.사원코드 = a.사원코드
   
   CREATE NONCLUSTERED INDEX idx_#사원마스터v on #사원마스터v(사원코드);
    

	-- 조직별 재적 집계
	select	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명,사원코드, sum(a.재적수) as 재적수, sum(a.특별위촉여부) as 특별위촉재적수
	 into	#조직별재적  -- drop table #조직별재적
	from	#사원마스터v as a 
	group by 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, 사원코드
	 

	CREATE NONCLUSTERED INDEX idx_#조직별재적 on #조직별재적(본부,지사,지점,팀,사원코드);

	  
	--///////  1.계약업로드  장기 집계 ///////////////////////////////////////////////////////////
	

	-- 계약업로드 기본 중간 집계용 TABLE 생성
	 -- drop table #계약_신계약업로드_결과
	create table #계약_신계약업로드_결과( 
		 
		 사원코드       	 varchar(10)
		, 유실적건수         numeric(18, 0) default 0

		, 장기_생보건수         numeric(18, 0) default 0
		, 장기_생보월납P        numeric(18, 0) default 0
		, 장기_손보건수         numeric(18, 0) default 0
		, 장기_손보월납P        numeric(18, 0) default 0

		, 자동차_건수        numeric(18, 0) default 0
		, 자동차유실적용건수 numeric(18, 0) default 0
		, 자동차_보험료      numeric(18, 0) default 0

		, 일반_건수          numeric(18, 0) default 0
		, 일반_보험료		 numeric(18, 0) default 0
		
		, 수수료_생보        numeric(18, 0) default 0
		, 수수료_손보        numeric(18, 0) default 0
		, 수수료_자동차      numeric(18, 0) default 0

		, 연체_2_13          numeric(18, 1) default 0
		, 연체_2_18          numeric(18, 1) default 0
		, 해당월_3_14        numeric(18, 1) default 0
		, 해당월_3_19        numeric(18, 1) default 0
	)

	 
	 -- 장기신계약
	insert into #계약_신계약업로드_결과( 사원코드, 유실적건수, 장기_생보건수, 장기_생보월납P, 장기_손보건수, 장기_손보월납P )
	select J.사원코드,J.전체건수,J.생보건수,J.생보월납P, J.손보건수,J.손보월납P
	  from dbo.F_계약_유실적_장기(@계약시작일자,@계약종료일자,@접수상태) J 

	-- 자동차
	insert into #계약_신계약업로드_결과( 사원코드, 자동차_건수, 자동차유실적용건수, 자동차_보험료 ) 
	select  사원코드,전체건수,유실적용건수,보험료 from dbo.F_계약_유실적_자동차(@계약시작일자,@계약종료일자,left(@계약종료일자,6)) C

	-- 일반화재
	insert into #계약_신계약업로드_결과( 사원코드, 일반_건수, 일반_보험료  )
	 select  사원코드,전체건수,보험료  from dbo.F_계약_유실적_일반(@계약시작일자,@계약종료일자,@접수상태) E 

	  

	 
	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드_결과 on #계약_신계약업로드_결과(사원코드);

	 select 사원코드 
	       --, sum(case when 장기_건수 + 자동차유실적용건수 + 일반_건수 = 0 then 0 else 1 end) as 유실적건수
	       , sum(장기_생보건수)     as 장기_생보건수 
		   , sum(장기_생보월납P)    as 장기_생보월납P
		   , sum(장기_손보건수)     as 장기_손보건수 
	       , sum(장기_손보월납P)    as 장기_손보월납P

		   , sum(자동차_건수)   as 자동차_건수
		   , sum(case when 자동차유실적용건수 > 0 then 1 else 0 end ) as 자동차유실적
		   , sum(자동차_보험료) as 자동차_보험료

		   , sum(일반_건수)     as 일반_건수 
		   , sum(일반_보험료)   as 일반_보험료
     
	   into #tmp_중간집계
	 
	   from #계약_신계약업로드_결과
	group by 사원코드 

	-- 계약업로드 자료 집계용 Table 생성
	-- drop table #계약_신계약업로드_자료
	create table #계약_신계약업로드_자료(
		  본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)
		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 사원코드		varchar(10)
		, 사원명		varchar(50)
		, 직책명		varchar(50)
		, 재적			int	default 0
		 
		, 전체_유실적		int	default 0
		, 장기_유실적		int	default 0
		, 자동차_유실적	int	default 0
		, 일반_유실적		int	default 0

		, 장기_생보건수		int
		, 장기_생보월납P	numeric(18, 0)
		, 장기_손보건수		int
		, 장기_손보월납P   numeric(18, 0)

		, 자동차_건수	int
		, 자동차_보험료	numeric(18, 0)

		, 일반_건수		int
		, 일반_보험료	numeric(18, 0)

		, 수수료_생보        numeric(18, 0) default 0
		, 수수료_손보        numeric(18, 0) default 0
		, 수수료_자동차      numeric(18, 0) default 0

		, 연체_2_13          numeric(18, 1) default 0
		, 연체_2_18          numeric(18, 1) default 0
		, 해당월_3_14        numeric(18, 1) default 0
		, 해당월_3_19        numeric(18, 1) default 0

		, 순서3			numeric(18, 0)
		, 순서4			int
	)

	-- 계약업로드 자료 집계용 Table index 생성
	CREATE NONCLUSTERED INDEX idx_계약_신계약업로드_자료 on #계약_신계약업로드_자료(사원코드);


	insert into #계약_신계약업로드_자료(사원코드, 재적, 전체_유실적, 장기_유실적, 자동차_유실적, 일반_유실적
				, 장기_생보건수, 장기_생보월납P, 장기_손보건수,장기_손보월납P 
				, 자동차_건수, 자동차_보험료, 일반_건수, 일반_보험료
				, 순서3, 순서4)

    select    b.사원코드 , b.재적수
	       , case when (장기_생보건수+장기_손보건수+자동차유실적+일반_건수) > 0 then 1 else 0 end 
		   , (case when (장기_생보건수+장기_손보건수)  > 0 then 1 else 0 end) 장기유실적
		   , (case when 자동차유실적 > 0 then 1 else 0 end) 자동차유실적
		   , (case when 일반_건수    > 0 then 1 else 0 end) 일반유실적

		   , 장기_생보건수   , 장기_생보월납P    , 장기_손보건수, 장기_손보월납P
		   , 자동차_건수 , 자동차_보험료
		   , 일반_건수   , 일반_보험료 
		   , 0 순서3, 10 as 순서4

	 from #tmp_중간집계 a
	   left outer join #조직별재적 b on a.사원코드 = b.사원코드 
	  

	update	a
	set		본부코드	= b.본부
			, 지사코드	= b.지사
			, 지점코드	= b.지점
			, 팀코드	= b.팀
			, 본부명	= b.본부명
			, 지사명	= b.지사명
			, 지점명	= b.지점명
			, 팀명		= b.팀명
			, 사원명	= b.사원명
			, 직책명	= b.직책
			, 순서3		= b.순서3
	from	#계약_신계약업로드_자료 as a
			inner join #사원마스터 as b
			on a.사원코드 = b.사원코드 
			  


	-- 지점
	select	본부코드, 지사코드, 지점코드, '' as 팀코드
			, 본부명, 지사명, 지점명, '' as 팀명
			, '' as 사원코드, '' as 사원명, '' as 직책명
			, 0 as 재적
			--, 0.0 as 전체_유실적율
			--, 0.0 as 장기_유실적율

			, isnull(sum(전체_유실적), 0) as 전체_유실적
			, isnull(sum(장기_유실적), 0) as 장기_유실적
			, isnull(sum(자동차_유실적), 0) as 자동차_유실적
			, isnull(sum(일반_유실적), 0) as 일반_유실적

			, isnull(sum(장기_생보건수), 0)  as 장기_생보건수
			, isnull(sum(장기_생보월납P), 0) as 장기_생보월납P
			, isnull(sum(장기_손보건수), 0)  as 장기_손보건수
			, isnull(sum(장기_손보월납P), 0) as 장기_손보월납P

			, isnull(sum(자동차_건수), 0) as 자동차_건수
			, isnull(sum(자동차_보험료), 0) as 자동차_보험료

			, isnull(sum(일반_건수), 0) as 일반_건수
			, isnull(sum(일반_보험료), 0) as 일반_보험료

			, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4
	into	#지점
	from	#계약_신계약업로드_자료
	where	본부코드 like @n본부코드 + '%'
	and		지사코드 like @n지사코드 + '%'
	and		지점코드 like @n지점코드 + '%'
	group by 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명

	update	a
	set		재적 = isnull(b.재적수, 0)
	from	#지점 as a
			left outer join (
				select	본부, 지사, 지점, sum(재적수) as 재적수
				from	#조직별재적
				where	본부 like @n본부코드 + '%'
				and		지사 like @n지사코드 + '%'
				and		지점 like @n지점코드 + '%'
				group by 본부, 지사, 지점
			) as b
			on a.본부코드 = b.본부
			and a.지사코드 = b.지사
			and a.지점코드 = b.지점

	update	a
	set		순서3 = b.순서3
	from	#지점 a
			inner join #점포 as b
			on a.지점코드 = b.점포코드
  
    
/*
    update a 
	   set 재적 = b.재적수 
	from #계약_신계약업로드_자료 a
	   inner join 	#조직별재적 b on a.사원코드 = b.사원코드 
	*/    
	
	select * 
	 from ( 
	 	select a.*,@업적년월 as 업적년월,

		    장기_생보건수 + 장기_손보건수 as 장기생손보_건수_합계,
			장기_생보월납P + 장기_손보월납P as 장기생손보_월납P_합계,
		        
            CASE    WHEN (전체_유실적) > (재적)  THEN 100
							   ELSE    CASE WHEN ISNULL((전체_유실적), 0) = 0    THEN 0
								  	   ELSE ROUND(((전체_유실적*1.0) / (재적*1.0)) * 100, 1)
									   END
							   END as 전체_유실적율, 
			   장기_유실적율 = CASE    WHEN (장기_유실적) > (재적)  THEN 100
							   ELSE    CASE WHEN ISNULL((장기_유실적), 0) = 0    THEN 0
									   ELSE ROUND(((장기_유실적*1.0) / (재적*1.0)) * 100, 1)
									   END
							   END ,

		    R2.수수료_합계,R2.수수료_생보,R2.수수료_손보,R2.수수료_자동차,
		       --R3.MOJI_0213, R3.YUJI_0213,R3.MOJI_0218,R3.YUJI_0218, 
			   --R4.MOJI_0314, R4.YUJI_0314,R4.MOJI_0319,R4.YUJI_0319,

		   RATE_0213	=	CASE    WHEN (R3.YUJI_0213) > (R3.MOJI_0213)  THEN 100
							ELSE    CASE WHEN ISNULL((R3.MOJI_0213), 0) = 0    THEN 0
									ELSE ROUND(((R3.YUJI_0213) / (R3.MOJI_0213)) * 100, 1)
									END
							END 
	,       RATE_0218	=	CASE    WHEN (R3.YUJI_0218) > (R3.MOJI_0218)  THEN 100
							ELSE    CASE WHEN ISNULL((R3.MOJI_0218), 0) = 0    THEN 0
									ELSE ROUND(((R3.YUJI_0218) / (R3.MOJI_0218)) * 100, 1)
									END
							END
	--당월 
	,       RATE_0314	=	CASE    WHEN (R4.YUJI_0314) > (R4.MOJI_0314)  THEN 100
							ELSE    CASE WHEN ISNULL((R4.MOJI_0314), 0) = 0    THEN 0
									ELSE ROUND(((R4.YUJI_0314) / (R4.MOJI_0314)) * 100, 1)
									END
							END
							 
	,       RATE_0319	=	CASE    WHEN (R4.YUJI_0319) > (R4.MOJI_0319)  THEN 100
							ELSE    CASE WHEN ISNULL((R4.MOJI_0319), 0) = 0    THEN 0
									ELSE ROUND(((R4.YUJI_0319) / (R4.MOJI_0319)) * 100, 1)
									END
							END

		  from #지점 a 
		   LEFT OUTER JOIN	(
					--수수료
					--2017.01.10 (기준년월 -1 월) 박종규 부장
					SELECT	AC.점포코드
	
					,		ISNULL(SUM(ISNULL(CT.PAYTOTAL, 0)), 0)																AS 수수료_합계
	
					,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR1' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS 수수료_생보
					,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR2' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS 수수료_손보
					,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS 수수료_자동차

					FROM	IS_INCOMETOTAL					CT	WITH (NOLOCK)
							LEFT OUTER JOIN 점포마스터	AC	ON	CT.CD_COMPANY = AC.점포코드
							LEFT OUTER JOIN (
											SELECT	CD_COMPANY
											FROM	IS_INCOMETOTAL
											--WHERE	ACCYYMM = @BASE_MON
											--2017.01.10
											WHERE	ACCYYMM = @전월_업적년월
											AND		CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')
											GROUP BY CD_COMPANY
											HAVING SUM(PAYTOTAL) <> 0
											)				SB	ON	CT.CD_COMPANY = SB.CD_COMPANY
					--WHERE	CT.ACCYYMM = @BASE_MON
					--2017.01.10
					WHERE	CT.ACCYYMM = @전월_업적년월
					AND		CT.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271')
					AND		SB.CD_COMPANY IS NOT NULL
					GROUP BY AC.점포코드, AC.화면표시여부
					)	R2	ON	a.지점코드 = R2.점포코드
 
          LEFT OUTER JOIN	(
					--연체기준(지점별)
					--회차별
					SELECT  CT.지점코드					    AS 점포코드

					,       SUM(CT.MOJI_0213)				AS MOJI_0213
					,       SUM(CT.YUJI_0213)				AS YUJI_0213 

					,       SUM(CT.MOJI_0218)				AS MOJI_0218
					,       SUM(CT.YUJI_0218)				AS YUJI_0218 

					FROM    (
							SELECT  기준년월 
							,       당월연체구분
							,       보험료금액구분
							,       본부코드
							,       지사코드
							,       지점코드
							,       팀코드
							,       사원코드

							,       SUM(CASE WHEN 유지회차 BETWEEN 2 AND 13	THEN 성립료전체 ELSE 0 END)			AS MOJI_0213
							,       SUM(CASE WHEN 유지회차 BETWEEN 2 AND 13	THEN 유지료전체 ELSE 0 END)			AS YUJI_0213
							,       SUM(CASE WHEN 유지회차 BETWEEN 2 AND 18	THEN 성립료전체 ELSE 0 END)			AS MOJI_0218
							,       SUM(CASE WHEN 유지회차 BETWEEN 2 AND 18	THEN 유지료전체 ELSE 0 END)			AS YUJI_0218

							FROM    계약마스터_일자별유지내역  -- CP_CONTRACT_CONTINURATE_HIS_V3

							WHERE   기준년월   = @업적년월
							AND     당월연체구분     = 'B'	--연체기준
							AND     보험료금액구분  = 'A'	--월납P
							AND		유지회차 BETWEEN 2 AND 25

							GROUP BY 기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드
							)   CT
					GROUP BY CT.지점코드 
					)	R3	ON	a.지점코드 = R3.점포코드

	       LEFT OUTER JOIN	(
					--당월기준(지점별)
					--회차별
					SELECT  CT.지점코드					AS 점포코드

					,       SUM(CT.MOJI_0314)				AS MOJI_0314
					,       SUM(CT.YUJI_0314)				AS YUJI_0314 

					,       SUM(CT.MOJI_0319)				AS MOJI_0319
					,       SUM(CT.YUJI_0319)				AS YUJI_0319 

					FROM    (
							SELECT  기준년월
							,       당월연체구분
							,       보험료금액구분
							,       본부코드
							,       지사코드
							,       지점코드
							,       팀코드
							,       사원코드

							,       SUM(CASE WHEN 유지회차 BETWEEN 3 AND 14	THEN 성립료전체 ELSE 0 END)			AS MOJI_0314
							,       SUM(CASE WHEN 유지회차 BETWEEN 3 AND 14	THEN 유지료전체 ELSE 0 END)			AS YUJI_0314
							,       SUM(CASE WHEN 유지회차 BETWEEN 3 AND 19	THEN 성립료전체 ELSE 0 END)			AS MOJI_0319
							,       SUM(CASE WHEN 유지회차 BETWEEN 3 AND 19	THEN 유지료전체 ELSE 0 END)			AS YUJI_0319

							FROM    계약마스터_일자별유지내역  -- CP_CONTRACT_CONTINURATE_HIS_V3

							WHERE   기준년월    = @업적년월
							AND     당월연체구분     = 'A'	--당월기준
							AND     보험료금액구분  = 'A'	--월납P
							AND		유지회차 BETWEEN 3 AND 26

							GROUP BY 기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드
							)   CT
					GROUP BY CT.지점코드
					)	R4	ON	a.지점코드 = R4.점포코드
	) AA
	where 본부코드 is not null
	order by 순서3, 순서4
END
 
  
