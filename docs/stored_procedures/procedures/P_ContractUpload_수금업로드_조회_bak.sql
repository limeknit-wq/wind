
-- =============================================
-- Author:		오종민
-- Create date: 2016.04.26
-- Description:	수금업로드 조회

-- SELECT * FROM 계약_수금업로드 WHERE 보험사코드 = 'ISR108' AND 업적년월 = '201710' AND 증권번호 = '1259810110003'
-- exec P_ContractUpload_수금업로드_조회 '201612', 'ISR208', '41416219260000', '1', '1', '1', '1', '20161201', '1', '20170102'
-- exec P_ContractUpload_수금업로드_조회 '201801', 'ISR205', '', '0', '0', '0', '1', '20170228', '0', '20170102'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_조회_bak](
	@업적년월					VARCHAR(6)	= ''
	, @보험사코드				VARCHAR(15)	= ''
	, @증권번호					VARCHAR(20)	= ''

	, @납입회차계산여부			VARCHAR(1)	= ''
	, @입금보험료계산여부		VARCHAR(1)	= ''
	, @최종월도계산여부			VARCHAR(1)	= ''
	, @전월수금마감계산여부		VARCHAR(1)	= ''
	, @전월수금마감일자			VARCHAR(8)	= ''

	, @당월수금마감계산여부		VARCHAR(1)	= ''
	, @당월수금마감일자			VARCHAR(8)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT @보험사코드	= ISNULL(@보험사코드, '')
	SELECT @증권번호	= ISNULL(@증권번호, '')

	SELECT	'0'																										AS 체크
	,		A.일련번호																								AS 일련번호
	,		A.업적년월																								AS 업적년월
	,		A.수금반영일자																							AS 수금반영일자
	,		A.보험사코드																							AS 보험사코드
	,		ISNULL(s1.NM_CODE, '')																					AS 보험사명
	,		A.증권번호																								AS 증권번호
	,		''																										AS 증번다건
	,		CASE WHEN ISNULL(G.증권번호, '') = '' THEN '증번없음'				ELSE ''						END		AS 보유증번여부
	,		CASE WHEN ISNULL(G.계약일자, '') = '' THEN ISNULL(A.계약일자, '')	ELSE ISNULL(G.계약일자, '')	END		AS 계약일자
	,		A.계약자명																								AS 계약자명
	,		A.소멸일자																								AS 소멸일자
			
	-- 수금사용인코드가 없으면 비매칭수금코드로 표시
	,		CASE	WHEN ISNULL(수금인사용인, '') = ''
					THEN
						CASE	WHEN ISNULL(G.수금사용인코드, '') = ''
								THEN
									'비매칭수금코드'
								ELSE
									G.수금사용인코드
								END
					ELSE
						수금인사용인
					END																								AS 수금인사용인코드
			
	-- 수금사원코드가 없으면 비매칭코드로 표시
	,		CASE	WHEN ISNULL(b.사원코드, '') = ''
					THEN 
						CASE	WHEN ISNULL(G.수금사원코드, '') = ''
								THEN
									'←비매칭코드'
								ELSE
									G.수금사원코드
								END
					ELSE
						b.사원코드
					END																								AS 수금인사원코드

	-- 수금사원명이 없으면 비매칭사원으로 표시
	,		CASE	WHEN ISNULL(c.사원명, '') = ''
					THEN
						CASE	WHEN ISNULL(G1.사원명,'') = ''
								THEN
									'←비매칭사원'
								ELSE
									G1.사원명
								END
					ELSE
						c.사원명
					END																								AS 수금인사원명

	-- 지점명이 존재하지 않으면..
	,		CASE	WHEN ISNULL(c.지점명, '') = ''
					THEN
						ISNULL(G1.지점명, '')
					ELSE
						ISNULL(c.지점명, '')
					END																								AS 수금인점포명

	,		ISNULL(G.관리사원코드, '')																				AS 관리사원코드
	,		ISNULL(H.사원명, '')																					AS 관리사원명
	,		ISNULL(H.지점명, '')																					AS 관리점포명

	-- 실제 업로드 데이터의 보험료, 보험료 값이 0일 경우는 한화손보 외에는 보유계약 상의 보험료를 불러오도록 함
	,		CASE	WHEN ISNULL(보험료, 0) = 0
					THEN
						G.원보험료
					ELSE
						보험료
					END																								AS 보험료

	-- 실제 업로드 데이터의 입금보험료
	,		ISNULL(A.입금보험료, 0)																					AS 입금보험료
	-- 반영 시 예상 입금보험료 계산 -> 입금보험료 자동 계산 여부에 따라 계산
	,		CASE	WHEN @입금보험료계산여부 = '1'
					THEN
						CASE	WHEN ISNULL(보험료, 0) = 0
								THEN
									G.원보험료
								ELSE
									보험료
								END
					ELSE
						입금보험료
					END																								AS 반영후_입금보험료
			
	-- 실제 업로드 데이터의 최종월도
	,		ISNULL(A.최종월도, '')																					AS 최종월도
	-- 반영 시 예상 최종월도 계산
	,		CASE	WHEN @보험사코드 = 'ISR208'
					THEN
						-- 흥국화재
						CASE	WHEN ISNULL(K.계약상태, A.납입방법) <> '월납'
								THEN
									-- 비월납
									CASE	WHEN @최종월도계산여부 = '1' AND (ISNULL(최종월도, '') IN ('', '000000', '999912') AND ISDATE(G.계약일자) = 1)
											THEN
												CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, 업적년월 + '01') + 1) - 납입회차) * -1, 업적년월 + '01'), 112)
											ELSE
												최종월도
											END
								ELSE
									최종월도
								END
					ELSE
						-- 그 외의 보험사
						CASE	WHEN @최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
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
																		최종월도
																	ELSE
																		CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112)
																	END
														END
											ELSE
												-- 그 외의 보험사
												CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.납입회차) * -1, A.업적년월 + '01'), 112) 
											END
								ELSE
									ISNULL(A.최종월도, '')
								END
					END																								AS 반영후_최종월도

	-- 실제 업로드 데이터의 납입회차
	,		A.납입회차																								AS 납입회차
	,		0																										AS 반영후_납입회차

	-- 도래회차 계산
	,		CASE	WHEN ISDATE(G.계약일자) = 1
					THEN
						DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1
					ELSE
						''
					END																								AS 도래회차

	,		A.원수사계약상태																						AS 원수사계약상태
	,		dbo.UFN_GET_NMCODE('IS139', ISNULL(K1.계약상태, ''))													AS 반영후_원수사계약상태

	,		A.수금상태																								AS 수금상태
	,		CONVERT(VARCHAR(50), '')																				AS 반영후_수금상태

	,		CONVERT(VARCHAR(50), '')																				AS 수금상태명
	,		CONVERT(VARCHAR(50), '')																				AS 반영후_수금상태명

	,		A.계약상태																								AS 계약상태
	,		CONVERT(VARCHAR(50), '')																				AS 반영후_계약상태

	,		CONVERT(VARCHAR(50), '')																				AS 계약상태명
	,		CONVERT(VARCHAR(50), '')																				AS 반영후_계약상태명

	,		ISNULL(최종입금일, '')																					AS 최종입금일
	,		A.수금방법																								AS 수금방법

	,		A.납입방법																								AS 납입방법
	,		ISNULL(K.계약상태, A.납입방법)																			AS 반영후_납입방법

	,		A.이체일자																								AS 이체일자
	,		A.계약자연락처																							AS 계약자연락처
	,		A.상품명																								AS 상품명

	,		0																										AS 월차
	INTO	#계약_수금업로드
	FROM	계약_수금업로드 AS A (NOLOCK)

			LEFT OUTER JOIN 사원_사용인코드 AS B (NOLOCK)
			ON A.보험사코드 = B.보험사코드
			AND A.수금인사용인 = B.사용인코드

			LEFT OUTER JOIN 사원마스터V AS C (NOLOCK)
			ON b.사원코드 = c.사원코드
			 
			LEFT OUTER JOIN 계약마스터 AS G (NOLOCK)
			ON A.보험사코드 = G.보험사코드
			AND A.증권번호 = G.증권번호

			LEFT OUTER JOIN 사원마스터V AS G1 (NOLOCK)
			ON G.수금사원코드 = G1.사원코드

			LEFT OUTER JOIN 사원마스터V AS H (NOLOCK)
			ON G.관리사원코드 = H.사원코드 

			LEFT OUTER JOIN SY_HRCODE AS s1 (NOLOCK)
			ON s1.CL_CODE = 'IS01'
			AND s1.CD_CODE = A.보험사코드

			LEFT OUTER JOIN 계약_계약상태값관리 AS K (NOLOCK)
			ON A.보험사코드 = K.보험사코드
			AND A.납입방법 = K.원수사계약상태
			AND K.구분 = '납방'

			LEFT OUTER JOIN 계약_계약상태값관리 AS K1 (NOLOCK)
			ON A.보험사코드 = K1.보험사코드
			AND A.원수사계약상태 = K1.원수사계약상태
			AND K1.구분 = '계약'
	WHERE	A.업적년월 = @업적년월

	AND		(CASE WHEN @보험사코드 = ''	THEN '1' ELSE A.보험사코드	END)
	=		(CASE WHEN @보험사코드 = ''	THEN '1' ELSE @보험사코드	END)

	AND		(CASE WHEN @증권번호 = ''	THEN '1' ELSE A.증권번호	END)
	=		(CASE WHEN @증권번호 = ''	THEN '1' ELSE @증권번호		END)

	CREATE NONCLUSTERED INDEX idx_01 ON #계약_수금업로드(업적년월, 증권번호, 보험사코드);


	-- 월차 셋팅
	UPDATE	A
	SET		월차 = ISNULL(DATEDIFF(MONTH, 반영후_최종월도 + '01', 업적년월 + '01'), 0)
	FROM	#계약_수금업로드 AS A
	WHERE	ISDATE(반영후_최종월도 + '01') = 1

	-- 반영 시 예상 입금보험료 -> 전월수금마감 기준에 따라 값 반영
	-- 반영 시 납입회차 계산여부에 따라 값 반영
	UPDATE	A
	SET		반영후_입금보험료	= CASE	WHEN @전월수금마감계산여부 = '1' AND LEN(@전월수금마감일자) = 8
										THEN
											CASE	WHEN ISDATE(A.최종입금일) = 1
													THEN
														CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @전월수금마감일자
																THEN
																	0
																ELSE
																	A.반영후_입금보험료
																END
													ELSE
														CASE	WHEN A.업적년월 >= A.반영후_최종월도 AND A.반영후_최종월도 <= LEFT(@전월수금마감일자, 6)
																THEN
																	0
																ELSE
																	A.반영후_입금보험료
																END
													END
										ELSE
											A.반영후_입금보험료
										END

			-- 비월납인 경우는 계약일자와 업적년월 기준으로 납입회차를 계산함
	,		반영후_납입회차	= CASE	WHEN @보험사코드 IN ('ISR101', 'ISR104', 'ISR208', 'ISR210')
									THEN
										-- 교보생명, 흥국생명, 흥국화재, 삼성화재
										CASE	WHEN A.반영후_납입방법 IN ('년납','연납')		THEN A.납입회차 * 12
												WHEN A.반영후_납입방법 IN ('2월납','2개월납')	THEN A.납입회차 * 2
												WHEN A.반영후_납입방법 IN ('3월납','3개월납')	THEN A.납입회차 * 3
												WHEN A.반영후_납입방법 IN ('6월납','6개월납')	THEN A.납입회차 * 6
												WHEN A.반영후_납입방법 IN ('36회납')			THEN A.납입회차 * 36
												ELSE
													A.납입회차
												END
									ELSE
										CASE	WHEN @납입회차계산여부 = '1' AND (ISNULL(A.납입회차, 0) = 0 OR ISNULL(A.반영후_최종월도, '') NOT IN ('', '0', '000000', '999912')) AND ISDATE(G.계약일자) = 1
												THEN
													-- 2017.10.19 최종월도가 없는 경우도 존재하여 일단 없는 경우는 원데이터 납입회차로 설정
													CASE	WHEN ISNULL(A.반영후_최종월도, '') <> ''
															THEN
																(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
															ELSE
																A.납입회차
															END
												ELSE
													CASE	WHEN @최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1 AND ISNULL(A.납입회차, 0) = 0
															THEN
																(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
															ELSE
																CASE	WHEN A.반영후_납입방법 NOT IN ('', '월납') AND ISDATE(A.계약일자) = 1 AND ISNULL(A.반영후_최종월도, '') NOT IN ('', '0', '000000', '999912')
																		THEN
																			(DATEDIFF(MONTH, A.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
																		ELSE
																			A.납입회차
																		END
															END
													END
									END
	FROM	#계약_수금업로드 AS A
			INNER JOIN 계약마스터 AS G (NOLOCK)
			ON A.보험사코드 = G.보험사코드
			AND A.증권번호 = G.증권번호

	-- 반영 시 예상 계약상태, 수금상태 값
	UPDATE	A
	SET		반영후_계약상태		= CASE	WHEN ((월차 <= 0 AND 반영후_입금보험료 >= 0) OR (월차 = 1 AND 반영후_입금보험료 = 0))
										THEN
											'IS01'
										WHEN ((월차  = 1 AND 반영후_입금보험료 >= 0) OR (월차 = 2))
										THEN
											'IS02'
										WHEN ((월차  > 2))
										THEN
											'IS03'
										ELSE
											''
										END

	,		반영후_수금상태		= CASE	WHEN (업적년월 <= 반영후_최종월도 OR 반영후_입금보험료 > 0 OR 최종입금일 >= 업적년월)
										THEN
											'IS01'
										ELSE
											'IS02'
										END
	FROM	#계약_수금업로드 AS A


	-- 반영 시 예상 입금보험료, 계약상태, 수금상태 -> 당월수금마감 기준으로 재반영
	-- (최종입금일이 당월수금마감일을 지났으면 입금보험료를 0, 수금상태를 '미입금'으로 처리)
	UPDATE	A
	SET		반영후_입금보험료	= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
										THEN
											CASE	WHEN ISDATE(최종입금일) = 1
													THEN
														CASE WHEN 최종입금일 > @당월수금마감일자 THEN 0 ELSE 반영후_입금보험료 END
													ELSE
														CASE WHEN 반영후_최종월도 > LEFT(@당월수금마감일자, 6) THEN 0 ELSE 반영후_입금보험료 END
													END
										ELSE
											반영후_입금보험료
										END

	,		반영후_계약상태		= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
										THEN
											CASE	WHEN ISDATE(최종입금일) = 1
													THEN
														CASE WHEN 최종입금일 > @당월수금마감일자 THEN 'IS02' ELSE 반영후_계약상태 END
													ELSE
														CASE WHEN 반영후_최종월도 > LEFT(@당월수금마감일자, 6) THEN 'IS02' ELSE 반영후_계약상태 END
													END
										ELSE
											반영후_계약상태
										END

	,		반영후_수금상태		= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
										THEN
											CASE	WHEN ISDATE(최종입금일) = 1
													THEN
														CASE WHEN 최종입금일 > @당월수금마감일자 THEN 'IS02' ELSE 반영후_수금상태 END
													ELSE
														CASE WHEN 반영후_최종월도 > LEFT(@당월수금마감일자, 6) THEN 'IS02' ELSE 반영후_수금상태 END
													END
										ELSE
											반영후_수금상태
										END
	FROM	#계약_수금업로드 AS A

	-- 흥국화재
	IF @보험사코드 = 'ISR208'
	BEGIN
		UPDATE	A
		SET		반영후_최종월도	= CASE	WHEN A.반영후_납입방법 <> '월납'
										THEN
											CASE	WHEN @최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
													THEN
														CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.반영후_납입회차) * -1, A.업적년월 + '01'), 112)
													ELSE
														ISNULL(A.반영후_최종월도, '')
													END
										ELSE
											A.반영후_최종월도
										END
		FROM	#계약_수금업로드 AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = G.증권번호
	END


	-- 다건 처리 로직
	-- 동양생명(ISR103), KDB생명(ISR105), DGB생명(ISR113), 동부화재(ISR202), 메리츠화재(ISR205), 한화손보(ISR206), 현대해상(ISR207), 롯데손보(ISR209), 농협손보(ISR212)
	IF @보험사코드 IN ('ISR103', 'ISR105', 'ISR113', 'ISR202', 'ISR205', 'ISR206', 'ISR207', 'ISR209', 'ISR212')
	BEGIN
		SELECT	'0'																															AS 체크
		,		MAX(A.일련번호)																												AS 일련번호
		,		A.업적년월																													AS 업적년월
		,		MAX(A.수금반영일자)																											AS 수금반영일자
		,		A.보험사코드																												AS 보험사코드
		,		MAX(A.보험사명)																												AS 보험사명
		,		A.증권번호																													AS 증권번호
		,		COUNT(A.증권번호)																											AS 증번다건
		,		MAX(A.보유증번여부)																											AS 보유증번여부
		,		MAX(A.계약자명)																												AS 계약자명

		-- 수금인사용인코드
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(수금인사용인코드)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
															FROM	#계약_수금업로드 AS C WITH (NOLOCK)
															WHERE	C.업적년월		= B.업적년월
															AND		C.보험사코드	= B.보험사코드
															AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
																						FROM	#계약_수금업로드 AS D WITH (NOLOCK)
																						WHERE	D.업적년월		= C.업적년월
																						AND		D.보험사코드	= C.보험사코드
																						AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 그 외 보험사 (가장 최근 최종입금일인 데이터)
							(	SELECT	MAX(B.수금인사용인코드)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월					= A.업적년월
								AND		B.보험사코드				= A.보험사코드
								AND		B.증권번호					= A.증권번호
								AND		ISNULL(B.최종입금일, '')	= ISNULL((	SELECT	MAX(C.최종입금일)
																				FROM	#계약_수금업로드 AS C WITH (NOLOCK)
																				WHERE	C.업적년월		= B.업적년월
																				AND		C.보험사코드	= B.보험사코드
																				AND		C.증권번호		= B.증권번호
																				AND		ISNULL(C.최종입금일, '') <> ''	), '')	)
						END																													AS 수금인사용인코드

				-- 수금인사원코드
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(수금인사원코드)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT MAX(C.납입회차)
															FROM	#계약_수금업로드 AS C WITH (NOLOCK)
															WHERE	C.업적년월		= B.업적년월
															AND		C.보험사코드	= B.보험사코드
															AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
					 																	FROM	#계약_수금업로드 AS D WITH (NOLOCK)
					 																	WHERE	D.업적년월		= C.업적년월
					 																	AND		D.보험사코드	= C.보험사코드
					 																	AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 그 외 보험사 (가장 최근 최종입금일인 데이터)
							(	SELECT	MAX(B.수금인사원코드)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.최종입금일	= (	SELECT	MAX(C.최종입금일)
					 										FROM	#계약_수금업로드 AS C WITH (NOLOCK)
					 										WHERE	C.업적년월					= B.업적년월
					 										AND		C.보험사코드				= B.보험사코드
					 										AND		C.증권번호					= B.증권번호
															AND		ISNULL(C.최종입금일, '')	<> ''	)	)
				END																															AS 수금인사원코드

				-- 수금인사원명
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(수금인사원명)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
															FROM	#계약_수금업로드 AS C WITH (NOLOCK)
					 										WHERE	C.업적년월		= B.업적년월
					 										AND		C.보험사코드	= B.보험사코드
					 										AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
					 																	FROM	#계약_수금업로드 AS D WITH (NOLOCK)
					 																	WHERE	D.업적년월		= C.업적년월
					 																	AND		D.보험사코드	= C.보험사코드
					 																	AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 그 외 보험사
							MAX(A.수금인사원명)
						END																													AS 수금인사원명
				
				-- 수금인점포명
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(수금인점포명)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
															FROM	#계약_수금업로드 AS C WITH (NOLOCK)
															WHERE	C.업적년월		= B.업적년월
															AND		C.보험사코드	= B.보험사코드
															AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
																						FROM	#계약_수금업로드 AS D WITH (NOLOCK)
																						WHERE	D.업적년월		= C.업적년월
																						AND		D.보험사코드	= C.보험사코드
																						AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 그 외 보험사
							MAX(A.수금인점포명)
						END																													AS 수금인점포명

		,		MAX(A.관리사원코드)																											AS 관리사원코드
		,		MAX(A.관리사원명)																											AS 관리사원명
		,		MAX(A.관리점포명)																											AS 관리점포명

				-- 보험료
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(보험료)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
					 										FROM	#계약_수금업로드 AS C WITH (NOLOCK)
					 										WHERE	C.업적년월		= B.업적년월
					 										AND		C.보험사코드	= B.보험사코드
					 										AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
					 																	FROM	#계약_수금업로드 AS D WITH (NOLOCK)
					 																	WHERE	D.업적년월		= C.업적년월
					 																	AND		D.보험사코드	= C.보험사코드
					 																	AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							-- 그 외 보험사
							CASE	WHEN @보험사코드 = 'ISR207'
									THEN
										-- 현대해상은 입금보험료로
										CASE	WHEN B.DATA_TYPE = 'MAX'
												THEN
													MAX(ISNULL(A.보험료, 0))
												WHEN B.DATA_TYPE = 'SHAKE'
												THEN
													(	SELECT	MAX(보험료)
														FROM	#계약_수금업로드 WITH (NOLOCK)
														WHERE	업적년월				= A.업적년월
														AND		보험사코드				= A.보험사코드
														AND		증권번호				= A.증권번호
														AND		ISNULL(최종입금일, '')	<> ''	)
												ELSE
													MAX(A.보험료)
												END
									ELSE
										CASE	WHEN @보험사코드 = 'ISR209'
												THEN
													-- 롯데손보
													CASE	WHEN B.DATA_TYPE = 'MAX'
															THEN
																MAX(A.보험료)
															WHEN B.DATA_TYPE = 'SHAKE'
															THEN
																MAX(A.보험료)
															ELSE
																(	SELECT	MAX(보험료)
																	FROM	#계약_수금업로드 AS B WITH (NOLOCK)
																	WHERE	B.업적년월		= A.업적년월
																	AND		B.보험사코드	= A.보험사코드
																	AND		B.증권번호		= A.증권번호
																	AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
																								FROM	#계약_수금업로드 AS C WITH (NOLOCK)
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
						END																													AS 보험료
		,		MAX(A.입금보험료)																											AS 입금보험료

		-- 반영후_입금보험료
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	ISNULL(MAX(입금보험료), 0)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
															FROM	#계약_수금업로드 AS C WITH (NOLOCK)
															WHERE	C.업적년월		= B.업적년월
					 										AND		C.보험사코드	= B.보험사코드
					 										AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
																						FROM	#계약_수금업로드 AS D WITH (NOLOCK)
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
																	FROM	#계약_수금업로드 WITH (NOLOCK)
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
														FROM	#계약_수금업로드 WITH (NOLOCK)
														WHERE	업적년월	= A.업적년월
														AND		보험사코드	= A.보험사코드
														AND		증권번호	= A.증권번호	)
												ELSE
													0
												END
									END
						END																													AS 반영후_입금보험료
						
		,		MAX(A.계약일자)																												AS 계약일자
		,		MAX(A.소멸일자)																												AS 소멸일자

		-- 최종월도
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(ISNULL(A.최종월도, 0))
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(최종월도)
								FROM	#계약_수금업로드  WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(ISNULL(A.최종월도, 0))
						END																													AS 최종월도

		-- 반영후_최종월도
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(ISNULL(A.반영후_최종월도, 0))
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(반영후_최종월도)
								FROM	#계약_수금업로드 WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(ISNULL(A.반영후_최종월도, 0))
						END																													AS 반영후_최종월도
		,		MAX(A.도래회차)																												AS 도래회차

		-- 납입회차
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(ISNULL(CONVERT(INT, A.납입회차), 0))
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(CONVERT(INT, 납입회차)) 
								FROM	#계약_수금업로드 WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월 
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(ISNULL(CONVERT(INT, A.납입회차), 0))
						END																													AS 납입회차
				
		-- 반영후_납입회차
		,		CASE	WHEN @보험사코드 = 'ISR209'
						THEN
							-- 롯데손보 입금일자가 없는 경우 회차 - 1
							CASE	WHEN B.DATA_TYPE = 'MAX'
									THEN
										MAX(ISNULL(CONVERT(INT, A.납입회차), 0))
									WHEN B.DATA_TYPE = 'SHAKE'
									THEN
										(	SELECT	MAX(CONVERT(INT, 납입회차)) 
											FROM	#계약_수금업로드 WITH (NOLOCK)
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
										(	SELECT	MAX(CONVERT(INT, 납입회차)) 
											FROM	#계약_수금업로드 WITH (NOLOCK)
											WHERE	업적년월				= A.업적년월 
											AND		보험사코드				= A.보험사코드
											AND		증권번호				= A.증권번호
											AND		ISNULL(최종입금일, '')	<> ''	)
									ELSE
										MIN(ISNULL(CONVERT(INT, A.납입회차), 0))
									END
						END																													AS 반영후_납입회차

		-- 원수사계약상태
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(ISNULL(A.원수사계약상태, ''))
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(ISNULL(원수사계약상태,''))
								FROM	#계약_수금업로드  WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(ISNULL(A.원수사계약상태,''))
						END																													AS 원수사계약상태
		,		MAX(A.반영후_원수사계약상태)																								AS 반영후_원수사계약상태	

		-- 계약상태
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(A.계약상태)
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(계약상태)
								FROM	#계약_수금업로드 WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
						ELSE
							MIN(A.계약상태)
						END																													AS 계약상태
		,		MAX(A.계약상태명)																											AS 계약상태명

		-- 수금상태
		,		CASE	WHEN B.DATA_TYPE = 'MAX'
						THEN
							MAX(A.수금상태)
						WHEN B.DATA_TYPE = 'SHAKE'
						THEN
							(	SELECT	MAX(수금상태)
								FROM	#계약_수금업로드 WITH (NOLOCK)
								WHERE	업적년월				= A.업적년월
								AND		보험사코드				= A.보험사코드
								AND		증권번호				= A.증권번호
								AND		ISNULL(최종입금일, '')	<> ''	)
				ELSE 'IS02'
				END																															AS 수금상태
		,		MAX(A.수금상태명)																											AS 수금상태명
				
		,		MAX(A.반영후_계약상태)																										AS 반영후_계약상태
		,		MAX(ISNULL(s3.NM_CODE, ''))																									AS 반영후_계약상태명

		,		MAX(A.반영후_수금상태)																										AS 반영후_수금상태
		,		MAX(ISNULL(s2.NM_CODE, ''))																									AS 반영후_수금상태명
		
		,		CASE	WHEN @보험사코드 = 'ISR105'
						THEN
							-- KDB생명 (가장 최근 최종월도 중 가장 높은 납입회차인 데이터)
							(	SELECT	MAX(최종입금일)
								FROM	#계약_수금업로드 AS B WITH (NOLOCK)
								WHERE	B.업적년월		= A.업적년월
								AND		B.보험사코드	= A.보험사코드
								AND		B.증권번호		= A.증권번호
								AND		B.납입회차		= (	SELECT	MAX(C.납입회차)
					 										FROM	#계약_수금업로드 AS C WITH (NOLOCK)
					 										WHERE	C.업적년월		= B.업적년월
					 										AND		C.보험사코드	= B.보험사코드
					 										AND		C.증권번호		= B.증권번호
															AND		C.최종월도		= (	SELECT	MAX(D.최종월도)
					 																	FROM	#계약_수금업로드 AS D WITH (NOLOCK)
					 																	WHERE	D.업적년월		= C.업적년월
					 																	AND		D.보험사코드	= C.보험사코드
					 																	AND		D.증권번호		= C.증권번호	)	)	)
						ELSE
							CASE	WHEN @보험사코드 = 'ISR207'
									THEN
										(	SELECT	MAX(B.최종입금일)
											FROM	#계약_수금업로드 AS B WITH (NOLOCK)
											WHERE	B.업적년월				= A.업적년월
											AND		B.보험사코드			= A.보험사코드
											AND		B.증권번호				= A.증권번호
											AND		ISNULL(B.입금보험료, 0)	<> 0	)
									ELSE
										MAX(A.최종입금일)
									END
				END																															AS 최종입금일

		,		MAX(A.수금방법)																												AS 수금방법

		,		MAX(A.납입방법)																												AS 납입방법
		,		MAX(A.반영후_납입방법)																										AS 반영후_납입방법

		,		MAX(A.이체일자)																												AS 이체일자
		,		MAX(A.계약자연락처)																											AS 계약자연락처
		,		MAX(A.상품명)																												AS 상품명
		INTO	#계약_수금그룹
		FROM	#계약_수금업로드 AS A WITH (NOLOCK)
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
											FROM	#계약_수금업로드	) AS A
								GROUP BY A.업적년월, A.보험사코드, A.증권번호	) AS B
				ON A.업적년월 = B.업적년월
				AND A.보험사코드 = B.보험사코드
				AND A.증권번호 = B.증권번호
				
				LEFT OUTER JOIN SY_HRCODE AS s2 (NOLOCK)
				ON s2.CL_CODE = 'IS43'
				AND s2.CD_CODE = A.반영후_수금상태

				LEFT OUTER JOIN SY_HRCODE AS s3 (NOLOCK)
				ON s3.CL_CODE = 'IS100'
				AND s3.CD_CODE = A.반영후_계약상태
		GROUP BY A.업적년월, A.보험사코드, A.증권번호, B.DATA_TYPE

		-- 수금상태 및 계약상태 업데이트
		UPDATE	A
		SET		수금상태		= 'IS02'
		,		계약상태		= 'IS02'
		,		반영후_수금상태	= 'IS02'
		,		반영후_계약상태	= 'IS02'
		FROM	#계약_수금그룹 AS A
		WHERE	ISNULL(최종입금일, '') = ''

		CREATE NONCLUSTERED INDEX idx_02 ON #계약_수금그룹(업적년월, 증권번호, 보험사코드);

		-- 입금보험료, 계약상태, 수금상태, 납입회차 업데이트
		UPDATE	A
		SET		반영후_입금보험료	= CASE	WHEN @전월수금마감계산여부 = '1' AND LEN(@전월수금마감일자) = 8	
											THEN
												CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @전월수금마감일자
														THEN
															0
														ELSE
															A.반영후_입금보험료
														END
												ELSE
													A.반영후_입금보험료 
												END

		,		반영후_계약상태		= CASE	WHEN @전월수금마감계산여부 = '1' AND LEN(@전월수금마감일자) = 8
											THEN
												CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @전월수금마감일자
														THEN
															'IS02'
														ELSE
															CASE	WHEN @보험사코드 = 'ISR114'
																	THEN
																		-- 라이나생명 기존 유지
																		CASE	WHEN LEN(A.최종입금일) = 8 AND A.업적년월 > LEFT(A.최종입금일, 6)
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

		,		반영후_수금상태		= CASE	WHEN @전월수금마감계산여부 = '1' AND LEN(@전월수금마감일자) = 8
											THEN
												CASE	WHEN A.업적년월 >= LEFT(A.최종입금일, 6) AND A.최종입금일 <= @전월수금마감일자
														THEN
															'IS02'
														ELSE
															CASE	WHEN @보험사코드 = 'ISR114'
																	THEN
																		-- 라이나생명 기존 유지
																		CASE	WHEN LEN(A.최종입금일) = 8 AND A.업적년월 > LEFT(A.최종입금일, 6)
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
												A.수금상태
											END

		-- 비월납인 경우는 계약일자와 업적년월 기준으로 납입회차를 계산함
		,		A.반영후_납입회차	= CASE	WHEN @보험사코드 IN ('ISR202', 'ISR205', 'ISR207', 'ISR208', 'ISR209')
											THEN
												CASE	WHEN A.반영후_납입방법 IN ('년납', '연납')		THEN A.반영후_납입회차 * 12
														WHEN A.반영후_납입방법 IN ('2월납', '2개월납')	THEN A.반영후_납입회차 * 2
														WHEN A.반영후_납입방법 IN ('3월납', '3개월납')	THEN A.반영후_납입회차 * 3
														WHEN A.반영후_납입방법 IN ('6월납', '6개월납')	THEN A.반영후_납입회차 * 6
														WHEN A.반영후_납입방법 IN ('36회납')			THEN A.반영후_납입회차 * 36
														ELSE
															A.반영후_납입회차
														END
											ELSE
												CASE	WHEN @보험사코드 = 'ISR105'
														THEN
															(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
														ELSE
															CASE	WHEN @납입회차계산여부 = '1' AND (ISNULL(A.반영후_납입회차, 0) = 0 OR ISNULL(A.반영후_최종월도, '') NOT IN ('', '0', '000000', '999912')) AND ISDATE(G.계약일자) = 1
																	THEN
																		-- 2017.10.19 최종월도가 없는 경우도 존재하여 일단 없는 경우는 납입회차를 1로 설정하게 함
																		CASE	WHEN ISNULL(A.반영후_최종월도, '') <> ''
																				THEN
																					(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
																				ELSE
																					A.반영후_납입회차
																				END
																	ELSE
																		CASE	WHEN @최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1 AND ISNULL(A.반영후_납입회차, 0) = 0
																				THEN
																					(DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
																				ELSE
																					CASE	WHEN A.반영후_납입방법 <> '월납' AND ISDATE(A.계약일자) = 1 AND ISNULL(A.반영후_최종월도, '') NOT IN ('','000000', '999912')
																							THEN
																								(DATEDIFF(MONTH, A.계약일자, A.업적년월 + '01') + 1) - DATEDIFF(MONTH, A.반영후_최종월도 + '01', A.업적년월 + '01')
																							ELSE
																								A.반영후_납입회차
																							END
																				END
																	 END
														END
											END
		FROM	#계약_수금그룹 AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = G.증권번호
		WHERE	CASE @보험사코드	WHEN 'ISR103' THEN '0'
									WHEN 'ISR202' THEN '0'
									WHEN 'ISR205' THEN '0'
									WHEN 'ISR206' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE ISNULL(최종입금일, '') END
		<>
				CASE @보험사코드	WHEN 'ISR103' THEN '1'
									WHEN 'ISR202' THEN '1'
									WHEN 'ISR205' THEN '1'
									WHEN 'ISR206' THEN '1'
									WHEN 'ISR207' THEN '1'
									WHEN 'ISR209' THEN '1'
									ELSE '' END

		-- 입금보험료, 계약상태, 수금상태 계산
		UPDATE	a
		SET		반영후_입금보험료	= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
											THEN
												CASE WHEN 최종입금일 > @당월수금마감일자 THEN 0 ELSE 반영후_입금보험료 END
											ELSE
												반영후_입금보험료
											END
		,		반영후_계약상태		= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
											THEN
												CASE WHEN 최종입금일 > @당월수금마감일자 THEN 'IS02' ELSE 반영후_계약상태 END
											ELSE
												반영후_계약상태
											END
		,		반영후_수금상태		= CASE	WHEN @당월수금마감계산여부 = '1' AND LEN(@당월수금마감일자) = 8
											THEN
												CASE WHEN 최종입금일 > @당월수금마감일자 THEN 'IS02' ELSE 반영후_수금상태 END
											ELSE
												반영후_수금상태
											END
		FROM	#계약_수금그룹 AS A
		WHERE	CASE @보험사코드	WHEN 'ISR202' THEN '0'
									WHEN 'ISR205' THEN '0'
									WHEN 'ISR206' THEN '0'
									WHEN 'ISR207' THEN '0'
									WHEN 'ISR209' THEN '0'
									ELSE ISNULL(최종입금일, '') END
		<>
				CASE @보험사코드	WHEN 'ISR202' THEN '1'
									WHEN 'ISR205' THEN '1'
									WHEN 'ISR206' THEN '1'
									WHEN 'ISR207' THEN '1'
									WHEN 'ISR209' THEN '1'
									ELSE '' END

		-- 수금상태명 및 계약상태명 업데이트
		UPDATE	A
		SET		수금상태명			= ISNULL(s2.NM_CODE, '')
		,		반영후_수금상태명	= ISNULL(s3.NM_CODE, '')
		,		계약상태명			= ISNULL(s4.NM_CODE, '')
		,		반영후_계약상태명	= ISNULL(s5.NM_CODE, '')
		FROM	#계약_수금그룹 AS A
				LEFT OUTER JOIN SY_HRCODE AS s2 (NOLOCK)
				ON s2.CL_CODE = 'IS43'
				AND s2.CD_CODE = A.수금상태

				LEFT OUTER JOIN SY_HRCODE AS s3 (NOLOCK)
				ON s3.CL_CODE = 'IS43'
				AND s3.CD_CODE = A.반영후_수금상태

				LEFT OUTER JOIN SY_HRCODE AS s4 (NOLOCK)
				ON s4.CL_CODE = 'IS100'
				AND s4.CD_CODE = A.계약상태

				LEFT OUTER JOIN SY_HRCODE AS s5 (NOLOCK)
				ON s5.CL_CODE = 'IS100'
				AND s5.CD_CODE = A.반영후_계약상태
			
		-- 동부화재, 현대해상, 롯데손보의 수금상태가 미입금이면 최종월도 계산여부에 따라 최종월도 재계산
		UPDATE	A
		SET		반영후_최종월도	= CASE	WHEN @최종월도계산여부 = '1' AND ISDATE(G.계약일자) = 1
										THEN
											CONVERT(VARCHAR(6), DATEADD(MONTH, ((DATEDIFF(MONTH, G.계약일자, A.업적년월 + '01') + 1) - A.반영후_납입회차) * -1, A.업적년월 + '01'), 112)
										ELSE
											ISNULL(A.반영후_최종월도, '')
										END
		FROM	#계약_수금그룹 AS A
				INNER JOIN 계약마스터 AS G (NOLOCK)
				ON A.보험사코드 = G.보험사코드
				AND A.증권번호 = G.증권번호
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
		SET		반영후_납입회차 = 반영후_납입회차 - 1
		FROM	#계약_수금그룹 AS A
		WHERE	수금상태 = 'IS02'
		AND		ISNULL(최종입금일, '') = ''
		AND		CASE @보험사코드 WHEN 'ISR209' THEN '0' ELSE '1' END
		=		CASE @보험사코드 WHEN 'ISR209' THEN '0' ELSE '0' END

		-- 수금인 정리
		UPDATE	A
		SET		수금인사원코드 = B.사원코드
		,		수금인사원명   = c.사원명
		FROM	#계약_수금그룹 AS A
				INNER JOIN 사원_사용인코드 AS B (NOLOCK)
				ON A.보험사코드 = B.보험사코드
				AND A.수금인사용인코드 = B.사용인코드
				AND CONVERT(VARCHAR(8), GETDATE(), 112) BETWEEN B.위촉일자 AND (CASE WHEN ISNULL(B.해촉일자, '') = '' THEN '99991231' ELSE B.해촉일자 END)

				INNER JOIN 사원마스터 AS C (NOLOCK)
				ON B.사원코드 = C.사원코드

		
		-- 결과 리스트 출력
		SELECT	체크, 일련번호, 업적년월, 수금반영일자, 보험사코드, 보험사명
				, 증권번호, 증번다건, 보유증번여부, 계약자명, 수금인사용인코드, 수금인사원코드, 수금인사원명, 수금인점포명
				, 관리사원코드, 관리사원명, 관리점포명
				, 보험료, 입금보험료, 반영후_입금보험료, 계약일자, 소멸일자, 최종월도, 반영후_최종월도
				, 도래회차, 납입회차, 반영후_납입회차
				, 원수사계약상태, 반영후_원수사계약상태, 계약상태, 계약상태명, 수금상태, 수금상태명
				, 반영후_계약상태, 반영후_계약상태명
				, 반영후_수금상태, 반영후_수금상태명
				, 최종입금일, 수금방법, 납입방법, 반영후_납입방법, 이체일자, 계약자연락처, 상품명
		FROM	#계약_수금그룹
		ORDER BY 보유증번여부 DESC
	END -- END of if @보험사코드 : 'ISR103', 'ISR105', 'ISR113', 'ISR202', 'ISR205', 'ISR206', 'ISR207', 'ISR209', 'ISR212'
	ELSE
	BEGIN
		-- 결과 리스트 출력
		SELECT	체크, 일련번호, 업적년월, 수금반영일자, 보험사코드, 보험사명
				, 증권번호, 증번다건, 보유증번여부, 계약자명, 수금인사용인코드, 수금인사원코드, 수금인사원명, 수금인점포명
				, 관리사원코드, 관리사원명, 관리점포명
				, 보험료, 입금보험료, 반영후_입금보험료, 계약일자, 소멸일자, 최종월도, 반영후_최종월도
				, 도래회차, 납입회차, 반영후_납입회차
				, 원수사계약상태, 반영후_원수사계약상태, 계약상태, 계약상태명, 수금상태, 수금상태명
				, 반영후_계약상태, ISNULL(s3.NM_CODE, '') AS 반영후_계약상태명
				, 반영후_수금상태, ISNULL(s2.NM_CODE, '') AS 반영후_수금상태명
				, 최종입금일, 수금방법, 납입방법, 반영후_납입방법, 이체일자, 계약자연락처, 상품명
		FROM	#계약_수금업로드 AS A
				LEFT OUTER JOIN SY_HRCODE AS s2 (NOLOCK)
				ON s2.CL_CODE = 'IS43'
				AND s2.CD_CODE = A.반영후_수금상태

				LEFT OUTER JOIN SY_HRCODE AS s3 (NOLOCK)
				ON s3.CL_CODE = 'IS100'
				AND s3.CD_CODE = A.반영후_계약상태
		ORDER BY 보유증번여부 DESC
	END
END
