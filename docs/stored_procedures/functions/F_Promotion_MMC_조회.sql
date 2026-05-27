-- Type: SQL_TABLE_VALUED_FUNCTION




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-02
-- Description: MMC 메인조회
-- 참고사항 : 퇴직인 인원은 제외하기로 함.(MMC 가이드 기준 적용)
-- exec P_Promotion_MMC_조회 '0000000001','2017','',''
-- exec P_Promotion_MMC_조회 '0000000001','201904','',''
-- ==================================================



CREATE function [dbo].[F_Promotion_MMC_조회]
(
 @점포코드			AS VARCHAR(10)
,@업적년월			AS VARCHAR(6)		--기준년도 2018년 의미 : 평가기간(2017.12.01~2018.11.30) 중 FP,MP,CM로 위촉 중인자의 성적 추출하기 위해 필요. 
,@사원코드			AS VARCHAR(10) = ''
,@사원명			AS VARCHAR(40) = ''
)
RETURNS @TBL TABLE

(
  업적년월           varchar(6),
  기준년도           varchar(4),
  본부               varchar(10),
  본부명             varchar(50),
  지점               varchar(10),
  지점명             varchar(50),
  사원코드           varchar(10),
  사원명             varchar(50),
  위촉일자           varchar(10),
  직책               varchar(20),
  Point              numeric(18,0) default 0,
  MMC_Point          numeric(18,0) default 0,
  통산유지율         numeric(5,1) default 0,
  영업개시월시작     varchar(10),
  영업개시월종료     varchar(10),
  Grade              varchar(30),
  남은점수_MMC       numeric(18,0) default 0,
  남은점수_DMMC      numeric(18,0) default 0,
  남은점수_COT       numeric(18,0) default 0,
  남은점수_TOT       numeric(18,0) default 0,
  남은점수_235MDRT   numeric(18,0) default 0
   
)
AS



