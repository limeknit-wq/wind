
-- =============================================
-- Author:		유환영
-- Create date: 2019.05.03
-- Description:	상환안내문 리포트 조회

-- EXEC P_경리회계_미환수관리_상환안내문_리포트조회 'p3_01','000290','201902','201905200007'
-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_상환안내문_리포트조회] 
	 @페이지구분		VARCHAR(5) = ''
	, @사원코드			VARCHAR(10)	 = ''
	, @지급년월			VARCHAR(6)	 = ''
	, @문서번호			VARCHAR(12)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
	@사업자등록번호	VARCHAR(50) = ''
	,@법인명			VARCHAR(50) = ''
	,@대표명			VARCHAR(50) = ''
	,@소재지주소		VARCHAR(100) = ''
	,@대표전화			VARCHAR(50) = ''
	,@FAX				VARCHAR(50) = ''
	,@도메인			VARCHAR(100) = ''
	,@영문_대표명		VARCHAR(50) = ''
	,@영문_법인명		VARCHAR(50) = ''
	,@담당자번호		VARCHAR(15) = ''
	,@상환안내문담당자	VARCHAR(50) = ''

	--회사정보 가져오기
	SELECT	@사업자등록번호	= LTRIM(RTRIM(STR_RELATION1))
		   ,@법인명			= LTRIM(RTRIM(STR_RELATION2))
		   ,@대표명			= LTRIM(RTRIM(STR_RELATION3))
		   ,@소재지주소		= LTRIM(RTRIM(STR_RELATION4))
		   ,@대표전화		= LTRIM(RTRIM(STR_RELATION5))
		   ,@FAX			= LTRIM(RTRIM(STR_RELATION6))
	 	   ,@도메인			= LTRIM(RTRIM(STR_RELATION7))
		   ,@영문_대표명	= LTRIM(RTRIM(STR_RELATION8))
		   ,@영문_법인명	= LTRIM(RTRIM(STR_RELATION9))
		   ,@상환안내문담당자 = LTRIM(RTRIM(STR_RELATION10))
	FROM	SY_HRCODE WHERE CL_CODE = 'HU210' AND CD_CODE = '01'

		IF @페이지구분 = 'p1_01'
		BEGIN
			SELECT 
				SUBSTRING(S.문서번호,0,9)+'-'+SUBSTRING(S.문서번호,9,13)+'호' AS 문서번호	
				, HU.현주소1 + HU.현주소2 AS 설계사주소	
				, HU.지점명		, S.사원코드	, HU.사원명		, HU.위촉일자	, HU.해촉일자	, HU.직책
				, LEFT(S.정산기준년월,4)+'년 '+SUBSTRING(S.정산기준년월,5,2)+'월' AS 정산기준년월
				, ISNULL(S.요청금액,0) AS 요청금액
				, LEFT(S.상환기한,4)+'년 '+SUBSTRING(S.상환기한,5,2)+'월 '+SUBSTRING(S.상환기한,7,2)+'일까지' AS 상환기한
				, LEFT(HU.주민번호,6)+'-'+SUBSTRING(HU.주민번호,7,1)+'******' AS 주민번호
				,@법인명+' '+@상환안내문담당자 AS 상환안내문담당자
			FROM Pay_미환수_상환안내문 S
			INNER JOIN 사원마스터V HU ON S.사원코드 = HU.사원코드
			WHERE S.사원코드 = @사원코드
			  AND S.문서번호 = @문서번호
		END

		ELSE IF @페이지구분 = 'p2_01'
		BEGIN
			SELECT
				LEFT(A.정산년월,4)+'.'+SUBSTRING(B.정산년월,5,2) AS 정산년월
				, A.사원코드		, HU.사원명			, 전월환수누계금액		, 당월상환	, 당월환수신규발생금액	, 발생년월	
				, 총환수누계금액	, 커미션_오버라이드	, 신인정착_지원수수료	, PB수당	, 정착지원수수료		, MP_Allowance	
				, 기타
			FROM
			(
				--환수내역
				--전월환수누계금액:전월금액, 당월환수신규발생금액:환수금액
				SELECT 
					G.일련번호	, G.지급년월 AS 정산년월	, 발생년월	, G.사원코드	
					, 전월금액 AS 전월환수누계금액	
					, (CASE WHEN 미환수구분코드 != '00000' THEN 상환금액 ELSE 0 END) AS 당월상환--당월상환(미환수구분코드(00000, 자동생성) 제외
					, G.환수금액 AS 당월환수신규발생금액	
					, (전월금액 + 상환금액 + G.환수금액) AS 총환수누계금액
				FROM Pay_미환수마스터 G
				INNER JOIN Pay_미환수상세 D ON G.지급년월 = D.지급년월 AND G.사원코드 = D.사원코드 
				WHERE G.지급년월	= @지급년월
					AND G.사원코드	= @사원코드

			)A
			INNER JOIN 
			(
				--당월 신규환수 발생액
				SELECT	
					A.지급년월 AS 정산년월, A.사원코드
					, SUM((CASE WHEN A.수수료코드 IN ('MT00001','MT00005','MT00009','MT00010','MT00011','MT00015','MT00016') THEN A.지급액 ELSE 0 END)) AS 커미션_오버라이드
					, SUM((CASE WHEN A.수수료코드 IN ('MT00012','MT00026','MT00013','MT00028') THEN A.지급액 ELSE 0 END)) AS 신인정착_지원수수료
					, SUM((CASE WHEN A.수수료코드 IN ('MT00002') THEN A.지급액 ELSE 0 END)) AS PB수당
					, SUM((CASE WHEN A.수수료코드 IN ('HR00001','HR00004','HR00005') THEN A.지급액 ELSE 0 END)) AS 정착지원수수료
					, SUM((CASE WHEN A.수수료코드 IN ('MT00017') THEN A.지급액 ELSE 0 END)) AS MP_Allowance
					, SUM(A.지급액) -		--기타 : 총합 - (커미션_오버라이드+신인정착_지원수수료+PB수당+정착지원수수료+MP_Allowance)
								(
								    SUM((CASE WHEN A.수수료코드 IN ('MT00001','MT00005','MT00009','MT00010','MT00011','MT00015','MT00016') THEN A.지급액 ELSE 0 END))
								  + SUM((CASE WHEN A.수수료코드 IN ('MT00012','MT00026','MT00013','MT00028') THEN A.지급액 ELSE 0 END))
								  + SUM((CASE WHEN A.수수료코드 IN ('MT00002') THEN A.지급액 ELSE 0 END))
								  + SUM((CASE WHEN A.수수료코드 IN ('HR00001','HR00004','HR00005') THEN A.지급액 ELSE 0 END))
								  + SUM((CASE WHEN A.수수료코드 IN ('MT00017') THEN A.지급액 ELSE 0 END))
								)
					AS 기타
				FROM Pay_지급수수료_수수료합계 A (NOLOCK)
				WHERE A.지급년월 = @지급년월
				  AND A.사원코드 = @사원코드
				GROUP BY A.지급년월, A.사원코드
				
			)B ON A.사원코드 = B.사원코드 AND A.정산년월 = B.정산년월
			LEFT OUTER JOIN 사원마스터V HU ON A.사원코드 = HU.사원코드
		END

		ELSE IF @페이지구분 = 'p2_02'
		BEGIN
			--당월 신규환수 발생액 상세 현황
			SELECT * FROM (

				--METLIFE
				SELECT
					지급년월, 사원코드, L.보험사코드	,B.NM_CODE AS 보험사명	, L.증권번호		, L.계약상태 , C.계약자명		, L.회차			
					, SUM((CASE WHEN 수수료코드 = 'MT00001' THEN L.지급액 ELSE 0 END)) AS 환수금액_Commission
					, SUM((CASE WHEN 수수료코드 = 'MT00002' THEN L.지급액 ELSE 0 END)) AS 환수금액_PB1
					, SUM(L.지급액) AS 환수금액_합계
				FROM Pay_지급수수료_증권번호별항목 L
				LEFT OUTER JOIN 계약마스터V C ON L.증권번호 = C.증권번호 AND L.보험사코드 = C.보험사코드
				inner join sy_hrcode b(nolock) on L.보험사코드 = b.CD_CODE and b.CL_CODE = 'IS01'
				WHERE 지급년월	= @지급년월
					AND 사원코드	= @사원코드
					AND 수수료코드 in ('MT00001','MT00002')
					AND 지급액 < 0
				GROUP BY 지급년월, 사원코드, L.보험사코드	,B.NM_CODE , L.증권번호	, L.계약상태 , C.계약자명 , L.회차	

			UNION ALL	--타생보(손보) UNION 처리.

				--타생보(손보) Commission,PB1,합계

				SELECT A.지급년월,B.사원코드,A.보험사코드,SH.NM_CODE AS 보험사명, A.증권번호, '환수' AS 계약상태, BB.계약자명, BB.납입회차 AS 회차
						, ROUND(SUM((CASE WHEN 수수료코드 = 'MT00001' THEN A.실지급액 * (B.공유율 /100.0) ELSE 0 END)),0,1) AS 환수금액_Commission
						, ROUND(SUM((CASE WHEN 수수료코드 = 'MT00002' THEN A.실지급액 * (B.공유율 /100.0) ELSE 0 END)),0,1) AS 환수금액_PB1
						, ROUND(SUM(A.실지급액 * (B.공유율 /100.0)),0,1) AS 환수금액_합계
				FROM Pay_수입수수료_수수료항목 A (NOLOCK)
				INNER JOIN 수수료공유자 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
				LEFT OUTER JOIN Pay_증권번호별수수료 BB (NOLOCK) ON A.증권번호 = BB.증권번호
															AND A.보험사코드 = BB.보험사코드  
															AND ISNULL(BB.FP금액,0) < 0     
				inner join sy_hrcode SH(nolock) on A.보험사코드 = SH.CD_CODE and SH.CL_CODE = 'IS01'
				WHERE A.지급년월 = @지급년월
					AND ISNULL(A.보험사지급액,0) <> 0
					AND ISNULL(A.실지급액,0) <> 0   --FP한테 지급되지 않는 수입항목은 제외
					AND ISNULL(A.보험사지급액,0) < 0
					AND b.사원코드 = @사원코드
					AND A.수수료코드 in ('MT00001','MT00002')
				GROUP BY A.지급년월,B.사원코드,A.보험사코드,SH.NM_CODE, A.증권번호, BB.계약자명, BB.납입회차
				
			)TMP
			ORDER BY 보험사코드, 계약자명, 계약상태
			
			
		END

		ELSE IF @페이지구분 = 'p3_01'
		BEGIN
			--총 환수 발생액(당월 신규환수 발생액 제외)에 대한 보험계약별 세부 내역
			SELECT * FROM
			(
					SELECT
						지급년월, 사원코드, L.보험사코드	,B.NM_CODE AS 보험사명	, L.증권번호		, L.계약상태 , C.계약자명		, L.회차			
						, SUM((CASE WHEN 수수료코드 = 'MT00001' THEN L.지급액 ELSE 0 END)) AS 환수금액_Commission
						, SUM((CASE WHEN 수수료코드 = 'MT00002' THEN L.지급액 ELSE 0 END)) AS 환수금액_PB1
						, SUM(L.지급액) AS 환수금액_합계
					FROM Pay_지급수수료_증권번호별항목 L
					LEFT OUTER JOIN 계약마스터V C ON L.증권번호 = C.증권번호 AND L.보험사코드 = C.보험사코드
					inner join sy_hrcode b(nolock) on L.보험사코드 = b.CD_CODE and b.CL_CODE = 'IS01'
					 where 지급년월 >=				--EX) 지급년월>= '201903' and 지급년월 < '201904'  , 201903:돈갚은날짜
									( 
									select MIN(지급년월)
									FROM Pay_미환수마스터 a    
									where a.사원코드 = @사원코드
									and  a.지급년월 > (select max(지급년월)
													   from Pay_미환수마스터 b
													   where a.사원코드 = b.사원코드
														 and b.당월금액 = 0
													   )
									GROUP BY  사원코드
									) 
					  AND
							지급년월 < 
							(select MAX(지급년월)
							FROM Pay_미환수마스터 a    
								where a.사원코드 = @사원코드
								and  a.지급년월 > (select max(지급년월)
												from Pay_미환수마스터 b
										where a.사원코드 =b.사원코드
										and b.당월금액 = 0)
							GROUP BY  사원코드
							)
					and 사원코드 = @사원코드
					AND 수수료코드 in ('MT00001','MT00002')
					and 지급액 < 0
					GROUP BY 지급년월, 사원코드, L.보험사코드	,B.NM_CODE , L.증권번호	, L.계약상태 , C.계약자명 , L.회차	

				UNION ALL	
					--생손보 union all
					SELECT A.지급년월,B.사원코드,A.보험사코드,SH.NM_CODE AS 보험사명, A.증권번호, '환수' AS 계약상태, BB.계약자명, BB.납입회차 AS 회차
							, ROUND(SUM((CASE WHEN 수수료코드 = 'MT00001' THEN A.실지급액 * (B.공유율 /100.0) ELSE 0 END)),0,1) AS 환수금액_Commission
							, ROUND(SUM((CASE WHEN 수수료코드 = 'MT00002' THEN A.실지급액 * (B.공유율 /100.0) ELSE 0 END)),0,1) AS 환수금액_PB1
							, ROUND(SUM(A.실지급액 * (B.공유율 /100.0)),0,1) AS 환수금액_합계
					FROM Pay_수입수수료_수수료항목 A (NOLOCK)
					INNER JOIN 수수료공유자 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
					LEFT OUTER JOIN Pay_증권번호별수수료 BB (NOLOCK) ON A.증권번호 = BB.증권번호
																AND A.보험사코드 = BB.보험사코드  
																AND ISNULL(BB.FP금액,0) < 0     
					inner join sy_hrcode SH(nolock) on A.보험사코드 = SH.CD_CODE and SH.CL_CODE = 'IS01'
					WHERE A.지급년월 = @지급년월
						AND ISNULL(A.보험사지급액,0) <> 0
						AND ISNULL(A.실지급액,0) <> 0   --FP한테 지급되지 않는 수입항목은 제외
						AND ISNULL(A.보험사지급액,0) < 0
						AND b.사원코드 = @사원코드
						AND A.수수료코드 in ('MT00001','MT00002')
					GROUP BY A.지급년월,B.사원코드,A.보험사코드,SH.NM_CODE, A.증권번호, BB.계약자명, BB.납입회차

			)TMP
			ORDER BY 보험사코드, 계약자명, 계약상태
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
