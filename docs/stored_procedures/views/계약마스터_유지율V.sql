










CREATE VIEW [dbo].[계약마스터_유지율V]
AS
	SELECT	A.보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			,A.증권번호, A.단체증권번호, A.차량번호, A.계약일자, A.보종코드, A.보종상세
			,H.납입보험료, H.실납입보험료
			,H.보험사환산P_1차년도, H.보험사환산P_2차년도, H.보험사환산P_3차년도
			,H.환산P_1차년도, H.환산P_2차년도, H.환산P_3차년도
			,H.MC_1차년도, H.MC_2차년도, H.MC_3차년도
			,A.조정율, A.상품별환산율
			,A.익월수수료적용여부, A.선납여부, A.선납개월수, A.본인계약정보, A.갱신여부, A.모바일계약여부
			,A.반송사유, DBO.UFN_GET_NMCODE('IS179', A.반송사유) AS 반송사유명
			,SH.모집자구분, (CASE WHEN SH.모집자구분 = '1' THEN '대표' ELSE '쉐어' END) AS 모집자구분명
			,SH.공유구분 AS 공유구분, SH.공유율 AS 공유율
			,A.납입주기

			,SWR.직상점포코드 AS 모집_직상점포, SWR.본부 AS 모집_본부, SWR.지사 AS 모집_지사, SWR.지점 AS 모집_지점, SWR.팀 AS 모집_팀
			,SWR.본부명 AS 모집_본부명, SWR.지사명 AS 모집_지사명, SWR.지점명 AS 모집_지점명, SWR.팀명 AS 모집_팀명
			,SWR.사원코드 AS 모집_사원코드, SWR.사원명 AS 모집_사원명

			,SWC.직상점포코드 AS 수금_직상점포, SWC.본부 AS 수금_본부, SWC.지사 AS 수금_지사, SWC.지점 AS 수금_지점, SWC.팀 AS 수금_팀
			,SWC.본부명 AS 수금_본부명, SWC.지사명 AS 수금_지사명, SWC.지점명 AS 수금_지점명, SWC.팀명 AS 수금_팀명
			,SWC.사원코드 AS 수금_사원코드, SWC.사원명 AS 수금_사원명
	FROM	계약마스터 AS A (NOLOCK)
	INNER JOIN
			수수료공유자 AS SH (NOLOCK)
	ON		A.보험사코드 = SH.보험사코드
	AND		A.증권번호 = SH.증권번호
	INNER JOIN
			(
				SELECT	보험사코드, 증권번호
						,SUM(납입보험료) AS 납입보험료
						,SUM(실납입보험료) AS 실납입보험료
						,SUM(보험사환산P_1차년도) AS 보험사환산P_1차년도
						,SUM(보험사환산P_2차년도) AS 보험사환산P_2차년도
						,SUM(보험사환산P_3차년도) AS 보험사환산P_3차년도
						,SUM(환산P_1차년도) AS 환산P_1차년도
						,SUM(환산P_2차년도) AS 환산P_2차년도
						,SUM(환산P_3차년도) AS 환산P_3차년도
						,SUM(MC_1차년도) AS MC_1차년도
						,SUM(MC_2차년도) AS MC_2차년도
						,SUM(MC_3차년도) AS MC_3차년도
				FROM	계약상태이력 (NOLOCK)
				GROUP BY 보험사코드, 증권번호
			) AS H
	ON		A.보험사코드 = H.보험사코드
	AND		A.증권번호 = H.증권번호

	LEFT OUTER JOIN
			사원마스터V AS SWR
	ON		SH.사원코드 = SWR.사원코드
	LEFT OUTER JOIN
			사원마스터V AS SWC
	ON		SH.수금사원코드 = SWC.사원코드
