

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-25>
-- Description:	<Description,,>
-- SELECT * from 사원_의무교육관리_마스터 where 직상점포코드 = '0000000001'
-- select * from 사원마스터v where 사원코드 = '000106'
-- delete from 사원_의무교육관리_마스터
-- insert into 사원_의무교육관리_마스터(신청년도, 신청분기,교육구분, 지점코드) values ('2019', '1' ,'01', '0000000340')
-- update 사원_의무교육관리_마스터 set 지점코드 = '0000000340'
-- P_CompulsoryEducationMag_사원_의무교육관리_마스터조회 '2019','2','01','0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_CompulsoryEducationMag_사원_의무교육관리_마스터조회]
@기준년도		varchar(4)='',
@시기구분       varchar(1)='',
@교육구분		varchar(2)='',
@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @기준일자		VARCHAR(8)

	IF (@교육구분 = '01') 
		BEGIN     --- MITC 1과정 

			SET @기준일자 = CASE @시기구분	WHEN '1' THEN @기준년도+'0401'
											WHEN '2' THEN @기준년도+'0701'
											WHEN '3' THEN @기준년도+'1001'
											WHEN '4' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@기준년도),112)
							END	

			SELECT	ISNULL(A.신청년도, @기준년도)	AS 신청년도
			,		ISNULL(A.신청분기, @시기구분)	AS 신청분기
			,		ISNULL(A.교육구분,@교육구분)	AS 교육구분
			,		M.본부명
			,		M.지점명
			,		M.지점 AS 지점코드
			,		COUNT(*)						AS 입과대상인원
			,		ISNULL(A.최종승인, 'N')			AS 최종승인
			,		A.승인사원코드
			,		M2.사원명 AS 승인사원명
			,		A.승인일자
			,		COUNT(
							CASE WHEN C.수료여부 = 'Y' THEN 1 END
			) AS 수료인원


			FROM 사원마스터V M
			INNER JOIN	(
							SELECT 사원코드, DBO.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
							FROM 사원마스터(NOLOCK)
			) B ON M.사원코드 = B.사원코드
			LEFT OUTER JOIN 사원_의무교육관리_마스터 A ON M.지점 = A.지점코드
			LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
			LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = A.승인사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) D ON D.점포코드 = M.직상점포코드

			WHERE M.재직구분 ='001'   -- 위촉자.
			AND ISNULL(M.위촉일자,'') <> ''
			AND M.본부 <> '0000000180'  -- 본사직원 제외...
			AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
			AND B.시점_위촉차월 BETWEEN 2 AND 6
			AND ISNULL(A.신청분기, @시기구분) = @시기구분

			GROUP BY	A.신청년도
			,			A.신청분기
			,			A.교육구분
			,			M.본부명
			,			M.지점명
			,			A.최종승인
			,			A.승인사원코드
			,			M2.사원명
			,			A.승인일자
			,			A.수료인원
			,			M.지점

		END

	IF (@교육구분 = '02') 
		BEGIN
			SET @기준일자 = CASE @시기구분	WHEN '1' THEN @기준년도+'0701' 
											WHEN '2' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@기준년도),112)
							END	

			SELECT	@기준년도	AS 신청년도
			,		@시기구분	AS 신청분기
			,		@교육구분	AS 교육구분
			,		M.본부명
			,		M.지점명
			,		M.지점 AS 지점코드
			,		COUNT(*)						AS 입과대상인원
			,		ISNULL(A.최종승인, 'N')			AS 최종승인
			,		A.승인사원코드
			,		M2.사원명 AS 승인사원명
			,		A.승인일자
			,		COUNT(
							CASE WHEN C.교육구분 = '02' AND C.수료여부 = 'Y' THEN 1 END
			) AS 수료인원

			FROM 사원마스터V M
			INNER JOIN	(
							SELECT 사원코드, DBO.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
							FROM 사원마스터(NOLOCK)
			) B ON M.사원코드 = B.사원코드
			LEFT OUTER JOIN 사원_의무교육관리_마스터 A ON M.지점 = A.지점코드
			LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
			LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = A.승인사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) D ON D.점포코드 = M.직상점포코드

			WHERE M.재직구분 ='001'   -- 위촉자.
			AND ISNULL(M.위촉일자,'') <> ''
			AND M.본부 <> '0000000180'  -- 본사직원 제외...
			AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
			AND B.시점_위촉차월 BETWEEN 7 AND 12

			AND EXISTS (
					SELECT 1 FROM 사원_의무교육관리 AA
					WHERE AA.대상사원코드 = M.사원코드
					AND AA.교육구분 = '01'
					AND AA.수료여부 = 'Y'
			)
			AND (
				CASE	WHEN EXISTS (
							SELECT 1 FROM 사원_의무교육관리 AA
							WHERE AA.대상사원코드 = M.사원코드
							AND AA.교육구분 = '02'
						)
						THEN C.교육구분
						ELSE @교육구분
						END
			) = @교육구분
			GROUP BY	A.신청년도
			,			A.신청분기
			,			A.교육구분
			,			M.본부명
			,			M.지점명
			,			A.최종승인
			,			A.승인사원코드
			,			M2.사원명
			,			A.승인일자
			,			M.지점
		END

	IF (@교육구분 = '03')
		BEGIN
			SET @기준일자 = CASE @시기구분	WHEN '1' THEN @기준년도+'0701' 
											WHEN '2' THEN CONVERT(VARCHAR(8),DATEADD(YEAR,1,@기준년도),112)
							END

			SELECT	@기준년도	AS 신청년도
			,		@시기구분	AS 신청분기
			,		@교육구분	AS 교육구분
			,		M.본부명
			,		M.지점명
			,		M.지점 AS 지점코드
			,		COUNT(*)						AS 입과대상인원
			,		ISNULL(A.최종승인, 'N')			AS 최종승인
			,		A.승인사원코드
			,		M2.사원명 AS 승인사원명
			,		A.승인일자
			,		COUNT(
							CASE WHEN C.교육구분 = '03' AND C.수료여부 = 'Y' THEN 1 END
			) AS 수료인원

			FROM 사원마스터V M
			INNER JOIN	(
							SELECT 사원코드,DBO.UFN_GET_직책차월수(사원코드, '00023', @기준일자) 직책위임차월     
							FROM 사원마스터(NOLOCK)
			) B ON M.사원코드 = B.사원코드
			LEFT OUTER JOIN 사원_의무교육관리_마스터 A ON M.지점 = A.지점코드
			LEFT OUTER JOIN 사원_의무교육관리 C ON M.사원코드 = C.대상사원코드
			LEFT OUTER JOIN 사원마스터V M2 ON M2.사원코드 = A.승인사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) D ON D.점포코드 = M.직상점포코드

			WHERE M.재직구분 ='001'   -- 위촉자.
			AND ISNULL(M.위촉일자,'') <> ''
			AND M.본부 <> '0000000180'  -- 본사직원 제외...
			AND M.직책코드_NEW = '00025'  -- 직책,  MENTEE : 00025
			and b.직책위임차월 >= 1
			AND EXISTS (
					SELECT 1 FROM 사원_의무교육관리 AA
					WHERE AA.대상사원코드 = M.사원코드
					AND AA.교육구분 = '02'
					AND AA.수료여부 = 'Y'
			)
			AND C.교육구분 = (
					CASE	WHEN EXISTS (
								SELECT 1 FROM 사원_의무교육관리 AA
								WHERE AA.대상사원코드 = M.사원코드
								AND AA.교육구분 = '03'
							)
							THEN @교육구분
							ELSE '02'
							END
			)
			GROUP BY	A.신청년도
			,			A.신청분기
			,			A.교육구분
			,			M.본부명
			,			M.지점명
			,			A.최종승인
			,			A.승인사원코드
			,			M2.사원명
			,			A.승인일자
			,			M.지점
	END 

