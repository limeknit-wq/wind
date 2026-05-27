
/*
 
  DESC : 최저업적 예고자 조회 sp
  Made by IC,Kim  2019.03.04
   

P_MinBusinessPostTarget_최저업적예고자조회 '0000000001',N'201907',N'최저업적예고자',N'',N'',N'ADMIN'

*/
CREATE proc [dbo].[P_MinBusinessPostTarget_최저업적예고자조회]

 @점포코드		VARCHAR(10)	= ''
, @기준년월     VARCHAR(6) = ''
, @업적구분		VARCHAR(20)	= '' -- A:최저업적대상자, B:최저업적예고자
, @차월			VARCHAR(2)	= ''
, @해촉유예		VARCHAR(1)	= ''
, @등록사원코드 VARCHAR(10) = ''
as

 set nocount on;

	declare @시작일자 varchar(8)  = convert(varchar(8),dateadd(m,-2,@기준년월+'01'),112)
	        ,@종료일자 varchar(8) = convert(varchar(8),dateadd(m,0,@기준년월+'01')-1,112)

	SET @차월 = CASE WHEN @차월 = '01' THEN 13 
					 WHEN @차월 = '02' THEN 14				
					 ELSE '' END			  
	
	select	사원코드, 입사일자, 위촉일자
			, dbo.UFN_GET_위촉차월수(a.사원코드, @기준년월+'01') AS 시점_위촉차월
			, CONVERT(INT,0) AS 최적업적대상건수
			, convert(int,0) 계약건수, convert(numeric(5,1),0) AS 공유계약건수
			, convert(numeric(13,1),0) AS MIP
			, convert(numeric(13,1),0) AS 공유MIP
			, convert(int,0) as 유예횟수
			, 재직상세
	into	#tmp_최저_대상자  -- drop table #tmp_최저_대상자
	 from	사원마스터v a 
	--WHERE	재직구분 in ('001','002')      -- 위촉자만.
	WHERE	재직구분 in ('001')      -- 위촉자만.
	AND		내근여부 NOT IN ('T') -- 내근제외
	and     직책 = 'FP'           -- 설계사만.(직급=>FP)
	AND		a.재직상세 <> '103' --활동중지대상자 뺴고

	    
	--  ... 공유제외 계약...
		SELECT	A.사원코드 , (AA.월납P) MIP, 1 계약건  
					       ,  case when 납입주기 = '일시납' then
						           case when 실보험료 < 2500000 then 0 else 1 end
							  else 
							       case when  AA.월납P < 25000 then 0 else 1 end 
							 end 계약대상여부 
				   into #tmp_기본계약  
					FROM	#TMP_최저_대상자 AS A 
					inner JOIN 계약마스터 AS AA 
					ON		AA.모집사원코드 = A.사원코드 
					AND		AA.계약일자 BETWEEN  @시작일자 AND @종료일자
					AND		AA.계약상태 IN ('C01')  -- 정상    
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and     AA.보험사코드 like 'ISR1%'  -- 생보만
				 	inner join 수수료공유자 G(nolock) on AA.보험사코드 = G.보험사코드 
					        and AA.증권번호 = G.증권번호 
					 and G.공유율 = 100  

    
					select  사원코드, sum(계약대상여부) 계약대상여부, sum(계약건) 계약건, sum(MIP) Mip
					 into #tmp_계약기본집계
					  from #tmp_기본계약 					 
					group by 사원코드     
					 
				    update a set 계약건수 = 계약건, MIP=b.Mip, 최적업적대상건수=b.계약대상여부 
					 from	 #TMP_최저_대상자 a
					   inner join #tmp_계약기본집계 b on a.사원코드 = b.사원코드 


	-- 공유계약건 처리  
	          SELECT	A.사원코드
							, CONVERT(NUMERIC(13,1), SUM(B.공유율 / 100)) AS 공유건
							, CONVERT(NUMERIC(13,1), SUM((C.원보험료 * (B.공유율/100)))) AS 공유MIP
					into #tmp_공유
					FROM	 #TMP_최저_대상자 AS A
					INNER JOIN
							수수료공유자 AS B
					ON		A.사원코드 = B.사원코드
					AND		B.공유율 < 100
					INNER JOIN 계약마스터 AS C
					ON		B.보험사코드 = C.보험사코드
					AND		B.증권번호 = C.증권번호 
					AND		C.계약일자 BETWEEN   @시작일자 AND @종료일자
					AND		C.계약상태 IN ('C01')  -- 정상
					--INNER JOIN --2019.04.25 김정기 추가 생보만 
					--		SY_HRCODE AS BB
					--ON		C.보험사코드 = BB.CD_CODE 
					--AND		BB.CL_CODE = 'IS01'
					--AND		BB.YN_USE = 'T' 
					--AND		BB.STR_RELATION2 = 'L' -- 생보만. 
					GROUP BY A.사원코드
            
			      update a
					    set 공유계약건수 = b.공유건, 공유MIP = b.공유MIP
				  from	 #TMP_최저_대상자 a
			     inner join  #tmp_공유 b on a.사원코드 = b.사원코드 
     

   -- 신계약입력정지, 해촉유예 
    -- 3. 활동중지대상자 제외.

   delete a  from #TMP_최저_대상자 a
     inner join (  
            select 사원코드 
			  from 사원_활동중지관리
	          where convert(varchar(8),getdate(),112) between 활동중지시작일 and 활동중지종료일 
	 ) b on a.사원코드 = b.사원코드 

  -- 4.유예횟수  

	 update a
	    set 유예횟수 = b.유예횟수
	   from #TMP_최저_대상자 a
	   inner join (  
	        select 사원코드, count(*) 유예횟수 from 사원_최저업적대상
	         where 기준년월 < @기준년월
			   and 해촉유예 = 'Y'
	         group by 사원코드 ) b on a.사원코드 = b.사원코드


  -- delete from 사원_최저업적대상 where 기준년월 = @기준년월

  -- insert into 사원_최저업적대상(기준년월, 사원코드, 업적구분, 승인상태, 위촉차월, 업적건수, MIP, 신계약입력정지, 해촉유예, 등록사원코드, 수정사원코드)
	select	'' AS 순서
			, @기준년월 AS 기준년월
			, b.본부명
			, b.지점명
			, b.권한명 as 직책
			, b.위촉일자
			, b.사원코드
			, b.사원명
			, '최저업적예고자' as 업적구분
			,  a.시점_위촉차월 as 위촉차월
			--, a.공유계약건수 as 업적건수
			--, a.MIP
			, A.공유계약건수+A.계약건수 AS 업적건수
			, A.공유MIP + A.MIP as MIP
			, C.신계약입력정지 AS 신계약입력정지
			, '' AS 해촉유예 --, @등록사원코드,@등록사원코드
			, A.유예횟수 
	INTO	#TMP_최저_대상자최종
	FROM	#TMP_최저_대상자 AS A
	INNER JOIN
			사원마스터V AS B 
	on		a.사원코드 = b.사원코드
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN
			사원마스터V_상세 AS C
	ON		A.사원코드 = C.사원코드 
	where	b.위촉일자 <> ''
	and		a.시점_위촉차월 > 2
	and     A.최적업적대상건수 = 0 and  not ((공유계약건수) >= 1 and (공유MIP) >= 25000 )


	IF @차월 = 13 --위촉차월 13개월 이하
	BEGIN
		SELECT	A.*
		FROM	#TMP_최저_대상자최종 AS A
		where	A.업적구분 = @업적구분
		AND		A.위촉차월 <= @차월
		AND		A.해촉유예 LIKE @해촉유예  + '%'
	end 
	ELSE IF @차월 = 14 --위촉차월 13개월 초과
	BEGIN
		SELECT	A.*
		FROM	#TMP_최저_대상자최종 AS A
		where	A.업적구분 = @업적구분
		AND		A.위촉차월 >= @차월
		AND		A.해촉유예 LIKE @해촉유예  + '%'
	END ELSE -- 위촉차월 전체
	BEGIN
		SELECT	A.*
		FROM	#TMP_최저_대상자최종 AS A
		where	A.업적구분 = @업적구분
		AND		A.해촉유예 LIKE @해촉유예  + '%'
	END
