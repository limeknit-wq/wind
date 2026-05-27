
-- =============================================
-- Author:		김정기
-- Create date: 2019.05.09
-- Description:	급여명세서(본인) 리포트 조회

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'LIFE','000021','201901'

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'FEES','000021','201901'

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'LIFE','000041','201908'
-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'LIFE','000041','201907'

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'FEES','000011','201901'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트조회] 
	@화면순서		VARCHAR(4)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@업적년월		VARCHAR(6)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@현재년월			VARCHAR(6) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@전년월			VARCHAR(6) = ''
		,@전전년월			VARCHAR(6) = ''
		,@응당6유지율합계	FLOAT = 0
		,@확정25유지율합계	FLOAT = 0
	
	SET @현재년월 = @업적년월
	SET @전년월	  = CONVERT(VARCHAR(6),DATEADD(MM ,-1,@업적년월+'01'),112)
	SET @전전년월 = CONVERT(VARCHAR(6),DATEADD(MM ,-2,@업적년월+'01'),112)
	SET	@현재년 = LEFT(@업적년월,4)
	SET	@현재월 = RIGHT(@업적년월,2)

	IF @화면순서 = 'LIFE'	--생명보험사
	BEGIN
		
		SELECT	B.NM_CODE AS 보험사명
				,A.사원코드, 보험사코드, 신계약건수, 초회환산P
				,(CASE WHEN A.보험사코드 = 'ISR112' THEN A.MC ELSE 0 END) AS MET_MC
				,(CASE WHEN A.보험사코드 = 'ISR112' THEN A.NMC ELSE 0 END) AS MET_NMC
				
				,(CASE WHEN A.보험사코드 <> 'ISR112' THEN A.MC ELSE 0 END) AS 타생보_C
				,(CASE WHEN A.보험사코드 <> 'ISR112' THEN A.NMC ELSE 0 END) AS 타생보_NC
				,CONVERT(INT, 0) AS 마감후청약철회성적
				,CONVERT(INT, 0) AS 전전월환수성적
				,CONVERT(INT, 0) AS 당월환수성적
				,CONVERT(INT, 0) AS 익월환수예상성적
				,응당6모집고
				,응당6유지고	
				,(CASE WHEN 응당6모집고 = 0 THEN 0 ELSE 응당6유지율 END ) AS 응당6유지율
				,CONVERT(FLOAT, 0) AS 확정25모집
				,CONVERT(FLOAT, 0) AS 확정25유지
				,CONVERT(FLOAT, 0) AS 확정25유지율
		INTO	#TMP보험사별유지율
		FROM	계약_유지율_보험사별 A 
		INNER JOIN
				SY_HRCODE AS B 
		ON		A.보험사코드 = B.CD_CODE
		AND		B.CL_CODE = 'IS01'
		AND		B.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
		WHERE	A.사원코드 = @사원코드
		AND		A.산출년월 = @전년월 -- 2019.08.23 응당유지율 전년월
		ORDER BY A.보험사코드
		
		--당월 확정모집 확정유지율 데이터가져오기
		UPDATE	A
		SET		A.확정25유지율 = B.확정25유지율
				,A.확정25모집 = B.확정25모집
				,A.확정25유지 = B.확정25유지
		FROM	#TMP보험사별유지율 AS A
		INNER JOIN
				(	SELECT	B.산출년월
							, B.사원코드
							, B.보험사코드
							, B.모집고 AS 확정25모집
							, B.유지고 AS 확정25유지
							, (CASE WHEN B.모집고 = 0 THEN 0 ELSE B.유지율 END) AS 확정25유지율
					FROM	계약_유지율_보험사항목별 AS B (NOLOCK)   --계약_유지율_보험사별 AS B  (※백성흠 수정 : 2019.08.24)
					INNER JOIN 
							SY_HRCODE AS C(NOLOCK) 
					ON		B.보험사코드 = C.CD_CODE 
					AND		C.CL_CODE = 'IS01'
					AND		C.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
					WHERE	B.산출년월 = @전년월 -- 2019.08.23 확정유지율 업적년월로 변경
					AND     B.유지율구분 = '확정2~25'
					--GROUP BY B.산출년월, B.사원코드, B.보험사코드--, 확정25모집, 확정25유지
				) AS B
		ON		A.사원코드 = B.사원코드
		AND		A.보험사코드 = B.보험사코드

		--익월 환수성적 데이터가져오기(전년월)
		UPDATE	A
		SET		A.익월환수예상성적 = B.익월환수예상성적
				,A.마감후청약철회성적 = B.마감후청약철회성적
		FROM	#TMP보험사별유지율 AS A
		INNER JOIN
				(	SELECT	산출년월
							, 사원코드
							, 보험사코드
							, SUM(환수성적)	AS 익월환수예상성적
							, SUM(마감후청약철회성적)	AS 마감후청약철회성적
					FROM	계약_유지율_보험사별 AS B
					INNER JOIN 
							SY_HRCODE AS C(NOLOCK) 
					ON		B.보험사코드 = C.CD_CODE 
					AND		C.CL_CODE = 'IS01'
					AND		C.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
					WHERE	B.산출년월 = @전년월
					GROUP BY B.산출년월, B.사원코드, B.보험사코드, 응당6모집고, 응당6유지고
				) AS B
		ON		A.사원코드 = B.사원코드
		AND		A.보험사코드 = B.보험사코드

		--당월 환수성적 데이터가져오기(전전년월)
		UPDATE	A
		SET		A.전전월환수성적 = B.전전월환수성적
		FROM	#TMP보험사별유지율 AS A
		INNER JOIN
				(	SELECT	산출년월
							, 사원코드
							, 보험사코드
							, SUM(환수성적)	AS 전전월환수성적
					FROM	계약_유지율_보험사별 AS B
					INNER JOIN 
							SY_HRCODE AS C(NOLOCK) 
					ON		B.보험사코드 = C.CD_CODE 
					AND		C.CL_CODE = 'IS01'
					AND		C.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
					WHERE	B.산출년월 = @전전년월
					GROUP BY B.산출년월, B.사원코드, B.보험사코드
				) AS B
		ON		A.사원코드 = B.사원코드
		AND		A.보험사코드 = B.보험사코드

		--당월환수성적 구하기( 전전월환수성적 + 전월마감후청약철회성적)
		UPDATE	A
		SET		당월환수성적 = 전전월환수성적+마감후청약철회성적
		from	#TMP보험사별유지율 AS A
		

		-- 메시지 8134, 수준 16, 상태 1, 줄 1
		-- 0으로 나누기 오류가 발생했습니다.
		SET ANSI_WARNINGS OFF
		SET ARITHIGNORE ON
		SET ARITHABORT OFF
		
		--응당유지율합계 합계
		SELECT	@응당6유지율합계   = ROUND(((SUM(응당6유지고)*1.0/1000.0) / (SUM(응당6모집고)*1.0/1000.0)) * 100,1,1)
		FROM	#TMP보험사별유지율 AS A
		--WHERE	응당6모집고 <> 0
		--AND		응당6유지고 <> 0

		--확정유지율 가져오기
		SELECT	@확정25유지율합계 = ROUND(((SUM(확정25유지)*1.0/1000.0) / (SUM(확정25모집)*1.0/1000.0)) * 100,1,1)
		FROM	#TMP보험사별유지율 AS A
		--WHERE	확정25모집 <> 0
		--AND	확정25유지 <> 0


		--결과
		SELECT	A.*
				, ISNULL(CONVERT(FLOAT, CASE WHEN @응당6유지율합계 = 0 THEN 0 ELSE @응당6유지율합계 END,0),0) AS 응당6유지율합계
				, ISNULL(CONVERT(FLOAT, CASE WHEN @확정25유지율합계 = 0 THEN 0 ELSE @확정25유지율합계 END,0),0) AS 확정25유지율합계
				,B.NO_SORT
		FROM	#TMP보험사별유지율 AS A
		INNER JOIN
				SY_HRCODE AS B 
		ON		A.보험사코드 = B.CD_CODE 
		AND		B.CL_CODE = 'IS01'
		ORDER BY B.NO_SORT
			
	END


	IF @화면순서 = 'LOSS'	--손해보험사
	BEGIN
		SELECT	A.사원코드
				,A.보험사코드
				,B.NM_CODE AS 보험사명
				,A.신계약건수 AS 장기건수
				,A.자동차 AS 자동차보험료
				,A.일반	  AS 일반보험료
				,A.보험료 AS 장기보험료
		FROM	계약_유지율_보험사별 A 
		INNER JOIN
				SY_HRCODE AS B 
		ON		A.보험사코드 = B.CD_CODE
		AND		B.CL_CODE = 'IS01'
		AND		B.STR_RELATION2 = 'N' --C.STR_RELATION2 => L:생보, N:손보
		WHERE	A.산출년월 = @전년월
		AND		A.사원코드 = @사원코드
		ORDER BY B.NO_SORT

	END

	IF @화면순서 = 'FEES'	--수수료지급내역
	BEGIN
	      --미환수상환액 임시저장
		  ---------------------------------------------------------------------//시작
          SELECT 사원코드, SUM(상환금액)  AS 미환수상환액
		    INTO #미환수상환액
		    FROM Pay_미환수상세 (NOLOCK)
		   WHERE 사원코드 = @사원코드
		     AND 지급년월 = @현재년월
		     AND 작업구분 <> '자동'
           GROUP BY 사원코드
		  ---------------------------------------------------------------------//끝
		  
        --결과 조회
		SELECT AA.지급년월
		      
			  --사원정보
		      ,SA.사원코드, SA.사원명
              ,B.본부,B.본부명,B.지점,B.지점명,B.팀,B.팀명
	          ,B.직책코드, ISNULL(E.권한명,'') AS 직책명

			  --보험사별 수수료항목
              ,ISNULL(BB.메트라이프생명수수료,0) AS 메트라이프생명수수료
              ,ISNULL(BB.교보생명수수료,0) AS 교보생명수수료
              ,ISNULL(BB.동양생명수수료,0) AS 동양생명수수료
              ,ISNULL(BB.미래에셋수수료,0) AS 미래에셋수수료
              ,ISNULL(BB.한화생명수수료,0) AS 한화생명수수료
              ,ISNULL(BB.삼성생명수수료,0) AS 삼성생명수수료
              ,ISNULL(BB.푸르덴셜생명수수료,0) AS 푸르덴셜생명수수료
              ,ISNULL(BB.KB손보수수료,0) AS KB손보수수료
              ,ISNULL(BB.DB손보수수료,0) AS DB손보수수료
              ,ISNULL(BB.메리츠화재수수료,0) AS 메리츠화재수수료
              ,ISNULL(BB.한화손보수수료,0) AS 한화손보수수료
			  ,ISNULL(BB.현대해상수수료,0) AS 현대해상수수료
              ,ISNULL(BB.삼성화재수수료,0) AS 삼성화재수수료
              ,ISNULL(BB.생보수수료합,0) AS 생보수수료합
              ,ISNULL(BB.손보수수료합,0) AS 손보수수료합

		      ,ISNULL(CC.기타수수료,0) + ISNULL(EE.미환수상환액,0) AS 기타수수료Total
			  ,ISNULL(BB.생보수수료합,0)+ISNULL(BB.손보수수료합,0)+ISNULL(CC.기타수수료,0) + ISNULL(EE.미환수상환액,0) AS 수수료Total

			  --수당합
		      ,AA.전월미환수합계, AA.당월환수금액
		      ,AA.전월적립합계 + AA.전월분급적립합계 AS 전월적립누계
			  ,AA.당월적립액 +AA.당월분급적립액  AS 당월적립
			  ,AA.당월적립지급액 AS 당월지급
			  ,AA.당월적립합계 + AA.당월분급적립합계 AS 총적립
			  ,ISNULL(BB.생보수수료합,0) + ISNULL(BB.손보수수료합,0) + ISNULL(CC.기타수수료,0) + AA.당월적립지급액  + ISNULL(EE.미환수상환액,0) AS 지급총액

			  ,AA.조서상선지급_생보,AA.조서상선지급_손보,(AA.조서상선지급_생보+AA.조서상선지급_손보) AS 선지급Total
			  ,AA.소득세,AA.주민세,AA.기타공제합계,(AA.소득세 + AA.주민세 + AA.기타공제합계) AS 공제Total
			  ,AA.실지급액
			  ,AA.실이체금액
			  ,DD.차인지급액 AS 구수당Total
		FROM 사원마스터 SA (NOLOCK)
		     INNER JOIN 사원점포변경이력_시점별V B ON SA.사원코드 = B.사원코드 
	                                          AND (@현재년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
	         LEFT OUTER JOIN SY_권한관리 E  (NOLOCK) ON B.직책코드 = E.권한코드
		     LEFT OUTER JOIN 수수료집계_사원 AA (NOLOCK) ON SA.사원코드 = AA.사원코드 AND AA.지급년월 = @현재년월
		     LEFT OUTER JOIN 
                       (SELECT B.사원코드
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR112' THEN B.지급액 ELSE 0 END) AS 메트라이프생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR101' THEN B.지급액 ELSE 0 END) AS 교보생명수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR103' THEN B.지급액 ELSE 0 END) AS 동양생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR106' THEN B.지급액 ELSE 0 END) AS 미래에셋수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR107' THEN B.지급액 ELSE 0 END) AS 한화생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR108' THEN B.지급액 ELSE 0 END) AS 삼성생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR121' THEN B.지급액 ELSE 0 END) AS 푸르덴셜생명수수료                       	      
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR201' THEN B.지급액 ELSE 0 END) AS KB손보수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR202' THEN B.지급액 ELSE 0 END) AS DB손보수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR205' THEN B.지급액 ELSE 0 END) AS 메리츠화재수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR206' THEN B.지급액 ELSE 0 END) AS 한화손보수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR207' THEN B.지급액 ELSE 0 END) AS 현대해상수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR210' THEN B.지급액 ELSE 0 END) AS 삼성화재수수료
                       	      ,SUM(CASE WHEN A.CD_CODE LIKE 'ISR1%' THEN B.지급액 ELSE 0 END) AS 생보수수료합
                       	      ,SUM(CASE WHEN A.CD_CODE LIKE 'ISR2%' THEN B.지급액 ELSE 0 END) AS 손보수수료합
                         FROM SY_HRCODE A (NOLOCK)
                               LEFT OUTER JOIN Pay_지급수수료_수수료합계 B (NOLOCK) ON A.CD_CODE = B.보험사코드
                        WHERE A.CL_CODE = 'IS01' 
                          AND A.YN_USE = 'T'
                          AND A.CD_CODE LIKE 'ISR%'
                          AND B.사원코드 = @사원코드
                          AND B.지급년월 = @현재년월
                          AND B.수수료명 NOT IN ('경상비','FPTC','복리후생','강사료','미환수상환액')
                        GROUP BY B.사원코드
						) BB ON AA.사원코드 = BB.사원코드
		     LEFT OUTER JOIN 
                       (SELECT 사원코드,SUM(지급액) AS 기타수수료
                         FROM Pay_지급수수료_수수료합계 (NOLOCK)
                        WHERE 사원코드 = @사원코드
                          AND 지급년월 = @현재년월
                          AND 수수료명 IN ('경상비','FPTC','복리후생','강사료','미환수상환액')
                        GROUP BY 사원코드
						) CC ON AA.사원코드 = CC.사원코드             
			 LEFT OUTER JOIN 수수료집계_사원_구수당 DD (NOLOCK) ON SA.사원코드 = DD.사원코드 AND DD.지급년월 = @현재년월
			 LEFT OUTER JOIN #미환수상환액 EE ON SA.사원코드 = EE.사원코드
		WHERE SA.사원코드 = @사원코드
	END
END
