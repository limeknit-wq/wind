-- =============================================
-- Author:		IC,Kim
-- Create date: 2021.10.14
-- Description:	유지율(확정) 조회

-- drop proc P_리스크_유지율상세_조회
-- EXEC P_리스크_유지율상세_조회 '202109', '0000000000', '',  '' 
-- EXEC P_리스크_유지율상세_조회 '202109', '0000000000', 'M430522',''

-- P_계약_유지율_02_상세내역
-- 인덱스 재생성
-- ALTER INDEX ALL ON dbo.계약_유지율_02_보험사항목별  REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) 
-- 통계처리..
-- UPDATE STATISTICS dbo.계약_유지율_02_보험사항목별 

-- P_계약_유지율_02_상세내역 
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_유지율상세_조회](
     @산출년월		VARCHAR(6)	= ''
	,@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@보험사코드	VARCHAR(10)	= ''   -- 생보/손보/각보험사 
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@점포코드	= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000000' ELSE @점포코드 END)
	SET	@사원코드	= ISNULL(@사원코드, '') 
	--SET @재직구분	= ISNULL(@재직구분, '')
	 
	-- SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
	 	
	if @보험사코드 ='' set @보험사코드 ='ISR000'  -- 전체
	set @사원코드 = isnull(@사원코드,'')
	if @사원코드 <> '' 
	   select @점포코드 = 직상점포코드 from 사원마스터v where 사원코드 = @사원코드 
		 
--   select * from 계약_유지율_03_보험사별  where 산출년월 = '202001'

    
	-- drop table #유지율
	CREATE TABLE #유지율(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,센터           varchar(10)
		,팀             varchar(10)
		,사업단명		VARCHAR(80)
		,본부명			VARCHAR(80)
		,지점명			VARCHAR(80)
		,센터명         varchar(80)
		,팀명           varchar(80)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50) 
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고02		NUMERIC(18, 0)	DEFAULT 0 
		,유지고02		NUMERIC(18, 0)	DEFAULT 0 
		,모집고03		NUMERIC(18, 0)	DEFAULT 0 
		,유지고03		NUMERIC(18, 0)	DEFAULT 0 
		,모집고04		NUMERIC(18, 0)	DEFAULT 0 
		,유지고04		NUMERIC(18, 0)	DEFAULT 0 
		,모집고05		NUMERIC(18, 0)	DEFAULT 0 
		,유지고05		NUMERIC(18, 0)	DEFAULT 0 
		,모집고06		NUMERIC(18, 0)	DEFAULT 0 
		,유지고06		NUMERIC(18, 0)	DEFAULT 0  
		,모집고07		NUMERIC(18, 0)	DEFAULT 0 
		,유지고07		NUMERIC(18, 0)	DEFAULT 0 
		,모집고08		NUMERIC(18, 0)	DEFAULT 0 
		,유지고08		NUMERIC(18, 0)	DEFAULT 0 
		,모집고09		NUMERIC(18, 0)	DEFAULT 0 
		,유지고09		NUMERIC(18, 0)	DEFAULT 0 
		,모집고10		NUMERIC(18, 0)	DEFAULT 0 
		,유지고10		NUMERIC(18, 0)	DEFAULT 0 
		,모집고11		NUMERIC(18, 0)	DEFAULT 0 
		,유지고11		NUMERIC(18, 0)	DEFAULT 0 
		,모집고12		NUMERIC(18, 0)	DEFAULT 0 
		,유지고12		NUMERIC(18, 0)	DEFAULT 0 
		,모집고13		NUMERIC(18, 0)	DEFAULT 0 
		,유지고13		NUMERIC(18, 0)	DEFAULT 0 
		,모집고14		NUMERIC(18, 0)	DEFAULT 0 
		,유지고14		NUMERIC(18, 0)	DEFAULT 0 
		,모집고15		NUMERIC(18, 0)	DEFAULT 0 
		,유지고15		NUMERIC(18, 0)	DEFAULT 0 
		,모집고16		NUMERIC(18, 0)	DEFAULT 0 
		,유지고16		NUMERIC(18, 0)	DEFAULT 0 
		,모집고17		NUMERIC(18, 0)	DEFAULT 0 
		,유지고17		NUMERIC(18, 0)	DEFAULT 0 
		,모집고18		NUMERIC(18, 0)	DEFAULT 0 
		,유지고18		NUMERIC(18, 0)	DEFAULT 0 
		,모집고19		NUMERIC(18, 0)	DEFAULT 0 
		,유지고19		NUMERIC(18, 0)	DEFAULT 0 
		,모집고20		NUMERIC(18, 0)	DEFAULT 0 
		,유지고20		NUMERIC(18, 0)	DEFAULT 0 
		,모집고21		NUMERIC(18, 0)	DEFAULT 0 
		,유지고21		NUMERIC(18, 0)	DEFAULT 0 
		,모집고22		NUMERIC(18, 0)	DEFAULT 0 
		,유지고22		NUMERIC(18, 0)	DEFAULT 0 
		,모집고23		NUMERIC(18, 0)	DEFAULT 0 
		,유지고23		NUMERIC(18, 0)	DEFAULT 0 
		,모집고24		NUMERIC(18, 0)	DEFAULT 0 
		,유지고24		NUMERIC(18, 0)	DEFAULT 0 
		,모집고25		NUMERIC(18, 0)	DEFAULT 0 
		,유지고25		NUMERIC(18, 0)	DEFAULT 0 
		,모집고26		NUMERIC(18, 0)	DEFAULT 0 
		,유지고26		NUMERIC(18, 0)	DEFAULT 0 
		,모집고27		NUMERIC(18, 0)	DEFAULT 0 
		,유지고27		NUMERIC(18, 0)	DEFAULT 0 
		,모집고28		NUMERIC(18, 0)	DEFAULT 0 
		,유지고28		NUMERIC(18, 0)	DEFAULT 0 
		,모집고29		NUMERIC(18, 0)	DEFAULT 0 
		,유지고29		NUMERIC(18, 0)	DEFAULT 0 
		,모집고30		NUMERIC(18, 0)	DEFAULT 0 
		,유지고30		NUMERIC(18, 0)	DEFAULT 0 
		,모집고31		NUMERIC(18, 0)	DEFAULT 0 
		,유지고31		NUMERIC(18, 0)	DEFAULT 0 
		,모집고32		NUMERIC(18, 0)	DEFAULT 0 
		,유지고32		NUMERIC(18, 0)	DEFAULT 0 
		,모집고33		NUMERIC(18, 0)	DEFAULT 0 
		,유지고33		NUMERIC(18, 0)	DEFAULT 0 
		,모집고34		NUMERIC(18, 0)	DEFAULT 0 
		,유지고34		NUMERIC(18, 0)	DEFAULT 0 
		,모집고35		NUMERIC(18, 0)	DEFAULT 0 
		,유지고35		NUMERIC(18, 0)	DEFAULT 0 
		,모집고36		NUMERIC(18, 0)	DEFAULT 0 
		,유지고36		NUMERIC(18, 0)	DEFAULT 0 

		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)
	-- drop table #유지율_결과
	CREATE TABLE #유지율_결과(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,센터           varchar(10)
		,팀             varchar(10)
		,사업단명		VARCHAR(80)
		,본부명			VARCHAR(80)
		,지점명			VARCHAR(80)
		,센터명         varchar(80)
		,팀명           varchar(80)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50) 
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고02		NUMERIC(18, 0)	DEFAULT 0 
		,유지율02		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고03		NUMERIC(18, 0)	DEFAULT 0 
		,유지율03		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고04		NUMERIC(18, 0)	DEFAULT 0 
		,유지율04		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고05		NUMERIC(18, 0)	DEFAULT 0 
		,유지율05		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고06		NUMERIC(18, 0)	DEFAULT 0 
		,유지율06		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고07		NUMERIC(18, 0)	DEFAULT 0 
		,유지율07		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고08		NUMERIC(18, 0)	DEFAULT 0 
		,유지율08		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고09		NUMERIC(18, 0)	DEFAULT 0 
		,유지율09		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고10		NUMERIC(18, 0)	DEFAULT 0 
		,유지율10		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고11		NUMERIC(18, 0)	DEFAULT 0 
		,유지율11		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고12		NUMERIC(18, 0)	DEFAULT 0 
		,유지율12		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고13		NUMERIC(18, 0)	DEFAULT 0 
		,유지율13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고14		NUMERIC(18, 0)	DEFAULT 0 
		,유지율14		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고15		NUMERIC(18, 0)	DEFAULT 0 
		,유지율15		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고16		NUMERIC(18, 0)	DEFAULT 0 
		,유지율16		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고17		NUMERIC(18, 0)	DEFAULT 0 
		,유지율17		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고18		NUMERIC(18, 0)	DEFAULT 0 
		,유지율18		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고19		NUMERIC(18, 0)	DEFAULT 0 
		,유지율19		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고20		NUMERIC(18, 0)	DEFAULT 0 
		,유지율20		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고21		NUMERIC(18, 0)	DEFAULT 0 
		,유지율21		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고22		NUMERIC(18, 0)	DEFAULT 0 
		,유지율22		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고23		NUMERIC(18, 0)	DEFAULT 0 
		,유지율23		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고24		NUMERIC(18, 0)	DEFAULT 0 
		,유지율24		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고25		NUMERIC(18, 0)	DEFAULT 0 
		,유지율25		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고26		NUMERIC(18, 0)	DEFAULT 0 
		,유지율26		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고27		NUMERIC(18, 0)	DEFAULT 0 
		,유지율27		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고28		NUMERIC(18, 0)	DEFAULT 0 
		,유지율28		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고29		NUMERIC(18, 0)	DEFAULT 0 
		,유지율29		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고30		NUMERIC(18, 0)	DEFAULT 0 
		,유지율30		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고31		NUMERIC(18, 0)	DEFAULT 0 
		,유지율31		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고32		NUMERIC(18, 0)	DEFAULT 0 
		,유지율32		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고33		NUMERIC(18, 0)	DEFAULT 0 
		,유지율33		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고34		NUMERIC(18, 0)	DEFAULT 0 
		,유지율34		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고35		NUMERIC(18, 0)	DEFAULT 0 
		,유지율35		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고36		NUMERIC(18, 0)	DEFAULT 0 
		,유지율36		NUMERIC(18, 1)	DEFAULT 0.0 

		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)
	 
	-- 점포 부분 집계
	SELECT	점포코드, 순서3
	INTO	#점포
	FROM	F_ORG_TopDown('0000000000')
	--ORDER BY 순서3
	
	CREATE NONCLUSTERED INDEX idx_#점포_001 on #점포(점포코드);

	-- 사원 기초 데이터 집계
	INSERT INTO #유지율(사업단, 본부, 지점, 센터, 팀, 사업단명, 본부명, 지점명, 센터명, 팀명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드, 순서3, 순서4)
	SELECT	 A.사업단
			,A.본부
			,A.지점, A.센터, A.팀
			,A.사업단명
			,A.본부명
			,A.지점명 
			,A.센터명, A.팀명
			,A.사원코드
			,A.사원명 
			,A.직급명_new AS 직책명
			,A.입사일자
			,A.퇴직일자 as 퇴사일자
			,A.직상점포코드 
			,ORG.순서3
			,10 AS 순서4 
	FROM	사원마스터v AS A(nolock)
	  INNER JOIN	#점포 AS ORG ON	A.직상점포코드 = ORG.점포코드
	where  (isnull(A.퇴직일자,'') = '' or A.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년월+'01'),112)+'01' )

	 

  -- select top 100 * from 계약_유지율_03_보험사별  where 산출년월 = '202001'
     
   -- 2.사원별 유지율 기본자료 생성...
   --update a 
   --  set 
    
	-- 사원,회차별 집계
	-- drop table #tmp_사원회차별_유지율
	select 모집사원코드 , 유지율구분, sum(모집고) 모집고,  sum(유지고) 유지고  
	into #tmp_사원회차별_유지율
	from 계약_유지율_02_보험사항목별 b(nolock)
    where b.산출년월 = @산출년월
	         and ( case @보험사코드
			           when ''       then @보험사코드
					   when 'ISR000' then @보험사코드
					   when 'ISR100' then left(b.보험사코드,4)
					   when 'ISR200' then left(b.보험사코드,4)					 
			       else  ''
				   end ) = @보험사코드 
    group by 모집사원코드 ,유지율구분

	--select * from #tmp_사원회차별_유지율	
    CREATE NONCLUSTERED INDEX [< idx_#tmp_사원회차별_유지율 >] ON [dbo].[#tmp_사원회차별_유지율] ([모집사원코드])
    INCLUDE ([유지율구분],[모집고],[유지고])



	-- select a.사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드	
	 -- drop table #tmp_유지율전체
	 select a.사원코드 
	       ,모집고02 = case when b.유지율구분 =2 then b.모집고 else 0 end
		   ,유지고02 = case when b.유지율구분 =2 then b.유지고 else 0 end
		   ,모집고03 = case when b.유지율구분 =3 then b.모집고 else 0 end
		   ,유지고03 = case when b.유지율구분 =3 then b.유지고 else 0 end
		   ,모집고04 = case when b.유지율구분 =4 then b.모집고 else 0 end
		   ,유지고04 = case when b.유지율구분 =4 then b.유지고 else 0 end
		   ,모집고05 = case when b.유지율구분 =5 then b.모집고 else 0 end
		   ,유지고05 = case when b.유지율구분 =5 then b.유지고 else 0 end
		   ,모집고06 = case when b.유지율구분 =6 then b.모집고 else 0 end
		   ,유지고06 = case when b.유지율구분 =6 then b.유지고 else 0 end
		   ,모집고07 = case when b.유지율구분 =7 then b.모집고 else 0 end
		   ,유지고07 = case when b.유지율구분 =7 then b.유지고 else 0 end
		   ,모집고08 = case when b.유지율구분 =8 then b.모집고 else 0 end
		   ,유지고08 = case when b.유지율구분 =8 then b.유지고 else 0 end
		   ,모집고09 = case when b.유지율구분 =9 then b.모집고 else 0 end
		   ,유지고09 = case when b.유지율구분 =9 then b.유지고 else 0 end
		   ,모집고10 = case when b.유지율구분 =10 then b.모집고 else 0 end
		   ,유지고10 = case when b.유지율구분 =10 then b.유지고 else 0 end
		   ,모집고11 = case when b.유지율구분 =11 then b.모집고 else 0 end
		   ,유지고11 = case when b.유지율구분 =11 then b.유지고 else 0 end
		   ,모집고12 = case when b.유지율구분 =12 then b.모집고 else 0 end
		   ,유지고12 = case when b.유지율구분 =12 then b.유지고 else 0 end
		   ,모집고13 = case when b.유지율구분 =13 then b.모집고 else 0 end
		   ,유지고13 = case when b.유지율구분 =13 then b.유지고 else 0 end
		   ,모집고14 = case when b.유지율구분 =14 then b.모집고 else 0 end
		   ,유지고14 = case when b.유지율구분 =14 then b.유지고 else 0 end
		   ,모집고15 = case when b.유지율구분 =15 then b.모집고 else 0 end
		   ,유지고15 = case when b.유지율구분 =15 then b.유지고 else 0 end
		   ,모집고16 = case when b.유지율구분 =16 then b.모집고 else 0 end
		   ,유지고16 = case when b.유지율구분 =16 then b.유지고 else 0 end
		   ,모집고17 = case when b.유지율구분 =17 then b.모집고 else 0 end
		   ,유지고17 = case when b.유지율구분 =17 then b.유지고 else 0 end
		   ,모집고18 = case when b.유지율구분 =18 then b.모집고 else 0 end
		   ,유지고18 = case when b.유지율구분 =18 then b.유지고 else 0 end
		   ,모집고19 = case when b.유지율구분 =19 then b.모집고 else 0 end
		   ,유지고19 = case when b.유지율구분 =19 then b.유지고 else 0 end
		   ,모집고20 = case when b.유지율구분 =20 then b.모집고 else 0 end
		   ,유지고20 = case when b.유지율구분 =20 then b.유지고 else 0 end
		   ,모집고21 = case when b.유지율구분 =21 then b.모집고 else 0 end
		   ,유지고21 = case when b.유지율구분 =21 then b.유지고 else 0 end
		   ,모집고22 = case when b.유지율구분 =22 then b.모집고 else 0 end
		   ,유지고22 = case when b.유지율구분 =22 then b.유지고 else 0 end
		   ,모집고23 = case when b.유지율구분 =23 then b.모집고 else 0 end
		   ,유지고23 = case when b.유지율구분 =23 then b.유지고 else 0 end
		   ,모집고24 = case when b.유지율구분 =24 then b.모집고 else 0 end
		   ,유지고24 = case when b.유지율구분 =24 then b.유지고 else 0 end
		   ,모집고25 = case when b.유지율구분 =25 then b.모집고 else 0 end
		   ,유지고25 = case when b.유지율구분 =25 then b.유지고 else 0 end
		   ,모집고26 = case when b.유지율구분 =26 then b.모집고 else 0 end
		   ,유지고26 = case when b.유지율구분 =26 then b.유지고 else 0 end
		   ,모집고27 = case when b.유지율구분 =27 then b.모집고 else 0 end
		   ,유지고27 = case when b.유지율구분 =27 then b.유지고 else 0 end
		   ,모집고28 = case when b.유지율구분 =28 then b.모집고 else 0 end
		   ,유지고28 = case when b.유지율구분 =28 then b.유지고 else 0 end
		   ,모집고29 = case when b.유지율구분 =29 then b.모집고 else 0 end
		   ,유지고29 = case when b.유지율구분 =29 then b.유지고 else 0 end
		   ,모집고30 = case when b.유지율구분 =30 then b.모집고 else 0 end
		   ,유지고30 = case when b.유지율구분 =30 then b.유지고 else 0 end
		   ,모집고31 = case when b.유지율구분 =31 then b.모집고 else 0 end
		   ,유지고31 = case when b.유지율구분 =31 then b.유지고 else 0 end
		   ,모집고32 = case when b.유지율구분 =32 then b.모집고 else 0 end
		   ,유지고32 = case when b.유지율구분 =32 then b.유지고 else 0 end
		   ,모집고33 = case when b.유지율구분 =33 then b.모집고 else 0 end
		   ,유지고33 = case when b.유지율구분 =33 then b.유지고 else 0 end
		   ,모집고34 = case when b.유지율구분 =34 then b.모집고 else 0 end
		   ,유지고34 = case when b.유지율구분 =34 then b.유지고 else 0 end
		   ,모집고35 = case when b.유지율구분 =35 then b.모집고 else 0 end
		   ,유지고35 = case when b.유지율구분 =35 then b.유지고 else 0 end
		   ,모집고36 = case when b.유지율구분 =36 then b.모집고 else 0 end
		   ,유지고36 = case when b.유지율구분 =36 then b.유지고 else 0 end
	 into #tmp_유지율전체
	from #유지율 a 
	  inner join #tmp_사원회차별_유지율 b on a.사원코드 = b.모집사원코드 --and b.모집사원코드 ='M831974'
	 

	 -- drop table #tmp_유지율인별
	 select 사원코드 
	 ,sum(모집고02) as 모집고02 
	 ,sum(유지고02) as 유지고02 
	 ,sum(모집고03) as 모집고03 
	 ,sum(유지고03) as 유지고03 
	 ,sum(모집고04) as 모집고04 
	 ,sum(유지고04) as 유지고04 
	 ,sum(모집고05) as 모집고05 
	 ,sum(유지고05) as 유지고05 
	 ,sum(모집고06) as 모집고06 
	 ,sum(유지고06) as 유지고06 
	 ,sum(모집고07) as 모집고07 
	 ,sum(유지고07) as 유지고07 
	 ,sum(모집고08) as 모집고08 
	 ,sum(유지고08) as 유지고08 
	 ,sum(모집고09) as 모집고09 
	 ,sum(유지고09) as 유지고09 
	 ,sum(모집고10) as 모집고10 
	 ,sum(유지고10) as 유지고10 
	 ,sum(모집고11) as 모집고11 
	 ,sum(유지고11) as 유지고11 
	 ,sum(모집고12) as 모집고12 
	 ,sum(유지고12) as 유지고12 
	 ,sum(모집고13) as 모집고13 
	 ,sum(유지고13) as 유지고13 
	 ,sum(모집고14) as 모집고14 
	 ,sum(유지고14) as 유지고14 
	 ,sum(모집고15) as 모집고15 
	 ,sum(유지고15) as 유지고15 
	 ,sum(모집고16) as 모집고16 
	 ,sum(유지고16) as 유지고16 
	 ,sum(모집고17) as 모집고17 
	 ,sum(유지고17) as 유지고17 
	 ,sum(모집고18) as 모집고18 
	 ,sum(유지고18) as 유지고18 
	 ,sum(모집고19) as 모집고19 
	 ,sum(유지고19) as 유지고19 
	 ,sum(모집고20) as 모집고20 
	 ,sum(유지고20) as 유지고20 
	 ,sum(모집고21) as 모집고21 
	 ,sum(유지고21) as 유지고21 
	 ,sum(모집고22) as 모집고22 
	 ,sum(유지고22) as 유지고22 
	 ,sum(모집고23) as 모집고23 
	 ,sum(유지고23) as 유지고23 
	 ,sum(모집고24) as 모집고24 
	 ,sum(유지고24) as 유지고24 
	 ,sum(모집고25) as 모집고25 
	 ,sum(유지고25) as 유지고25 
	 ,sum(모집고26) as 모집고26 
	 ,sum(유지고26) as 유지고26 
	 ,sum(모집고27) as 모집고27 
	 ,sum(유지고27) as 유지고27 
	 ,sum(모집고28) as 모집고28 
	 ,sum(유지고28) as 유지고28 
	 ,sum(모집고29) as 모집고29 
	 ,sum(유지고29) as 유지고29 
	 ,sum(모집고30) as 모집고30 
	 ,sum(유지고30) as 유지고30 
	 ,sum(모집고31) as 모집고31 
	 ,sum(유지고31) as 유지고31 
	 ,sum(모집고32) as 모집고32 
	 ,sum(유지고32) as 유지고32 
	 ,sum(모집고33) as 모집고33 
	 ,sum(유지고33) as 유지고33 
	 ,sum(모집고34) as 모집고34 
	 ,sum(유지고34) as 유지고34 
	 ,sum(모집고35) as 모집고35 
	 ,sum(유지고35) as 유지고35 
	 ,sum(모집고36) as 모집고36 
	 ,sum(유지고36) as 유지고36 
	 into #tmp_유지율인별
	  from #tmp_유지율전체 -- where 사원코드 ='M831974'
	  group by 사원코드 


	  /*
	  select * from #tmp_유지율인별 where 사원코드 ='M831974'
	  select * from #tmp_유지율전체 where 사원코드 ='M831974'
	  select * from #유지율 where 사원코드 ='M831974'
	  select * from #tmp_사원회차별_유지율 where 모집사원코드 ='M831974'
*/
	  -- drop table #유지율_기본자료
	  select  a.사업단, 본부, 지점,센터,팀, 사업단명, 본부명, 지점명,센터명, 팀명, a.사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드
	  ,b.모집고02
	  ,b.유지고02
	  ,b.모집고03
	  ,b.유지고03
	  ,b.모집고04
	  ,b.유지고04
	  ,b.모집고05
	  ,b.유지고05
	  ,b.모집고06
	  ,b.유지고06
	  ,b.모집고07
	  ,b.유지고07
	  ,b.모집고08
	  ,b.유지고08
	  ,b.모집고09
	  ,b.유지고09
	  ,b.모집고10
	  ,b.유지고10
	  ,b.모집고11
	  ,b.유지고11
	  ,b.모집고12
	  ,b.유지고12
	  ,b.모집고13
	  ,b.유지고13
	  ,b.모집고14
	  ,b.유지고14
	  ,b.모집고15
	  ,b.유지고15
	  ,b.모집고16
	  ,b.유지고16
	  ,b.모집고17
	  ,b.유지고17
	  ,b.모집고18
	  ,b.유지고18
	  ,b.모집고19
	  ,b.유지고19
	  ,b.모집고20
	  ,b.유지고20
	  ,b.모집고21
	  ,b.유지고21
	  ,b.모집고22
	  ,b.유지고22
	  ,b.모집고23
	  ,b.유지고23
	  ,b.모집고24
	  ,b.유지고24
	  ,b.모집고25
	  ,b.유지고25
	  ,b.모집고26
	  ,b.유지고26
	  ,b.모집고27
	  ,b.유지고27
	  ,b.모집고28
	  ,b.유지고28
	  ,b.모집고29
	  ,b.유지고29
	  ,b.모집고30
	  ,b.유지고30
	  ,b.모집고31
	  ,b.유지고31
	  ,b.모집고32
	  ,b.유지고32
	  ,b.모집고33
	  ,b.유지고33
	  ,b.모집고34
	  ,b.유지고34
	  ,b.모집고35
	  ,b.유지고35
	  ,b.모집고36
	  ,b.유지고36
	  ,a.순서3
	   into #유지율_기본자료
	  from #유지율 a
	    inner join #tmp_유지율인별 b on a.사원코드 = b.사원코드 
		-- (6695개 행이 영향을 받음)
 
   

	  CREATE NONCLUSTERED INDEX idx_#유지율_001 on #유지율_기본자료(직상점포코드);

	-- select * from #유지율 

	-- 유지 항목이 존재하지 않는 데이터는 삭제
	/*
	DELETE	A
	FROM	#유지율 AS A
	LEFT OUTER JOIN
			#보험사별_유지율 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	ISNULL(B.사원코드, '') = ''
	*/
	 
   --  truncate table #유지율_결과
	-- 3. 회사전체 집계 (점포코드 검색 값만 무시한 전체 집계임..)
	insert into #유지율_결과
	SELECT	'' AS 사업단, '' AS 본부, '' AS 지점, '' 센터, '' 팀, '회사전체' AS 사업단명, '' as 본부명, '' AS 지점명, '' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명,  '전체합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)	
	,1 AS 순서3, 0 AS 순서4 
	FROM	#유지율_기본자료

	 


	-- select * from #유지율_결과
	
	
	-- 4. 사업단별 집계  ------------------------------------------------------------------
	insert into #유지율_결과
	SELECT 
			a.사업단, '' AS 본부, '' AS 지점, '' 센터, '' 팀,  a.사업단명, '' as 본부명, '' AS 지점명, '' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명,  '사업단합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 1 AS 순서4
	--INTO	#사업단  -- drop table #사업단
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	group by a.사업단, a.사업단명

	-- select * from #사업단 
	update A
	  set 순서3 = B.순서3
	from  #유지율_결과 A
	INNER JOIN
			#점포 AS B
	ON		A.사업단 = B.점포코드 and 순서4=1
	 
	  
		  
		  	  
	-- 사업단 순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#사업단 AS A
	INNER JOIN
			#점포 AS B
	ON		A.사업단 = B.점포코드
	*/
	--- 사업단 집계 종료 ---------------------------------------------------------------------------------------------------------------

	
	-- 5. 본부별 집계  ------------------------------------------------------------------
	insert into #유지율_결과
	SELECT 
			a.사업단, a.본부, '' AS 지점, '' 센터, '' 팀, a.사업단명, a.본부명, '' AS 지점명, '' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명, '본부합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			 ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)	 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 2 AS 순서4
	--INTO	#본부  -- drop table #본부
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.본부,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 

	update A
	  set 순서3 = B.순서3
	from  #유지율_결과 A
	INNER JOIN	#점포 AS B ON A.본부 = B.점포코드 and A.순서4=2
	 
		 

	-- select * from #본부 
	 	  
	--  순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#본부  AS A
	INNER JOIN
			#점포 AS B
	ON		A.본부 = B.점포코드*/
	--- 본부 집계 종료 ---------------------------------------------------------------------------------------------------------------



	-- 6. 지점별 집계  ------------------------------------------------------------------
	insert into #유지율_결과
	SELECT 
			a.사업단, a.본부, a.지점,'' 센터, '' 팀, a.사업단명, a.본부명, a.지점명,'' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명, '지점합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			 ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 3 AS 순서4
	--INTO	#지점  -- drop table #지점
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.지점,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명

	update A
	  set 순서3 = B.순서3
	from  #유지율_결과 A
	INNER JOIN	#점포 AS B ON A.지점 = B.점포코드 and A.순서4=3
	 

	-- 6-1. 센터별 집계  ------------------------------------------------------------------
	insert into #유지율_결과
	SELECT 
			a.사업단, a.본부, a.지점,a.센터, '' 팀, a.사업단명, a.본부명, a.지점명, a.센터명, '' 팀명, '' AS 사원코드, '' AS 사원명, '센터합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			 ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 4 AS 순서4
	--INTO	#지점  -- drop table #지점
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.센터,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명, a.센터, a.센터명

	update A
	  set 순서3 = B.순서3
	from  #유지율_결과 A
	INNER JOIN	#점포 AS B ON A.센터 = B.점포코드 and A.순서4 = 4
	 
	-- 6-2. 팀별 집계  ------------------------------------------------------------------
	insert into #유지율_결과
	SELECT 
			a.사업단, a.본부, a.지점,a.센터, a.팀, a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명, '' AS 사원코드, '' AS 사원명, '팀합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			 ,sum(모집고02)
	  ,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고03)
	  ,유지율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(유지고03) = 0 THEN 0 ELSE ROUND(((sum(유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고04)
	  ,유지율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고05)
	  ,유지율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(유지고05) = 0 THEN 0 ELSE ROUND(((sum(유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고06)
	  ,유지율06 =	(CASE WHEN sum(모집고06) = 0 OR sum(유지고06) = 0 THEN 0 ELSE ROUND(((sum(유지고06) / 1000) / (sum(모집고06) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고07)
	  ,유지율07 =	(CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고08)
	  ,유지율08 =	(CASE WHEN sum(모집고08) = 0 OR sum(유지고08) = 0 THEN 0 ELSE ROUND(((sum(유지고08) / 1000) / (sum(모집고08) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고09)
	  ,유지율09 =	(CASE WHEN sum(모집고09) = 0 OR sum(유지고09) = 0 THEN 0 ELSE ROUND(((sum(유지고09) / 1000) / (sum(모집고09) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고10)
	  ,유지율10 =	(CASE WHEN sum(모집고10) = 0 OR sum(유지고10) = 0 THEN 0 ELSE ROUND(((sum(유지고10) / 1000) / (sum(모집고10) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고11)
	  ,유지율11 =	(CASE WHEN sum(모집고11) = 0 OR sum(유지고11) = 0 THEN 0 ELSE ROUND(((sum(유지고11) / 1000) / (sum(모집고11) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고12)
	  ,유지율12 =	(CASE WHEN sum(모집고12) = 0 OR sum(유지고12) = 0 THEN 0 ELSE ROUND(((sum(유지고12) / 1000) / (sum(모집고12) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고13)
	  ,유지율13 =	(CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고14)
	  ,유지율14 =	(CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고15)
	  ,유지율15 =	(CASE WHEN sum(모집고15) = 0 OR sum(유지고15) = 0 THEN 0 ELSE ROUND(((sum(유지고15) / 1000) / (sum(모집고15) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고16)
	  ,유지율16 =	(CASE WHEN sum(모집고16) = 0 OR sum(유지고16) = 0 THEN 0 ELSE ROUND(((sum(유지고16) / 1000) / (sum(모집고16) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고17)
	  ,유지율17 =	(CASE WHEN sum(모집고17) = 0 OR sum(유지고17) = 0 THEN 0 ELSE ROUND(((sum(유지고17) / 1000) / (sum(모집고17) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고18)
	  ,유지율18 =	(CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고19)
	  ,유지율19 =	(CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고20)
	  ,유지율20 =	(CASE WHEN sum(모집고20) = 0 OR sum(유지고20) = 0 THEN 0 ELSE ROUND(((sum(유지고20) / 1000) / (sum(모집고20) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고21)
	  ,유지율21 =	(CASE WHEN sum(모집고21) = 0 OR sum(유지고21) = 0 THEN 0 ELSE ROUND(((sum(유지고21) / 1000) / (sum(모집고21) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고22)
	  ,유지율22 =	(CASE WHEN sum(모집고22) = 0 OR sum(유지고22) = 0 THEN 0 ELSE ROUND(((sum(유지고22) / 1000) / (sum(모집고22) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고23)
	  ,유지율23 =	(CASE WHEN sum(모집고23) = 0 OR sum(유지고23) = 0 THEN 0 ELSE ROUND(((sum(유지고23) / 1000) / (sum(모집고23) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고24)
	  ,유지율24 =	(CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고25)
	  ,유지율25 =	(CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고26)
	  ,유지율26 =	(CASE WHEN sum(모집고26) = 0 OR sum(유지고26) = 0 THEN 0 ELSE ROUND(((sum(유지고26) / 1000) / (sum(모집고26) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고27)
	  ,유지율27 =	(CASE WHEN sum(모집고27) = 0 OR sum(유지고27) = 0 THEN 0 ELSE ROUND(((sum(유지고27) / 1000) / (sum(모집고27) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고28)
	  ,유지율28 =	(CASE WHEN sum(모집고28) = 0 OR sum(유지고28) = 0 THEN 0 ELSE ROUND(((sum(유지고28) / 1000) / (sum(모집고28) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고29)
	  ,유지율29 =	(CASE WHEN sum(모집고29) = 0 OR sum(유지고29) = 0 THEN 0 ELSE ROUND(((sum(유지고29) / 1000) / (sum(모집고29) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고30)
	  ,유지율30 =	(CASE WHEN sum(모집고30) = 0 OR sum(유지고30) = 0 THEN 0 ELSE ROUND(((sum(유지고30) / 1000) / (sum(모집고30) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고31)
	  ,유지율31 =	(CASE WHEN sum(모집고31) = 0 OR sum(유지고31) = 0 THEN 0 ELSE ROUND(((sum(유지고31) / 1000) / (sum(모집고31) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고32)
	  ,유지율32 =	(CASE WHEN sum(모집고32) = 0 OR sum(유지고32) = 0 THEN 0 ELSE ROUND(((sum(유지고32) / 1000) / (sum(모집고32) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고33)
	  ,유지율33 =	(CASE WHEN sum(모집고33) = 0 OR sum(유지고33) = 0 THEN 0 ELSE ROUND(((sum(유지고33) / 1000) / (sum(모집고33) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고34)
	  ,유지율34 =	(CASE WHEN sum(모집고34) = 0 OR sum(유지고34) = 0 THEN 0 ELSE ROUND(((sum(유지고34) / 1000) / (sum(모집고34) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고35)
	  ,유지율35 =	(CASE WHEN sum(모집고35) = 0 OR sum(유지고35) = 0 THEN 0 ELSE ROUND(((sum(유지고35) / 1000) / (sum(모집고35) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고36)
	  ,유지율36 =	(CASE WHEN sum(모집고36) = 0 OR sum(유지고36) = 0 THEN 0 ELSE ROUND(((sum(유지고36) / 1000) / (sum(모집고36) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 5 AS 순서4
	--INTO	#지점  -- drop table #지점
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.팀,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명, a.센터, a.센터명, a.팀, a.팀명 

	update A
	  set 순서3 = B.순서3
	from  #유지율_결과 A
	INNER JOIN	#점포 AS B ON A.팀 = B.점포코드 and A.순서4=5
	 

	-- select * from #지점
	 	  
	--  순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#지점  AS A
	INNER JOIN
			#점포 AS B
	ON		A.지점 = B.점포코드*/
	--- 지점 집계 종료 ---------------------------------------------------------------------------------------------------------------
	 
 -- CREATE NONCLUSTERED INDEX  idx_tmp_##유지율_전체_001  ON  #유지율_전체 (순서3) 
	
	--select * from #유지율 
	--select * from #유지율_기본자료

  -- 설계사 인별
  	--insert into #유지율_결과
	SELECT	사업단, 본부, 지점,센터, 팀, 사업단명, 본부명, 지점명, 센터명, 팀명, 사원코드, 사원명, 직책명 ,입사일자, 퇴사일자, 직상점포코드
	  , 모집고02 
	  ,유지율02 =	(CASE WHEN  모집고02  = 0 OR 유지고02 = 0 THEN 0 ELSE ROUND((( 유지고02  / 1000) / ( 모집고02  / 1000)) * 100, 1, 1) END)	
	  ,모집고03
	  ,유지율03 =	(CASE WHEN 모집고03 = 0 OR (유지고03) = 0 THEN 0 ELSE ROUND((((유지고03) / 1000) / ((모집고03) / 1000)) * 100, 1, 1) END)	
	  ,모집고04
	  ,유지율04 =	(CASE WHEN 모집고04 = 0 OR (유지고04) = 0 THEN 0 ELSE ROUND((((유지고04) / 1000) / ((모집고04) / 1000)) * 100, 1, 1) END)	
	  ,모집고05
	  ,유지율05 =	(CASE WHEN 모집고05 = 0 OR (유지고05) = 0 THEN 0 ELSE ROUND((((유지고05) / 1000) / ((모집고05) / 1000)) * 100, 1, 1) END)	
	  ,모집고06
	  ,유지율06 =	(CASE WHEN 모집고06 = 0 OR (유지고06) = 0 THEN 0 ELSE ROUND((((유지고06) / 1000) / ((모집고06) / 1000)) * 100, 1, 1) END)	
	  ,모집고07
	  ,유지율07 =	(CASE WHEN 모집고07 = 0 OR (유지고07) = 0 THEN 0 ELSE ROUND((((유지고07) / 1000) / ((모집고07) / 1000)) * 100, 1, 1) END)	
	  ,모집고08
	  ,유지율08 =	(CASE WHEN 모집고08 = 0 OR (유지고08) = 0 THEN 0 ELSE ROUND((((유지고08) / 1000) / ((모집고08) / 1000)) * 100, 1, 1) END)	
	  ,모집고09
	  ,유지율09=	(CASE WHEN 모집고09 = 0 OR (유지고09) = 0 THEN 0 ELSE ROUND((((유지고09) / 1000) / ((모집고09) / 1000)) * 100, 1, 1) END)	
	  ,모집고10
	  ,유지율10=	(CASE WHEN 모집고10 = 0 OR (유지고10) = 0 THEN 0 ELSE ROUND((((유지고10) / 1000) / ((모집고10) / 1000)) * 100, 1, 1) END)	
	  ,모집고11
	  ,유지율11=	(CASE WHEN 모집고11 = 0 OR (유지고11) = 0 THEN 0 ELSE ROUND((((유지고11) / 1000) / ((모집고11) / 1000)) * 100, 1, 1) END)	
	  ,모집고12
	  ,유지율12=	(CASE WHEN 모집고12 = 0 OR (유지고12) = 0 THEN 0 ELSE ROUND((((유지고12) / 1000) / ((모집고12) / 1000)) * 100, 1, 1) END)	
	  ,모집고13
	  ,유지율13=	(CASE WHEN 모집고13 = 0 OR (유지고13) = 0 THEN 0 ELSE ROUND((((유지고13) / 1000) / ((모집고13) / 1000)) * 100, 1, 1) END)	
	  ,모집고14
	  ,유지율14=	(CASE WHEN 모집고14 = 0 OR (유지고14) = 0 THEN 0 ELSE ROUND((((유지고14) / 1000) / ((모집고14) / 1000)) * 100, 1, 1) END)	
	  ,모집고15
	  ,유지율15=	(CASE WHEN 모집고15 = 0 OR (유지고15) = 0 THEN 0 ELSE ROUND((((유지고15) / 1000) / ((모집고15) / 1000)) * 100, 1, 1) END)	
	  ,모집고16
	  ,유지율16=	(CASE WHEN 모집고16 = 0 OR (유지고16) = 0 THEN 0 ELSE ROUND((((유지고16) / 1000) / ((모집고16) / 1000)) * 100, 1, 1) END)	
	  ,모집고17
	  ,유지율17=	(CASE WHEN 모집고17 = 0 OR (유지고17) = 0 THEN 0 ELSE ROUND((((유지고17) / 1000) / ((모집고17) / 1000)) * 100, 1, 1) END)	
	  ,모집고18
	  ,유지율18=	(CASE WHEN 모집고18 = 0 OR (유지고18) = 0 THEN 0 ELSE ROUND((((유지고18) / 1000) / ((모집고18) / 1000)) * 100, 1, 1) END)	
	  ,모집고19
	  ,유지율19=	(CASE WHEN 모집고19 = 0 OR (유지고19) = 0 THEN 0 ELSE ROUND((((유지고19) / 1000) / ((모집고19) / 1000)) * 100, 1, 1) END)	
	  ,모집고20
	  ,유지율20=	(CASE WHEN 모집고20 = 0 OR (유지고20) = 0 THEN 0 ELSE ROUND((((유지고20) / 1000) / ((모집고20) / 1000)) * 100, 1, 1) END)	
	  ,모집고21
	  ,유지율21=	(CASE WHEN 모집고21 = 0 OR (유지고21) = 0 THEN 0 ELSE ROUND((((유지고21) / 1000) / ((모집고21) / 1000)) * 100, 1, 1) END)	
	  ,모집고22
	  ,유지율22=	(CASE WHEN 모집고22 = 0 OR (유지고22) = 0 THEN 0 ELSE ROUND((((유지고22) / 1000) / ((모집고22) / 1000)) * 100, 1, 1) END)	
	  ,모집고23
	  ,유지율23=	(CASE WHEN 모집고23 = 0 OR (유지고23) = 0 THEN 0 ELSE ROUND((((유지고23) / 1000) / ((모집고23) / 1000)) * 100, 1, 1) END)	
	  ,모집고24
	  ,유지율24=	(CASE WHEN 모집고24 = 0 OR (유지고24) = 0 THEN 0 ELSE ROUND((((유지고24) / 1000) / ((모집고24) / 1000)) * 100, 1, 1) END)	
	  ,모집고25
	  ,유지율25=	(CASE WHEN 모집고25 = 0 OR (유지고25) = 0 THEN 0 ELSE ROUND((((유지고25) / 1000) / ((모집고25) / 1000)) * 100, 1, 1) END)	
	  ,모집고26
	  ,유지율26=	(CASE WHEN 모집고26 = 0 OR (유지고26) = 0 THEN 0 ELSE ROUND((((유지고26) / 1000) / ((모집고26) / 1000)) * 100, 1, 1) END)	
	  ,모집고27
	  ,유지율27=	(CASE WHEN 모집고27 = 0 OR (유지고27) = 0 THEN 0 ELSE ROUND((((유지고27) / 1000) / ((모집고27) / 1000)) * 100, 1, 1) END)	
	  ,모집고28
	  ,유지율28=	(CASE WHEN 모집고28 = 0 OR (유지고28) = 0 THEN 0 ELSE ROUND((((유지고28) / 1000) / ((모집고28) / 1000)) * 100, 1, 1) END)	
	  ,모집고29
	  ,유지율29=	(CASE WHEN 모집고29 = 0 OR (유지고29) = 0 THEN 0 ELSE ROUND((((유지고29) / 1000) / ((모집고29) / 1000)) * 100, 1, 1) END)	
	  ,모집고30
	  ,유지율30=	(CASE WHEN 모집고30 = 0 OR (유지고30) = 0 THEN 0 ELSE ROUND((((유지고30) / 1000) / ((모집고30) / 1000)) * 100, 1, 1) END)	
	  ,모집고31
	  ,유지율31=	(CASE WHEN 모집고31 = 0 OR (유지고31) = 0 THEN 0 ELSE ROUND((((유지고31) / 1000) / ((모집고31) / 1000)) * 100, 1, 1) END)	
	  ,모집고32
	  ,유지율32=	(CASE WHEN 모집고32 = 0 OR (유지고32) = 0 THEN 0 ELSE ROUND((((유지고32) / 1000) / ((모집고32) / 1000)) * 100, 1, 1) END)	
	  ,모집고33
	  ,유지율33=	(CASE WHEN 모집고33 = 0 OR (유지고33) = 0 THEN 0 ELSE ROUND((((유지고33) / 1000) / ((모집고33) / 1000)) * 100, 1, 1) END)	
	  ,모집고34
	  ,유지율34=	(CASE WHEN 모집고34 = 0 OR (유지고34) = 0 THEN 0 ELSE ROUND((((유지고34) / 1000) / ((모집고34) / 1000)) * 100, 1, 1) END)	
	  ,모집고35
	  ,유지율35=	(CASE WHEN 모집고35 = 0 OR (유지고35) = 0 THEN 0 ELSE ROUND((((유지고35) / 1000) / ((모집고35) / 1000)) * 100, 1, 1) END)	
	  ,모집고36
	  ,유지율36 =	(CASE WHEN 모집고36 = 0 OR (유지고36) = 0 THEN 0 ELSE ROUND((((유지고36) / 1000) / ((모집고36) / 1000)) * 100, 1, 1) END)	
	  ,  순서3, 1000 AS 순서4 
    into #유지율_기본자료_사원별
	FROM #유지율_기본자료

	--select * FROM	#유지율_기본자료_사원별


	-- 결과출력  
	SELECT	@산출년월 as 산출년월, @보험사코드 as 보험사코드,*, '0' sup_사업단, '0' sup_본부, '0' sup_지점,'0' sup_센터, '0' sup_팀
	FROM	(
				SELECT	*
				FROM	#유지율_결과 
				UNION ALL
				SELECT	a.*
				FROM	#유지율_기본자료_사원별 a
				  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
				  where a.사원코드 like  @사원코드 +'%'
			) AS A
	WHERE	순서3 <> 0
	ORDER BY 순서3, 순서4
 
	--DROP TABLE #사원마스터;
	--DROP TABLE #회사;
	--DROP TABLE #본부;
	--DROP TABLE #지점;
	--DROP TABLE #사업단;
	--DROP TABLE #유지율;
	--drop table #유지율_전체;

	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
