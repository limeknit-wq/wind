
















CREATE VIEW [dbo].[계약마스터_보유계약_시점별V]
AS
	SELECT	A.보험사코드
	        ,sy.NM_CODE as 보험사명
			--,DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			,A.증권번호
			,A.단체증권번호
			,A.차량번호
			,A.계약일자
			,A.보험개시일자
			,A.보험종기일자
			,A.계약구분
			,A.보종코드
			,A.보종상세
			,A.상품코드
			,A.상품군
			,A.상품명
			,A.납입주기
			,A.수금방법
			,A.납기코드
			,A.납기명
			,A.납입기간종류
			,A.보험기간
			,A.보험기간종류
			,A.만기일자
			,A.만기일자2
			,A.소멸일자
			,A.도래회차
			,A.최종납입회차
			,A.최종납입일
			,A.최종납입월도
			,A.보험가입금액
			,A.초회보험료
			,A.원보험료
			,A.실보험료
			,A.월납P
			,A.월납환산P
			,A.보험사환산P_1차년도
			,A.보험사환산P_2차년도
			,A.보험사환산P_3차년도
			,A.환산P_1차년도
			,A.환산P_2차년도
			,A.환산P_3차년도
			,A.MC_1차년도
			,A.MC_2차년도
			,A.MC_3차년도
			,A.총환산P
			,A.계약자구분
			,A.계약자명
			,A.계약자주민번호
			,A.계약자외국인구분
			,A.계약자전화번호
			,A.계약자전화번호2
			,A.계약자전화번호3
			,A.계약자휴대폰번호
			,A.계약자휴대폰번호2
			,A.계약자휴대폰번호3
			,A.계약자이메일
			,A.계약자우편번호
			,A.계약자주소1
			,A.계약자주소2
			,A.계약자직업
			,A.주피보험자구분
			,A.주피보험자명
			,A.주피보험자주민번호
			,A.주피보험자외국인구분
			,A.주피보험자전화번호
			,A.주피보험자전화번호2
			,A.주피보험자전화번호3
			,A.주피보험자휴대폰번호
			,A.주피보험자휴대폰번호2
			,A.주피보험자휴대폰번호3
			,A.주피보험자이메일
			,A.주피보험자우편번호
			,A.주피보험자주소
			,A.주피보험자상세주소
			,A.주피보험자직업
			,A.계약자와관계
			,A.이체희망일자
			,A.이체일자
			,A.은행명
			,A.계좌번호
			,A.예금주
			,A.예금주주민번호
			,A.가상계좌
			,A.계약이관구분
			,A.배서구분
			,A.접수상태
			,A.수금상태
			,A.조정율
			,A.상품별환산율
			,A.익월수수료적용여부
			,A.선납여부
			,A.선납개월수
			,A.본인계약정보
			,A.갱신여부
			,A.모바일계약여부
			,A.반송사유
			,DBO.UFN_GET_NMCODE('IS179', A.반송사유) AS 반송사유명

			,A.계약상태_원수사
			,H.시작일자
			,H.종료일자
			,H.계약상태
			,DBO.UFN_GET_NMCODE('IS139', H.계약상태) AS 계약상태명
			,H.계약상세상태
			,(CASE	WHEN H.계약상태 = 'C01'
					THEN
						DBO.UFN_GET_NMCODE('IS139_' + H.계약상태, H.계약상세상태)
					ELSE
						DBO.UFN_GET_NMCODE('IS139', H.계약상태)
					END) AS 계약상세상태명
			,H.회차 AS 최종회차
			,H.납입보험료 AS 최종납입보험료
			,H.실납입보험료 AS 최종실납입보험료
			,H.보험사환산P_1차년도 AS 최종보험사환산P_1차년도
			,H.MC_1차년도 AS 최종MC_1차년도

			,SH.모집자구분
			,(CASE WHEN SH.모집자구분 = '1' THEN '대표' ELSE '쉐어' END) AS 모집자구분명
			,SH.공유구분 AS 공유구분
			,SH.공유율 AS 공유율

			,SWR.직상점포코드 AS 모집_직상점포
			,SWR.사업단 as 모집_사업단
			,SWR.본부 AS 모집_본부 
			,SWR.지점 AS 모집_지점
			,SWR.센터 as 모집_센터
			,SWR.팀 AS 모집_팀

			,SWR.사업단명 as 모집_사업단명
			,SWR.본부명 AS 모집_본부명 
			,SWR.지점명 AS 모집_지점명
			,SWR.센터명 as 모집_센터명
			,SWR.팀명 AS 모집_팀명
			,A.모집사용인코드
			,SWR.사원코드 AS 모집_사원코드
			,SWR.사원명 AS 모집_사원명

			,SWC.직상점포코드 AS 수금_직상점포
			,SWR.사업단 as 수금_사업단
			,SWC.본부 AS 수금_본부 
			,SWC.지점 AS 수금_지점
			,SWR.센터 as 수금_센터
			,SWC.팀 AS 수금_팀
			,SWR.사업단명 as 수금_사업단명
			,SWC.본부명 AS 수금_본부명 
			,SWC.지점명 AS 수금_지점명
			,SWR.센터명 as 수금_센터명
			,SWC.팀명 AS 수금_팀명
			,A.수금사용인코드
			,A.수금사원코드 AS 수금_사원코드
			,SWC.사원명 AS 수금_사원명

			,A.비고
			,A.등록일자
			,A.등록사원코드
			,nw.사원명  AS 등록사원명 

			/*
			,(CASE	WHEN H.계약상태 IN ('정상', 'C01', '') AND ISNULL(납입주기, '') NOT IN ('일시납') AND ISDATE(A.최종납입월도 + '01') = 1 
					THEN
						(CASE	WHEN DATEDIFF(MONTH, LEFT((CASE WHEN ISDATE(A.최종납입월도 + '01') = 0 THEN A.계약일자 ELSE A.최종납입월도 END), 6) + '01', CONVERT(VARCHAR(10), GETDATE(), 112)) = 2
								THEN '연체' 
								WHEN DATEDIFF(MONTH, LEFT((CASE WHEN ISDATE(A.최종납입월도 + '01') = 0 THEN A.계약일자 ELSE A.최종납입월도 END), 6) + '01', CONVERT(VARCHAR(10), GETDATE(), 112)) > 2
								THEN '실효'
								ELSE
									(CASE WHEN ISNULL(H.계약상태, '') = '' THEN '정상' ELSE DBO.UFN_GET_NMCODE('IS139', H.계약상태) END)
								END)
					ELSE
						DBO.UFN_GET_NMCODE('IS139', H.계약상태)
					END) AS 수납상태
			*/
	FROM	계약마스터 AS A (NOLOCK)

	INNER JOIN
			수수료공유자 AS SH (NOLOCK)
	ON		A.보험사코드 = SH.보험사코드
	AND		A.증권번호 = SH.증권번호

	INNER JOIN
			계약상태이력 AS H (NOLOCK)
	ON		A.보험사코드 = H.보험사코드
	AND		A.증권번호 = H.증권번호	
	AND		CONVERT(VARCHAR(8), GETDATE(), 112) BETWEEN H.시작일자 AND H.종료일자
	and     H.등록일자 = ( select max(등록일자) from 계약상태이력 where 보험사코드 = H.보험사코드 and 증권번호 = H.증권번호 )
	--AND		H.시작일자 < H.종료일자

	LEFT OUTER JOIN
			사원마스터_시점별V AS SWR
	ON		SH.사원코드 = SWR.사원코드
	AND		LEFT(A.계약일자, 6) BETWEEN SWR.시작년월 AND SWR.종료년월


	LEFT OUTER JOIN   -- 수금사원가져오기....
			사원마스터_시점별V AS SWC  
	ON		A.수금사원코드 = SWC.사원코드
	AND		LEFT(A.계약일자, 6) BETWEEN SWC.시작년월 AND SWC.종료년월

	left outer join 사원마스터 nw (nolock) on nw.사원코드 = A.등록사원코드
	left outer join SY_HRCODE sy(nolock) on sy.CL_CODE='IS01' and sy.CD_CODE = A.보험사코드 
