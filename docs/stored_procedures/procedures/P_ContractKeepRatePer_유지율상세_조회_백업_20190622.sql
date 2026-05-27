
-- =============================================
-- Author:		오종민
-- Create date: 2019.04.16
-- Description:	유지율 상세 계약 조회

-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000340', '', '201812', '응당', 2, 13
-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000339', '', '201902', '응당', 2, 6
-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000339', '', '201902', '확정', 2, 25

-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', '201905', '확정', 2, 25
-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '001735', '201904', '응당', 2, 2
-- EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '000064', '201901', '확정', 2, 13
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractKeepRatePer_유지율상세_조회_백업_20190622](
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@산출년월		VARCHAR(6)	= ''
	,@유지구분		VARCHAR(10)	= '' -- 확정 / 응당
	,@유지시작회차	INT			= 0
	,@유지종료회차	INT			= 0
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@산출전년월		VARCHAR(6)	= ''
		,@산출후년월	VARCHAR(6)	= ''

		,@계약시작일자	VARCHAR(8)	= ''
		,@계약종료일자	VARCHAR(8)	= ''

	-- 기존 인트라 기준으로 맞추기 위해 @산출년월 - 1
	SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)

	SET @산출전년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
	SET @산출후년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @산출년월 + '01'), 112)

	SET @점포코드	= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000001' ELSE @점포코드 END)

	IF @유지구분 = '응당'
	BEGIN
		SET @계약시작일자	= CONVERT(VARCHAR(6), DATEADD(MONTH, -@유지종료회차 + 1, @산출년월 + '01'), 112) + '01'
		SET	@계약종료일자	= (CASE	WHEN @유지시작회차 = 2
									THEN
										CONVERT(VARCHAR(8), DATEADD(DAY, -1, @산출년월 + '01'), 112)
									ELSE
										CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@유지시작회차 + 2, @산출년월 + '01'), 112)), 112)
									END)
	END
	ELSE
	BEGIN
		SET @계약시작일자	= CONVERT(VARCHAR(6), DATEADD(MONTH, -@유지종료회차 + 1, @산출전년월 + '01'), 112) + '01'
		SET	@계약종료일자	= (CASE	WHEN @유지시작회차 = 2
									THEN
										CONVERT(VARCHAR(8), DATEADD(DAY, -1, @산출전년월 + '01'), 112)
									ELSE
										CONVERT(VARCHAR(8), DATEADD(DAY, -1, CONVERT(VARCHAR(8), DATEADD(MONTH, -@유지시작회차 + 2, @산출전년월 + '01'), 112)), 112)
									END)
	END

	--SELECT	@계약시작일자 AS 계약시작일자, @계약종료일자 AS 계약종료일자

	-- 1. 대상 계약 집계
	SELECT	SW.본부명
			,SW.지점명
			,G.보험사코드
			,G.증권번호
			,G.계약일자
			,G.수정계약일자
			,G.상품명
			,G.계약자명
			,G.최종납입월도
			,G.최종납입회차
			,SH.사원코드
			,SW.사원명
			,SH.공유율
			,G.납입주기 AS 납입방법
	INTO	#계약마스터
	FROM	계약마스터 AS G
	INNER JOIN
			수수료공유자 AS SH
	ON		G.보험사코드 = SH.보험사코드
	AND		G.증권번호 = SH.증권번호
	INNER JOIN
			사원마스터V AS SW
	ON		SH.사원코드 = SW.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS ORG
	ON		SW.직상점포코드 = ORG.점포코드
	WHERE	SH.보험사코드 LIKE 'ISR1%'
	-- 확정 상세 조회하는 경우 메트라이프는 계약 집계 대상에서 제외
	AND		(CASE WHEN @유지구분 = '확정' THEN SH.보험사코드 ELSE '1' END)
	<>		(CASE WHEN @유지구분 = '확정' THEN 'ISR112' ELSE '0' END)
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE SH.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	AND		(CASE WHEN ISNULL(G.수정계약일자, '') <> '' THEN G.수정계약일자 ELSE G.계약일자 END) BETWEEN @계약시작일자 AND @계약종료일자
	AND		ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음

	CREATE NONCLUSTERED INDEX [idx_#tmp_계약마스터_00]  ON #계약마스터 ([보험사코드],[증권번호]) 

	-- 2. 대상 수금 데이터 집계
	SELECT	P.보험사코드
			,P.증권번호
			,G.사원코드
			,P.납입회차
			,P.최종월도
			,P.최종입금일
			,CONVERT(VARCHAR(4), C.ApplyYear) + (CASE WHEN C.ApplyMonth < 10 THEN '0' + CONVERT(VARCHAR(2), C.ApplyMonth) ELSE CONVERT(VARCHAR(2), C.ApplyMonth) END) AS 마감년월
	INTO	#계약_수금마스터
	FROM	계약_수금마스터 AS P
	INNER JOIN
			#계약마스터 AS G
	ON		P.보험사코드 = G.보험사코드
	AND		P.증권번호 = G.증권번호
	INNER JOIN
			Met_JEO..FP_Contract_Closing AS C
	ON		P.마감아이디 = C.ClosingID
	-- 확정 상세 조회하는 경우 메트라이프는 계약 집계 대상에서 제외
	WHERE	(CASE WHEN @유지구분 = '확정' THEN P.보험사코드 ELSE '1' END)
	<>		(CASE WHEN @유지구분 = '확정' THEN 'ISR112' ELSE '0' END)

	-- 3. 모집고에 대한 MC 1차년도 데이터 집계
	-- 1) 산출년월 기준으로 계약상태가 실효, 해약, 대체계약, 대체취소, 감액, 부활을 제외환 MC를 합산
	-- 2) 산출년월 기준으로 계약상태가 청약철회, 반송, 해지, 마감후철회, 사고소멸인 계약의 MC는 제외함
	SELECT	H.보험사코드
			,H.증권번호
			,G.사원코드
			,SUM(H.MC_1차년도) AS MC_1차년도
	INTO	#계약상태이력_모집
	FROM	계약상태이력 AS H
	INNER JOIN
			#계약마스터 AS G
	ON		H.보험사코드 = G.보험사코드
	AND		H.증권번호 = G.증권번호
	WHERE	LEFT(H.시작일자, 6) <= @산출년월
	AND		H.계약상태 NOT IN ('C07', 'C08', 'C11', 'C15')
	AND		H.계약상세상태 NOT IN ('002', '004')
	AND		NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = H.보험사코드
							AND		증권번호 = H.증권번호
							AND		LEFT(시작일자, 6) <= @산출년월
							AND		계약상태 IN ('C02', 'C04', 'C05', 'C12', 'C14')
						)
	-- 확정 상세 조회하는 경우 메트라이프는 계약 집계 대상에서 제외
	AND		(CASE WHEN @유지구분 = '확정' THEN H.보험사코드 ELSE '1' END)
	<>		(CASE WHEN @유지구분 = '확정' THEN 'ISR112' ELSE '0' END)
	GROUP BY H.보험사코드, H.증권번호, G.사원코드

	-- 4. 유지고에 대한 MC_1차년도 데이터 집계
	-- 1) 산출년월 기준 계약상태가 정상, 감액인 것만 가져오는데.. 정상 외의 성적은 회차 + 1한 미유지 회차에 환수율 만큼 계산하여 합산
	-- 2) 산출년월 기준으로 계약상태가 청약철회, 반송, 해지, 마감후철회, 사고소멸인 계약의 MC는 제외함
	SELECT	H.보험사코드
			,H.증권번호
			,G.사원코드
			,SUM(CASE	WHEN H.계약상태 = 'C01' AND H.계약상세상태 = '001'
						THEN
							H.MC_1차년도
						ELSE
							FLOOR((
									CASE H.회차 + 1	WHEN 2 THEN H.MC_1차년도 / R.RATE02
													WHEN 3 THEN H.MC_1차년도 / R.RATE03
													WHEN 4 THEN H.MC_1차년도 / R.RATE04
													WHEN 5 THEN H.MC_1차년도 / R.RATE05
													WHEN 6 THEN H.MC_1차년도 / R.RATE06
													WHEN 7 THEN H.MC_1차년도 / R.RATE07
													WHEN 8 THEN H.MC_1차년도 / R.RATE08
													WHEN 9 THEN H.MC_1차년도 / R.RATE09
													WHEN 10 THEN H.MC_1차년도 / R.RATE10
													WHEN 11 THEN H.MC_1차년도 / R.RATE11
													WHEN 12 THEN H.MC_1차년도 / R.RATE12
													WHEN 13 THEN H.MC_1차년도 / R.RATE13
													WHEN 14 THEN H.MC_1차년도 / R.RATE14
													WHEN 15 THEN H.MC_1차년도 / R.RATE15
													WHEN 16 THEN H.MC_1차년도 / R.RATE16
													WHEN 17 THEN H.MC_1차년도 / R.RATE17
													WHEN 18 THEN H.MC_1차년도 / R.RATE18
													WHEN 19 THEN H.MC_1차년도 / R.RATE19
													WHEN 20 THEN H.MC_1차년도 / R.RATE20
													WHEN 21 THEN H.MC_1차년도 / R.RATE21
													WHEN 22 THEN H.MC_1차년도 / R.RATE22
													WHEN 23 THEN H.MC_1차년도 / R.RATE23
													WHEN 24 THEN H.MC_1차년도 / R.RATE24
													ELSE 0 END
								) * 100.0)
						END) AS MC_1차년도
	INTO	#계약상태이력_유지
	FROM	계약상태이력 AS H
	INNER JOIN
			#계약마스터 AS G
	ON		H.보험사코드 = G.보험사코드
	AND		H.증권번호 = G.증권번호
	INNER JOIN
			FAV5_RETURNRATE_TABLE_F30 AS R
	ON		H.보험사코드 = R.ISRCORPCD
	-- 현재는 모든 보종의 환수율이 동일하고, 보종코드로 매칭 시킬 경우 없는 보종코드도 존재하여 '생보'의 보종코드만 매칭하도록 해놓음..
	AND		R.보종코드 = '생보'
	-- 추후에 보종별로 환수율이 달라진다면, 해당 주석을 해제하고 없는 보종코드가 존재하는 경우 해당 환수율 자료를 생성해줘야 함 (현재 보종코드 '생실'의 환수율 자료 없음)
	--AND		G.보종코드 = R.보종코드
	AND		R.CD_DEPT = '0000000001'
	AND		@산출년월 BETWEEN R.적용년월시작 AND R.적용년월종료
	WHERE	LEFT(H.시작일자, 6) <= @산출년월
	AND		H.계약상태 IN ('C01')
	AND		H.계약상세상태 IN ('001', '002')
	AND		NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = H.보험사코드
							AND		증권번호 = H.증권번호
							AND		LEFT(시작일자, 6) <= @산출년월
							AND		계약상태 IN ('C02', 'C04', 'C05', 'C12', 'C14')
						)
	GROUP BY H.보험사코드, H.증권번호, G.사원코드
    
	CREATE NONCLUSTERED INDEX [idx_#계약상태이력_유지_000]
	ON #계약상태이력_유지 ([보험사코드],[증권번호]) 


	-- 확정 유지고 집계 기준 계약상태이력을 집계
	-- 계약상태가 "실효"인 경우는 마감 테이블을 보지 않고, 계약상태이력 시작일자의 익월 2일까지의 최종 계약상태를 보도록 함.. (수금 마감 기준은 익월 2일까지 기준으로 처리하기 때문)
	SELECT	A.보험사코드, A.증권번호, A.일련번호, A.계약상태, A.계약상세상태,A.시작일자,A.종료일자
			,(CASE	WHEN A.계약상태 = 'C07'
					THEN
						(CASE	WHEN CONVERT(VARCHAR(8), A.시작일자, 112) <= @산출후년월 + '02'
								THEN
									'Y'
								ELSE
									'N'
								END)
					ELSE
						(CASE	WHEN (SELECT CONVERT(VARCHAR(6), ConfigTime, 112) FROM Met_JEO..FP_Contract_Closing WHERE A.마감아이디 = ClosingID) <= @산출후년월
								THEN
									'Y'
								ELSE
									'N'
								END)
					END) AS 마감기준여부
	INTO	#계약상태이력_확정유지
	FROM	계약상태이력 AS A
	INNER JOIN
			#계약상태이력_유지 AS H
	ON		A.보험사코드 = H.보험사코드
	AND		A.증권번호 = H.증권번호


	-- 최종결과
	SELECT	@산출년월 AS 산출년월
			,A.본부명
			,A.지점명
			,A.사원코드
			,A.사원명
			,A.보험사코드
			,DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			,A.증권번호
			,A.상품명
			,A.계약자명
			,A.계약일자
			,(
				SELECT	TOP 1 DBO.UFN_GET_NMCODE('IS139', Y.계약상태)
				FROM	#계약상태이력_확정유지 AS Y
				WHERE	Y.보험사코드 = A.보험사코드
				AND		Y.증권번호 = A.증권번호
				AND		Y.마감기준여부 = 'Y'
				AND		Y.일련번호 = (
										SELECT	TOP 1 (Y2.일련번호)    --[일련번호] 오류 : 이관시 Order by 하지 않아 처음자료가 뒤자료보다 일련번호가 큼 (예,7450000321)
										FROM	#계약상태이력_확정유지 AS Y2
										WHERE	Y2.보험사코드 = Y.보험사코드
										AND		Y2.증권번호 = Y.증권번호
										AND		Y2.마감기준여부 = 'Y'
										ORDER BY Y2.시작일자 DESC, Y2.일련번호 DESC
									)
			) AS 계약상태
			--,(CASE WHEN Y.계약상태 = 'C01' THEN DBO.UFN_GET_NMCODE('IS139_C01', Y.계약상세상태) ELSE DBO.UFN_GET_NMCODE('IS139', Y.계약상태) END) AS 계약상태
			,DATEDIFF(MONTH, (CASE WHEN ISNULL(A.수정계약일자, '') <> '' THEN A.수정계약일자 ELSE A.계약일자 END), (CASE WHEN @유지구분 = '응당' THEN @산출년월 + '01' ELSE @산출후년월 + '01' END)) AS 경과회차
			,(
				SELECT	MAX(P.최종월도)
				FROM	#계약_수금마스터 AS P
				WHERE	P.보험사코드 = A.보험사코드
				AND		P.증권번호 = A.증권번호
				AND		P.사원코드 = A.사원코드
				AND		P.마감년월 <= @산출년월
			) AS 최종납입월도
			,(
				SELECT	MAX(P.납입회차)
				FROM	#계약_수금마스터 AS P
				WHERE	P.보험사코드 = A.보험사코드
				AND		P.증권번호 = A.증권번호
				AND		P.사원코드 = A.사원코드
				AND		P.마감년월 <= @산출년월
			) AS 최종납입회차
			,ISNULL(CONVERT(NUMERIC(18, 0), FLOOR((
				SELECT	SUM(H.MC_1차년도)
				FROM	#계약상태이력_모집 AS H
				WHERE	H.보험사코드 = A.보험사코드
				AND		H.증권번호 = A.증권번호
				AND		H.사원코드 = A.사원코드
			) * (A.공유율 / 100))), 0) AS 모집고
			,ISNULL(CONVERT(NUMERIC(18, 0), FLOOR((
				SELECT	SUM(H.MC_1차년도)
				FROM	#계약상태이력_유지 AS H
				WHERE	H.보험사코드 = A.보험사코드
				AND		H.증권번호 = A.증권번호
				AND		H.사원코드 = A.사원코드
				AND		(CASE	WHEN A.납입방법 = '일시납'
								THEN
									-- 일시납 계약은 무조건 유지 대상으로 합산
									1
								ELSE
									(CASE	WHEN @유지구분 = '응당'
											THEN
												-- 비일시납 계약은 해당 응당회차에 납입한 수납내역이 산출년월 기준 마감년월 기간에 포함되면, 유지 대상으로 합산
												(
													SELECT	COUNT(*)
													FROM	#계약_수금마스터 AS P
													WHERE	P.보험사코드 = A.보험사코드
													AND		P.증권번호 = A.증권번호
													AND		P.사원코드 = A.사원코드
													AND		P.납입회차 = DATEDIFF(MONTH, (CASE WHEN ISNULL(A.수정계약일자, '') <> '' THEN A.수정계약일자 ELSE A.계약일자 END), @산출년월 + '01') + 1
													AND		P.마감년월 <= @산출년월
												)
											ELSE
												-- 비일시납은 마감기준이 되는 계약상태가 정상이거나 부활이면, 유지 대상으로 합산
												ISNULL((
													SELECT	TOP 1 (CASE WHEN HK.계약상태 = 'C01' AND HK.계약상세상태 IN ('001', '004') THEN 1 ELSE 0 END)
													FROM	#계약상태이력_확정유지 AS HK
													WHERE	HK.보험사코드 = H.보험사코드
													AND		HK.증권번호 = H.증권번호
													AND		HK.마감기준여부 = 'Y'
													AND		HK.일련번호 = (
																			SELECT	TOP 1 (HK2.일련번호)
																			FROM	#계약상태이력_확정유지 AS HK2
																			WHERE	HK2.보험사코드 = HK.보험사코드
																			AND		HK2.증권번호 = HK.증권번호
																			AND		HK2.마감기준여부 = 'Y'
																			ORDER BY HK2.시작일자 DESC, HK2.일련번호 DESC
																		)

													/*
													--기존소스 (2019.06.17 백성흠 수정)
													AND		HK.일련번호 = (
																			SELECT	MAX(HK2.일련번호) --[일련번호] 오류 : 이관시 Order by 하지 않아 처음자료가 뒤자료보다 일련번호가 큼 (예,7450000321)
																			FROM	#계약상태이력_확정유지 AS HK2
																			WHERE	HK2.보험사코드 = HK.보험사코드
																			AND		HK2.증권번호 = HK.증권번호
																			AND		HK2.마감기준여부 = 'Y'
																		)
                                                    */

													/*
													SELECT	1
													FROM	계약상태이력 AS A
													INNER JOIN
															Met_JEO..FP_Contract_Closing AS C
													ON		A.마감아이디 = C.ClosingID
													AND		CONVERT(VARCHAR(6), C.ConfigTime, 112) <= @산출후년월
													WHERE	A.보험사코드 = H.보험사코드
													AND		A.증권번호 = H.증권번호
													AND		A.계약상태 IN ('C01')
													AND		A.계약상세상태 IN ('001', '004')
													AND		A.일련번호 = (
																			SELECT	MAX(일련번호)
																			FROM	계약상태이력 AS H2
																			INNER JOIN
																					Met_JEO..FP_Contract_Closing AS C
																			ON		H2.마감아이디 = C.ClosingID
																			AND		CONVERT(VARCHAR(6), C.ConfigTime, 112) <= @산출후년월
																			WHERE	H2.보험사코드 = A.보험사코드
																			AND		H2.증권번호 = A.증권번호
																		)
													*/
												), 0)
											END)
								END)
				= 1
			) * (A.공유율 / 100))), 0) AS 유지고
	INTO	#유지율상세
	FROM	#계약마스터 AS A
	/*
	INNER JOIN
			계약상태이력 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	INNER JOIN
			Met_JEO..FP_Contract_Closing AS C
	ON		B.마감아이디 = C.ClosingID
	AND		CONVERT(VARCHAR(6), C.ConfigTime, 112) <= @산출후년월
	WHERE	B.일련번호 = (
							SELECT	MAX(H.일련번호)
							FROM	계약상태이력 AS H
							INNER JOIN
									Met_JEO..FP_Contract_Closing AS C
							ON		H.마감아이디 = C.ClosingID
							AND		CONVERT(VARCHAR(6), C.ConfigTime, 112) <= @산출후년월
							WHERE	H.보험사코드 = B.보험사코드
							AND		H.증권번호 = B.증권번호
						)
	*/
	
	-- 확정 상세 조회하는 경우는 메트라이프 데이터는 별도로 가져옴
	UNION ALL

	SELECT	A.산출년월
			,SW.본부명
			,SW.지점명
			,A.사원코드
			,SW.사원명
			,A.보험사코드
			,A.보험사명
			,A.증권번호
			,A.상품명
			,A.계약자명
			,A.계약일자
			,A.계약상태명
			,A.경과회차
			,A.최종납입월도
			,A.최종납입회차
			,A.모집고
			,A.유지고
	FROM	계약_유지율_보험사항목별_상세 AS A
	INNER JOIN
			사원마스터V AS SW
	ON		A.사원코드 = SW.사원코드
	WHERE	산출년월 = @산출년월
	AND		A.경과회차 BETWEEN @유지시작회차 AND @유지종료회차
	AND		(CASE WHEN @유지구분 = '확정' THEN '1' ELSE '0' END) = '1'
	AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	
	-- 최종결과
	-- 메트라이프 확정 데이터를 가져오는 경우 모집고가 0인 데이터도 가져옴
	SELECT	*
	FROM	#유지율상세
	WHERE	(CASE WHEN 보험사코드 = 'ISR112' AND @유지구분 = '확정' THEN '0' ELSE 모집고 END)
	<>		(CASE WHEN 보험사코드 = 'ISR112' AND @유지구분 = '확정' THEN '1' ELSE 0 END)
	ORDER BY 계약일자 desc, 보험사코드, 증권번호

	DROP TABLE #계약상태이력_확정유지;
	DROP TABLE #계약상태이력_유지;
	DROP TABLE #계약상태이력_모집;
	DROP TABLE #계약_수금마스터;
	DROP TABLE #계약마스터;
	DROP TABLE #유지율상세;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

