-- =============================================
-- Author:		김정기
-- Create date: 2020.04.07
-- Description:	자기계약 마스터 조회


-- exec P_ManyArchitect_자기계약_조회 'MST','0000000000','202003','','','','','',''

-- exec P_ManyArchitect_자기계약_조회 'DT','0000000000','202003','','','','','',''


-- exec P_ManyArchitect_자기계약_조회 N'DT',N'',N'202003',N'',N'',N'A01',N'M831526',N'',N'',N'',N''

-- =============================================
CREATE PROCEDURE [dbo].[P_ManyArchitect_자기계약_조회] 
	 @조회구분				VARCHAR(3) = 'MST'
	 ,@점포코드				VARCHAR(10) = ''
	 ,@기준년월				VARCHAR(6) = ''
	 ,@보험사구분			VARCHAR(10) = ''
	 ,@보험사코드			VARCHAR(10) = ''
	 ,@보종코드				VARCHAR(50) = ''	--IS106 : A01 보장, A02 종신, B05 저축
	 ,@사원코드				VARCHAR(10) = ''
	 ,@사유서구분			VARCHAR(1) = ''
	 ,@인사유의자등록여부	VARCHAR(1) = ''
	 ,@3개월연속여부		VARCHAR(1) = ''
	 ,@진행상태				VARCHAR(5) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	IF @조회구분 = 'MST'
	BEGIN
		SELECT	'0' AS 선택
				, C.사업단명
				, C.본부명
				, C.지점명
				, C.센터명
				, C.팀명
				, C.사원명
				, A.기준년월
				, A.모집사원코드
				, A.모집직상점포
				, A.전전월비율_건수
				, A.전전월비율_보험료
				, A.전월비율_건수
				, A.전월비율_보험료
				, A.당월비율_건수
				, A.당월비율_보험료
				, A.당월신계약_건수
				, A.당월신계약_보험료
				, A.생보건수
				, A.생보보험료
				, A.손보건수
				, A.손보보험료
				, A.총건수
				, A.총보험료
				, A.인사유의자등록여부
				, A.연속여부_3개월
				, A.사유서여부
		FROM	리스크_자기계약_마스터 AS A
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS B 
		ON		A.모집직상점포 = B.점포코드 
		INNER JOIN 
				사원마스터V AS C 
		ON		A.모집사원코드 = C.사원코드 
		WHERE	A.기준년월 = @기준년월
		AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.모집사원코드 END
		=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
		AND		CASE WHEN @사유서구분 = '' THEN '1' ELSE A.사유서여부 END
		=		CASE WHEN @사유서구분 = '' THEN '1' ELSE @사유서구분 END
		AND		CASE WHEN @인사유의자등록여부 = '' THEN '1' ELSE A.인사유의자등록여부 END
		=		CASE WHEN @인사유의자등록여부 = '' THEN '1' ELSE 인사유의자등록여부 END
		AND		CASE WHEN @3개월연속여부 = '' THEN '1' ELSE A.연속여부_3개월 END
		=		CASE WHEN @3개월연속여부 = '' THEN '1' ELSE @3개월연속여부 END
		ORDER BY B.순서3
	END
 
	IF @조회구분 = 'DT'
	BEGIN
		SELECT	  A.기준년월
				, C.사업단명
				, C.본부명
				, C.지점명
				, C.센터명
				, C.팀명
				, A.모집사원코드
				, C.사원명 AS 모집사원명
				, C.입사일자
				, C.퇴직일자
				, A.모집직상점포
				, A.보험사코드
				, A.증권번호
				, A.보종코드
				, A.보험료
				, B.최종납입회차 AS 회차
				, B.계약자명
				, B.계약자주민번호 AS 생년월일
				, B.주피보험자명
				, B.최종납입월도 AS 최종납입월
				, B.계약상태
				, B.수납상태 AS 수납상태
				, A.계약일자
				, B.소멸일자
				, B.납입주기
				, B.상품명
				, B.수금사원코드
				, B.수금_사원명
		INTO	#TMP_결과
		FROM	리스크_자기계약_상세 AS A
		INNER JOIN
				계약마스터V AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		LEFT OUTER JOIN
				사원마스터V AS C
		ON		A.모집사원코드 = C.사원코드
		WHERE	A.기준년월 = @기준년월
		AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.모집사원코드 END
		=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
		AND		LEFT(ISNULL(A.보험사코드,''),4) LIKE CASE @보험사구분	WHEN 'L' THEN 'ISR1'
																		WHEN 'N' THEN 'ISR2'
																		WHEN ''	 THEN  @보험사구분+'%'
																		END
		AND		ISNULL(A.보험사코드,'') LIKE CASE @보험사코드	WHEN 'ISR100' THEN 'ISR1%'
																WHEN 'ISR200' THEN 'ISR2%'
																ELSE  @보험사코드+'%'
																END

				

		IF @보종코드 = 'A01' --  A01 보장
		BEGIN
			
			SELECT * FROM #TMP_결과 WHERE 보종코드 IN ('생보장','생저','손보장','손재')

		END ELSE IF @보종코드 = 'B05' -- B05 저축
		BEGIN
			
			SELECT * FROM #TMP_결과 WHERE 보종코드 IN ('생변연','생연','생연저','생변저','생저','손연','손저')

		END ELSE IF @보종코드 = 'A02' -- A02 종신
		BEGIN
			
			SELECT * FROM #TMP_결과 WHERE 보종코드 IN ('생종','생CI','생변종')

		END ELSE
		BEGIN
			
			SELECT * FROM #TMP_결과 
		END

	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
