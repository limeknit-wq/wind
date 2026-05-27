-- =============================================
-- Author:		오종민
-- Create date: 2016.03.16
-- Description:	수금 최종 반영

/*
SELECT * FROM 계약_수금마스터 WHERE 업적년월 = '201604' AND 계약반영여부 = 'Y' ORDER BY 증권번호

SELECT	A.계약반영여부, A.계약미반영사유, B.*
FROM	계약_수금마스터 a
		INNER JOIN 계약마스터v b ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
WHERE	업적년월 = '201604'
ORDER BY A.증권번호
*/
-- exec P_ContractUpload_수금_반영 '201803','ISR205','160790'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금_반영_bak](
	@업적년월		VARCHAR(8)	= ''
	, @보험사코드	VARCHAR(15) = ''
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n납입회차계산여부			VARCHAR(1)
		, @n입금보험료계산여부		VARCHAR(1)
		, @n최종월도계산여부		VARCHAR(1)
		, @n전월수금마감계산여부	VARCHAR(1)
		, @n전월수금마감일자		VARCHAR(8)
		, @n당월수금마감계산여부	VARCHAR(1)
		, @n당월수금마감일자		VARCHAR(8)

	SELECT	@n납입회차계산여부			= 납입회차계산여부
			, @n입금보험료계산여부		= 입금보험료계산여부
			, @n최종월도계산여부		= 최종월도계산여부
			, @n전월수금마감계산여부	= 수금마감계산여부
			, @n전월수금마감일자		= 수금마감일자
			, @n당월수금마감계산여부	= 당월수금마감계산여부
			, @n당월수금마감일자		= 당월수금마감일자
	FROM	계약_수금최종반영자동계산옵션 (NOLOCK)
	WHERE	보험사코드 = @보험사코드


	/***********************************************************************
		1.임시테이블 설정 (시작)
	***********************************************************************/
	CREATE TABLE #계약_수금업로드_TEMP(
		업적년월			VARCHAR(6)
		, 보험사코드		VARCHAR(10)
		, 증권번호			VARCHAR(20)
		, 납입회차			BIGINT
		, 일련번호			NUMERIC(18, 0)
		, 수금반영일자		VARCHAR(8)
		, 수금인사용인코드	VARCHAR(50)
		, 수금인사원코드	VARCHAR(50)
		, 수금인사원명		VARCHAR(50)
		, 계약일자			VARCHAR(8)
		, 계약자명			VARCHAR(50)
		, 계약자연락처		VARCHAR(20)
		, 보험료			NUMERIC(18, 0)
		, 입금보험료		NUMERIC(18, 0)
		, 최종월도			VARCHAR(8)
		, 최종입금일		VARCHAR(8)
		, 이체일자			VARCHAR(10)
		, 수금방법			VARCHAR(50)
		, 수금상태			VARCHAR(50)
		, 계약상태			VARCHAR(20)
		, 원수사계약상태	VARCHAR(50)
		, 반영_계약상태		VARCHAR(50)
		, 반영_계약상세상태	VARCHAR(50)
		, 납입방법			VARCHAR(10)
		, 도래회차			BIGINT
		, 월차				INT
		, 상품명			VARCHAR(100)
		, 계약반영여부		VARCHAR(2)
		, 계약미반영사유	VARCHAR(200)
		, 데이터존재여부	VARCHAR(2)
		, 등록사원코드		VARCHAR(10)
	)

	CREATE NONCLUSTERED INDEX idx_01 ON #계약_수금업로드_TEMP(업적년월, 증권번호, 보험사코드);


	CREATE TABLE #계약_수금업로드_1 (
		업적년월			VARCHAR(6)
		, 보험사코드		VARCHAR(15)
		, 증권번호			VARCHAR(20)
		, 납입회차			BIGINT
		, 일련번호			BIGINT
		, 수금반영일자		VARCHAR(10)
		, 수금인사용인코드	VARCHAR(50)
		, 수금인사원코드	VARCHAR(50)
		, 수금인사원명		VARCHAR(50)
		, 계약자명			VARCHAR(50)
		, 계약자연락처		VARCHAR(15)
		, 보험료			NUMERIC(18, 0)
		, 입금보험료		NUMERIC(18, 0)
		, 계약일자			VARCHAR(10)
		, 도래회차			INT
		, 최종월도			VARCHAR(8)
		, 최종입금일		VARCHAR(8)
		, 수금방법			VARCHAR(50)
		, 납입방법			VARCHAR(10)
		, 이체일자			VARCHAR(10)
		, 원수사계약상태	VARCHAR(20)
		, 반영_계약상태		VARCHAR(20)
		, 반영_계약상세상태	VARCHAR(20)
		, 수금상태			VARCHAR(50)
		, 계약상태			VARCHAR(20)
		, 계약반영여부		VARCHAR(2)
		, 계약미반영사유	VARCHAR(200)
		, 등록사원코드		VARCHAR(10)
		, 최종반영처리구분	VARCHAR(3)
	)

	CREATE NONCLUSTERED INDEX idx_02 ON #계약_수금업로드_1(업적년월, 증권번호, 보험사코드);


	CREATE TABLE #계약_수금업로드_2 (
		업적년월			VARCHAR(6)
		, 보험사코드		VARCHAR(15)
		, 증권번호			VARCHAR(20)
		, 납입회차			BIGINT
		, 일련번호			BIGINT
		, 수금반영일자		VARCHAR(10)
		, 수금인사용인코드	VARCHAR(50)
		, 수금인사원코드	VARCHAR(50)
		, 수금인사원명		VARCHAR(50)
		, 계약자명			VARCHAR(50)
		, 계약자연락처		VARCHAR(15)
		, 보험료			NUMERIC(18, 0)
		, 입금보험료		NUMERIC(18, 0)
		, 계약일자			VARCHAR(10)
		, 도래회차			INT
		, 최종월도			VARCHAR(8)
		, 최종입금일		VARCHAR(8)
		, 수금방법			VARCHAR(50)
		, 납입방법			VARCHAR(10)
		, 이체일자			VARCHAR(10)
		, 원수사계약상태	VARCHAR(20)
		, 반영_계약상태		VARCHAR(20)
		, 반영_계약상세상태	VARCHAR(20)
		, 수금상태			VARCHAR(50)
		, 계약상태			VARCHAR(20)
		, 계약반영여부		VARCHAR(2)
		, 계약미반영사유	VARCHAR(200)
		, 등록사원코드		VARCHAR(10)
		, 최종반영처리구분	VARCHAR(3)
	)

	CREATE NONCLUSTERED INDEX idx_03 ON #계약_수금업로드_2(업적년월, 증권번호, 보험사코드);


	CREATE TABLE #계약_수금업로드_최종 (
		업적년월			VARCHAR(6)
		, 보험사코드		VARCHAR(15)
		, 증권번호			VARCHAR(20)
		, 납입회차			BIGINT
		, 일련번호			BIGINT
		, 수금반영일자		VARCHAR(10)
		, 수금인사용인코드	VARCHAR(50)
		, 수금인사원코드	VARCHAR(50)
		, 수금인사원명		VARCHAR(50)
		, 계약자명			VARCHAR(50)
		, 계약자연락처		VARCHAR(15)
		, 보험료			NUMERIC(18, 0)
		, 입금보험료		NUMERIC(18, 0)
		, 계약일자			VARCHAR(10)
		, 도래회차			INT
		, 최종월도			VARCHAR(8)
		, 최종입금일		VARCHAR(8)
		, 수금방법			VARCHAR(50)
		, 납입방법			VARCHAR(10)
		, 이체일자			VARCHAR(10)
		, 원수사계약상태	VARCHAR(20)
		, 반영_계약상태		VARCHAR(20)
		, 반영_계약상세상태	VARCHAR(20)
		, 수금상태			VARCHAR(50)
		, 계약상태			VARCHAR(20)
		, 계약반영여부		VARCHAR(2)
		, 계약미반영사유	VARCHAR(200)
		, 등록사원코드		VARCHAR(10)
		, 최종반영처리구분	VARCHAR(3)
	)

	CREATE NONCLUSTERED INDEX idx_04 ON #계약_수금업로드_최종(업적년월, 증권번호, 보험사코드);


	CREATE TABLE #계약_수금마스터(
		업적년월					VARCHAR(6)
		, 보험사코드				VARCHAR(15)
		, 증권번호					VARCHAR(50)
		, 납입회차					INT
		, 일련번호					BIGINT
		, 수금반영일자				VARCHAR(10)
		, 수금인사용인코드			VARCHAR(50)
		, 수금인사원코드			VARCHAR(50)
		, 수금인사원명				VARCHAR(50)
		, 계약자명					VARCHAR(50)
		, 계약자연락처				VARCHAR(30)
		, 보험료					NUMERIC(18, 0)
		, 입금보험료				NUMERIC(18, 0)
		, 계약일자					VARCHAR(10)
		, 도래회차					INT
		, 최종월도					VARCHAR(8)
		, 최종입금일				VARCHAR(8)
		, 수금방법					VARCHAR(50)
		, 납입방법					VARCHAR(10)
		, 이체일자					VARCHAR(10)
		, 원수사계약상태			VARCHAR(50)
		, 반영_계약상태				VARCHAR(50)
		, 반영_계약상세상태			VARCHAR(50)
		, 수금상태					VARCHAR(50)
		, 계약상태					VARCHAR(20)
		, 계약반영여부				VARCHAR(2)
		, 계약미반영사유			VARCHAR(200)
		, 등록사원코드				VARCHAR(10)
		, 최종반영처리구분			VARCHAR(3)
		, 최종월도비매칭수			INT
		, 최종입금일비매칭수		INT
		, 납입회차비매칭수			INT
		, 입금보험료비매칭수		INT
		, 수금인사용인코드비매칭수	INT
		, 수금인사원코드비매칭수	INT
		, 계약자명비매칭수			INT
		, 이체일자비매칭수			INT
		, 계약자연락처비매칭수		INT
		, 도래회차비매칭수			INT
		, 납입방법비매칭수			INT
		, 계약상태비매칭수			INT
		, 계약상세상태비매칭수		INT
		, 총비매칭횟수				INT
	)

	CREATE NONCLUSTERED INDEX idx_05 ON #계약_수금마스터(보험사코드, 증권번호, 일련번호);
	/***********************************************************************
		1.임시테이블 설정 (끝)
	***********************************************************************/


	-- 1) 수금 테이블 초기화
	DELETE	A
	FROM	계약_수금마스터 AS A
	WHERE	업적년월	= @업적년월
	AND		보험사코드	= @보험사코드

	-- 2) 대상 데이터 먼저 생성(빠져있는 정보를 조인을 통해 받아오고, 납입회차, 입금보험료, 최종월도 계산 처리는 여기서 함)
	INSERT INTO #계약_수금업로드_TEMP(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호
			, 수금반영일자, 수금인사용인코드, 수금인사원코드, 수금인사원명, 계약일자, 계약자명, 계약자연락처
			, 보험료, 입금보험료, 최종월도, 최종입금일, 이체일자, 수금방법, 수금상태, 계약상태
			, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 납입방법, 도래회차, 월차, 상품명
			, 계약반영여부, 계약미반영사유, 데이터존재여부, 등록사원코드)
	SELECT	A.업적년월														AS 업적년월
	,		A.보험사코드													AS 보험사코드
	,		REPLACE(A.증권번호, '-', '')									AS 증권번호
	,		A.납입회차														AS 납입회차
	,		A.일련번호														AS 일련번호

	,		A.수금반영일자													AS 수금반영일자

	-- 수금사용인코드
	,		CASE	WHEN ISNULL(A.수금인사용인, '') = ''
					THEN
						CASE	WHEN ISNULL(G.수금사용인코드,'') = ''
								THEN
									ISNULL(A.수금인사용인, '')
								ELSE
									G.수금사용인코드
								END
					ELSE
						A.수금인사용인
					END														AS 수금인사용인코드

	-- 수금사원코드
	,		CASE	WHEN ISNULL(B.사원코드, '') = ''
					THEN
						CASE	WHEN ISNULL(G.수금사원코드, '') = ''
								THEN
									ISNULL(B.사원코드, '') 
								ELSE
									G.수금사원코드
								END
					ELSE
						B.사원코드
					END														AS 수금인사원코드
			
	-- 수금사원명
	,		CASE	WHEN ISNULL(C.사원명, '') = ''
					THEN 
						CASE	WHEN ISNULL(G1.사원명,'') = ''
								THEN
									ISNULL(C.사원명, '')
								ELSE
									G1.사원명
								END
					ELSE
						C.사원명
					END														AS 수금인사원명
	
	,		ISNULL(G.계약일자, '')											AS 계약일자
	,		ISNULL(A.계약자명, G.계약자명)									AS 계약자명
	,		A.계약자연락처													AS 계약자연락처

	-- 보험료
	,		CASE	WHEN ISNULL(A.보험료, 0) = 0
					THEN
						G.원보험료
					ELSE
						A.보험료
					END														AS 보험료

	-- 입금보험료 계산
	,		CASE	WHEN @n입금보험료계산여부 = '1'
					THEN
						CASE	WHEN ISNULL(A.보험료, 0) = 0
								THEN
									G.원보험료
								ELSE
									A.보험료
								END
					ELSE
						A.입금보험료
					END														AS 입금보험료

	-- 최종월도 계산
	,		CASE	WHEN @보험사코드 = 'ISR208'
					THEN
						-- 흥국화재
						CASE	WHEN ISNULL(K.계약상태, A.납입방법) <> '월납'
								THEN
									-- 비월납
									CASE	WHEN @n최종월도계산여부 = '1' AND (ISNULL(A.최종월도, '') IN ('', '000000', '999912') AND ISDATE(G.계약일자) = 1)
											THEN
												CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112)
											ELSE
												A.최종월도
											END
								ELSE
									A.최종월도
								END
					ELSE
						-- 그 외의 보험사
						CASE	WHEN @n최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
								THEN
									-- 최종월도 계산 여부 활성화이고, 제대로 된 계약일자의 경우..
									CASE	WHEN @보험사코드 IN ('ISR114', 'ISR116', 'ISR210')
											THEN
												-- 라이나생명, 농협생명, 삼성화재
												CASE	WHEN ISNULL(K.계약상태, A.납입방법) IN ('년납', '연납')
														THEN
															CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차 * 12) * -1, A.업적년월 + '01'), 112) 
						 								WHEN ISNULL(K.계약상태, A.납입방법) IN ('2월납', '2개월납')
														THEN
															CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차 * 2) * -1, A.업적년월 + '01'), 112) 
						 								WHEN ISNULL(K.계약상태, A.납입방법) IN ('3월납', '3개월납')
														THEN
															CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차 * 3) * -1, A.업적년월 + '01'), 112) 
						 								WHEN ISNULL(K.계약상태, A.납입방법) IN ('6월납', '6개월납')
														THEN
															CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차 * 6) * -1, A.업적년월 + '01'), 112) 
						 								WHEN ISNULL(K.계약상태, A.납입방법) IN ('36회납')
														THEN
															CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차 * 36) * -1, A.업적년월 + '01'), 112) 
														ELSE
															CASE	WHEN @보험사코드 = 'ISR210'
																	THEN
																		-- 삼성화재는 최종월도 그대로 반영
																		A.최종월도
																	ELSE
																		CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112)
																	END
														END
											ELSE
												CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112) 
											END
								ELSE
									ISNULL(A.최종월도, '')
								END 
					END														AS 최종월도

	,		A.최종입금일													AS 최종입금일
	,		A.이체일자														AS 이체일자
	,		A.수금방법														AS 수금방법

	,		A.수금상태														AS 수금상태
	,		A.계약상태														AS 계약상태
	,		A.원수사계약상태												AS 원수사계약상태
	,		ISNULL(K2.계약상태, '')											AS 반영_계약상태
	,		ISNULL(K2.계약상세, '')											AS 반영_계약상세상태
	,		ISNULL(K.계약상태, A.납입방법)									AS 납입방법
	
	-- 도래회차 계산
	,		CASE	WHEN ISDATE(G.계약일자) = 1
					THEN
						DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1
					ELSE
						''
					END														AS 도래회차

	,		0																AS 월차
	,		A.상품명														AS 상품명

	,		A.계약반영여부													AS 계약반영여부
	,		A.계약미반영사유												AS 계약미반영사유
	,		'N'																AS 데이터존재여부
	,		A.등록사원코드													AS 등록사원코드
	FROM	계약_수금업로드 AS A (NOLOCK)

			LEFT OUTER JOIN 사원_사용인코드 AS B (NOLOCK)
			ON A.보험사코드 = B.보험사코드
			AND A.수금인사용인 = B.사용인코드

			LEFT OUTER JOIN 사원마스터 AS C (NOLOCK)
			ON B.사원코드 = C.사원코드

			LEFT OUTER JOIN 계약마스터 AS G (NOLOCK)
			ON A.보험사코드 = G.보험사코드
			AND A.증권번호 = G.증권번호

			LEFT OUTER JOIN 사원마스터 AS G1 (NOLOCK)
			ON G.수금사원코드 = G1.사원코드

			LEFT OUTER JOIN 계약_계약상태값관리 AS K (NOLOCK)
			ON A.보험사코드 = K.보험사코드
			AND A.납입방법 = K.원수사계약상태
			AND K.구분 = '납방'

			-- 보유계약에 계약상태 값 반영을 위해 JOIN
			LEFT OUTER JOIN 계약_계약상태값관리 AS K2 (NOLOCK)
			ON A.보험사코드 = K2.보험사코드
			AND A.원수사계약상태 = K2.원수사계약상태
			AND K2.구분 = '계약'
	WHERE	A.업적년월		= @업적년월
	AND		A.보험사코드	= @보험사코드
	AND     G.증권번호 IS NOT NULL

	-- 사원코드 없는 건 삭제
	DELETE	A
	FROM	#계약_수금업로드_TEMP AS A
	WHERE	ISNULL(수금인사원코드, '') = ''

	-- 2)-1 계약상태, 수금상태 값 셋팅을 위한 월차 값 업데이트
	UPDATE	A
	SET		월차 = ISNULL(DATEDIFF(MONTH, 최종월도 + '01', 업적년월 + '01'), 0)
	FROM	#계약_수금업로드_TEMP AS A
	WHERE	ISDATE(최종월도 + '01') = 1

	-- 2)-2 입금보험료 -> 전월수금마감 기준에 따라 값 반영
	-- 납입회차 계산여부에 따라 값 반영
	UPDATE	A
	SET		입금보험료	= CASE	WHEN @n전월수금마감계산여부 = '1' AND LEN(@n전월수금마감일자) = 8
								THEN
									CASE	WHEN ISDATE(A.최종입금일) = 1
											THEN
												CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @n전월수금마감일자
														THEN
															0
														ELSE
															A.입금보험료
														END
											ELSE
												CASE	WHEN A.업적년월 >= A.최종월도 AND A.최종월도 <= LEFT(@n전월수금마감일자, 6)
														THEN
															0
														ELSE
															A.입금보험료
														END
											END
								ELSE
									A.입금보험료
								END

			-- 비월납인 경우는 계약일자와 업적년월 기준으로 납입회차를 계산함 (교보생명, 흥국생명, 흥국화재, 삼성화재)
	,		납입회차	= CASE	WHEN @보험사코드 IN ('ISR101', 'ISR104', 'ISR208', 'ISR210')
								THEN
									CASE	WHEN A.납입방법 IN ('년납','연납')		THEN A.납입회차 * 12
											WHEN A.납입방법 IN ('2월납','2개월납')	THEN A.납입회차 * 2
											WHEN A.납입방법 IN ('3월납','3개월납')	THEN A.납입회차 * 3
											WHEN A.납입방법 IN ('6월납','6개월납')	THEN A.납입회차 * 6
											WHEN A.납입방법 IN ('36회납')			THEN A.납입회차 * 36
											ELSE
												A.납입회차
											END
								ELSE
									CASE	WHEN @n납입회차계산여부 = '1' AND (ISNULL(A.납입회차, 0) = 0 OR ISNULL(A.최종월도, '') NOT IN ('', '0', '000000', '999912')) AND ISDATE(G.계약일자) = 1
											THEN
												-- 2017.10.19 최종월도가 없는 경우도 존재하여 일단 없는 경우는 원데이터 납입회차로 설정
												CASE	WHEN ISNULL(A.최종월도, '') <> ''
												THEN
													(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
												ELSE
													A.납입회차
												END
											ELSE
												CASE	WHEN @n최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1 AND ((ISNULL(A.납입회차, '') = '' OR A.납입회차 = 0))
														THEN
															(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
														ELSE
															CASE	WHEN ISNULL(A.납입방법, '') NOT IN ('', '월납') AND ISDATE(A.계약일자) = 1 AND ISNULL(A.최종월도, '') NOT IN ('', '0', '000000', '999912')
																	THEN
																		(DATEDIFF(MONTH, A.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
																	ELSE
																		A.납입회차
																	END
														END
											END
								END
	FROM	#계약_수금업로드_TEMP AS A
			INNER JOIN 계약마스터 AS G (NOLOCK)
			ON A.보험사코드 = G.보험사코드
			AND A.증권번호 = G.증권번호

	-- 2)-3 계약상태, 수금상태 값 반영
	UPDATE	A
	SET		계약상태	= CASE	WHEN ((월차 <= 0 AND 입금보험료 >= 0) OR (월차 = 1 AND 입금보험료 = 0))
								THEN
									'IS01'
								WHEN ((월차  = 1 AND 입금보험료 >= 0) OR (월차 = 2))
								THEN
									'IS02'
								WHEN ((월차  > 2))
								THEN
									'IS03'
								ELSE
									''
								END

	,		수금상태	= CASE	WHEN (업적년월 <= 최종월도 OR 입금보험료 > 0 OR 최종입금일 >= 업적년월)
								THEN
									'IS01'
								ELSE
									'IS02'
								END
	FROM	#계약_수금업로드_TEMP AS A

	-- 2)-4 수금사원코드 공백 제거
	UPDATE	A
	SET		수금인사원코드 = REPLACE(수금인사원코드, ' ', '')
	FROM	#계약_수금업로드_TEMP AS A


	-- 입금보험료, 계약상태, 수금상태 -> 당월수금마감 기준으로 재반영
	-- (최종입금일이 당월수금마감일을 지났으면 입금보험료를 0, 수금상태를 '미입금'으로 처리)
	UPDATE	A
	SET		입금보험료	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
								THEN
									CASE	WHEN ISDATE(최종입금일) = 1
											THEN
												CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 0 ELSE 입금보험료 END
											ELSE
												CASE WHEN 최종월도 > LEFT(@n당월수금마감일자, 6) THEN 0 ELSE 입금보험료 END
											END
								ELSE
									입금보험료
								END

	,		계약상태	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
								THEN
									CASE	WHEN ISDATE(최종입금일) = 1
											THEN
												CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 'IS02' ELSE 계약상태 END
											ELSE
												CASE WHEN 최종월도 > LEFT(@n당월수금마감일자, 6) THEN 'IS02' ELSE 계약상태 END
											END
								ELSE
									계약상태
								END

	,		수금상태	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
								THEN
									CASE	WHEN ISDATE(최종입금일) = 1
											THEN
												CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 'IS02' ELSE 수금상태 END
											ELSE
												CASE WHEN 최종월도 > LEFT(@n당월수금마감일자, 6) THEN 'IS02' ELSE 수금상태 END
											END
								ELSE
									수금상태
								END
	FROM	#계약_수금업로드_TEMP AS A

	-- 흥국화재
	IF @보험사코드 = 'ISR208'
	BEGIN
		UPDATE	A
		SET		최종월도	= CASE	WHEN 납입방법 <> '월납'
									THEN
										CASE	WHEN @n최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
												THEN
													CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112)
												ELSE
													ISNULL(A.최종월도, '')
												END
									ELSE
										ISNULL(A.최종월도, '')
									END

		FROM	#계약_수금업로드_TEMP AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = G.증권번호
	END

	
    -- 다건 처리
	-- 동양생명(ISR103), KDB생명(ISR105), DGB생명(ISR113), 동부화재(ISR202), 메리츠화재(ISR205), 한화손보(ISR206), 현대해상(ISR207), 롯데손보(ISR209), 농협손보(ISR212)
	IF @보험사코드 IN ('ISR103', 'ISR105', 'ISR113', 'ISR202', 'ISR205', 'ISR206', 'ISR207', 'ISR209', 'ISR212')
	BEGIN
		INSERT INTO	#계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자, 수금인사용인코드, 수금인사원코드, 수금인사원명
					, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
					, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분
					, 최종월도비매칭수, 최종입금일비매칭수, 납입회차비매칭수, 입금보험료비매칭수, 수금인사용인코드비매칭수, 수금인사원코드비매칭수
					, 계약자명비매칭수, 이체일자비매칭수, 계약자연락처비매칭수, 도래회차비매칭수, 납입방법비매칭수, 계약상태비매칭수, 계약상세상태비매칭수, 총비매칭횟수)
		SELECT	A.업적년월						AS 업적년월
		,		A.보험사코드					AS 보험사코드
		,		A.증권번호						AS 증권번호

				-- 납입회차
		,		CASE	WHEN @보험사코드 = 'ISR209'
						THEN
							-- 롯데손보 입금일자가 없는 경우 회차 - 1
							CASE	WHEN B.DATA_TYPE = 'MAX'
									THEN
										MAX(ISNULL(CONVERT(INT, A.납입회차), 0))
									WHEN B.DATA_TYPE = 'SHAKE'
									THEN
										(	SELECT	MAX(CONVERT(INT,납입회차)) 
											FROM	#계약_수금업로드_TEMP WITH (NOLOCK)
											WHERE	업적년월				= A.업적년월 
											AND		보험사코드				= A.보험사코드
											AND		증권번호				= A.증권번호
											AND		ISNULL(최종입금일, '')	<> ''	)
									ELSE
										MIN(ISNULL(CONVERT(INT, A.납입회차), 0))
									END
						ELSE
							CASE	WHEN B.DATA_TYPE = 'MAX'
									THEN
										MAX(ISNULL(CONVERT(INT, A.납입회차), 0))
									WHEN B.DATA_TYPE = 'SHAKE'
									THEN
										(	SELECT	MAX(CONVERT(INT,납입회차))
											FROM	#계약_수금업로드_TEMP WITH (NOLOCK)
											WHERE	업적년월				= A.업적년월
											AND		보험사코드				= A.보험사코드
											AND		증권번호				= A.증권번호
											AND		ISNULL(최종입금일, '')	<> ''	)
									ELSE
										MIN(ISNULL(CONVERT(INT, A.납입회차), 0))
									END
						END						AS 납입회차

		,		MAX(A.일련번호)					AS 일련번호
		,		MAX(A.수금반영일자)				AS 수금반영일자

		-- 수금사용인코드
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.수금인사용인코드)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
						 									FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
						 									WHERE	C.업적년월	= B.업적년월
						 									AND		C.보험사코드 = B.보험사코드
						 									AND		C.증권번호 = B.증권번호
															AND		C.최종월도 = (	SELECT	MAX(D.최종월도)
						 															FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
						 															WHERE	D.업적년월		= C.업적년월
						 															AND		D.보험사코드	= C.보험사코드
						 															AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							(	SELECT	MAX(B.수금인사용인코드)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월					= A.업적년월
								AND		B.보험사코드				= A.보험사코드
								AND		B.증권번호					= A.증권번호
								AND		ISNULL(B.최종입금일, '')	= ISNULL((	SELECT	MAX(C.최종입금일)
																				FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
																				WHERE	C.업적년월					= B.업적년월
																				AND		C.보험사코드				= B.보험사코드
																				AND		C.증권번호					= B.증권번호
																				AND		ISNULL(C.최종입금일, '')	<> ''	), '')	)
						END						AS 수금인사용인코드

		-- 수금사원코드
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.수금인사원코드)
								FROM	#계약_수금업로드_TEMP  B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT MAX(C.납입회차)
						 									FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
						 									WHERE	C.업적년월		= B.업적년월
						 									AND		C.보험사코드	= B.보험사코드
						 									AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
						 																FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
						 																WHERE	D.업적년월	= C.업적년월
						 																AND		D.보험사코드 = C.보험사코드
						 																AND		D.증권번호 = C.증권번호	)	)	)
						ELSE
							(	SELECT	MAX(B.수금인사원코드)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.최종입금일	= (	SELECT	MAX(C.최종입금일)
															FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
															WHERE	C.업적년월					= B.업적년월
															AND		C.보험사코드				= B.보험사코드
															AND		C.증권번호					= B.증권번호
															AND		ISNULL(C.최종입금일, '')	<> ''	)	)
						END						AS 수금인사원코드
		
		-- 수금인사원명
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.수금인사원명)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월	= A.업적년월
								AND		B.보험사코드 = A.보험사코드
								AND		B.증권번호 = A.증권번호
								AND		B.납입회차 = (	SELECT	MAX(C.납입회차)
														FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
														WHERE	C.업적년월		= B.업적년월
														AND		C.보험사코드	= B.보험사코드
														AND		C.증권번호		= B.증권번호
														AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
						 															FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
						 															WHERE	D.업적년월		= C.업적년월
						 															AND		D.보험사코드	= C.보험사코드
						 															AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							MAX(A.수금인사원명)
						END						AS 수금인사원명

		,		MAX(A.계약자명)					AS 계약자명
		,		MAX(A.계약자연락처)				AS 계약자연락처

		-- 보험료
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.보험료)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
						 									FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
						 									WHERE	C.업적년월		= B.업적년월
						 									AND		C.보험사코드	= B.보험사코드
						 									AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
						 																FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
						 																WHERE	D.업적년월		= C.업적년월
						 																AND		D.보험사코드	= C.보험사코드
						 																AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 현대해상은 입금보험료로
							CASE	WHEN @보험사코드 = 'ISR207'
									THEN
										CASE	WHEN B.DATA_TYPE = 'MAX'
												THEN
													MAX(ISNULL(A.보험료, 0))
												WHEN B.DATA_TYPE = 'SHAKE'
												THEN
													(	SELECT	MAX(보험료)
														FROM	#계약_수금업로드_TEMP WITH (NOLOCK)
														WHERE	업적년월				= A.업적년월
														AND		보험사코드				= A.보험사코드
														AND		증권번호				= A.증권번호
														AND		ISNULL(최종입금일, '')	<> ''	)
												ELSE
													-- 2017.01.18 이희정과장
													MAX(보험료)
												END
									ELSE
										CASE	WHEN @보험사코드 = 'ISR209'
												THEN
													-- 롯데손보
													CASE	WHEN B.DATA_TYPE = 'MAX'
															THEN
																MAX(보험료)
															WHEN B.DATA_TYPE = 'SHAKE'
															THEN
																MAX(보험료)
															ELSE
																(	SELECT	MAX(B.보험료)
																	FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
																	WHERE	B.업적년월		= A.업적년월
																	AND		B.보험사코드	= A.보험사코드
																	AND		B.증권번호		= A.증권번호
																	AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
						 																		FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
						 																		WHERE	C.업적년월		= B.업적년월
						 																		AND		C.보험사코드	= B.보험사코드
						 																		AND		C.증권번호		= B.증권번호	)	)
															END
												ELSE
													CASE	WHEN @보험사코드 = 'ISR205'
															THEN
																-- 메리츠화재
																CASE	WHEN B.DATA_TYPE = 'MAX'
																		THEN
																			MAX(A.보험료)
																		WHEN B.DATA_TYPE = 'SHAKE'
																		THEN
																			MAX(A.보험료)
																		ELSE
																			MIN(A.보험료)
																		END
															ELSE
																MAX(A.보험료)
															END
												END
									END
						END						AS 보험료

		-- 입금보험료
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.입금보험료)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
															FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
															WHERE	C.업적년월		= B.업적년월
															AND		C.보험사코드	= B.보험사코드
															AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
																						FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
																						WHERE	D.업적년월		= C.업적년월
																						AND		D.보험사코드	= C.보험사코드
																						AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							CASE	WHEN @보험사코드 = 'ISR207'
									THEN
										-- 현대해상은 입금일 체크함
										CASE	WHEN B.DATA_TYPE = 'MAX'
												THEN
													CASE	WHEN SUM(ISNULL(A.입금보험료, 0)) = 0
															THEN
																0
															ELSE
																MAX(ISNULL(A.입금보험료, 0))
															END
												WHEN B.DATA_TYPE = 'SHAKE'
												THEN
													CASE	WHEN SUM(ISNULL(A.입금보험료, 0)) = 0
															THEN
																0
															ELSE
																(	SELECT	MAX(입금보험료)
																	FROM	#계약_수금업로드_TEMP WITH (NOLOCK)
																	WHERE	업적년월				= A.업적년월
																	AND		보험사코드				= A.보험사코드
																	AND		증권번호				= A.증권번호
																	AND		ISNULL(최종입금일, '')	<> ''	)
															END
												ELSE
													0
												END
									ELSE
										CASE	WHEN B.DATA_TYPE = 'MAX'
												THEN
													MAX(ISNULL(A.보험료, 0))
												WHEN B.DATA_TYPE = 'SHAKE'
												THEN
													(	SELECT	MAX(보험료)
														FROM	#계약_수금업로드_TEMP WITH (NOLOCK)
														WHERE	업적년월	= A.업적년월
														AND		보험사코드	= A.보험사코드
														AND		증권번호	= A.증권번호	)
												ELSE
													0
												END
									END
						END						AS 입금보험료

		,		MAX(A.계약일자)					AS 계약일자
		,		MAX(A.도래회차)					AS 도래회차

		-- 최종월도
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(ISNULL(A.최종월도, 0))
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(최종월도)
								FROM	#계약_수금업로드_TEMP  WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(ISNULL(A.최종월도, 0))
						END						AS 최종월도

		-- 최종입금일
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							(	SELECT	MAX(B.최종입금일)
								FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
						 									FROM	#계약_수금업로드_TEMP AS C WITH (NOLOCK)
						 									WHERE	C.업적년월		= B.업적년월
						 									AND		C.보험사코드	= B.보험사코드
						 									AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
						 																FROM	#계약_수금업로드_TEMP AS D WITH (NOLOCK)
						 																WHERE	D.업적년월	= C.업적년월
						 																AND		D.보험사코드 = C.보험사코드
						 																AND		D.증권번호 = C.증권번호	)	)	)
						ELSE
							CASE	WHEN @보험사코드 = 'ISR207'
									THEN
										(	SELECT	MAX(B.최종입금일)
											FROM	#계약_수금업로드_TEMP AS B WITH (NOLOCK)
											WHERE	B.업적년월				= @업적년월
											AND		B.보험사코드			= @보험사코드
											AND		B.증권번호				= A.증권번호
											AND		ISNULL(B.입금보험료, 0)	<> 0	)
									ELSE
										MAX(A.최종입금일)
									END
						END						AS 최종입금일

		,		MAX(A.수금방법)					AS 수금방법
		,		MAX(A.납입방법)					AS 납입방법
		,		MAX(A.이체일자)					AS 이체일자

		-- 원수사계약상태
		,		MAX(ISNULL(원수사계약상태, ''))	AS 원수사계약상태

		-- 반영_계약상태 및 반영_계약상세상태
		,		MAX(반영_계약상태)				AS 반영_계약상태
		,		MAX(반영_계약상세상태)			AS 반영_계약상세상태

		-- 수금상태
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(A.수금상태)
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(수금상태)
								FROM	#계약_수금업로드_TEMP  WITH (NOLOCK)
								WHERE	업적년월	= A.업적년월
								AND		보험사코드 = A.보험사코드
								AND		증권번호 = A.증권번호
								AND		ISNULL(최종입금일, '') <> ''	)
						ELSE
							'IS02'
						END						AS 수금상태

		,		''								AS 계약상태
		,		''								AS 계약반영여부
		,		''								AS 계약미반영사유
		,		@등록사원코드					AS 등록사원코드
		,		''								AS 최종반영처리구분

		,		0								AS 최종월도비매칭수
		,		0								AS 최종입금일비매칭수
		,		0								AS 납입회차비매칭수
		,		0								AS 입금보험료비매칭수
		,		0								AS 수금인사용인코드비매칭수
		,		0								AS 수금인사원코드비매칭수
		,		0								AS 계약자명비매칭수
		,		0								AS 이체일자비매칭수
		,		0								AS 계약자연락처비매칭수
		,		0								AS 도래회차비매칭수
		,		0								AS 납입방법비매칭수
		,		0								AS 계약상태비매칭수
		,		0								AS 계약상세상태비매칭수
		,		0								AS 총비매칭횟수
		FROM	#계약_수금업로드_TEMP AS A WITH (NOLOCK)
				INNER JOIN (	SELECT	A.업적년월
								,		A.보험사코드
								,		A.증권번호
								,		CASE	WHEN A.보험사코드 IN ('ISR101', 'ISR102', 'ISR203')															THEN 'MAX'
												-- 다건 중 입금일자 최소 한개이상 있는 경우
												WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) > 0										THEN 'SHAKE'
												-- 다건중 모두 최종입금일이 있는 경우
												WHEN (ISNULL(SUM(EMPTY_DATA), 0) = 0 AND ISNULL(SUM(FULL_DATA), 0) > 0)										THEN 'MAX'
												-- 다건중 모두 최종입금일이 없는 경우
												WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.입금보험료), 0) > 0	THEN 'MAX'
												WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.입금보험료), 0) <= 0	THEN 'MIN'
												END AS DATA_TYPE
								FROM	(	SELECT	업적년월
											,		보험사코드
											,		증권번호
											,		입금보험료
											,		CASE WHEN ISNULL(최종입금일, '') = '' THEN 1 ELSE 0 END AS EMPTY_DATA
											,		CASE WHEN ISNULL(최종입금일, '') = '' THEN 0 ELSE 1 END AS FULL_DATA
											FROM	#계약_수금업로드_TEMP	) AS A
								GROUP BY A.업적년월, A.보험사코드, A.증권번호	) AS B
				ON A.업적년월 = B.업적년월
				AND A.보험사코드 = B.보험사코드
				AND A.증권번호 = B.증권번호

				LEFT OUTER JOIN SY_HRCODE AS s2 (NOLOCK)
				ON s2.CL_CODE = 'IS43'
				AND s2.CD_CODE = A.수금상태

				LEFT OUTER JOIN SY_HRCODE AS s3 (NOLOCK)
				ON s3.CL_CODE = 'IS100'
				AND s3.CD_CODE = A.계약상태
		GROUP BY A.업적년월, A.보험사코드, A.증권번호, B.DATA_TYPE

		-- 수금상태 및 계약상태 업데이트
		UPDATE	A
		SET		수금상태	= 'IS02'
		,		계약상태	= 'IS02'
		FROM	#계약_수금마스터 AS A
		WHERE	ISNULL(최종입금일, '') = ''

		-- 입금보험료, 계약상태, 수금상태, 납입회차 업데이트
		UPDATE	A
		SET		입금보험료	= CASE	WHEN @n전월수금마감계산여부 = '1' AND LEN(@n전월수금마감일자) = 8
									THEN
										CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @n전월수금마감일자
												THEN
													0
												ELSE
													A.입금보험료
												END
											ELSE
												A.입금보험료 
											END

		,		계약상태	= CASE	WHEN @n전월수금마감계산여부 = '1' AND LEN(@n전월수금마감일자) = 8
									THEN
										CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @n전월수금마감일자
												THEN
													'IS02'
												ELSE
													CASE	WHEN @보험사코드 = 'ISR114'
															THEN
																-- 라이나생명 기존 유지
																CASE	WHEN LEN(최종입금일) = 8 AND 업적년월 > LEFT(최종입금일, 6)
																		THEN
																			'IS02'
																		ELSE
																			CASE	WHEN ISNULL(A.최종입금일, '') = ''
																					THEN
																						'IS02'
																					ELSE
																						'IS01'
																					END
																		END
															ELSE
																CASE	WHEN ISNULL(A.최종입금일, '') = ''
																		THEN
																			'IS02'
																		ELSE
																			'IS01'
																		END	
															END
																
												END
									ELSE
										A.계약상태
									END

		,		수금상태	= CASE	WHEN @n전월수금마감계산여부 = '1' AND LEN(@n전월수금마감일자) = 8
									THEN
										CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @n전월수금마감일자
												THEN
													'IS02'
												ELSE
													CASE	WHEN @보험사코드 = 'ISR114'
															THEN
																-- 라이나생명 기존 유지
																CASE	WHEN LEN(최종입금일) = 8 AND 업적년월 > LEFT(최종입금일, 6)
																		THEN
																			'IS02'
																		ELSE
													 						CASE	WHEN ISNULL(A.최종입금일,'') = ''
													 								THEN
																						'IS02'
													 								ELSE
																						'IS01'
													 								END
													 				END
															ELSE
																CASE	WHEN ISNULL(A.최종입금일,'') = ''
													 					THEN
																			'IS02'
													 					ELSE
																			'IS01'
													 					END
															END
												END
									ELSE
										A.수금상태
									END

		-- 비월납인 경우는 계약일자와 업적년월 기준으로 납입회차를 계산함
		,		납입회차	= CASE	WHEN @보험사코드 IN ('ISR202', 'ISR205', 'ISR207', 'ISR208', 'ISR209')
									THEN
										CASE	WHEN A.납입방법 IN ('년납','연납')		THEN A.납입회차 * 12
												WHEN A.납입방법 IN ('2월납', '2개월납')	THEN A.납입회차 * 2
												WHEN A.납입방법 IN ('3월납', '3개월납')	THEN A.납입회차 * 3
												WHEN A.납입방법 IN ('6월납', '6개월납')	THEN A.납입회차 * 6
												WHEN A.납입방법 IN ('36회납')			THEN A.납입회차 * 36
												ELSE
													A.납입회차
												END
									ELSE
										CASE	WHEN @보험사코드 = 'ISR105'
												THEN
													(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
												ELSE
													CASE	WHEN @n납입회차계산여부 = '1' AND (ISNULL(A.납입회차, 0) = 0 OR ISNULL(A.최종월도, '') NOT IN ('', '0', '000000', '999912')) AND ISDATE(G.계약일자) = 1
															THEN
																-- 2017.10.19 최종월도가 없는 경우도 존재하여 일단 없는 경우는 납입회차를 1로 설정하게 함
																CASE	WHEN ISNULL(A.최종월도, '') <> ''
																		THEN
																			(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
																		ELSE
																			A.납입회차
																		END
															ELSE
																CASE	WHEN @n최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1 AND ISNULL(A.납입회차, 0) = 0
																		THEN
																			(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
																		ELSE
																			CASE	WHEN A.납입방법 <> '월납' AND ISDATE(A.계약일자) = 1 AND ISNULL(A.최종월도, '') NOT IN ('','000000', '999912')
																					THEN
																						(DATEDIFF(MONTH, A.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.최종월도 + '01', A.업적년월 + '01')
																					ELSE
																						A.납입회차
																					END
																		END
															END
												END
									END
		FROM	#계약_수금마스터 AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = REPLACE(G.증권번호, '-', '')
		WHERE	CASE @보험사코드	WHEN 'ISR103' THEN '0'
									WHEN 'ISR205' THEN '0'
									WHEN 'ISR206' THEN '0'
									WHEN 'ISR202' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE ISNULL(최종입금일, '') END
		<>
				CASE @보험사코드	WHEN 'ISR103' THEN '1'
									WHEN 'ISR205' THEN '1'
									WHEN 'ISR206' THEN '1'
									WHEN 'ISR202' THEN '1'
									WHEN 'ISR207' THEN '1'
									WHEN 'ISR209' THEN '1'
									ELSE '' END
			
		-- 입금보험료, 계약상태, 수금상태 계산
		UPDATE	A
		SET		입금보험료	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
									THEN
										CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 0 ELSE 입금보험료 END
									ELSE
										입금보험료
									END
		,		계약상태	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
									THEN
										CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 'IS02' ELSE 계약상태 END
									ELSE
										계약상태
									END
		,		수금상태	= CASE	WHEN @n당월수금마감계산여부 = '1' AND LEN(@n당월수금마감일자) = 8
									THEN
										CASE WHEN 최종입금일 > @n당월수금마감일자 THEN 'IS02' ELSE 수금상태 END
									ELSE
										수금상태
									END
		FROM	#계약_수금마스터 AS A
		WHERE	CASE @보험사코드	WHEN 'ISR202' THEN '0'
									WHEN 'ISR205' THEN '0'
									WHEN 'ISR206' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE ISNULL(최종입금일, '') END
		<>
				CASE @보험사코드	WHEN 'ISR202' THEN '1'
									WHEN 'ISR205' THEN '0'
									WHEN 'ISR206' THEN '1'
									WHEN 'ISR207' THEN '1'
									WHEN 'ISR209' THEN '1'
									ELSE '' END

		-- 동부화재, 현대해상, 롯데손보의 수금상태가 미입금이면 최종월도 계산여부에 따라 최종월도 재계산
		UPDATE	A
		SET		최종월도	= CASE	WHEN @n최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
									THEN
										CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112) 
									ELSE
										ISNULL(A.최종월도, '')
									END
		FROM	#계약_수금마스터 AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = REPLACE(G.증권번호, '-', '')
		WHERE	A.수금상태 = 'IS02'
		AND		CASE @보험사코드	WHEN 'ISR202' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE '1' END
		=
				CASE @보험사코드	WHEN 'ISR202' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE '0' END

		-- 롯데손보의 수금상태가 미입금이면, 회차 -1, 최종월도 -1
		UPDATE	A
		SET		납입회차 = 납입회차 - 1
		FROM	#계약_수금마스터 AS A
		WHERE	수금상태 = 'IS02'
		AND		ISNULL(최종입금일, '') = ''
		AND		CASE @보험사코드 WHEN 'ISR209' THEN '0' ELSE '1' END
		=		CASE @보험사코드 WHEN 'ISR209' THEN '0' ELSE '0' END

		-- 수금인 정리
		UPDATE	A
		SET		수금인사원코드 = B.사원코드
		,		수금인사원명   = C.사원명
		FROM	#계약_수금마스터 AS A
				INNER JOIN 사원_사용인코드 AS B (NOLOCK)
				ON A.보험사코드 = B.보험사코드
				AND A.수금인사용인코드 = B.사용인코드

				INNER JOIN 사원마스터 AS C (NOLOCK)
				ON B.사원코드 = C.사원코드
	END
	ELSE
	BEGIN
		/*
			3) "#계약_수금업로드_TEMP" 데이터로 수금 반영처리구분을 위해 "#계약_수금업로드_1" 으로 재생성
		*/
		INSERT INTO	#계약_수금업로드_1(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분)
		SELECT	업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드

				-- 수금 최종반영 시 수금마스터 테이블에 반영할 상태값 만들기
				, CASE WHEN (SELECT COUNT(*) FROM #계약_수금업로드_TEMP WHERE 업적년월 = A.업적년월 AND 증권번호 = A.증권번호 AND 보험사코드 = A.보험사코드 AND 입금보험료 > 0) > 0 THEN 'A01'
				  ELSE 'A02' END AS 최종반영처리구분
		FROM	#계약_수금업로드_TEMP AS A
		ORDER BY 증권번호, 납입회차, 입금보험료

		/*
			4) "#계약_수금업로드_1" 데이터에서 규칙에 따라 걸러내어 "#계약_수금업로드_2" 으로 재생성
			-> 입금보험료가 있는 것으로 처리된 데이터 -> 가장 큰 최종월도
			-> 입금보험료가 없는 것으로 처리된 데이터 -> 가장 작은 최종월도
		*/
		INSERT INTO	#계약_수금업로드_2(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분)
		SELECT	업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분
		FROM	#계약_수금업로드_1 AS A
		WHERE	최종월도 = CASE WHEN 최종반영처리구분 = 'A01' THEN (SELECT MAX(최종월도) FROM #계약_수금업로드_1 WHERE 업적년월 = A.업적년월 AND 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호)
						   ELSE (SELECT min(최종월도) FROM #계약_수금업로드_1 WHERE 업적년월 = A.업적년월 AND 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호) END

		/*
			5) "#계약_수금업로드_2" 데이터에서 입금보험료가 가장 큰 것만 걸러내어 "#계약_수금업로드_최종" 으로 재생성
			-> 변경 2016.12.07 최종월도, 납입회차 0 이 아닌것
		*/
		INSERT INTO	#계약_수금업로드_최종(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분)
		SELECT	업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자
				, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차
				, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태
				, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분
		FROM	#계약_수금업로드_2 AS A
		WHERE	입금보험료 = (SELECT MAX(입금보험료) FROM #계약_수금업로드_2 WHERE 업적년월 = A.업적년월 AND 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호)

		/*
			6) "#계약_수금업로드_최종" 데이터에서 최종적으로 수금마스터에 넣을 데이터 재생성
		*/
		INSERT INTO	#계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분
				, 최종월도비매칭수, 최종입금일비매칭수, 납입회차비매칭수, 입금보험료비매칭수
				, 수금인사용인코드비매칭수, 수금인사원코드비매칭수, 계약자명비매칭수
				, 이체일자비매칭수, 계약자연락처비매칭수, 도래회차비매칭수, 납입방법비매칭수
				, 계약상태비매칭수, 계약상세상태비매칭수, 총비매칭횟수)
		SELECT	업적년월, 보험사코드, 증권번호, 납입회차, 일련번호, 수금반영일자, 수금인사용인코드, 수금인사원코드, 수금인사원명
				, 계약자명, 계약자연락처, 보험료, 입금보험료, 계약일자, 도래회차, 최종월도, 최종입금일, 수금방법, 납입방법, 이체일자
				, 원수사계약상태, 반영_계약상태, 반영_계약상세상태, 수금상태, 계약상태, 계약반영여부, 계약미반영사유, 등록사원코드, 최종반영처리구분
				, 0 AS 최종월도비매칭수, 0 AS 최종입금일비매칭수, 0 AS 납입회차비매칭수, 0 AS 입금보험료비매칭수
				, 0 AS 수금인사용인코드비매칭수, 0 AS 수금인사원코드비매칭수, 0 AS 계약자명비매칭수
				, 0 AS 이체일자비매칭수, 0 AS 계약자연락처비매칭수, 0 AS 도래회차비매칭수, 0 AS 납입방법비매칭수
				, 0 AS 계약상태비매칭수, 0 AS 계약상세상태비매칭수, 0 AS 총비매칭횟수		
		FROM	#계약_수금업로드_최종 AS A
		WHERE	일련번호 = (SELECT MAX(일련번호) FROM #계약_수금업로드_최종 WHERE 업적년월 = A.업적년월 AND 보험사코드 = A.보험사코드 AND 증권번호 = A.증권번호)

		--// 납입회차 처리...
		-- 롯데손보, 최종입금일에 날짜값이 없으면 납입회차를 -1 로 셋팅 (12.16)
		IF @보험사코드 = 'ISR209'
		BEGIN
			UPDATE	A
			SET		납입회차 = CASE WHEN 보험사코드 = 'ISR209' AND ISDATE(최종입금일) = 0 THEN 납입회차 - 1 ELSE 납입회차 END
			FROM	#계약_수금마스터 AS A
		END
		--// 납입회차 처리...
	END

	-- 7) 수금마스터 Insert 처리
	INSERT INTO 계약_수금마스터(
			업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 수금인사용인, 수금인사번, 수금인사원명
			, 계약일자
			, 계약자명
			, 계약자연락처, 보험료, 입금보험료, 최종월도, 최종입금일, 이체일자
			, 수금방법, 납입방법, 수금상태, 계약상태, 원수사계약상태, 최종반영처리구분, 등록사원코드, 수정사원코드)
	SELECT	업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 수금인사용인코드, 수금인사원코드, 수금인사원명
			, 계약일자
			, REPLACE(계약자명, ' ', '') AS 계약자명
			, 계약자연락처, 보험료, 입금보험료, 최종월도, 최종입금일, 이체일자
			, 수금방법, 납입방법, 수금상태, 계약상태, 원수사계약상태, 최종반영처리구분, 등록사원코드, 등록사원코드
	FROM	#계약_수금마스터
	ORDER BY 증권번호, 납입회차, 입금보험료

	-- 8) 계약마스터 UPDATE
	-- 수금사용인코드, 수금사원코드 : 업로드 되는 코드가 현재 코드와 값이 다르고, 공백인 경우에만 업데이트
	-- 계약자명 : 업로드 되는 데이터에 "*"가 포함되지 않은 경우에만 업데이트
	-- 이체일자 : 업로드 되는 데이터에 "일"이 포함되지 않은 경우와 공백이 아닌 경우에만 업데이트
	-- 각 컬럼 비매칭횟수 계산
	/*
	UPDATE	A
	SET		최종월도비매칭수			= (CASE WHEN A.최종월도 <> ISNULL(B.최종납입월도,'') THEN 1 ELSE 0 END)
	,		최종입금일비매칭수			= (CASE WHEN A.최종입금일 <> ISNULL(B.최종납입일,'') THEN 1 ELSE 0 END)
	,		납입회차비매칭수			= (CASE WHEN A.납입회차 <> ISNULL(B.최종납입회차,'') THEN 1 ELSE 0 END)
	,		입금보험료비매칭수			= (CASE WHEN A.입금보험료 <> ISNULL(B.실보험료,'') THEN 1 ELSE 0 END)
	,		수금인사용인코드비매칭수	= (CASE WHEN A.수금인사용인코드 <> ISNULL(B.수금사용인코드,'') THEN 1 ELSE 0 END)
	,		수금인사원코드비매칭수		= (CASE WHEN A.수금인사원코드 <> ISNULL(B.수금사원코드,'') THEN 1 ELSE 0 END)
	,		계약자명비매칭수			= (CASE WHEN A.계약자명 <> ISNULL(B.계약자명,'') THEN 1 ELSE 0 END)
	,		이체일자비매칭수			= (CASE WHEN A.이체일자 <> ISNULL(B.이체일자,'') THEN 1 ELSE 0 END)
	,		계약자연락처비매칭수		= (CASE WHEN A.계약자연락처 <> ISNULL(B.계약자전화번호,'') THEN 1 ELSE 0 END)
	,		도래회차비매칭수			= (CASE WHEN A.도래회차 <> ISNULL(B.도래회차,'') THEN 1 ELSE 0 END)
	,		납입방법비매칭수			= (CASE WHEN A.납입방법 <> ISNULL(B.납입주기,'') THEN 1 ELSE 0 END)
	,		계약상태비매칭수			= (CASE WHEN A.반영_계약상태 <> ISNULL(B.계약상태,'') THEN 1 ELSE 0 END)
	,		계약상세상태비매칭수		= (CASE WHEN A.반영_계약상세상태 <> ISNULL(B.계약상세상태,'') THEN 1 ELSE 0 END)
	FROM	#계약_수금마스터 AS A
			INNER JOIN 계약마스터 AS B (NOLOCK)
			ON A.보험사코드 = B.보험사코드
			AND	A.증권번호 = REPLACE(B.증권번호, '-', '')

	-- 9) 비매칭횟수 합산
	UPDATE	A
	SET		총비매칭횟수				= 최종월도비매칭수 + 최종입금일비매칭수 + 납입회차비매칭수 + 입금보험료비매칭수
										+ 수금인사용인코드비매칭수 + 수금인사원코드비매칭수 + 계약자명비매칭수
										+ 이체일자비매칭수 + 도래회차비매칭수 + 납입방법비매칭수			--계약자연락처비매칭수 + 
	FROM	#계약_수금마스터 AS A
	*/

	/*
		SELECT	총비매칭횟수, COUNT(*)
		FROM	#계약_수금마스터
		group by 총비매칭횟수
	
		SELECT	최종월도, 최종입금일, 납입회차, 입금보험료, 수금인사용인코드, 수금인사원코드, 계약자명, 이체일자, 계약자연락처, 도래회차, 납입방법
		FROM	#계약_수금마스터
	*/

	/*
		10) 보유계약 항목에 UPDATE 처리

		최종월도
		최종납입일
		납입회차
		수금인FP코드
		계약자명
		이체일
		계약자전화번호
		도래회차
		수금상태
		계약상태(2018.03.28 원수사계약상태 매칭 계약상태 값으로 반영하도록 추가)
	*/
	UPDATE	A
	SET		최종납입월도	= CASE	WHEN ISNULL(B.최종월도, '') = ''
									THEN
										A.최종납입월도
									ELSE
										B.최종월도
									END

	,		최종납입일		= CASE	WHEN ISNULL(B.최종입금일, '') = ''
									THEN
										A.최종납입일
									ELSE
										B.최종입금일
									END

	,		최종납입회차	= CASE	WHEN ISNULL(B.납입회차, '') = ''
									THEN
										A.최종납입회차
									ELSE
										B.납입회차
									END

	,		수금사용인코드	= CASE	WHEN ISNULL(A.수금사용인코드, '') <> B.수금인사용인코드
									THEN
										B.수금인사용인코드
									ELSE
										ISNULL(A.수금사용인코드, '')
									END
			 
	,		계약자명		= CASE	WHEN ISNULL(A.계약자명, '') = ''
									THEN
										B.계약자명
									ELSE
										CASE	WHEN ISNULL(B.계약자명, '') <> '' AND CHARINDEX('*', B.계약자명) = 0
												THEN
													REPLACE(B.계약자명, ' ', '')		--공백제거 2017.01.16
												ELSE
													A.계약자명
												END
									END

	,		이체일자		= CASE	WHEN ISNULL(B.이체일자, '') = '' OR ISNULL(B.이체일자, '') = '일'
									THEN
										A.이체일자
									ELSE
										B.이체일자
									END

	,		계약자전화번호	= CASE	WHEN @보험사코드 = 'ISR114'
									THEN
										A.계약자전화번호
									ELSE
										CASE	WHEN ISNULL(B.계약자연락처, '') = ''
												THEN
													A.계약자전화번호
												ELSE
													B.계약자연락처
												END
									END

	,		도래회차		= B.도래회차
	,		수금상태		= CASE	WHEN ISNULL(B.수금상태, '') = 'IS01'
									THEN
										'입금'
									WHEN ISNULL(B.수금상태, '') = 'IS02'
									THEN
										'미입금'
									ELSE
										''
									END

	-- 2018.03.28 원수사계약상태 매칭된 계약상태 값으로 Update 반영 부분 추가
	,		계약상태_원수사	= CASE	WHEN B.원수사계약상태 = ''
									THEN
										A.계약상태_원수사
									ELSE
										B.원수사계약상태
									END
	,		계약상태		= CASE	WHEN B.반영_계약상태 = ''
									THEN
										A.계약상태
									ELSE
										B.반영_계약상태
									END
	,		계약상세상태	= CASE	WHEN B.반영_계약상세상태 = ''
									THEN
										A.계약상세상태
									ELSE
										B.반영_계약상세상태
									END
	FROM	계약마스터 AS A (NOLOCK)
			INNER JOIN #계약_수금마스터 AS B
			ON A.보험사코드 = B.보험사코드
			AND	REPLACE(A.증권번호, '-', '') = B.증권번호
	--WHERE	총비매칭횟수 > 0
	
	-- 11) 수금인 사원코드가 시스템에 등록되어 있는 경우만
	UPDATE	A
	SET		수금사원코드	= CASE	WHEN ISNULL(A.수금사원코드, '') <> B.수금인사원코드			--OK
									THEN
										B.수금인사원코드
									ELSE
										ISNULL(A.수금사원코드, '')
									END

	,		수정사원코드	= @등록사원코드
	,		수정일자		= GETDATE()
	FROM	계약마스터 AS A (NOLOCK)
			INNER JOIN #계약_수금마스터 AS b
			ON A.보험사코드 = B.보험사코드
			AND	REPLACE(A.증권번호, '-', '') = B.증권번호
			AND B.수금인사원코드 IS NOT NULL -- 수금인 사원코드가 없는 경우 보유계약에 수금사원코드를 UPDATE를 하지 않음
	--WHERE	총비매칭횟수 > 0

	-- 12) 매칭된 건은 반영여부 'Y'
	UPDATE	A
	SET		계약반영여부	= 'Y'
	FROM	#계약_수금마스터 AS A
			INNER JOIN 계약마스터 AS B (NOLOCK)
			ON A.보험사코드 = B.보험사코드
			AND	A.증권번호 = REPLACE(B.증권번호, '-', '')
			AND A.수금인사원코드 IS NOT NULL
	--WHERE	총비매칭횟수	> 0

	-- 13) 매칭되지 않은 건은 사유 사항 입력
	UPDATE	A
	SET		계약미반영사유	= '증권번호 또는 보험사코드 비매칭'
	FROM	#계약_수금마스터 AS A
	WHERE	계약반영여부	= 'N'

	-- 14) 계약_수금업로드 테이블에 반영여부 및 계약미반영사유 UPDATE 처리
	UPDATE	A
	SET		계약반영여부	= B.계약반영여부
	,		계약미반영사유	= B.계약미반영사유
	FROM	계약_수금업로드 AS A (NOLOCK)
			INNER JOIN #계약_수금마스터 AS B
			ON A.보험사코드 = B.보험사코드
			AND	REPLACE(A.증권번호, '-', '') = B.증권번호
			AND A.일련번호 = B.일련번호
	WHERE	A.업적년월		= @업적년월
END

 