BEGIN
	
	--SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	



	DECLARE @최종현재년월	VARCHAR(6) = '',
			@업적년월시작	VARCHAR(6) = '',
			@기준년도		VARCHAR(4) = ''

			--평가기간 시작날짜(=전년도 12월)
			SELECT 
				@업적년월시작 = CASE 
									WHEN RIGHT(@업적년월,2) = '12' --2018.12 -> 12월이면 평가기간이 작년 12월부터 이므로 업적년월 그대로 사용
									THEN @업적년월 
									ELSE convert(varchar(4),dateadd(y,-1,LEFT(@업적년월,4)),112) + '12'	-- 12월이 아니면 작년 12월로 사용
								END
			
			--기준년도
			SELECT
				@기준년도 = CASE
								WHEN RIGHT(@업적년월,2) = '12'
								THEN convert(varchar(4),dateadd(yy,1,LEFT(@업적년월,4)),112)
								ELSE LEFT(@업적년월,4)
				END
			
			--누적 될 업적년월(From(x), to(o) == @최종현재년월)
			SELECT @최종현재년월 = MAX(업적년월)
			FROM Promotion_MMC_Racing 
			WHERE 업적년월 = @업적년월






			insert into @TBL

			SELECT 
				@최종현재년월 as 업적년월	, 기준년도			, 본부				, 본부명			
				, 지점						, 지점명			, 사원코드			, 사원명			
				, 위촉일자					, 직책				, Point				, MMC_Point			
				, 통산유지율				, 영업개시월시작	, 영업개시월종료
				, CASE 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') ELSE ''
				  END AS Grade
				--STR_RELATION1 은 각 M,MD,C,T 의 문자관계로서 배율을 의미한다. MMC_Point 기준으로, M:1배, MD:2배, C:3배,T:6배,235M:1배
				--계산법 : 남은점수  =  Point - MMC Point * 배율
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_MMC	
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_DMMC
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_COT		
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_TOT	
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = '235M')) > 0	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = '235M'))--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_235MDRT	
			FROM
			(
				SELECT
					기준년도			, HU.본부			, HU.본부명				, HU.지점					
					, HU.지점명			, M.사원코드		, HU.사원명				, HU.위촉일자				
					, HU.직책			, SUM(Point) Point	, MAX(T.통산유지율) AS 통산유지율
				FROM Promotion_MMC_Racing M
				INNER JOIN 사원마스터v HU				on M.사원코드		= hu.사원코드 
				INNER JOIN F_ORG_TopDown(@점포코드) ORG on hu.직상점포코드	= org.점포코드		--조직별
				LEFT OUTER JOIN (SELECT 사원코드,통산유지율_월마감 as 통산유지율 
							FROM Promotion_MMC_Racing 
							WHERE 기준년도 = @기준년도 AND 업적년월 = @최종현재년월 ) T ON M.사원코드 = T.사원코드
				WHERE 
					M.업적년월 between @업적년월시작 and @최종현재년월--BETWEEN CONVERT(VARCHAR(6),DATEADD(MM, DATEDIFF(MM, 0, CONVERT(DATE, @조회년월시작+'01')) - 1, 0),112) AND @조회년월종료
					
				--AND	HU.재직여부 = '재직'
				and hu.사원구분 = '001'   -- 설계사
				and hu.재직구분 = '001'   -- 위촉
				AND HU.직책 IN ('FP','MP','CM')		--평가대상은 FP,MP,CM 로 위촉 중인 자
				GROUP BY 기준년도, HU.본부, HU.본부명, HU.지점, HU.지점명, M.사원코드, 사원명, 위촉일자, HU.직책
			)TMP
			LEFT OUTER JOIN Promotion_MMC_Point기준 M ON TMP.기준년도 = LEFT(M.영업개시월시작,4)	--평가기간 xxxx-1.12.01~xxxx.11.30 까지이여서 전년도 12월인 경우는 기준년도가 xxxx로 측정됨
			WHERE LEFT(위촉일자,6) BETWEEN 영업개시월시작 AND 영업개시월종료	--new fp challenge(xxxx+1년 1월 위촉자 이후) 처리
			  AND TMP.사원코드 LIKE ISNULL(@사원코드,'') + '%'
			
			UNION ALL		--New FP Challenge(xxxx+1년 1월 위촉자 이후) + MDRT Challenge(xxxx년 12월 위촉자 이전) 데이터 UNION ALL
			
			SELECT 
				@최종현재년월 as 업적년월	,기준년도			, 본부				, 본부명			, 지점			
				, 지점명					, 사원코드			, 사원명			, 위촉일자			, 직책						
				, Point						, MMC_Point			, 통산유지율		, 영업개시월시작	, 영업개시월종료
				, CASE 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM') 
						WHEN Point >= MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') 
						THEN (SELECT NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M') ELSE ''
				  END AS Grade
				--STR_RELATION1 은 각 M,MD,C,T 의 문자관계로서 배율을 의미한다. MMC_Point 기준으로, M:1배, MD:2배, C:3배,T:6배,235M:1배
				--계산법 : 남은점수  =  Point - MMC Point * 배율
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'M'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_MMC	
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'DM'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_DMMC
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'C'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_COT		
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T')) > 0		--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = 'T'))	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_TOT	
				,	CASE
						WHEN Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = '235M')) > 0	--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
						THEN 0 ELSE Point - (MMC_Point * (SELECT STR_RELATION1 FROM SY_HRCODE WHERE CL_CODE = 'IS188' AND CD_CODE = '235M'))--IS188(MMC Grade, M:MMC,MS:MMCS,DM:DMMC,C:COT,T:TOT,235M:235MDRT)
					END AS 남은점수_235MDRT	
			FROM
			(
				SELECT
					기준년도			, HU.본부			, HU.본부명							, HU.지점			
					, HU.지점명			, M.사원코드		, HU.사원명							, HU.위촉일자		
					, HU.직책			, SUM(Point) Point	, MAX(T.통산유지율) AS 통산유지율
				FROM Promotion_MMC_Racing M
				INNER JOIN 사원마스터v HU				on M.사원코드		= hu.사원코드 
				INNER JOIN F_ORG_TopDown(@점포코드) ORG on hu.직상점포코드	= org.점포코드		--조직별
				LEFT OUTER JOIN (SELECT 사원코드, 통산유지율_월마감 as 통산유지율 
							FROM Promotion_MMC_Racing 
							WHERE 기준년도 = @기준년도 AND 업적년월 = @최종현재년월 ) T ON M.사원코드 = T.사원코드
				WHERE 
					M.업적년월 between @업적년월시작 and @최종현재년월--M.업적년월 BETWEEN CONVERT(VARCHAR(6),DATEADD(MM, DATEDIFF(MM, 0, CONVERT(DATE, @조회년월시작+'01')) - 1, 0),112) AND @조회년월종료
					
				
				and hu.사원구분 = '001'   -- 설계사
				and hu.재직구분 = '001'   -- 위촉
				AND HU.직책 IN ('FP','MP','CM')		--평가대상은 FP,MP,CM 로 위촉 중인 자
				GROUP BY 기준년도, HU.본부, HU.본부명, HU.지점, HU.지점명, M.사원코드, 사원명, 위촉일자, HU.직책
			)TMP
			LEFT OUTER JOIN Promotion_MMC_Point기준 M ON TMP.기준년도 = LEFT(M.영업개시월시작,4)--평가기간 xxxx-1.12.01~xxxx.11.30 까지이여서 전년도 12월인 경우는 기준년도가 xxxx로 측정됨
			
			WHERE 
				기준년도 > LEFT(위촉일자,4)
				AND 기준년도 = 영업개시월시작 AND 기준년도 = 영업개시월종료	--MMC Point 기준 등록시 영업개시월시작,종료 등록할때 년월이 아닌 년도로 등록은 xxxx년 12월 위촉자 이전을 의미, 년월로 등록은 xxxx+1년 1월 위촉자 이후를 의미
				AND TMP.사원코드 LIKE ISNULL(@사원코드,'') + '%'

			ORDER BY Point DESC	--순위는 Point가 높은 순으로 진행.


			return;

    --MMC 메인조회 ------------------------------//끝
	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