--	create table #tmp_1(
--	 대상년도   varchar(4),
--	 시기구분   varchar(1),
--	 교육구분   varchar(2),
--	 지점       varchar(10),
--	 입과대상인원 int default 0,
--	 수료인원 int default 0
--	)  
 
 --delete from 사원_의무교육관리 
 --delete from 사원_의무교육관리_마스터 

--if (@교육구분 = '01') begin     --- MITC 1과정 
--		-- 대상자 추출
--		insert into #tmp_1
--		select @기준년도 대상년도, @시기구분 시기구분, a.교육구분, hu.지점, 
--			   --sum(case when isnull(a.수료여부,'N') = 'N' then 1 else 0 end) 입과대상인원, 
--			   count(*) 입과대상인원, 
--			   sum(case when a.수료여부 ='Y' then 1 else 0 end) 수료인원 
--		 -- into #tmp_1
--		  from 사원_의무교육관리 a
--		  inner join 사원마스터v hu on a.대상사원코드 = hu.사원코드 
--		  --inner join F_ORG_TopDown('0000000001') g on hu.직상점포코드 = g.점포코드 
--		 where a.대상년도 = @기준년도  -- and  수료여부 = 'N'
--		  and a.대상분기 LIKE  @시기구분 + '%'
--		  and a.교육구분 like  @교육구분 + '%'
--		 group by a.교육구분, hu.지점
--
--		 -- 없는 것 넣어주기
--		  insert into 사원_의무교육관리_마스터(신청년도, 신청분기, 교육구분, 지점코드)
--		 select a.대상년도,a.시기구분, a.교육구분, a.지점
--		   from #tmp_1 a
--		  left outer join 사원_의무교육관리_마스터 b on a.대상년도 = b.신청년도 and a.시기구분 =b.신청분기   and a.교육구분 = b.교육구분 and a.지점 = b.지점코드 
--		  where b.신청년도 is null
--   
--		  -- 기존생성된 자료중, 없는건 삭제할것
--		  -- select b.교육년월, b.교육구분, b.지점코드
--		   delete b  -- select *
--		   from 사원_의무교육관리_마스터  b
--		  left outer join #tmp_1 a on a.대상년도 = b.신청년도 and a.교육구분 = b.교육구분  and a.지점 = b.지점코드 
--		  where b.신청년도 =   @기준년도
--			and b.신청분기 LIKE  @시기구분 + '%'
--			and a.대상년도 is null
--			and b.최종승인 <> 'Y'
--
--		   -- 기자료 있으면
--		  update b
--			 set 입과대상인원 = a.입과대상인원, 수료인원 = a.수료인원
--		   from #tmp_1 a
--		  inner join 사원_의무교육관리_마스터 b on a.대상년도 = b.신청년도 and a.교육구분 = b.교육구분 and a.지점 = b.지점코드 
-- 
--		  delete 사원_의무교육관리_마스터 where 신청년도 = @기준년도 and 신청분기 LIKE @시기구분 + '%' and 교육구분 like @교육구분 + '%'  and 입과대상인원 = 0
--
-- -- end   ---  end of   if (@교육구분 = '01')
--
--	SELECT	신청년도 
--	,		신청분기
--	,		B.본부명
--	,		지점코드
--	,		B.지점명
--	,		교육구분
--	,		입과대상인원
--	,		수료인원
--	,		최종승인
--	,		A.승인사원코드
--	,		M.사원명 AS 승인사원명
--	,		A.승인일자
--
--	FROM 사원_의무교육관리_마스터 A 
--	--INNER JOIN 점포마스터V JM ON A.지점코드 = JM.지점
--	
--	left outer JOIN 사원마스터V M ON A.승인사원코드 = M.사원코드
--	INNER JOIN F_ORG_TopDown(@점포코드) B ON A.지점코드 = B.점포코드
--	where A.신청년도 = @기준년도 and A.신청분기 like @시기구분 + '%' and A.교육구분 like @교육구분 + '%'
--	order by B.순서3

	

	 
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
